import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
Rectangle{
id: rect;
color:"Transparent";
Timer{interval: 200;running:audio.playbackState === Audio.PlayingState?true:false;repeat:true;  onRunningChanged: {if(!running)rect1.height=15;}  onTriggered: rect1.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 210;running:audio.playbackState === Audio.PlayingState?true:false;repeat:true;  onRunningChanged: {if(!running)rect2.height=15;}  onTriggered: rect2.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 220;running:audio.playbackState === Audio.PlayingState?true:false;repeat:true;  onRunningChanged: {if(!running)rect3.height=15;}  onTriggered: rect3.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 230;running:audio.playbackState === Audio.PlayingState?true:false;repeat:true;  onRunningChanged: {if(!running)rect4.height=15;}  onTriggered: rect4.height=Math.floor(Math.random() * (parent.height - 20 + 1));}
Timer{interval: 240;running:audio.playbackState === Audio.PlayingState?true:false;repeat:true;  onRunningChanged: {if(!running)rect5.height=15;}  onTriggered: rect5.height=Math.floor(Math.random() * (parent.height - 20 + 1));}

Rectangle{
id: rect1;
color:Theme.highlightColor;
height: 15;
Behavior on height{NumberAnimation{}}
anchors{
    bottom:parent.bottom
}
x:0;
width: parent.width/6;
}

Rectangle{
    color:Theme.highlightColor
    id: rect2;
    height: 15;
    Behavior on height{NumberAnimation{}}
    anchors{
        bottom: parent.bottom
    }
    x:width*1.2;
    width: parent.width/6;
}

Rectangle{
    id: rect3;
    height: 15;
    color:Theme.highlightColor
    Behavior on height{NumberAnimation{}}
    anchors{
        bottom: parent.bottom
    }
    x:width*2.3;
    width: parent.width/6;
}

Rectangle{
    id: rect4;
    height: 15;
    color:Theme.highlightColor
    Behavior on height{NumberAnimation{}}
    anchors{
        bottom: parent.bottom
    }
    x: width*3.4;
    width: parent.width/6;
}

Rectangle{
    id: rect5;
    height: 15;
    color:Theme.highlightColor
    Behavior on height{NumberAnimation{}}
    anchors{
        bottom:parent.bottom
    }
    x:width*4.5;
    width: parent.width/6;
}
}

