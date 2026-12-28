/**
  Copyright (C) 2022 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Silica.private 1.0
import Sailfish.Silica.Background 1.0
import QtMultimedia 5.6


Page{
    backNavigation: true;
    allowedOrientations: decideOrientation();
    id: playerUIRecordings;
    property bool open;
    property string recordingURL
    property string recordingName
    Component.onCompleted: {
        window.recordingsPlayer = true;
    }

    Component.onDestruction: {
        window.recordingsPlayer = false;
    }

    Connections{
        target: window

        onNightVolumeChanged: {
            if(nightVolume) audio.dropVolume(0.3);
            else audio.raiseVolume(1, 1500);
        }

        onRecordingsPlayPause:{
            audio.playPause();
        }

    }


    NumberAnimation{id: fadeOut; duration: 4000; target:audio; property: "volume"; from: 1; }
    NumberAnimation{id: fadeIn; duration: 4000; target:audio; property: "volume"; from: 0; }

    Audio{
        id: audio
        volume: 1
        source: recordingURL
        property bool repeat
        loops: repeat? Audio.Infinite : 0

        onPositionChanged: {
            window.recordingElapsed = getTimeFromMSec(audio.position);
        }

        onPlaying: {
            window.recordingPlaying = true;
            window.recordingName = recordingName;
        }

        onPaused: {
            window.recordingPlaying = false;
        }

        function playPause(){
            if(audio.playbackState === Audio.PlayingState){
                audio.pause();
            }
            else  audio.play()
        }

        function dropVolume(value){
            fadeOut.to = value;
            fadeOut.start();
        }

        function raiseVolume(value, duration){
            fadeIn.to = value;
            fadeIn.duration = duration;
            fadeIn.start();
        }
        onDurationChanged: console.log("Duration" + audio.duration)


        onStatusChanged: {
            console.log("Audio.status: " + status)
            switch(status) {
            case Audio.NoMedia:
                console.log("no media has been set.")
                break
            case Audio.Loading:
                console.log("the media is currently being loaded.")
                break
            case Audio.Loaded:
                console.log("the media has been loaded.")
                audio.play();
                break
            case Audio.Buffering:
                console.log("the media is buffering data.")
                break
            case Audio.Stalled:
                console.log("playback has been interrupted while the media is buffering data.")
                break
            case Audio.Buffered:
                console.log("the media has buffered data.")
                break
            case Audio.EndOfMedia:
                console.log("the media has played to the end.")
                break
            case Audio.InvalidMedia:
                console.log("the media cannot be played.")
                break
            case Audio.UnknownStatus:
                console.log("the status of the media is unknown.")
                break
            }
        }

    }


         function hide(){
             loader.opacity = 0;
             pageStack.pop();
         }

         onStatusChanged: {
                if(status == PageStatus.Active){
                    open = true; var timer = createTimer(playerUIRecordings, (100));
                    timer.triggered.connect(function() {
                        loader.opacity = 1;
                    })}

                else if(status == PageStatus.Inactive){
                    open = false;
                    loader.opacity = 0;
                }
         }

         TouchBlocker{
             z:10;
             anchors.fill: parent;
             enabled: false;
             id: blocker
         }

         Behavior on opacity{FadeAnimation{}}

         QtObject {id: creator; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(playerUIRecordings)} }

         Loader{
             anchors.fill: parent;
             asynchronous: true;
             id: loader;
             opacity: 0;
             Behavior on opacity {FadeAnimation{}}
             source: compactMode? "PlayerUIRecordingsPortrait.qml" : "PlayerUIRecordingsLandscape.qml"
         }
     }
