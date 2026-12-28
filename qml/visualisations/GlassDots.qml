/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/

import QtQuick 2.6

Item{
    z:Infinity
    anchors.fill: parent;
    id: root;
   // Component.onCompleted: {forceActiveFocus();}
    QtObject {id: create; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(root)} }

    Timer{
        id: creationTimer;
        running: true;
        repeat: true;
        triggeredOnStart: true;
        interval: 400;
        onTriggered: {create.createComponent("extras/GlassDot.qml");}
    }
}
