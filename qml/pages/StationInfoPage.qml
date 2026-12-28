/**
Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
Page {
  Connections{
      target: imgDownloader;
      onDownloadComplete:{
          Notices.show(qsTr("Artwork saved"), 3000, Notice.Center);
      }
  }

  allowedOrientations: decideOrientation();
  id: stationInfo

  Component.onCompleted: {
      var timer = createTimer(stationInfo, (200));
      timer.triggered.connect(function() {
          flickable.opacity = 1;
      })
  }

  QtObject {id: create; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(stationInfo)} }

  SilicaFlickable{

    PullDownMenu {
        id: logoDo;
        visible: logoURL ? true : false;

        MenuItem{
            text:qsTr("Save Artwork");
            enabled: qmlUtils.isLocal(logoURL) ? false : true
            onClicked: {
                imgDownloader.download(logoURL, StandardPaths.pictures + "/" + qmlUtils.getFileName(logoURL) + ".png");
            }
        }
    }
    opacity: 0;
    id: flickable;
    anchors.fill: parent;
    contentHeight: column.height;
    Behavior on opacity{FadeAnimation{}}

    Column{
        width: parent.width;
        id: column;
        bottomPadding: Theme.paddingSmall;
        spacing: largeScreen? Theme.paddingLarge *1.5 : Theme.paddingLarge

        PageHeader {
            id: header;
            title: qsTr("Station info")
        }

    Image{
        id: img;
        onStatusChanged:if(img.status == Image.Error) {
              source = "../" + window.defaultPlaceholderImg;
              logoDo.visible = false;
               }
        sourceSize.width: parent.width/4;
        sourceSize.height: parent.width/4;
        width: sourceSize.width;
        height: sourceSize.height;
        anchors.horizontalCenter: parent.horizontalCenter;
        source: logoURL ? logoURL :"../" + window.defaultPlaceholderImg}

    DetailItem {
        label:qsTr("Title");
        value: stationName? stationName: audio.metaData.title
    }

    DetailItem {
        label:qsTr("Genre");
        value: genreName? genreName : audio.metaData.genre;
    }

    DetailItem {
        label:qsTr("Bit rate");
        // Temp until we can figure out a better way to prevent undefined blanking the text out when audio component is been annoying
       // visible: singleStream ? false : true
        Component.onCompleted: {
            l = audio.metaData.audioBitRate
            console.log("Bitrate: " + l)
        }
        property string l;
        value: Math.round(l/1000)  + "Kbps"
    }

    DetailItem {
        label: qsTr("URL");
        value: audio.streamSource
    }
}
}
}

