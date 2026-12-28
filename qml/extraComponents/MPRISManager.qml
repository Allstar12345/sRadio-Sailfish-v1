import QtQuick 2.6
import QtMultimedia 5.6
import Amber.Mpris 1.0
// For 4.4+
Item{
    MprisPlayer {
        id: mprisPlayer
        serviceName: appSettings.getSystemSetting("mprisServiceName", "allstar.sRadio")
        identity: qsTr("sRadio")
        canControl: true
        canPause: false
        canPlay: false
        canGoNext: window.canGoForward
        canGoPrevious: window.canGoPrevious
        canSeek: false
        onOpenUriRequested: message.lastMessage = "Requested to open uri \"" + url + "\""

        playbackStatus: {
                switch (audio.playbackState) {
                case Audio.PlayingState:
                    return Mpris.Playing
                case Audio.PausedState:
                    return Mpris.Paused
                default:
                    return Mpris.Stopped
                }
            }
        onPauseRequested: audio.pause();
        onPlayRequested: audio.play();
        onPlayPauseRequested: audio.playPause();
        onNextRequested: nextStation();
        onPreviousRequested: previousStation();
        onMetaDataChanged: {
            var  titleString = audio.streamSource.length >0? stationName? stationName : audio.metaData.title : qsTr("Unknown title")
            mprisPlayer.metaData.title = titleString;
        }
        }
    Timer {
        interval: metaRefreshInterval;
        running: audio.playbackState === Audio.PlayingState;
        repeat: true;
        triggeredOnStart: true
       // property string titleString
        onTriggered: {
            var  titleString = audio.streamSource.length >0? stationName? stationName : audio.metaData.title : qsTr("Unknown title")
         //   console.log(titleString)
            if(titleString !== undefined) {
                streamMetaText1 = titleString;
                mprisPlayer.metaData.title = titleString;
                mprisPlayer.metaData.artUrl = logoURL;
                mprisPlayer.metaData.artist = audio.metaData.publisher;
                streamMetaText2 = audio.metaData.publisher;


            } else {
                 mprisPlayer.metaData.title = streamMetaText1;
            }
        }
    }


    Connections {
        target: audio
        onPlaybackStateChanged: {
            var status
            if(audio.playbackState === Audio.PlayingState)status = Mpris.Playing
            else if(audio.playbackState === Audio.StoppedState) status = Mpris.Stopped
            else status = Mpris.Paused
            // it seems that in order to use the play button on the Lock screen
            // when canPlay is true so should canPause be.
            mprisPlayer.canPlay =status !== Mpris.Playing
            mprisPlayer.canPause = status !== Mpris.Stopped
            mprisPlayer.playbackStatus = status
           console.log("onPlaybackStateChanged canPlay=" + mprisPlayer.canPlay + ", canPause=" + mprisPlayer.canPause)
        }
    }
}
