import QtQuick
import QtQuick.Controls
import FluentUI
import "../Component"
import "../Global"
import "../Content" as Content

SplitPanel{
    id: root

    property string configName: ""
    property int settingsRequest: 0
    readonly property var toolPages: ({
        "Image Rule": Qt.resolvedUrl("../Content/ImageRule.qml"),
        "Ocr Rule": Qt.resolvedUrl("../Content/OcrRule.qml"),
        "Click Rule": Qt.resolvedUrl("../Content/ClickRule.qml"),
        "Long Click Rule": Qt.resolvedUrl("../Content/LongClickRule.qml"),
        "Swipe Rule": Qt.resolvedUrl("../Content/SwipeRule.qml"),
        "List Rule": Qt.resolvedUrl("../Content/ListRule.qml")
    })

    Component {
        id: taskOverview
        Content.TaskList {
            configName: root.configName
            onTaskSelected: taskId => root.title = taskId
        }
    }

    Timer{
        id: startPython
        interval: 400 // 定时器间隔为一秒
        repeat: false // 设置为一次性定时器
        onTriggered: {
            // 停止定时器
            process_manager.add(root.configName)
            startPython.stop()
        }
    }

    Component {
        id: loadError
        Item {
            FluText {
                anchors.centerIn: parent
                text: qsTr("Could not load settings")
            }
        }
    }

    Timer {
        id: requestSettings
        interval: 45
        onTriggered: root.settingsRequest = process_manager.request_task_settings(root.configName, root.title)
    }

    Connections {
        target: process_manager

        function onConfigViewReady(requestId, settings) {
            if (requestId !== root.settingsRequest)
                return

            if (!settings.args || !settings.values) {
                root.setLoader(loadError)
                return
            }

            root.setLoaderSource(Qt.resolvedUrl("../Component/Args.qml"), {
                configName: root.configName,
                taskName: root.title,
                argsData: settings.args,
                valueData: settings.values
            })
        }
    }

    onTitleChanged: {
        requestSettings.stop()
        settingsRequest = 0

        if (title === "Overview") {
            showDefalut()
        } else if (title === "TaskList") {
            setLoader(taskOverview)
        } else if (toolPages[title]) {
            setLoaderSource(toolPages[title])
        } else if (title && configName) {
            showLoaderPending()
            requestSettings.restart()
        }
    }

    onConfigNameChanged: {
        if(configName === ""){
            console.info('configname is emtry')
            return
        }

        //创建左边的菜单
        const data = JSON.parse(process_manager.gui_menu())
        if(MainEvent.branch == 'master'){
            if('Tools' in data){
                delete data['Tools']
            }
        }

        create(data)

        // 点击的时候顺带创建 python 进程
        setDefalutConfig(configName)
        startPython.start()
    }


    Component.onCompleted:{

        const component = Qt.createComponent("../../qml/Component/Overview.qml")
        if (component.status === Component.Ready) {
            setDefalut(component)

        } else {
            // 组件加载失败
            console.debug('组件!加载失败')
        }
    }
}
