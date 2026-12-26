import QtQuick
import QtQuick.Controls
import FluentUI
import QtQuick.Layouts
import "./ModelParse.js" as MP
import "../Global"

Item {
    id: settingsForm
    objectName: "taskSettingsForm"
    property string argsData: ""
    property string valueData: ""
    // 存入 配置名和 任务名两个 上下文
    property string configName: ""
    property string taskName: ""
    property var settingGroups: []

    function configLabel(source, key, context) {
        const language = MainEvent.language
        const label = source || key
        const translated = qsTranslate(context || "Args", label)
        if (translated !== label || !translator)
            return translated
        return translator.asset_text(key, language) || label
    }

    function configDescription(modelData) {
        if (MP.usesMinutes(modelData))
            return configLabel("Enter minutes. For example, 60 is one hour and 0.5 is 30 seconds.", "runtime_minutes_help")
        const source = modelData && modelData.description
        if (!source)
            return ""
        const description = configLabel(source.replace(/\\n/g, "\n"), source)
        return description === source && /^\w+_help$/.test(source) ? "" : description
    }

    component SettingLabel: RowLayout {
        id: fieldLabel
        property var modelData: null
        readonly property string label: {
            if (!modelData)
                return ""
            const title = configLabel(modelData.title, modelData.name)
            return MP.usesMinutes(modelData) ? configLabel("%1 (minutes)", "runtime_minutes_label").arg(title) : title
        }
        readonly property string description: configDescription(modelData)
        spacing: 4

        FluText {
            Layout.maximumWidth: Math.max(0, fieldLabel.width - (helpButton.visible ? helpButton.width + fieldLabel.spacing : 0))
            text: fieldLabel.label
            font: FluTextStyle.BodyStrong
            wrapMode: Text.WrapAnywhere
        }

        FluIconButton {
            id: helpButton
            objectName: "settingHelpButton"
            visible: fieldLabel.description !== ""
            width: 24
            height: 24
            iconSource: FluentIcons.StatusCircleQuestionMark
            iconSize: 16
            text: qsTr("Setting details")
            onClicked: {
                settingHelp.titleText = fieldLabel.label
                settingHelp.detailText = fieldLabel.description
                settingHelp.open()
            }
        }

        Item { Layout.fillWidth: true }
    }

    Popup {
        id: settingHelp
        objectName: "settingHelpDialog"
        property string titleText: ""
        property string detailText: ""
        anchors.centerIn: Overlay.overlay
        width: Math.min(520, Overlay.overlay ? Overlay.overlay.width - 32 : 520)
        padding: 16
        modal: true
        focus: true
        closePolicy: Popup.CloseOnEscape | Popup.CloseOnPressOutside

        background: Rectangle {
            color: FluTheme.dark ? "#2d2d2d" : "#f9f9f9"
            radius: 6
        }

        contentItem: ColumnLayout {
            spacing: 12

            FluText {
                Layout.fillWidth: true
                text: settingHelp.titleText
                font: FluTextStyle.Subtitle
                wrapMode: Text.WrapAnywhere
                textFormat: Text.PlainText
            }

            ScrollView {
                id: helpScroll
                Layout.fillWidth: true
                Layout.preferredHeight: Math.min(helpText.implicitHeight, Overlay.overlay ? Overlay.overlay.height * 0.55 : 300)
                clip: true
                contentWidth: availableWidth
                ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

                FluText {
                    id: helpText
                    width: helpScroll.availableWidth
                    text: settingHelp.detailText
                    wrapMode: Text.Wrap
                    textFormat: Text.PlainText
                }
            }

            FluButton {
                Layout.alignment: Qt.AlignRight
                text: qsTr("Close details")
                onClicked: settingHelp.close()
            }
        }
    }

    FluScrollablePage {
        width: Math.min(700, parent.width)
        height: parent.height
        spacing: 12
        anchors.horizontalCenter: parent.horizontalCenter

        Repeater {
            model: settingsForm.settingGroups

            FluExpander {
                id: group
                required property var modelData
                expand: true
                headerText: qsTr("%1 Settings").arg(configLabel(modelData.title, modelData.name))
                width: parent.width
                contentHeight: fields.implicitHeight + 24

                Column {
                    id: fields
                    spacing: 4
                    anchors.top: parent.top
                    anchors.topMargin: 12
                    anchors.left: parent.left
                    anchors.leftMargin: 15
                    anchors.right: parent.right
                    anchors.rightMargin: 15

                    Repeater {
                        model: group.modelData.fields

                        Loader {
                            required property var modelData
                            readonly property var fieldData: modelData
                            readonly property string groupName: group.modelData.name
                            width: fields.width
                            height: item ? item.implicitHeight : 34
                            asynchronous: true
                            visible: sourceComponent !== null
                            sourceComponent: settingsForm.editorFor(fieldData.type)
                        }
                    }
                }
            }
        }
    }

    component SettingField: Item {
        readonly property var modelData: (parent && parent.fieldData) || null
        readonly property string groupName: parent ? parent.groupName : ""
        readonly property string valueText: modelData ? String(modelData.value ?? "") : ""
        readonly property string defaultText: modelData ? String(modelData.default ?? "") : ""

        function saveValue(value) {
            return modelData && groupName && settingsForm.set_task(groupName, modelData.name, value)
        }
    }

    function editorFor(type) {
        switch (type) {
        case "string":
        case "date_time":
        case "time":
        case "time_delta":
            return string_item
        case "integer":
            return int_item
        case "number":
            return float_item
        case "boolean":
            return bool_item
        case "enum":
            return enum_item
        case "multi_line":
            return multi_line_item
        default:
            return null
        }
    }

    Component{
        id: string_item
        SettingField {
            id: stringItem
            readonly property bool isDateTime: modelData !== null && (modelData.type === "date_time" || defaultText.startsWith("2023-01-01"))
            readonly property bool isDuration: MP.usesMinutes(modelData) || false
            property string savedDuration: valueText
            readonly property bool canPickWindow: taskName === "Script" && modelData !== null && modelData.name === "handle"
            width: parent.width
            implicitHeight: Math.max(fieldLabel.implicitHeight, string_text.height + 4, windowPicker.visible ? windowPicker.height + 4 : 0)
            Layout.fillHeight: true
            FluTextBox{
                id: string_text
                width: Math.min(300, Math.round(parent.width * 0.42)) - (windowPicker.visible ? windowPicker.width + 6 : 0)
                anchors{
                    top: parent.top
                    topMargin: 2
                    right: windowPicker.visible ? windowPicker.left : parent.right
                    rightMargin: windowPicker.visible ? 6 : 0
                }
                text: stringItem.isDuration ? MP.minutesFromTime(stringItem.savedDuration) : valueText
                placeholderText: stringItem.isDuration ? MP.minutesFromTime(defaultText) : defaultText
                onEditingFinished: {
                    if (stringItem.isDuration) {
                        const duration = MP.timeFromMinutes(text)
                        if (duration === null) {
                            showError(configLabel("Enter a valid number of minutes below 24 hours.", "runtime_minutes_invalid"))
                        } else if (duration !== stringItem.savedDuration) {
                            if (stringItem.saveValue(duration)) {
                                stringItem.savedDuration = duration
                                showSuccess(qsTr("Successful setting"))
                            } else {
                                showError(qsTranslate("TaskList", "Could not save"))
                            }
                        }
                        text = MP.minutesFromTime(stringItem.savedDuration)
                        return
                    }
                    if(stringItem.isDateTime){
                        if(string_text.text === ""){
                            string_text.text = utils.current_datetime()
                        }
                    }

                    if (stringItem.saveValue(text)) {
                        showSuccess( qsTr("Successful setting"))
                    } else {
                        showError(qsTranslate("TaskList", "Could not save"))
                    }
                }
            }

            Loader {
                id: windowPicker
                active: stringItem.canPickWindow
                visible: active
                width: active ? 30 : 0
                height: width
                anchors.right: parent.right
                anchors.verticalCenter: string_text.verticalCenter

                sourceComponent: FluIconButton {
                    id: pickerButton
                    objectName: "emulatorWindowPicker"
                    color: pickMouse.pressed ? pressedColor : pickMouse.containsMouse ? hoverColor : normalColor
                    Accessible.name: qsTr("Drag onto the emulator window")

                    contentItem: Item {
                        Rectangle {
                            anchors.centerIn: parent
                            width: 12
                            height: width
                            radius: width / 2
                            color: "transparent"
                            border.color: pickerButton.iconColor
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: 18
                            height: 1
                            color: pickerButton.iconColor
                        }
                        Rectangle {
                            anchors.centerIn: parent
                            width: 1
                            height: 18
                            color: pickerButton.iconColor
                        }
                    }

                    MouseArea {
                        id: pickMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        preventStealing: true
                        cursorShape: pressed ? Qt.CrossCursor : Qt.OpenHandCursor
                        ToolTip.visible: containsMouse && !pressed
                        ToolTip.delay: 400
                        ToolTip.text: qsTr("Drag onto the emulator window")

                        onReleased: {
                            const selected = utils.window_under_cursor()
                            if (!selected.handle) {
                                showWarning(qsTr("No external window selected"))
                                return
                            }
                            if (!stringItem.saveValue(selected.handle)) {
                                showError(qsTr("Could not save window handle"))
                                return
                            }
                            string_text.text = selected.handle
                            showSuccess(qsTr("Selected: %1").arg(selected.title || selected.handle))
                        }
                    }
                }
            }

            SettingLabel {
                id: fieldLabel
                modelData: stringItem.modelData
                anchors {
                    left: parent.left
                    right: string_text.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
            }

        }
    }
    Component{
        id: int_item
        SettingField {
            id: itemArg
            width: parent.width
            implicitHeight: Math.max(fieldLabel.implicitHeight, itemArg_text.height + 4)
            Layout.fillHeight: true
            FluTextBox{
                id: itemArg_text
                width: Math.min(300, Math.round(parent.width * 0.42))
                anchors{
                    top: parent.top
                    topMargin: 2
                    right: parent.right
                }
                validator: IntValidator {}
                text: valueText
                placeholderText: defaultText
                onEditingFinished: {
                    if (itemArg.saveValue(parseInt(text))) {
                        showSuccess( qsTr("Successful setting"))
                    }
                }
            }

            SettingLabel {
                id: fieldLabel
                modelData: itemArg.modelData
                anchors {
                    left: parent.left
                    right: itemArg_text.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
            }

        }
    }
    Component{
        id: float_item
        SettingField {
            id: itemArg
            width: parent.width
            implicitHeight: Math.max(fieldLabel.implicitHeight, itemArg_text.height + 4)
            Layout.fillHeight: true
            FluTextBox{
                id: itemArg_text
                width: Math.min(300, Math.round(parent.width * 0.42))
                anchors{
                    top: parent.top
                    topMargin: 2
                    right: parent.right
                }
                validator: DoubleValidator {}
                text: valueText
                placeholderText: defaultText
                onEditingFinished: {
                    if (itemArg.saveValue(parseFloat(text))) {
                        showSuccess( qsTr("Successful setting"))
                    }
                }
            }

            SettingLabel {
                id: fieldLabel
                modelData: itemArg.modelData
                anchors {
                    left: parent.left
                    right: itemArg_text.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
            }

        }
    }
    Component{
        id: bool_item
        SettingField {
            id: itemArg
            width: parent.width
            implicitHeight: Math.max(fieldLabel.implicitHeight, itemArg_text.height + 4)
            Layout.fillHeight: true
            FluCheckBox{
                id: itemArg_text
                anchors{
                    top: parent.top
                    topMargin: 2
                    right: parent.right
                    rightMargin: Math.max(0, Math.min(300, Math.round(parent.width * 0.42)) - itemArg_text.width)
                }
                selected: modelData !== null && modelData.value
                clickFunc: function click_func(){
                    selected = !selected
                    if (itemArg.saveValue(selected)) {
                        showSuccess( qsTr("Successful setting"))
                    }
                }
            }

            SettingLabel {
                id: fieldLabel
                modelData: itemArg.modelData
                anchors {
                    left: parent.left
                    right: itemArg_text.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
            }

        }
    }
    Component{
        id: enum_item
        SettingField {
            id: itemArg
            property var selectedValue: modelData ? modelData.value : undefined
            width: parent.width
            implicitHeight: Math.max(fieldLabel.implicitHeight, itemArg_text.height + 4)
            Layout.fillHeight: true
            FComboBox{
                id: itemArg_text
                width: Math.min(300, Math.round(parent.width * 0.42))
                anchors{
                    top: parent.top
                    topMargin: 2
                    right: parent.right
                }
                textRole: "label"
                valueRole: "value"
                model: modelData ? modelData.options.map(value => ({
                    label: configLabel(String(value), String(value), "ArgOptions"), value: value
                })) : []
                currentIndex: modelData ? modelData.options.indexOf(itemArg.selectedValue) : -1
                onActivated: {
                    if (itemArg.saveValue(currentValue)) {
                        itemArg.selectedValue = currentValue
                        showSuccess( qsTr("Successful setting"))
                    }
                }
            }

            SettingLabel {
                id: fieldLabel
                modelData: itemArg.modelData
                anchors {
                    left: parent.left
                    right: itemArg_text.left
                    rightMargin: 8
                    verticalCenter: parent.verticalCenter
                }
            }

        }
    }
    Component{
        id: multi_line_item
        SettingField {
            id: multiLineItem
            width: parent.width
            implicitHeight: Math.max(fieldLabel.implicitHeight, string_text.height + 4)
            Layout.fillHeight: true
            FluMultilineTextBox{
                id: string_text
                width: Math.min(300, Math.round(parent.width * 0.42))
                anchors{
                    top: parent.top
                    topMargin: 2
                    right: parent.right
                }
                text: valueText
                placeholderText: defaultText
                onEditingFinished: {
                    if (multiLineItem.saveValue(text)) {
                        showSuccess( qsTr("Successful setting"))
                    }
                }
//                onTextChanged: {
//                    if(set_task(multiLineItem.groupName, modelData.name, text)){
//                        showSuccess( qsTr("Successful setting"))
//                    }
//                }
            }

            SettingLabel {
                id: fieldLabel
                modelData: multiLineItem.modelData
                anchors {
                    left: parent.left
                    right: string_text.left
                    rightMargin: 8
                    top: parent.top
                }
            }

        }
    }
    Component.onCompleted: {
        if (!argsData || !valueData)
            return

        const schema = JSON.parse(argsData)
        const values = JSON.parse(valueData)
        const definitions = schema["$defs"] || schema.definitions || {}
        const groups = []
        for (const name in schema.properties) {
            const reference = schema.properties[name].$ref
            if (!reference)
                continue

            const title = MP.parseRef(reference)
            const fields = MP.parseArgument(definitions, title)
            if (fields)
                groups.push({name: name, title: title, fields: MP.mergeArgument(fields, values[name] || {})})
        }
        settingGroups = groups
    }

    function set_task(group, arg, value){
        //如果是字符串
        if( typeof value == "string" ){
        if(process_manager.gui_set_task(configName, taskName, group, arg, value)){
            return true
        }
        else{
            return false
        }}

        //如果是整形的
        else if(typeof value == "number"){
        if(process_manager.gui_set_task_number(configName, taskName, group, arg, value)){
            return true
        }
        else{
            return false
        }}


        //如果是bool的
        else if(typeof value == "boolean"){
        if(process_manager.gui_set_task_bool(configName, taskName, group, arg, value)){
            return true
        }
        else{
            return false
        }}


    }
}
