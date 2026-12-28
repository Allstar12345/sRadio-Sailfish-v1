import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
Connections{
    target: tabs;
    onMovingChanged:{
        if(!tabs.moving)show();
    }
}

function show(){
    var timer = createTimer(customise, (300));timer.triggered.connect(function() {
        customise.visible = true;
        flickable.opacity = 1;
    })}

anchors.fill: parent;
visible: false;
id: customise;
property bool allowDeletion: true
Component.onCompleted: {
    show();
}

SilicaFlickable{
    opacity: 0;
    id: flickable;
    width: parent.width;
    anchors{
        top:parent.top;
        bottom:parent.bottom;
    }
    contentHeight: column.height;
    Behavior on opacity{FadeAnimation{}}

    Column{
        width:parent.width;
        id: column;
        spacing: largeScreen? Theme.paddingLarge : Theme.paddingMedium

        TextSwitch{
            text: qsTr("Bubble controls (Experimental)");
            description: qsTr("This will replace the traditional controls bar with a movable floating bubble")
            checked: bubbleControls
            onClicked: {
                if(bubbleControls){
                    bubbleControls = false;
                    if(bubbleCircle.isOpen){
                        bottomBar.show();
                        bubbleCircle.hide();
                    }
                }
                else {
                    bubbleControls = true;
                    if(bottomBar.open){
                        bottomBar.hide();
                        bubbleCircle.show();
                    }
                }
            }
        }

        TextSwitch{
            text: qsTr("Show favourites overview")
            description: qsTr("Show your favourites on the apps homescreen")
            checked: showFavsOnHome
            onClicked: {
                if(showFavsOnHome){
                    showFavsOnHome = false;
                }
                else showFavsOnHome = true;
            }
        }

        Slider{
            visible: showFavsOnHome;
            opacity: showFavsOnHome ? 1 : 0
            Behavior on opacity {FadeAnimation{}}
            valueText: Math.round(value) + " " + qsTr("Favourites");
            stepSize: 1;
            value: appSettings.getSystemSetting("homeFavsLimit", 50);
            onValueChanged:{
                appSettings.saveSystemSetting("homeFavsLimit", value);
            }
            minimumValue: 1;
            maximumValue: 100;
            width: parent.width;
            label: qsTr("How many favourites to show")}

        TextSwitch{
            text: qsTr("Show recents overview")
            description: qsTr("Shows recently played stations on the apps homescreen")
            checked: showRecentsOnHome
            onClicked: {
                if(showRecentsOnHome){
                    showRecentsOnHome = false;
                }
                else showRecentsOnHome = true;
            }
        }

        Slider{
            visible: showRecentsOnHome;
            opacity: showRecentsOnHome ? 1 : 0
            Behavior on opacity {FadeAnimation{}}
            valueText: Math.round(value)+ " "+ qsTr("Recents");
            stepSize: 1;
            value: appSettings.getSystemSetting("homeRecentsLimit", 50);
            onValueChanged:{
                appSettings.saveSystemSetting("homeRecentsLimit", value);
            }
            minimumValue: 1;
            maximumValue: 100;
            width: parent.width
            label: qsTr("How many recents to show")
        }

        ComboBox{
        label: qsTr("Screen orientation")
        Component.onCompleted: {
            if(appSettings.getSystemSetting("orientationLabel", "") === "") currentIndex = 0;
            else currentIndex = parseInt(appSettings.getSystemSetting("orientationLabel", ""))
        }
        onCurrentIndexChanged:{
            appSettings.saveSystemSetting("orientationLabel", currentIndex);
        }
         menu: ContextMenu{

             MenuItem{
                 text: qsTr("Automatic");
                 onClicked: {
                     appSettings.saveSystemSetting("applicationOrientation", "All");
                     allowedOri = "All";
                 }
             }
             MenuItem{
                 text: qsTr("Portrait");
                 onClicked: {
                     appSettings.saveSystemSetting("applicationOrientation", "Portrait");
                     allowedOri = "Portrait";
                 }
             }
             MenuItem{
                 text: qsTr("Landscape");
                 onClicked: {
                     appSettings.saveSystemSetting("applicationOrientation", "Landscape");
                     allowedOri = "Landscape";
                 }
             }

         }

        }

        Button{
            width: parent.width/1.1;
            anchors.horizontalCenter: parent.horizontalCenter;
            text: qsTr("Record Location");
            onClicked: {
                pageStack.push(Qt.resolvedUrl("RecordingLocationPicker.qml"));
            }
        }

        SectionHeader{text:qsTr("Player")}


        TextSwitch{
            text: qsTr("Fullscreen player artwork");
            description: qsTr("Let artwork take up the entire screen in the player UI")
            checked: playerUIArtFullscreen
            onClicked: {
                if(playerUIArtFullscreen){
                    playerUIArtFullscreen = false;
                }
                else playerUIArtFullscreen = true;
            }
        }

        Button{
            width: parent.width/1.1;
            anchors.horizontalCenter: parent.horizontalCenter;
            text: qsTr("Visualisations");
            onClicked: {
                pageStack.push(Qt.resolvedUrl("VisualisationsPickerPage.qml"));
            }
        }




        SectionHeader{
            text:qsTr("Car Mode")
        }

        ComboBox{
        label: qsTr("Switch to Car Mode")
        Component.onCompleted: {
            if(appSettings.getSystemSetting("carmodeLabel", "") === "")currentIndex = 2;
            else currentIndex = parseInt(appSettings.getSystemSetting("carmodeLabel", ""));
        }
        onCurrentIndexChanged:{
            appSettings.saveSystemSetting("carmodeLabel", currentIndex);
        }
        menu: ContextMenu{

             MenuItem{
                 text:qsTr("Always on");
                 onClicked: {
                     carMode = true;
                     carModeToggle = false;
                     appSettings.saveSystemSetting("carMode", "true");
                     appSettings.saveSystemSetting("carModeToggle", "false");
                 }
             }

             MenuItem{
                 text:qsTr("Never on");
                 onClicked: {
                     carMode = false;
                     carModeToggle = false;
                     appSettings.saveSystemSetting("carMode", "");
                     appSettings.saveSystemSetting("carModeToggle", "false");
                 }
             }

             MenuItem{
                 text:qsTr("Show toggle button");
                 onClicked: {
                     carMode = false;
                     carModeToggle = true;
                     appSettings.saveSystemSetting("carMode", "");
                     appSettings.saveSystemSetting("carModeToggle", "");
                 }
             }
         }
        }

        TextSwitch{
            text: qsTr("Keep screen on with Car Mode")
            description: qsTr("This will prevent the screen from dimming while using Car Mode")
            checked: appSettings.getSystemSetting("noDimForCar", "") === ""? false : true
            onClicked: {
                if(appSettings.getSystemSetting("noDimForCar", "")===""){
                    appSettings.saveSystemSetting("noDimForCar", "true");
                }
                else appSettings.saveSystemSetting("noDimForCar", "");
            }
        }
    }
}
}
