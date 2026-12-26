import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtQuick.Layouts
import Qt.labs.platform

import FluentUI
import "./Global/"
import "./Component/"

FluWindow {
    id:window
    title: "oas"
    readonly property int availableWidth: Screen.desktopAvailableWidth || 960
    readonly property int availableHeight: Screen.desktopAvailableHeight || 620
    width: Math.min(960, Math.floor(availableWidth * 0.9))
    height: Math.min(620, Math.floor(availableHeight * 0.9))
    closeDestory:false
    minimumWidth: Math.min(520, Math.floor(availableWidth * 0.9))
    minimumHeight: Math.min(460, Math.floor(availableHeight * 0.9))
    launchMode: FluWindow.SingleTask

    FluAppBar{
       id:appbar
       z:9
       width: parent.width
    }
//    OverStatus{
//        anchors{
//            top: parent.top
//            horizontalCenter: parent.horizontalCenter
//        }
//    }


// 任务栏的右边边系统图标
    SystemTrayIcon {
        id:system_tray
        visible: true
        icon.source: "qrc:/res/icon.ico"
        tooltip: "oas"
        menu: Menu {
            MenuItem {
                text: "退出"
                onTriggered: {
                    window.destoryWindow()
                    FluApp.closeApp()
                }
            }
        }
        onActivated:
            (reason)=>{
                if(reason === SystemTrayIcon.Trigger){
                    window.show()
                    window.raise()
                    window.requestActivate()
                }
            }
    }

    //添加一份脚本实例的dialog
    Add{
        id: add
        property bool add_open: MainEvent.addOpen
        onAdd_openChanged: {
            add.open()
        }
        onUpdateScriptItems: {
            nav_view.items.addFluPaneItems()
//            process_manager.create_all()
        }
    }
    FluNavigationView{
        id:nav_view
        anchors.fill: parent
        items: ItemsOriginal
        footerItems:ItemsFooter
        z:11
        displayMode:MainEvent.displayMode
        logo: "qrc:/res/icon.ico"
        title:"OAS"
        Component.onCompleted: {
            items.navigationView = nav_view
            footerItems.navigationView = nav_view
            nav_view.setCurrentIndex(0)
            items.addFluPaneItems()
        }
    }
    Component.onCompleted:{
//        process_manager.create_all()
    }

}
