/**
  Copyright (C) 2022 Allstar Software (Paul Wallace)
*/

import QtQuick 2.6
import Sailfish.Silica 1.0

Item {

Connections{
    target: tabs;
    onMovingChanged:{
        if(!tabs.moving)show();
    }
}
anchors.fill: parent;
visible: false;
id: settings;
property bool allowDeletion:true
function show(){var timer = createTimer(settings, (300));timer.triggered.connect(function() {settings.visible=true;flickable.opacity=1;})}

Component.onCompleted: {
    if(tabs.moving === false)show();
}

SilicaFlickable{
    opacity: 0;
    id: flickable;
    width: parent.width;
    anchors{
        top: parent.top;
        bottom: parent.bottom;
    }
    contentHeight: column.height;
    Behavior on opacity{FadeAnimation{}
    }

    Column{
        width:parent.width;
        id: column;
        spacing: largeScreen? Theme.paddingLarge: Theme.paddingMedium

        TextSwitch{
        checked: appSettings.getSystemSetting("fadeInAudio", "") === "" ? false : true
        text: qsTr("Fade in audio");
        description: qsTr("This will smoothly fade the audio in when playback starts")
        onClicked: {
            if(appSettings.getSystemSetting("fadeInAudio", "")==="") appSettings.saveSystemSetting("fadeInAudio", "true")
           else{
                appSettings.saveSystemSetting("fadeInAudio", "");
                audio.volume = 1;
            }
        }
        }

        TextSwitch{
        checked: appSettings.getSystemSetting("rememberLastStation", "") === "" ? false : true
        text: qsTr("Remember last station");
        description: qsTr("This will remember your last station and automatically play when you open sRadio")
        onClicked: {
            if(appSettings.getSystemSetting("rememberLastStation", "") === ""){
                appSettings.saveSystemSetting("rememberLastStation", "true");
            }
        else{
                appSettings.saveSystemSetting("rememberLastStation", "");
            }
        }
        }

        TextSwitch{
        checked: startFromBuffer
        text: qsTr("Start at buffered percentage")
        description: qsTr("Start playback when buffered to a set percentage, turning this off will start playback immediately but may cause the playback to stutter")
        onClicked: {
            if(startFromBuffer){
                startFromBuffer = false;
                appSettings.saveSystemSetting("startFromBuffer", "false");
            }
            else{
                startFromBuffer = true;
                appSettings.saveSystemSetting("startFromBuffer", "");
                }
        }
        }

        Slider{
            opacity: startFromBuffer ? 1 : 0
            visible: startFromBuffer;
            valueText: Math.round(value*100)+ "%";
            stepSize :0.01;
            value: bufferThres;
            onValueChanged:{
                bufferThres = value;
                appSettings.saveSystemSetting("bufferThres", value);
            }
            minimumValue: 0.05;
            maximumValue: 1.0;
            width: parent.width;
            label: qsTr("Buffer percentage")
            Behavior on opacity {FadeAnimation{}}
        }

        TextSwitch{
        checked: monitorBattery
        text:qsTr("Monitor battery");
        description: qsTr("This will monitor the battery when playing the radio and perform an action when battery reaches a set percentage")
        onClicked: {
            if(monitorBattery){
                appSettings.saveSystemSetting("monitorBattery", "");
                monitorBattery = false;
            }
        else{
                appSettings.saveSystemSetting("monitorBattery", "true");
                monitorBattery = true;
            }
        }
        }

        ComboBox{
        visible: monitorBattery
        opacity: monitorBattery ? 1 : 0
        Behavior on opacity {FadeAnimation{}}
        label: qsTr("Battery action")
        Component.onCompleted: {
            if(appSettings.getSystemSetting("batteryMonitorActionLabel", "") === "") currentIndex = 0;
            else currentIndex = parseInt(appSettings.getSystemSetting("batteryMonitorActionLabel", ""))
        }
        onCurrentIndexChanged:{
            appSettings.saveSystemSetting("batteryMonitorActionLabel", currentIndex);
        }
        menu:ContextMenu{

            MenuItem{
            text:qsTr("Stop playback");
            onClicked: {
                appSettings.saveSystemSetting("batteryMonitorAction", "stop");
            }
        }
        MenuItem{
            text:qsTr("Close sRadio");
            onClicked: {
                appSettings.saveSystemSetting("batteryMonitorAction", "quit");
            }
        }
        MenuItem{
            text:qsTr("Lower volume");
            onClicked: {
                appSettings.saveSystemSetting("batteryMonitorAction", "voldown");
            }
        }
        }
        }

        Slider{
            visible: monitorBattery;
            opacity: monitorBattery ? 1 : 0
            valueText: Math.round(value)+ "%";
            stepSize: 1;
            value: appSettings.getSystemSetting("batteryMonitorPerc", "20");
            onValueChanged:{
                appSettings.saveSystemSetting("batteryMonitorPerc", value);
            }
            minimumValue: 5;
            maximumValue: 90;
            width: parent.width;
            label: qsTr("Battery action percentage")
            Behavior on opacity {FadeAnimation{}}
        }


       ComboBox{
           label: qsTr("Stream Format")
           Component.onCompleted: {
               if(appSettings.getSystemSetting("streamFormatLabel", "") === "")currentIndex = 0;
               else currentIndex = parseInt(appSettings.getSystemSetting("streamFormatLabel", ""))
           }
           onCurrentIndexChanged:{
               appSettings.saveSystemSetting("streamFormatLabel", currentIndex);
           }

     menu: ContextMenu{

     MenuItem{
         text:qsTr("Show all");
         onClicked: {
             appSettings.saveSystemSetting("mimeTypeFilter", 0);
         }
     }
     MenuItem{
         text:qsTr("Show only MP3");
         onClicked: {
             appSettings.saveSystemSetting("mimeTypeFilter", 1);
         }
     }
     MenuItem{
         text:qsTr("Show only AAC");
         onClicked: {
             appSettings.saveSystemSetting("mimeTypeFilter", 2);
         }
     }
 }
}

Slider{
    valueText: Math.round(value/1000) + " " + qsTr("Seconds");
    stepSize: 1000;
    value: appSettings.getSystemSetting("metaRefreshInterval", 5000);
    onValueChanged:{
        metaRefreshInterval = value;
        appSettings.saveSystemSetting("metaRefreshInterval", value);
    }
    minimumValue: 1000;
    maximumValue: 30000;
    width: parent.width;
    label: qsTr("Now playing update interval")
}

SilicaItem{
width:parent.width;
height: Theme.itemSizeSmall;
visible: bigPlayCounter > 0

Label{
    anchors{
        leftMargin: Theme.paddingLarge;
        left:parent.left;
        verticalCenter: parent.verticalCenter
    }
    text: qsTr("Play counter")
}

Label{
    anchors{
        rightMargin: Theme.paddingLarge;
        right:parent.right;
        verticalCenter: parent.verticalCenter
    }
    text: getTimeFromMSec(bigPlayCounter*1000)
}
}
}
}
}
