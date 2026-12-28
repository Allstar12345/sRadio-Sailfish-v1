/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
Page {
    allowedOrientations: decideOrientation();
    id: keyboardShortcuts
    Component.onCompleted: {
        var timer = createTimer(keyboardShortcuts, (200));
        timer.triggered.connect(function() {
            flickable.opacity = 1;
        })}

    QtObject {id: create; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(stationInfo)} }

    SilicaFlickable{
    opacity: 0;
    id:flickable;
    anchors.fill: parent;
    contentHeight: column.height;
    Behavior on opacity{FadeAnimation{}}

    Column{
        width:parent.width;
        id: column;
        bottomPadding: Theme.paddingSmall;
        spacing: largeScreen?Theme.paddingLarge *1.5 : Theme.paddingLarge

    PageHeader {
        id: header;
        title: qsTr("Keyboard shortcuts")
    }

    SectionHeader{
        text:qsTr("Around The App");
    }

    DetailItem {
        label:qsTr("P - Key");
        value:qsTr("Play/Pause Station");
    }

    DetailItem {
        label:qsTr("N - Key");
        value:qsTr("Next Station");
    }

    DetailItem {
        label:qsTr("B - Key");
        value:qsTr("Previous Station");
    }

    DetailItem {
        label:qsTr("R - Key");
        value:qsTr("Toggle Recording");
    }

    DetailItem {
        label:qsTr("S - Key");
        value:qsTr("Toggle Sleep Timer");
    }

    SectionHeader{
        text:qsTr("Now Playing View");
    }

    DetailItem {
        label:qsTr("F - Key");
        value:qsTr("Add To Favourites");
    }

    DetailItem {
        label:qsTr("C - Key");
        value:qsTr("Toggle Car Mode (show toggle button mode only)");
    }
}
}
}
