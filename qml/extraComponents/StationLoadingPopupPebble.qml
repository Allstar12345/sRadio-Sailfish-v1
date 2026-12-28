import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6

Rectangle {
 radius: width * 0.5
 z: Infinity
 id: root
 property alias running: indi.running
 color: Theme.darkSecondaryColor
 width: Theme.itemSizeMedium
 height: Theme.itemSizeMedium
 anchors{
     bottom: parent.bottom;
     bottomMargin: - root.height;
     horizontalCenter: parent.horizontalCenter
 }
 Behavior on anchors.bottomMargin {SpringAnimation{spring: 1.5; damping: 0.2 }}

 BusyIndicator{
   id: indi
   size: BusyIndicatorSize.Medium
   anchors.centerIn: parent;
   running: audio.status === Audio.Loading || audio.status === Audio.Loaded || audio.status === Audio.Buffering
   onRunningChanged: {
       if(!running) root.anchors.bottomMargin = - root.height;
       else root.anchors.bottomMargin = Theme.paddingLarge * 1.5;
   }
}
}
