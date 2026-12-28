/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
Page {
    allowedOrientations: decideOrientation();
    id: permexplain
    Component.onCompleted: {var timer = createTimer(permexplain, (200));timer.triggered.connect(function() {flickable.opacity=1;})}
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
            title: qsTr("sRadio permissions")
        }

        DetailItem {
        label: qsTr("Internet");
        value: qsTr("This permission allows access to the internet through WLAN or mobile data");
        }

        DetailItem {
        label: qsTr("Play and record audio");
        value: qsTr("This allows audio to be played, the record permission is not used but is bundled together by Jolla");
        }

        DetailItem {
        label: qsTr("User directories");
        value: qsTr("This permission allows access the Documents, Downloads, Music, Pictures, Public and Video folders");
        }

        DetailItem {
        label: qsTr("Media index");
        value: qsTr("This permission allows access to the image picker, we use this for the change image option when editing a favourite");
        }

   }
}
}

