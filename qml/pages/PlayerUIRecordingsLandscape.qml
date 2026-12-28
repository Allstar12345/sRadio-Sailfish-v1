/**
  Copyright (C) 2022 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Silica.private 1.0
Item{
    anchors.fill:parent

SilicaFlickable{
    anchors.fill: parent;
    id: flickableLandscape;
    Behavior on opacity{FadeAnimation{}}

    PullDownMenu{
        MenuItem{
            text: qsTr("Open external")
            onClicked: {
            audio.pause();
            Qt.openUrlExternally(recordingURL);
            }
        }
    }


    Image {
         id: glassTextureImage;
         opacity: 0.2;
         width:parent.width/2;
         source: "image://theme/graphic-shader-texture"
         Behavior on opacity { FadeAnimation { duration: 200 } }
         anchors{
             left:parent.left;
             top:parent.top;
             bottom:parent.bottom
         }
         fillMode: Image.Tile
         horizontalAlignment: Image.AlignLeft
         verticalAlignment: Image.AlignTop

         Image{
         id: artImg;
         z: 1
         width: sourceSize.width;
         height: sourceSize.height;
         sourceSize.width: compactMode? parent.height/1.3 : parent.height/1.8;
         sourceSize.height: compactMode? parent.height/1.3 : parent.height/1.8;
         source: "../" + defaultPlaceholderImg;
         anchors{
             centerIn:parent;
         }
         }
     }


    Item{
        anchors{
            right: parent.right;
            top: parent.top;
            bottom: parent.bottom
        }
        width: parent.width/2

    Label{
        color: Theme.highlightColor;
        font.pixelSize: Theme.fontSizeLarge;
        anchors{
            bottom: slider.top;
            bottomMargin: Theme.paddingLarge;
            horizontalCenter: parent.horizontalCenter;
        }

        truncationMode: TruncationMode.Elide;
        wrapMode: Text.Wrap;
        width: parent.width/1.2;
        text: recordingName? recordingName: audio.metaData.title;
        maximumLineCount: 3;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit
    }

    Slider {
        id: slider
        width: parent.width
        minimumValue: 0
        stepSize: 1000
        maximumValue: audio.duration
        value: audio.position
        valueText: getTimeFromMSec(audio.position);
        anchors{
            bottom: playPause.top;
            bottomMargin: Theme.paddingMedium;
            horizontalCenter: playPause.horizontalCenter
        }
        onPressedChanged: {
            audio.seek(value);
            audio.play();
        }

    }

    IconButton{
        id: playPause;
        icon.source: audio.playbackState === Audio.PlayingState? "image://theme/icon-l-pause?"+ (pressed? Theme.highlightColor: Theme.primaryColor): "image://theme/icon-l-play?" + (pressed? Theme.highlightColor: Theme.primaryColor);
        onClicked: audio.playPause();
        anchors{
            bottom: subControlsRow.top;
            horizontalCenter: parent.horizontalCenter;
            bottomMargin: Theme.paddingLarge*3
        }
    }

    BusyIndicator {
        id: busyIndicator;
        opacity: running? 1 : 0;
        Behavior on opacity {FadeAnimation{}}
        size: BusyIndicatorSize.Large;
        anchors{
            horizontalCenter: playPause.horizontalCenter;
            verticalCenter: playPause.verticalCenter;
        }
        z: 0;
        running: audio.status === Audio.Loading || audio.status === Audio.Loaded || audio.status === Audio.Buffering
    }



   Row{
       id: subControlsRow;
       spacing: largeScreen? Theme.paddingLarge* 1.8 : Theme.paddingMedium* 1.5;
       anchors{
           horizontalCenter: parent.horizontalCenter;
           bottom: parent.bottom;
           bottomMargin: Theme.paddingMedium
       }

       IconButton{
           GlassItem{
               color: Theme.highlightColor;
               Behavior on opacity {FadeAnimation{}}
               radius: 15;
               cache: false;
               anchors.centerIn: parent;
               height: parent.height +5;
               width: parent.width +5;
               opacity: nightVolume ? 0.7 : 0;
           }
           icon.source: "image://theme/icon-m-night?"+ (pressed? Theme.highlightColor: Theme.primaryColor);
           onClicked:{
           nightVolume = !nightVolume
       }

       }


       IconButton{
           GlassItem{
               color:Theme.highlightColor;
               Behavior on opacity {FadeAnimation{}}
               radius: 15;
               cache: false;
               anchors.centerIn: parent;
               height: parent.height +5;
               width: parent.width +5;
               opacity: audio.repeat ? 0.7 : 0;
           }
           icon.source: "image://theme/icon-m-repeat?" + (pressed? Theme.highlightColor: Theme.primaryColor);
           onClicked:{
              audio.repeat = !audio.repeat
           }
         }


       IconButton{
           icon.source: "image://theme/icon-m-share?" + (pressed? Theme.highlightColor: Theme.primaryColor);
           onClicked:{
               // Sailfish Share for 4.2 and higher, old method for 4.0/4.1 compatability
               if(qmlUtils.getOSVersion() >= "4.2"){
               var component = Qt.createComponent("../extraComponents/ShareComponent.qml");
               component.createObject(playerUIRecordings, {toBeSharedPath : recordingURL , mimeType: "audio/mpeg"});
               }

               else{
               pageStack.push(Qt.resolvedUrl("LegacySharePage.qml"), {shareName: recordingName, shareURL: recordingURL});
               }
           }
         }

}
}
}
}
