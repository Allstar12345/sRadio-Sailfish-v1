import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
Rectangle{
id: rect;
color: "Transparent";
property bool isInPicker: parent.objectName === "pickerLoader"
property bool isRunning: isInPicker ? true : audio.playbackState === Audio.PlayingState? true : false
Timer{interval: 200; running:isRunning; repeat:true;  onRunningChanged: {if(!running)rect1.height=15;}  onTriggered: rect1.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 210; running:isRunning; repeat:true;  onRunningChanged: {if(!running)rect2.height=15;}  onTriggered: rect2.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 220; running:isRunning; repeat:true;  onRunningChanged: {if(!running)rect3.height=15;}  onTriggered: rect3.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 230; running:isRunning; repeat:true;  onRunningChanged: {if(!running)rect4.height=15;}  onTriggered: rect4.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 240; running:isRunning; repeat:true;  onRunningChanged: {if(!running)rect5.height=15;}  onTriggered: rect5.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 250; running:isRunning; repeat:true;  onRunningChanged: {if(!running)rect6.height=15;}  onTriggered: rect6.height=Math.floor(Math.random() * (parent.height - 20 + 1));}

Row{
    width: parent.width
    spacing: Theme.paddingMedium
    anchors.bottom: parent.bottom
    x: Theme.paddingMedium;

Rectangle{
    id: rect1;
    color:Theme.highlightColor;
    height: 15;
    Behavior on height{NumberAnimation{}}
    anchors{
        bottom:parent.bottom
    }
    width: parent.width/7;
    }

    Rectangle{
        color:Theme.highlightColor
        id: rect2;
        height: 15;
        Behavior on height{NumberAnimation{}}
        anchors{
            bottom:parent.bottom
        }
        width: parent.width/7;
    }

    Rectangle{
        id: rect3;
        height: 15;
        color:Theme.highlightColor
        Behavior on height{NumberAnimation{}}
        anchors{
            bottom:parent.bottom
        }
        width: parent.width/7;
    }

    Rectangle{
        id: rect4
        ;height: 15;
        color:Theme.highlightColor
        Behavior on height{NumberAnimation{}}
        anchors{
            bottom:parent.bottom
        }
        width: parent.width/7;
    }

    Rectangle{
        id: rect5;
        height: 15;
        color:Theme.highlightColor
        Behavior on height{NumberAnimation{}}
        anchors{
            bottom:parent.bottom
        }
        width: parent.width/7;
    }
    Rectangle{
        id: rect6;
        height: 15;
        color:Theme.highlightColor
        Behavior on height{NumberAnimation{}}
        anchors{
            bottom: parent.bottom
        }
        width: parent.width/7;
    }

}

}

