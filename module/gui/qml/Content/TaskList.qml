import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import FluentUI

Item {
    id: taskList
    property string configName: ""
    signal taskSelected(string taskId)

    property var tasks: ({})
    property var groups: ({})
    property var collapsed: ({})
    property int requestId: 0
    readonly property int columnCount: Math.max(1, Math.min(3, Math.floor(taskView.width / 220)))

    function buildRows(taskGroups, collapsedGroups, columns) {
        const rows = []
        for (const group in taskGroups) {
            rows.push({group: group, tasks: []})
            if (collapsedGroups[group])
                continue

            const members = taskGroups[group]
            for (let start = 0; start < members.length; start += columns)
                rows.push({group: "", tasks: members.slice(start, start + columns)})
        }
        return rows
    }

    function toggleGroup(group) {
        const updated = Object.assign({}, collapsed)
        updated[group] = !updated[group]
        collapsed = updated
    }

    function setEnabled(taskId, enabled) {
        if (!process_manager.gui_set_task_bool(configName, taskId, "scheduler", "enable", enabled)) {
            showError(qsTr("Could not save"))
            return
        }

        const updated = Object.assign({}, tasks)
        updated[taskId] = Object.assign({}, updated[taskId], {enable: enabled})
        tasks = updated
        showSuccess(qsTr("Saved"))
    }

    Component.onCompleted: requestId = process_manager.request_task_list(configName)

    Connections {
        target: process_manager
        function onConfigViewReady(finishedId, result) {
            if (finishedId !== taskList.requestId)
                return

            taskList.requestId = 0
            if (result.tasks)
                taskList.loadTasks(result.tasks)
            else
                showError(qsTr("Could not load tasks"))
        }
    }

    function loadTasks(snapshotJson) {
        const snapshot = JSON.parse(snapshotJson)
        const menu = JSON.parse(process_manager.gui_menu())
        const visibleGroups = {}
        for (const group in menu) {
            const members = menu[group].filter(taskId => taskId in snapshot)
            if (members.length > 0)
                visibleGroups[group] = members
        }
        tasks = snapshot
        groups = visibleGroups
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: taskList.requestId !== 0
        visible: running
    }

    ListView {
        id: taskView
        objectName: "taskOverviewList"
        anchors.horizontalCenter: parent.horizontalCenter
        width: Math.min(800, parent.width)
        height: parent.height
        clip: true
        spacing: 6
        cacheBuffer: 80
        reuseItems: true
        model: taskList.buildRows(taskList.groups, taskList.collapsed, taskList.columnCount)

        ScrollBar.vertical: FluScrollBar {}

        delegate: Column {
            id: taskRow
            required property var modelData
            width: taskView.width - 12

            FluButton {
                visible: taskRow.modelData.group !== ""
                width: parent.width
                height: 34
                onClicked: taskList.toggleGroup(taskRow.modelData.group)

                contentItem: RowLayout {
                    spacing: 8

                    FluIcon {
                        iconSource: taskList.collapsed[taskRow.modelData.group] ? FluentIcons.ChevronRight : FluentIcons.ChevronDown
                        iconSize: 12
                    }
                    FluText {
                        Layout.fillWidth: true
                        text: qsTranslate("FluTreeView", taskRow.modelData.group)
                        font: FluTextStyle.BodyStrong
                    }
                }
            }

            RowLayout {
                width: parent.width
                visible: taskRow.modelData.tasks.length > 0
                spacing: 6

                Repeater {
                    model: taskRow.modelData.tasks

                    FluArea {
                        id: card
                        required property string modelData
                        readonly property var taskState: taskList.tasks[modelData]
                        objectName: "taskOverviewCard"
                        Layout.preferredWidth: Math.floor((taskRow.width - 6 * (taskList.columnCount - 1)) / taskList.columnCount)
                        Layout.preferredHeight: 50

                        FluText {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.right: enabledBox.left
                            anchors.rightMargin: 6
                            anchors.top: parent.top
                            anchors.topMargin: 5
                            text: qsTranslate("FluTreeView", card.modelData)
                            elide: Text.ElideRight
                            font: FluTextStyle.BodyStrong
                        }

                        FluText {
                            anchors.left: parent.left
                            anchors.leftMargin: 8
                            anchors.right: settingsButton.left
                            anchors.rightMargin: 6
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: 5
                            text: card.taskState ? card.taskState.next_run : ""
                            elide: Text.ElideRight
                            font: FluTextStyle.Caption
                        }

                        FluCheckBox {
                            id: enabledBox
                            anchors.right: settingsButton.left
                            anchors.rightMargin: 6
                            anchors.top: parent.top
                            anchors.topMargin: 5
                            selected: card.taskState ? card.taskState.enable : false
                            clickFunc: () => taskList.setEnabled(card.modelData, !selected)
                        }

                        FluButton {
                            id: settingsButton
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            text: qsTr("Settings")
                            onClicked: taskList.taskSelected(card.modelData)
                        }
                    }
                }
                Item { Layout.fillWidth: true }
            }
        }
    }
}
