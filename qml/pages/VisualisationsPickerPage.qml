import QtQuick 2.6
import Sailfish.Silica 1.0

Page{
    id: visPicker
    signal clearSelected
    property string trimmed
    property int selectedIndex: -1
    property int savedSelectedIndex: parseInt(appSettings.getSystemSetting("visPickerIndex", "0"))
    onStatusChanged: {
        if(status==PageStatus.Inactive){
            changeVis();
        }
    }

    function changeVis(){
       if(visPicker.selectedIndex === -1){}

       else{
        trimmed = listModel.get(listView.currentIndex).url;
        trimmed = trimmed.replace("pickerItems/", "");
        trimmed = trimmed.replace("../" , "");
        appSettings.saveSystemSetting("visPickerIndex", listView.currentIndex);
        appSettings.saveSystemSetting("visualisationSource", trimmed)
        window.changeVisualisation();
       }
    }

    QtObject { id: creator; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject( visPicker)} }



    Timer{
        interval: 50;
        id: launchTimer;
        onTriggered: {
            listModel.append({"url" : "../visualisations/pickerItems/FullscreenBars.qml"});
            listModel.append({"url" : "../visualisations/pickerItems/Circles.qml"});
            listModel.append({"url" : "../visualisations/pickerItems/Dots.qml"});
            listModel.append({"url" : "../visualisations/pickerItems/GlassDots.qml"});
            listModel.append({"url" : "../visualisations/pickerItems/Bounce.qml"});
            listModel.append({"url" : "../visualisations/pickerItems/NowPlayingTextFloat.qml"});
        }
    }

    ListModel{id: listModel}

    allowedOrientations: decideOrientation();
    Component.onCompleted: {
        launchTimer.start();
        if(appSettings.getSystemSetting("visPickerfirstRun", "") === ""){
            creator.createComponent("../extraComponents/visPickerTutorial.qml");
        }
    }


    PageHeader {
            id: pHeader
            title: qsTr("Choose a visualisation")
        }

  BusyIndicator{
    running: true
    id: busy
    size: BusyIndicatorSize.Large
    anchors{
        centerIn:parent
    }
    }

ListView{
id: listView;
opacity: 0
visible: false
clip:true;
Behavior on opacity {OpacityAnimator{}}
orientation: Qt.Horizontal
width:parent.width
currentIndex: -1
contentWidth: listView.count * Screen.width
anchors{
    top: pHeader.bottom;
    bottom: pageIndi.top
}
snapMode: ListView.SnapOneItem;
boundsBehavior: Flickable.StopAtBounds;
highlightRangeMode: ListView.StrictlyEnforceRange;
model: listModel
cacheBuffer: 1

// Makes touchwiz look smooth without these loading delays
Timer{
    id: fadeInDelay;
    interval: 800;
    onTriggered:{
        busy.visible = false;
        busy.running = false;
        listView.visible = true;
        listView.opacity = 1;
        pageIndi.visible = true;
    }
}

Timer{
    id: timer;
    interval: 400;
    onTriggered:{
      listView.currentIndex = visPicker.savedSelectedIndex;
    }
}

Component.onCompleted: {
    timer.start();
    fadeInDelay.start();
}

delegate: Rectangle {
    property bool selected
    Connections{
        target: visPicker;
        onClearSelected:{
            selected = false;
        }
    }

    onSelectedChanged: {
        if(selected) visPicker.selectedIndex = listView.currentIndex; else visPicker.selectedIndex= -1;
    }
    color: "Transparent"
    id: delg
    width:  visPicker.width
    height: listView.height



    Loader{
    id: visualisationLoader
    asynchronous: true
    source: model.url
    Behavior on opacity{OpacityAnimator{}}
    visible: status == Loader.Ready
    opacity: status == Loader.Ready? 1:0
    width: parent.width
    anchors{
        bottom: parent.bottom;
        bottomMargin: Theme.paddingLarge;
        top: parent.top
    }
    }



    Rectangle{
        Behavior on opacity{OpacityAnimator{}}
        opacity: delg.selected ? 0.1 : 0;
        anchors.fill: parent;
        color: Theme.secondaryHighlightColor;
        }

    Image{
        Behavior on scale{SpringAnimation { spring: 1.1; damping: 0.2 }}
        Behavior on opacity{OpacityAnimator{}}
        scale: delg.selected ? 1 : 0.90
        opacity: delg.selected? 0.95 : 0;
        z: 1;
        sourceSize.height: Theme.iconSizeLarge;
        sourceSize.width: Theme.iconSizeLarge;
        width: sourceSize.width;
        height: sourceSize.height
        source: "../images/vis_picker_selected.svg"
        anchors{
          top: parent.top;
          topMargin: Theme.paddingMedium;
          horizontalCenter: parent.horizontalCenter
        }
    }
}

}

Item{
    id: pageIndi;
    visible: false;
    height: Theme.itemSizeExtraSmall / 11
    anchors{
        bottom: parent.bottom;
        right: parent.right;
        left: parent.left;
        rightMargin: Theme.paddingSmall / 2;
        leftMargin: Theme.paddingSmall / 2
    }

Rectangle{
    onXChanged:{
        opacity = 0.6;
        if(opaTimer.running) opaTimer.restart();
        else opaTimer.start();
    }

    Timer{
        id: opaTimer;
        interval: 1500;
        onTriggered: {
            parent.opacity = 0;
        }

    }
    Behavior on opacity {OpacityAnimator{duration: 150;}}
    Behavior on x{NumberAnimation{}}
    color: lightTheme? Theme.darkPrimaryColor : Theme.lightPrimaryColor;
    opacity: 0;
    x: listView.currentIndex*width;
    width: visPicker.width/ listModel.count;
    height: Theme.itemSizeExtraSmall / 12;
    anchors{verticalCenter: parent.verticalCenter}
}
}

}
