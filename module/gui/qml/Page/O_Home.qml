import QtQuick
import QtQuick.Layouts
import QtQuick.Window
import QtQuick.Controls
import FluentUI

import "../Component"


SplitPanel{

    property string configName: ""

    onTitleChanged: {
        if(title === "Home"){
            showDefalut()
        }else if(title === "Update"){
            setLoaderSource(Qt.resolvedUrl("Update.qml"))
        }else if(title === "NotifyTest"){
            setLoaderSource(Qt.resolvedUrl("../Content/NotifyTest.qml"))
        }
    }
    Component.onCompleted:{
        var data = { "Home":[], 'Update': [], 'NotifyTest':[]}
        create(data)

        var comp = Qt.createComponent("../../qml/Page/Home.qml")
        if (comp.status === Component.Ready) {
            setDefalut(comp)
        }
    }
}

