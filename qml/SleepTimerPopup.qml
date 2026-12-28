/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0

DockedPanel{
animationDuration: 500;
z: Infinity;
open:true;
id:sleepTimerPopup;
dock: Dock.Bottom;
modal:true;
width: parent.width;
height:compactMode? Theme.itemSizeExtraLarge*4.5 : Theme.itemSizeExtraLarge*4
Component.onCompleted: {
    parent.opacity = 0.2;
    if(blocker) blocker.enabled = true;
}

onOpenChanged: {
    parent.opacity = 1;
    if(blocker) var timer = createTimer(sleepTimerPopup, (400));timer.triggered.connect(function() {blocker.enabled=false;})
}
//make sure parent page handles opacity behavior for smooth transition
// use TouchBlocker if closing this causes accidenatal touch issues
 Column{
     id: column;
     anchors.fill: parent;
     spacing: Theme.paddingLarge*1.5

 Column {
     id: lvColumn;
     width: parent.width - 2 * Theme.paddingMedium;
     x: Theme.paddingMedium;
     anchors.bottomMargin: Theme.paddingLarge;
     spacing: Theme.paddingLarge;

 PageHeader {
     id: pHeader;
     width: parent.width;
     title: qsTr("Sleep Timer")

     IconButton{
         onClicked:{
             sleepTimerPopup.hide();
         }
         visible: compactMode? false : true;
         anchors.left: parent.left;
         icon.source: "image://theme/icon-m-close"
     }
     anchors.horizontalCenter: parent.horizontalCenter
}
}    // description: "Time remaining:" convertMS();

TextSwitch{
    checked: sleepTimer;
    text: qsTr("Enabled");
    onClicked: {
        sleepTimer = !sleepTimer
    }
    anchors{
        horizontalCenter: parent.horizontalCenter
    }
}

ComboBox{
    label:"Timer Action";
    Component.onCompleted: {
        if(appSettings.getSystemSetting("sleepTimerLabel", "") === "") currentIndex = 0;
        else currentIndex = parseInt(appSettings.getSystemSetting("sleepTimerLabel", ""))
    }
    onCurrentIndexChanged:{
        appSettings.saveSystemSetting("sleepTimerLabel", currentIndex);
    }
menu: ContextMenu{
   MenuItem{
       text: qsTr("Pause playback");
       onClicked: {appSettings.saveSystemSetting("sleepTimerFunction", "pause");
       }
   }

   MenuItem{
       text: qsTr("Night volume");
       onClicked: {appSettings.saveSystemSetting("sleepTimerFunction", "dropvolume");
       }
   }

   MenuItem{
       text: qsTr("Close app");
       onClicked: {
           appSettings.saveSystemSetting("sleepTimerFunction", "closeapp");
       }
   }

}
}
function convertMS(milliseconds) {
    var date = new Date(milliseconds);
    var str = '';if(date.getUTCHours()=="0"){}
    else {str += date.getUTCHours() + " hours, ";}
    str += date.getUTCMinutes() + " minutes";
    return str;
}

Slider{
    valueText: parent.convertMS(value);
    stepSize: 300000;
    value: sleepTimerInterval;
    onValueChanged:{
        sleepTimerInterval = value;
    }

    minimumValue: 300000;
    maximumValue: 21600000;
    width: parent.width;
    label: qsTr("Timer Duration")
}
}
}
