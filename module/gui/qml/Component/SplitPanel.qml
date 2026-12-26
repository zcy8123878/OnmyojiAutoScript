import QtQuick
import QtQuick.Controls
import FluentUI
import "../Global"

Item {
    id: splitPanel
    property string title: ""
    property var menuData: null
    property bool waitingForContent: false

    Connections {
        target: MainEvent
        function onLanguageChanged() {
            if (splitPanel.menuData !== null)
                Qt.callLater(splitPanel.rebuildMenu)
        }
    }

    // 左边菜单
    FluArea{
        id: menuArea
        anchors.left: parent.left
        height: parent.height
        width: Math.min(200, Math.max(120, Math.round(splitPanel.width * 0.2)))
        FluTreeView{
            id: menu_tree
            anchors.fill: parent
            selectionMode: FluTabView.SizeToContent

            onItemClicked:(model)=>{
                    MainEvent.menuTitle = model.data.itemId
                    splitPanel.title = model.data.itemId
                }
        }
    }
    // 右边内容
    Loader{
        id: contentDefalut
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.left: menuArea.right
        anchors.leftMargin: 12
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12

        onLoaded: {
            if (!contentDefalut.item)
                return

            if(typeof contentDefalut.item.splitPanel === "undefined"){
                return
            }

            contentDefalut.item.splitPanel = menuArea.parent
        }
    }
    Loader{
        id: contentLoader
        anchors.right: parent.right
        anchors.rightMargin: 12
        anchors.left: menuArea.right
        anchors.leftMargin: 12
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 12
    }

    BusyIndicator {
        anchors.centerIn: contentLoader
        running: contentLoader.visible && (splitPanel.waitingForContent || contentLoader.status === Loader.Loading)
        visible: running
    }

    //创建左边的菜单，最多两级
    //['home', 'xxx':['x1', 'x2']]  是英文的
    function create(data){
        menuData = data
        rebuildMenu()
    }

    function rebuildMenu() {
        const items = []
        for (const groupId in menuData) {
            const children = menuData[groupId]
                .filter(itemId => typeof itemId === "string")
                .map(itemId => menu_tree.createItem(qsTranslate("FluTreeView", itemId), false, [], {itemId: itemId}))
            items.push(menu_tree.createItem(qsTranslate("FluTreeView", groupId), children.length > 0, children, {itemId: groupId}))
        }
        menu_tree.updateData(items)
    }

    //右侧的分为两个部分一个部分是contentDefalut表示固定的不动的
    //第二个部分是一个加载器动态加载不同的组件
    //显示固定的部分
    function showDefalut(){
        waitingForContent = false
        if (contentLoader.status === Loader.Loading)
            contentLoader.active = false
        contentDefalut.visible = true
        contentLoader.visible = false
        contentDefalut.focus = true
    }
    //显示不固定的
    function showLoader(){
        contentDefalut.visible = false
        contentLoader.visible = true
        contentLoader.focus = true
    }

    //设置固定的部分的具体内容  主要是传一个组件
    function setDefalut(component){
        contentDefalut.sourceComponent = component 
        showDefalut()

    }
    //
    function setLoader(component){
        waitingForContent = false
        if (contentLoader.sourceComponent !== component)
            contentLoader.active = false
        contentLoader.asynchronous = false
        contentLoader.sourceComponent = component
        contentLoader.active = true
        showLoader()
    }

    function setLoaderSource(url, properties = {}) {
        waitingForContent = false
        contentLoader.active = false
        contentLoader.asynchronous = true
        contentLoader.setSource(url, properties)
        contentLoader.active = true
        showLoader()
    }

    function showLoaderPending() {
        waitingForContent = true
        contentLoader.active = false
        showLoader()
    }

    //设置配置的名称
    function setDefalutConfig(name){
        if (!contentDefalut.item) {
            console.log("SplitPanel: contentDefalut.item is null in setDefalutConfig")
            return
        }
        contentDefalut.item.configName = name
    }


}
