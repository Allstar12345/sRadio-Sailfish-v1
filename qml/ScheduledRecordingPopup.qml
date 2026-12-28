/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0

DockedPanel{
Connections{
    target:window;
    onSchedShowBusyChanged:{
        underOpacity=0.1;
    }
    onSchedUnavailable:{
        onSwitch.busy=false;
    }
    onSchedAvailable:{
        onSwitch.busy=false;
        onSwitch.checked=true;
        scheduledRecording = true;
    }
}


function convertMS(milliseconds) {var date = new Date(milliseconds);var str = '';if(date.getUTCHours()==="0"){} else {str += date.getUTCHours() + " hours, ";}str += date.getUTCMinutes() + " minutes"; return str;}

property bool fromCustomModel;
animationDuration: 500;
z: Infinity;
open:true;
id:schedPopup;
dock: Dock.Bottom;
modal:true;
width: parent.width;
height:compactMode? Theme.itemSizeExtraLarge*5: Theme.itemSizeExtraLarge*4

Component.onCompleted: {
    schedOpen=true;
    underOpacity=0;
    if(blocker) blocker.enabled=true;

if(!fromCustomModel){
    onSwitch.busy=true;
    getURLForSched(schedId, schedInfo, schedBase);
}

else{
    onSwitch.enabled=true;
}
}


onOpenChanged: {
    if(open){underOpacity=0;schedOpen=true;}
    else{underOpacity=1;schedOpen=false;}
    if(blocker) var timer = createTimer(schedPopup, (400));timer.triggered.connect(function() {blocker.enabled=false;});}

// make sure parent page handles opacity behavior for smooth transition
// use TouchBlocker if closing this causes accidenatal touch issues

 Column{
     id: column;
     anchors.fill: parent;
     spacing: Theme.paddingLarge*1.3

 Column {
     id: lvColumn;
     width: parent.width - 2 * Theme.paddingMedium;
     x: Theme.paddingMedium;
     anchors.bottomMargin: Theme.paddingLarge;
     spacing: Theme.paddingLarge;

 PageHeader {
     id: pHeader;
     width: parent.width;
     title: qsTr("Scheduled Recording")

 IconButton{
     onClicked:{
         schedPopup.hide();
     }
     visible: compactMode? false : true;
     anchors.left: parent.left;
     icon.source: "image://theme/icon-m-close"}
     anchors.horizontalCenter: parent.horizontalCenter

}

Label{
    font.pixelSize:Theme.fontSizeSmall;
    anchors{
        horizontalCenter: parent.horizontalCenter
    }
    width: parent.width/1.2;
    verticalAlignment: Text.AlignVCenter;
    horizontalAlignment: Text.AlignHCenter;
    wrapMode: Text.WordWrap;
    text:qsTr("Scheduled Recording requires sRadio to be running (in cover is fine)");
}
}

TextSwitch{
    id: onSwitch;
    checked: scheduledRecording;
    text: qsTr("Enabled");
    onClicked: {
        if(!scheduledRecording){scheduledRecording=true;onSwitch.checked=true;}
        else{scheduledRecording=false;}
    }
 anchors{
     horizontalCenter: parent.horizontalCenter
 }
}

Row{
width:parent.width;
spacing: Theme.paddingSmall;
anchors{
    horizontalCenter: parent.horizontalCenter
}

ComboBox{
    id: startBox;
    value:appSettings.getSystemSetting("schedRecordingStartTime", "");
    label:qsTr("Start Time");
    width: parent.width/2;
    onClicked:{underOpacity=1;var dialog = pageStack.push("Sailfish.Silica.TimePickerDialog", {minute:scheduledRecordingStartTime.substring(scheduledRecordingStartTime.length, 3), hour: scheduledRecordingStartTime.substring(0, 2), hourMode: DateTime.TwentyFourHours}); dialog.rejected.connect(function(){underOpacity=0.1;}); dialog.accepted.connect(function() {underOpacity=0.1;scheduledRecordingStartTime=dialog.timeText;startBox.value= dialog.timeText; appSettings.saveSystemSetting("schedRecordingStartTime", dialog.timeText)})}
}

ComboBox{
    id: endBox;
    value:appSettings.getSystemSetting("schedRecordingEndTime", "");
    label:qsTr("End Time");
    width: parent.width/2;
    onClicked:{
        underOpacity=1;
        var dialog = pageStack.push("Sailfish.Silica.TimePickerDialog", {minute:scheduledRecordingEndTime.substring(scheduledRecordingEndTime.length, 3), hour: scheduledRecordingEndTime.substring(0, 2),hourMode: DateTime.TwentyFourHours});dialog.rejected.connect(function(){underOpacity=0.1;});dialog.accepted.connect(function() {underOpacity=0.1;scheduledRecordingEndTime=dialog.timeText;endBox.value= dialog.timeText; appSettings.saveSystemSetting("schedRecordingEndTime", dialog.timeText)})}
}
}

TextSwitch{
    checked: scheduledRecordingOverride;
    text: qsTr("Override active recordings");
    description:qsTr("This will stop any recordings which are already in progress when scheduled recording starts, turn this off and scheduled recording will not start if another station is been recorded");
    onClicked: {if(scheduledRecordingOverride){scheduledRecordingOverride=false; appSettings.saveSystemSetting("scheduledRecordingOverride", "false")} else{scheduledRecordingOverride=true; appSettings.saveSystemSetting("scheduledRecordingOverride", "");}}
    anchors{horizontalCenter: parent.horizontalCenter}
}

}
}
