/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0

Item {
property bool showGlass;
property alias glassColour: glass.color;
width:largeScreen? carMode ? Theme.itemSizeSmall *2.5 : Theme.itemSizeSmall *1.4 : carMode? Theme.itemSizeSmall *2 : Theme.itemSizeSmall * 1.4;
opacity: enabled?1:0.6;height: icon.height+label.height;
property bool highlighted;
signal clicked;
signal pressAndHold;
id:root;
property alias text:label.text;
property alias source: icon.source

MouseArea{
    enabled: root.enabled;
    id: mouse;
    anchors.fill: parent;
    onClicked:{
        //haptics.play();
        root.clicked();
    }
    onPressAndHold: root.pressAndHold();
}

Icon{
    id: icon;
    color: mouse.pressed? Theme.highlightColor : root.highlighted ? Theme.highlightColor : Theme.primaryColor;
    anchors{
        horizontalCenter: parent.horizontalCenter;
        top:parent.top
    }
}

GlassItem {
    id: glass;
    opacity: showGlass ? 1 : 0;
    Behavior on opacity {FadeAnimation{}}
    radius: 15;
    cache:false;
    anchors{
        centerIn:icon
    }
}

Label{
    id:label;
    width: parent.width;
    color:mouse.pressed? Theme.highlightColor:root.highlighted? Theme.highlightColor:Theme.primaryColor;
    anchors{
        top:icon.bottom;
        horizontalCenter:parent.horizontalCenter;
        topMargin: Theme.paddingSmall
    }
    horizontalAlignment: Text.AlignHCenter;
    font.pixelSize:carMode? Theme.fontSizeSmall: Theme.fontSizeExtraSmall;
    fontSizeMode: Text.VerticalFit;
    wrapMode:Text.Wrap;
}
}
