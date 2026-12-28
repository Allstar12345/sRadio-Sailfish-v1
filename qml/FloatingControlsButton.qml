/**
Copyright (C) 2022 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
Item{
    id: root;
    property bool secondHalf:rect.x>=Screen.width/2;
    z: isOpen ? Infinity: -1;
    anchors.fill: parent;
    property bool expanded;
    property bool isOpen

    function hide(){
        expanded = false;
        isOpen = false;
        rect.opacity = 0;
        rect.scale = 0.95;
    }

    function show(){
        isOpen = true;
        rect.opacity = 0.9;
        rect.scale = 1;
    }

    Rectangle {
        Behavior on opacity{FadeAnimation{}}
        opacity: expanded? 0.6 : mouseArea.drag.target == undefined? 0 : 0.6;
        color:"black";
        anchors.fill: parent;
        id: fill;
    }

   Item{
       id: visualItem;
       anchors{
           horizontalCenter:rect.horizontalCenter;
           verticalCenter:rect.verticalCenter;
       }
       width:root.expanded? Theme.itemSizeHuge *1.5 : rect.width;
       height: root.expanded? Theme.itemSizeHuge * 1.5 : rect.height
   }

   Label{
       opacity: expanded? 1 : 0;
       Behavior on anchors.horizontalCenterOffset {NumberAnimation{}}
       Behavior on opacity{FadeAnimation{}}
       truncationMode: TruncationMode.Elide;
       font.pixelSize: Theme.fontSizeSmall;
       horizontalAlignment: Text.AlignHCenter;
       fontSizeMode: Text.VerticalFit;
       width: parent.width/1.5;
       anchors{
           horizontalCenter: rect.horizontalCenter;
           horizontalCenterOffset: secondHalf ? -50 : 50;
           bottom: closeButton.top;
           bottomMargin: Theme.paddingMedium
       }

       color: Theme.primaryColor;
       text: audio.streamSource.length >0 ? stationName?  stationName : audio.metaData.title : "";
   }


  Rectangle{
     MouseArea{
         enabled: isOpen ? expanded? true : false : false;
         id: closeMouse;
         anchors.fill: parent;
         onClicked: {
             expanded = false;
         }
         onPressAndHold: {
             audio.killPlayback();
         }
     }

     Image{
         anchors.centerIn: parent;
         source: "image://theme/icon-m-dismiss?" + (closeMouse.pressed? Theme.highlightColor: Theme.primaryColor)
     }
     id: closeButton;
     Behavior on opacity {FadeAnimation{}}
     Behavior on scale{ScaleAnimator{}}
     z:1;
     smooth:true;
     scale:expanded?1:0.95;
     radius: width*0.5;
     height: carMode? Theme.itemSizeMedium: Theme.itemSizeSmall;
     width: carMode? Theme.itemSizeMedium: Theme.itemSizeSmall;
     color: Qt.darker(Theme.highlightBackgroundColor, 1.35);
     opacity: expanded? 0.9 : 0;
     x: secondHalf ? rect.x-width / 1.3 : rect.x+width;

  Behavior on x {NumberAnimation{}}
    anchors{
        bottom: rect.top;
    }
   }

   Rectangle{
    MouseArea{
        z: expanded? Infinity : 0;
        enabled: isOpen?expanded? true : false : false;
        id: playerMouse;
        anchors.fill: parent;
        onClicked: {
            hide();
            pageStack.push(playerUI);
        }
    }

    Image{
        anchors.centerIn: parent;
        source: "image://theme/icon-m-file-audio?" + (playerMouse.pressed? Theme.highlightColor : Theme.primaryColor)
    }

    id: playerUIButton;
    Behavior on opacity {FadeAnimation{}}
    Behavior on scale{ScaleAnimator{}}
    z: expanded? 10 : 0;
    smooth:true;
    scale: expanded? 1 : 0.95;
    radius: width * 0.5;
    height: carMode? Theme.itemSizeMedium : Theme.itemSizeSmall;
    width: carMode? Theme.itemSizeMedium : Theme.itemSizeSmall;
    color: Qt.darker(Theme.highlightBackgroundColor, 1.35);
    opacity: expanded? 0.9 : 0;
    anchors{
        verticalCenter:rect.verticalCenter
    }

    Behavior on x {NumberAnimation{}}
    x: secondHalf ? rect.x - width - Theme.paddingSmall : rect.x+width * 1.3;
   }

   BusyIndicator {
       id: busyIndicator;
       size: BusyIndicatorSize.Medium;
       Behavior on opacity {FadeAnimation{}}
       opacity: isOpen?running? 1:0:0;
       anchors{
           horizontalCenter: rect.horizontalCenter;
           verticalCenter: rect.verticalCenter;
       }
       z: 2;
       running: audio.status === Audio.Loading || audio.status === Audio.Loaded || audio.status === Audio.Buffering
   }
       Rectangle{
       Behavior on opacity {FadeAnimation{}}
       Behavior on scale{ScaleAnimator{}}
       id: rect;
       z:1;
       smooth:true;
       scale:0.95;
       opacity: 0;
       Behavior on x {NumberAnimation{duration:50}}
       Behavior on y{NumberAnimation{duration:50}}
       property point beginDrag
       Drag.active: mouseArea.drag.active
       x: mouseArea.drag.maximumX
   //    onXChanged: {console.log(x>=Screen.width/2)}
       y: mouseArea.drag.maximumY
       width:carMode? Theme.itemSizeLarge : Theme.itemSizeMedium;
       height:carMode? Theme.itemSizeLarge : Theme.itemSizeMedium;
       color: Qt.darker(Theme.highlightBackgroundColor, 1.35);
       radius: width * 0.5

       Image{
           opacity: busyIndicator.running ? expanded ? true : false : true;
           Behavior on opacity {FadeAnimation{}}
           anchors.centerIn: parent;
           source: root.expanded? audio.playbackState == Audio.PlayingState? "image://theme/icon-m-pause?" + (mouseArea.pressed? Theme.highlightColor: Theme.primaryColor): "image://theme/icon-m-play?" + (mouseArea.pressed? Theme.highlightColor : Theme.primaryColor) : "image://theme/icon-m-menu"}

       //drag.maximumX= Screen.width-rect.width*2
       //remember to set maximum drags to new size when expanded!!
       MouseArea {
                     id: mouseArea;
                     enabled: isOpen;
                     z:expanded?0:5
                     onClicked: {
                         if(expanded) audio.playPause();
                         else expanded = true;
                     }

                     height: rect.height + Theme.itemSizeSmall;
                     width: rect.width + Theme.itemSizeSmall
                     drag.minimumY: visualItem.height - rect.height + Theme.paddingSmall
                     drag.maximumY: Screen.height - rect.width - Theme.paddingSmall
                     drag.maximumX: Screen.width - rect.width - Theme.paddingSmall
                     drag.minimumX: Theme.paddingSmall
                     onPressAndHold: {
                         drag.target = parent;
                     }
                     onReleased: {
                         drag.target = undefined;
                     }

                 }
    }
}
