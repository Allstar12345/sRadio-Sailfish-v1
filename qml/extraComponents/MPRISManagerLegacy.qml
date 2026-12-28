import QtQuick 2.6
import org.nemomobile.mpris 1.0
import QtMultimedia 5.6
// For 4.3 and lower
Item{
    MprisPlayer {
        id: mprisPlayer
        serviceName: appSettings.getSystemSetting("mprisServiceName", "allstar.sRadio")
        property var metaData
        identity: qsTr("sRadio")
        canControl: true
        canPause: false
        canPlay: false
        canGoNext: window.canGoForward
        canGoPrevious:window.canGoPrevious
        canSeek: false
        playbackStatus: Mpris.Stopped
        onPauseRequested: audio.pause();
        onPlayRequested: audio.play();
        onPlayPauseRequested: audio.playPause();
        onNextRequested: nextStation();
        onPreviousRequested: previousStation()
        onMetaDataChanged: {
            var metadata = {}
            if (metaData && 'artist' in metaData)
                metadata[Mpris.metadataToString(Mpris.Artist)] = [metaData['artist']] // List of strings
            if (metaData && 'title' in metaData)
                metadata[Mpris.metadataToString(Mpris.Title)] = metaData['title'] // String
            if (metaData && 'artUrl' in metaData)
                metadata[Mpris.metadataToString(Mpris.ArtUrl)] = metaData['artUrl']
            mprisPlayer.metadata = metadata
        }


        }
    Timer {
        interval: metaRefreshInterval;
        running: audio.playbackState === Audio.PlayingState;
        repeat: true;
        triggeredOnStart: true
        onTriggered: {
            var title = audio.metaData.title
            var metaData
            if(title !== undefined) {
                streamMetaText1 = title;
                streamMetaText2 = audio.metaData.publisher;
                metaData = {}
                metaData['title'] = title;
                metaData['artist'] = audio.metaData.publisher;
                metaData['artUrl'] = logoURL;
                mprisPlayer.metaData = metaData;
            } else {
                metaData = {}
                metaData['title'] = streamMetaText1;
                metaData['artist'] = stationName;
                metaData['artUrl'] = logoURL;
                mprisPlayer.metaData = metaData;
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
