/**
  Copyright (C) 2017 Willem-Jan de Hoog
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/

import QtQuick 2.6
import Sailfish.Silica 1.0
import "shoutcast.js" as Shoutcast

Page {
    id: subGenrePage
    objectName: "SubGenrePage"
    property string genreName: ""
    property string genreId: ""
    property bool showBusy: false
    allowedOrientations:decideOrientation()
    Component.onCompleted: {var timer = createTimer(subGenrePage, (400));timer.triggered.connect(function() {genresModel.source= Shoutcast.SecondaryGenreBase+ "?" + Shoutcast.getParentGenrePart(genreId)+ "&" + Shoutcast.DevKeyPart+ "&" + Shoutcast.QueryFormat});genresModel.refresh(); }

    JSONListModel {
        id: genresModel
        query: "$..genre.*"
        onCountChanged: {
            genreView.opacity = 1;
            showBusy = false;
        }
    }

    onGenreIdChanged: {
        showBusy = true;
    }
    function reload() {
        showBusy = true;
        genresModel.refresh();
    }
    Connections {
        target: genresModel
        function onLoaded () {
            showBusy = false;
            if(genresModel.count === 0){
                if(retryAttempts<2){
                    reload();
                    genresModel.retryAttempts++;}
            }

            else{
                genresModel.retryAttempts = 0;
                if(genresModel.count === 0) Notices.show(qsTr("SHOUTcast server did not respond"), 5000, Notice.Center);
            }
        }
        function onTimeout() {
            showBusy = false;
            Notices.show(qsTr("SHOUTcast server did not respond"), 5000, Notice.Center);
            console.log("SHOUTcast server did not respond");
        }
    }

    BusyIndicator {
        id: busyThingy;
        opacity: running? 1:0;
        size: BusyIndicatorSize.Large
        Behavior on opacity {FadeAnimation{}}
        anchors.centerIn: parent
        running: showBusy
    }

    SilicaGridView {
        id: genreView
        opacity: 0;
        visible: true
        Behavior on opacity {FadeAnimation{}}
        model: genresModel.model
        anchors.fill: parent
        cellWidth: largeScreen? carMode? parent.width/2:parent.width/3: compactMode?carMode?parent.width:parent.width/2 : parent.width/3;
        cellHeight: compactMode? cellWidth/3: cellWidth/4
         function getRandomColor() {
          var letters = '0123456789ABCDEF'; var color = '#';
          for (var i = 0; i < 6; i++) {color += letters[Math.floor(Math.random() * 16)];}
          return color;
        }

        PullDownMenu {
            MenuItem {
                text: qsTr("Refresh")
                onClicked: reload()
            }
        }

        header: Column {
            id: lvColumn
            width: parent.width - 2*Theme.paddingMedium
            x: Theme.paddingMedium
            anchors.bottomMargin: Theme.paddingLarge
            spacing: Theme.paddingLarge

            PageHeader {
                id: pHeader;
                title: genreName;
                anchors.horizontalCenter: parent.horizontalCenter;
            }
        }

        delegate: GridItem {
            id: delegate
            width:genreView.cellWidth;
            height: genreView.cellHeight
            Rectangle{
                id: colourBox;
                color: genreView.getRandomColor();
                height: parent.height/1.3;
                width: Theme.itemSizeExtraSmall/3.6;
                anchors{
                    left:parent.left;
                    leftMargin: Theme.paddingMedium;
                    verticalCenter:parent.verticalCenter
                }
            }
            Label {
                id: nameLabel
                anchors{
                    left:colourBox.right;
                    leftMargin: Theme.paddingLarge}

                anchors.verticalCenter: parent.verticalCenter
                color: Theme.primaryColor
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                truncationMode: TruncationMode.Fade
                width: parent.width-colourBox.width-Theme.paddingLarge*1.3
                text: name ? name : qsTr("No Name")
            }

            onClicked: {
                var page = pageStack.nextPage()
                if(!page) pageStack.pushAttached(Qt.resolvedUrl("StationsPage.qml"),{genreId: model.id, genreName: model.name})
                else {
                    page.genreId = model.id;
                    page.genreName = model.name
                }
                pageStack.navigateForward(PageStackAction.Animated)
            }
        }
    }
}

