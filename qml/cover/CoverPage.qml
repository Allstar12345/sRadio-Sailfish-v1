/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Silica.Background 1.0
import Sailfish.Silica.private 1.0



CoverBackground {
    id: cover;
    anchors.fill: parent;
    Behavior on opacity {FadeAnimation{}}

    FilteredImage{
        id: backgroundImage
        opacity: 0.3
        visible: audio.streamSource.length >0 ? false:true
        source: "../" + defaultPlaceholderImg
        filters: Filters["glassBlurDark"];
        sourceSize.width: parent.width;
        sourceSize.height: parent.width
        width: sourceSize.width
        height: sourceSize.height
        anchors.centerIn: parent
        }


    Label {
        font.pixelSize: Theme.fontSizeLarge;
        visible: recordingsPlayer ? false : audio.streamSource.length >0 ? false : true;
        id: labelnostat;
        text: qsTr("No station selected");
        color: Theme.highlightColor;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit;
        width: parent.width/1.1;
        anchors{
            horizontalCenter: parent.horizontalCenter;
            verticalCenter: parent.verticalCenter
        }
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere
    }

    Item{
        id: detailsView;
        anchors.fill: parent
        Rectangle{
            z:1;
            anchors.fill: img;
            color: "Black";
            opacity: audio.streamSource.length >0? 0.3 : 0
        }

    FilteredImage{
        id: img;
        anchors.fill: parent;
        source: logoURL? logoURL: "";
        opacity: 1;
        filters: Filters["glassBlur"];
    }



    Label{
        z: 2;
        visible: recordingsPlayer ? true : audio.streamSource.length >0? true : false;
        id: progressLabel;
        text: recordingsPlayer ? recordingElapsed : getTimeFromMSec(audio.position);
        font.pixelSize: Theme.fontSizeHuge;
        color: Theme.highlightColor;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit;
        width: parent.width/1.1;
        wrapMode: Text.WrapAnywhere

        anchors{
            horizontalCenter: parent.horizontalCenter;
            bottom: singleStream? coverActionSingle.top : coverAction.top;
            top: parent.top;
            topMargin: Theme.paddingSmall
        }
    }

    Label {
        z:2;
        visible: recordingsPlayer ? true : audio.streamSource.length >0? true : false;
        id: label;
        text: recordingsPlayer ? recordingName : audio.streamSource.length>0 ? stationName? stationName : audio.metaData.title : "";
        color: Theme.highlightColor;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit;
        width: parent.width/1.1;
        wrapMode: Text.WrapAtWordBoundaryOrAnywhere

        anchors{
            horizontalCenter: parent.horizontalCenter;
            bottom: recordingsPlayer ? coverActionSingle.top : singleStream? coverActionSingle.top : coverAction.top;
            top: progressLabel.bottom;
            topMargin: Theme.paddingMedium
        }
    }
    }

    CoverActionList {
        enabled: recordingsPlayer ? true : audio.streamSource.length >0? singleStream : false;
        id: coverActionSingle;
        CoverAction {
            onTriggered:{
                if(recordingsPlayer){
                  recordingsPlayPause();
                }
                else{
                audio.playPause();
                }
            }
            iconSource: recordingsPlayer ? recordingPlaying? "image://theme/icon-cover-pause" : "image://theme/icon-cover-play" : audio.playbackState === Audio.PlayingState ? "image://theme/icon-cover-pause" : "image://theme/icon-cover-play"
        }
    }

    CoverActionList {
        enabled: audio.streamSource.length>0? singleStream? false : true : false;
        id: coverAction

        CoverAction {
            iconSource:"image://theme/icon-cover-previous-song";
            onTriggered: {
                previousStation();
            }
        }

        CoverAction {
            onTriggered:{
                audio.playPause();
            }
            iconSource: audio.playbackState === Audio.PlayingState ? "image://theme/icon-cover-pause" : "image://theme/icon-cover-play"
        }

        CoverAction {
            iconSource: "image://theme/icon-cover-next-song";
            onTriggered: {
                nextStation();
            }
        }
    }
}
