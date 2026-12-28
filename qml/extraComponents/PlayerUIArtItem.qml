import QtQuick 2.6
import Sailfish.Silica 1.0
Item{
    width:parent.width;
    height: parent.height;
    property bool showBars

    MouseArea{
        anchors.fill: parent;
        preventStealing: false;
        property real velocity: 0.0;
        property int xStart: 0;
        property int xPrev: 0;
        property bool tracing: false;

         onClicked: {showBars = !showBars;}
         onPressed: {
             xStart = mouse.x;
             xPrev = mouse.x;
             velocity = 0;
             tracing = true;
         }

         onPositionChanged: {
             if(!singleStream){
             if ( !tracing ) return
              var currVel = (mouse.x-xPrev);velocity = (velocity + currVel)/2.0;xPrev = mouse.x
             if ( velocity > 15 && mouse.x > parent.width*0.2 ) { tracing = false; }}
         }
         onReleased: {
             if(!singleStream){
             tracing = false;
             if ( velocity > 15 && mouse.x > parent.width*0.2 ) {
                 leftSwipeInd.flash();
                 previousStation();
             }

             if ( velocity < 15 && mouse.x < parent.width*0.2 ) {
                 rightSwipeInd.flash();
                 nextStation();
             }
         }
         }
     }
Image{

BusyIndicator{
    size: BusyIndicatorSize.Medium;
    running: artImg.status == Image.Loading;
    anchors{centerIn:artImg}
}

Behavior on opacity{FadeAnimation{}}
id:artImg;
opacity:showBars?0:0.7;
width: sourceSize.width;
height: sourceSize.height;
sourceSize.width: compactMode? parent.height/1.3 : parent.height/1.8;
sourceSize.height: compactMode? parent.height/1.3 : parent.height/1.8;
source: playerUIArtFullscreen? "" : logoURL? logoURL : "../" + defaultPlaceholderImg;

onStatusChanged: if (artImg.status == Image.Error) {
                     source= "../"+defaultPlaceholderImg;
                 }
anchors{
    centerIn:parent;
}
}

Loader{
    id: barsLoader;
    opacity: showBars?1:0;
    anchors.centerIn: parent;
    Behavior on opacity{FadeAnimation{}}
    asynchronous: true;
    width:artImg.width/1.2;
    height:artImg.height/1.2;
    source:showBars? "JumpingBars.qml" : ""
}
}
