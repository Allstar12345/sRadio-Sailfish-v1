/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "shoutcast.js" as Shoutcast
import "shoutcastFavorites.js" as ShoutcastFavorites
import "paths.js" as Paths
import "extraComponents"

Page{
id:page;
highContrast: searchField.activeFocus
allowedOrientations: decideOrientation();

TouchBlocker{
    z:10;
    anchors.fill: parent;
    enabled: false;
    id: blocker
}

Behavior on opacity{FadeAnimation{}}

Connections{
    target: window;
    onStartInteractiveTut:{
        creator.createComponent("pages/Tutorial/Interactive.qml")
    }
}

Component.onCompleted: {var timer = createTimer(page, (100));timer.triggered.connect(function() {flickable.opacity=1;})}

QtObject {id: creator; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(page)} }

SearchPage{id:searchPage}

SilicaFlickable{
   id: flickable;
   opacity: 0;
   Behavior on opacity{FadeAnimation{}}
   contentHeight: column.height + Theme.paddingSmall;
   anchors.fill: parent

PullDownMenu {

    MenuItem{
        text:qsTr("Settings");
        onClicked: {
            pageStack.push(Qt.resolvedUrl("SettingsBasePage.qml"));
        }
    }

    MenuItem{
        enabled: networkOnline;
        text:qsTr("Enter URL");
        onClicked: {
            pageStack.push(Qt.resolvedUrl("EnterURLDialog.qml"));
        }
    }
}

Column{
    id: column;
    width:parent.width;
    bottomPadding: Theme.paddingMedium;
    spacing: carMode? 0 : compactMode? 0 : 0

    SectionHeader{
        text: qsTr("Search for stations");
    }


    SearchField {
        enabled: networkOnline;
        id: searchField;
        width: parent.width;
        canHide: text.length>0;
        onHideClicked: {
            text = "";
            searchPage.searchString = "";
        }
        placeholderText:networkOnline? qsTr("Enter your search query") : qsTr("No internet connection");
        text: searchPage.searchString;
        onTextChanged: {
            searchPage.searchString = text.toLowerCase().trim();
        }
        EnterKey.enabled: text.length > 0;
        EnterKey.iconSource: "image://theme/icon-m-enter-next";
        EnterKey.onClicked: {
            pageStack.pushAttached(searchPage);
            pageStack.navigateForward(PageStackAction.Animated);
        }
    }


    Label{
        topPadding: compactMode ? Theme.paddingLarge*4 : Theme.paddingLarge*3;
        bottomPadding: compactMode? Theme.paddingLarge*2 : Theme.paddingLarge;
        id: info;
        visible: favsPanel.visible === false && historyPanel.visible === false;
        anchors.horizontalCenter: parent.horizontalCenter;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit;
        maximumLineCount: 3;
        truncationMode: TruncationMode.Fade;
        wrapMode:Text.Wrap;
        width:parent.width/1.1;
        color:Theme.highlightColor;
        font.pixelSize: Theme.fontSizeExtraLarge;
        text:qsTr("Welcome, choose a option from below to get started")
    }

SectionHeader{
    opacity: searchField.activeFocus? 0.6 : 1;
    visible: favsPanel.visible;
    text: qsTr("Discover your favourites")
}


HomeFavouritesPanel{
    opacity: searchField.activeFocus? 0.6 : 1;
    enabled: searchField.activeFocus? false : true;
    id: favsPanel
}

SectionHeader{
    Behavior on opacity{FadeAnimation{}}
    opacity: searchField.activeFocus? 0.6 : 1;
    visible: historyPanel.visible;
    text: qsTr("Your recents")}

HomeHistoryPanel{
    Behavior on opacity{FadeAnimation{}}
    opacity: searchField.activeFocus ? 0.6 : 1;
    enabled:searchField.activeFocus ? false:true;
    id:historyPanel
}

SectionHeader{
    visible: recordingActive;
    Behavior on opacity{FadeAnimation{}}
    opacity: searchField.activeFocus? 0.6 : 1;
    text: qsTr("Station recording")
}

RecordingProgressWidget{
    id: recWidget;
    visible:recordingActive;
}

// Landscape Row
Row{
    Behavior on opacity{FadeAnimation{}}
    opacity: searchField.activeFocus ? 0.6:1;
    enabled: searchField.activeFocus ? false:true;
    visible: compactMode? false:true;
    topPadding: 0;
    spacing: largeScreen? Theme.paddingLarge * 1.7 : carMode? 0 : Theme.paddingLarge * 1.5;
    anchors.horizontalCenter: parent.horizontalCenter

    IconButtonWithText{
        enabled: networkOnline;
        text:qsTr("Top 500");
        source:"image://theme/icon-m-top-menu";
        onClicked: {
            pageStack.pushAttached(Qt.resolvedUrl("Top500.qml"));
            pageStack.navigateForward(PageStackAction.Animated);
        }
    }

    IconButtonWithText{
        enabled: networkOnline;
        text:qsTr("Genres");
        source:"image://theme/icon-m-accessory-speaker";
        onClicked: {
            pageStack.push(Qt.resolvedUrl("Genres.qml"))
        }
    }

    IconButtonWithText{
        text:qsTr("Favourites");
        source:"image://theme/icon-m-favorite";
        onClicked: {
            pageStack.push(Qt.resolvedUrl("FavouritesPage.qml"))
        }
    }

    IconButtonWithText{
        text:qsTr("History");
        source:"image://theme/icon-m-file-document";
        onClicked: {
            pageStack.push(Qt.resolvedUrl("HistoryPage.qml"))
        }
    }

    IconButtonWithText{
        text:qsTr("Recordings");
        source:recordingActive? "image://theme/icon-m-call-recording-on-light" : "image://theme/icon-m-call-recording-off";
        onClicked: {
            pageStack.push(Qt.resolvedUrl("RecordingsPage.qml"))
        }
    }

    IconButtonWithText{
        text:qsTr("Sleep Timer");
        source:"image://theme/icon-m-timer";
        highlighted: sleepTimer;
        onClicked: {
            creator.createComponent(Qt.resolvedUrl("SleepTimerPopup.qml"))
        }
    }
}


Row{
    Behavior on opacity{FadeAnimation{}}
    opacity: searchField.activeFocus? 0.6 : 1;
    enabled: searchField.activeFocus? false : true;
    visible: compactMode;
    topPadding: compactMode? recordingActive? Theme.paddingLarge : Theme.paddingLarge * 1.1 : 0;
    spacing: largeScreen? carMode? Theme.paddingLarge * 4.5 : Theme.paddingLarge * 4 : compactMode? carMode? Theme.paddingLarge * 1.3 : Theme.paddingLarge * 2.5 : Theme.paddingLarge * 3;
    anchors.horizontalCenter: parent.horizontalCenter;

IconButtonWithText{
    enabled: networkOnline;
    text:qsTr("Top 500");
    source:"image://theme/icon-m-top-menu";
    onClicked: {
        pageStack.pushAttached(Qt.resolvedUrl("Top500.qml"));
        pageStack.navigateForward(PageStackAction.Animated);
    }
}


IconButtonWithText{
    enabled: networkOnline;
    text:qsTr("Genres");
    source:"image://theme/icon-m-accessory-speaker";
    onClicked: {
        pageStack.push(Qt.resolvedUrl("Genres.qml"))
    }
}
IconButtonWithText{
    text:qsTr("Favourites");
    source:"image://theme/icon-m-favorite";
    onClicked: {
        pageStack.push(Qt.resolvedUrl("FavouritesPage.qml"))
    }
}
}

Row{
    Behavior on opacity{FadeAnimation{}}
    opacity: searchField.activeFocus? 0.6:1;
    enabled: searchField.activeFocus?false:true;
    visible: compactMode;
    topPadding: compactMode? recordingActive? Theme.paddingLarge : Theme.paddingLarge * 1.1 : 0;
    spacing: largeScreen?carMode? Theme.paddingLarge * 4.5 : Theme.paddingLarge * 4 : compactMode? carMode? Theme.paddingLarge * 1.3 : Theme.paddingLarge * 2.5 : Theme.paddingLarge * 3;
    anchors.horizontalCenter: parent.horizontalCenter

    IconButtonWithText{
        text:qsTr("History");
        source:"image://theme/icon-m-file-document";
        onClicked: {
            pageStack.push(Qt.resolvedUrl("HistoryPage.qml"))
        }
    }


IconButtonWithText{
    id: recordingsButton;
    text:qsTr("Recordings");
    source:recordingActive? "image://theme/icon-m-call-recording-on-light" : "image://theme/icon-m-call-recording-off";
    onClicked: {
        pageStack.push(Qt.resolvedUrl("RecordingsPage.qml"));
    }
}

IconButtonWithText{
    text:qsTr("Sleep Timer");
    source:"image://theme/icon-m-timer";
    highlighted: sleepTimer;
    onClicked: {
        creator.createComponent(Qt.resolvedUrl("SleepTimerPopup.qml"))
    }
}
}
}
}
}
