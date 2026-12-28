/**
Shoutcast API calls and handling based on https://github.com/wdehoog/shoutcast-sailfish -Copyright (C) 2017 Willem-Jan de Hoog
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "shoutcast.js" as Shoutcast
import "shoutcastStationHistory.js" as ShoutcastHistory
import QtMultimedia 5.6
import AppSettings 1.0
import QMLUtils 1.0
import DownloadManager 1.0
import Nemo.Connectivity 1.0
import Nemo.Mce 1.0
import ImageDownloader 1.0
import Nemo.Notifications 1.0
import "extraComponents"
//import org.nemomobile.ngf 1.0


ApplicationWindow
{
    //NonGraphicalFeedback {
     //   id: haptics;
      //  event: 'pulldown_lock'
    //}

    id: window
    Shortcut {
        sequence: "p";
        context: Qt.ApplicationShortcut;
        onActivated:{
               if(recordingsPlayer){
                  recordingsPlayPause();
                }
                else{
                audio.playPause();
            }
        }
    }

    Shortcut {
        sequence: "n";
        context: Qt.ApplicationShortcut;
        onActivated: {
            if(canGoForward) nextStation();
        }
    }

    Shortcut {
        sequence: "b";
        context: Qt.ApplicationShortcut;
        onActivated: {
            if(canGoPrevious) previousStation();
        }
    }

    Shortcut {
        sequence: "r";
        context: Qt.ApplicationShortcut;
        onActivated: {
            toggleRecording();
        }
    }

    Shortcut {
        sequence: "s";
        context: Qt.ApplicationShortcut;
        onActivated: {
            sleepTimer = !sleepTimer
        }
    }


    ImageDownloader{
        id: imgDownloader
    }

    Connections{
        target: qmlUtils;

        onShowBanner:{
            Notices.show(qsTr(message), 4000, Notice.Center);
        }

        onClosing:{
            if(recordingActive){
                downloadManager.cancel();
            }

            appSettings.saveSystemSetting("bigPlayCounter", bigPlayCounter);
            if(appSettings.getSystemSetting("rememberLastStation", "") === "true"){
                if(audio.streamSource.length>0)appSettings.saveSystemSetting("lastStationURL", audio.streamSource);
                console.log(appSettings.getSystemSetting("lastStationURL", ""));
                appSettings.saveSystemSetting("lastStationTitle", stationName);
                if(logoURL.length>0) appSettings.saveSystemSetting("lastStationImage", logoURL);
            }
        }
    }
    property bool lightTheme: {
            try {
                if (Theme.colorScheme !== Theme.LightOnDark)
                    return true
            } catch (e) {}
            return false
        }
    signal changeVisualisation
    signal addFavourite
    signal schedUnavailable;
    signal schedAvailable;
    signal schedShowBusyChanged
    signal updateFavsPage
    property bool carModeToggle: appSettings.getSystemSetting("carModeToggle", "") === "" ? true : false
    property bool carMode: appSettings.getSystemSetting("carMode", "") === "" ? false : true
    property bool bubbleControls:appSettings.getSystemSetting("bubbleControls", "") === "" ? false : true

    onBubbleControlsChanged: {
        if(bubbleControls) appSettings.saveSystemSetting("bubbleControls", "true");
        else appSettings.saveSystemSetting("bubbleControls", "");
    }

    property string defaultPlaceholderImg: "images/radio.svg"
    property bool singleStream
    signal nextStation
    signal previousStation
    property bool canGoForward: singleStream? false : false
    property bool canGoPrevious: singleStream? false : false
    property bool manualUpdateCheck
    property bool recordingsPlayer
    property bool recordingPlaying
    property string recordingName
    property string recordingElapsed
    signal recordingsPlayPause
    signal updateFavs
    signal startInteractiveTut
    signal updateHistory
    property bool nightVolume
    property bool playerUIArtFullscreen
    onPlayerUIArtFullscreenChanged: {
        if(playerUIArtFullscreen)appSettings.saveSystemSetting("playerUIArtFullscreen", "true");
        else appSettings.saveSystemSetting("playerUIArtFullscreen", "");
    }
    property string batteryActionTriggered
    property bool monitorBattery
    property int metaRefreshInterval
    property bool overideStackResize:false;
    onNightVolumeChanged: {
        if(nightVolume) audio.dropVolume(0.3);
        else audio.raiseVolume(1, 1500);
    }
    _resizeContent: overideStackResize //The lag caused by resizing PageStack for VKB is unbearable, keep false in normal use!!!

    DownloadManager{
        id: downloadManager
        onRecordFailed: {
            Notices.show(qsTr("Recording failed, this stream may not allow recording"), 7000, Notice.Center);
        }

        onDownloadStarted: {
            console.log("Recording Started");
            recordingActive = true;
            recordingTime.start();
        }

        onDownloadError: {
            if(scheduledRecorder.running){
                notification.summary = qsTr("Your sRadio scheduled recording was unable to start");
                notification.body = qsTr("Error: " + code);
                notification.subText = qsTr("Scheduled recording unable to start");
                notification.publish();
            }
            recordingActive = false;
            recordingTime.stop();
            recordedTime = 0;
        }

        onDownloadComplete: {
            recordingActive = false;
            recordingTime.stop();
            recordedTime = 0;
        }

        onDownloadCancelled: {
            recordingActive = false;
            recordingTime.stop();
            recordedTime = 0;
        }

        onDownloadedBytes: {
            recordedBytes = bytesReceived;
        }

        onDirNotExist:{
            Notices.show(qsTr("Unable to start recording, directory is not accessible or you do not have permission to access"), 7000, Notice.Center);
        }
    }

    property int bigPlayCounter: parseInt(appSettings.getSystemSetting("bigPlayCounter", ""))
    property real bufferThres: appSettings.getSystemSetting("bufferThres", 0.2)
    property bool largeScreen:Screen.sizeCategory == Screen.Large
    function getTimeFromMSec(msec) {
        if (msec <= 0 || msec === undefined) {return "0:00"} else {var sec = "" + Math.floor(msec / 1000) % 60
            if (sec.length === 1) sec = "0" + sec
            var hour = Math.floor(msec / 3600000)
            if (hour < 1) {return Math.floor(msec / 60000) + ":" + sec} else { var min = "" + Math.floor(msec / 60000) % 60; if (min.length == 1) min = "0" + min; return hour + ":" + min + ":" + sec}
        }
    }
    Notification {
        id: notification;
        appIcon: "images/icon.svg";
    }
    AppSettings{id:appSettings}
    QMLUtils{id: qmlUtils}
    PlayerUI{id: playerUI}
    BottomControlsBar{id:bottomBar}
    FloatingControlsButton{id: bubbleCircle}


    function toggleSchedRecording(){
    if(recordingActive){
        downloadManager.cancel();
        recordingTime.stop();
        recordedTime = 0;
        recordingActive = false;
        scheduledRecorder.stop();
        scheduledRecording = false;
    }

    else{
        qmlUtils.dirCheckOrCreate(appSettings.getSystemSetting("recordingLocation", StandardPaths.music + "/Recordings"));
        downloadManager.download(scheduledRecordingURL, appSettings.getSystemSetting("recordingLocation", StandardPaths.music + "/Recordings")+ "/" + scheduledRecordingStationName + "-" + Qt.formatDateTime(new Date(), "dd-MM-yy") + "-" + Qt.formatDateTime(new Date(), "hh-mm-ss") + ".mp3");
    }
    }

    function toggleRecording(){

    if(recordingActive){
        downloadManager.cancel();
        recordingTime.stop();
        recordedTime = 0;
        recordingActive = false;
    }
    else{
        qmlUtils.dirCheckOrCreate(appSettings.getSystemSetting("recordingLocation", StandardPaths.music + "/Recordings"));
        downloadManager.download(audio.source, appSettings.getSystemSetting("recordingLocation", StandardPaths.music + "/Recordings") + "/" + stationName + "-" + Qt.formatDateTime(new Date(), "dd-MM-yy") + "-" + Qt.formatDateTime(new Date(), "hh-mm-ss") + ".mp3");
    }

    }

    property string allowedOri: appSettings.getSystemSetting("applicationOrientation", "") === "" ? "All" : appSettings.getSystemSetting("applicationOrientation", "")
    bottomMargin: bottomBar.open? bottomBar.height : 0

    function decideOrientation(){
        if(allowedOri === "All"){
            return Orientation.All
        }
        else if(allowedOri === "Landscape"){
            return Orientation.Landscape
        }
        else if (allowedOri === "Portrait"){
            return Orientation.Portrait
        }
    }

    QtObject {id: create; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(window)} }
    property bool compactMode: checkOrientation()
    initialPage: Component { MainPage { } }
    cover: Qt.resolvedUrl("cover/CoverPage.qml");
    allowedOrientations:Orientation.All
    onOrientationChanged: {
        checkOrientation();
    }

    function checkOrientation(){
        if(orientation === 0) compactMode = true;
        else if(orientation===1) compactMode = true;
        else if(orientation===2) compactMode = false;
        else if(orientation===4) compactMode = true;
        else if(orientation===8) compactMode = false;
        else{
            compactMode = true;
        }
    }




    Timer{
        id: scheduledRecorderInit;
        running: scheduledRecording;
        repeat: true;
        interval: 1000;
        onTriggered:{
        clockTime = Qt.formatDateTime (new Date(), "hh:mm")
        if(clockTime === scheduledRecordingStartTime){
        //use scheduledRecordingOverride to stop any currently active scheduledRecordingStartTime
        //then start the scheduled recording
            if(recordingActive){
            if(scheduledRecordingOverride){
            downloadManager.cancel();
            scheduledRecorder.start();
            var schedtime = createTimer(window, 500);schedtime.triggered.connect(function() {toggleSchedRecording();});
        }
        else{
           Notices.show(qsTr("Your scheduled recording did not start because 'override active recordings' is not turned on"), 7000, Notice.Center);
            }
      }

      else{
       toggleSchedRecording();
       scheduledRecorder.start();
      }
       stop();
        }
        }
    }

    Timer{
        id: scheduledRecorder;
        interval: 1000;
        repeat:true;
        onTriggered: {
            clockTime = Qt.formatDateTime (new Date(), "hh:mm")
            if(clockTime === scheduledRecordingEndTime){
                stop();
                downloadManager.cancel();
                recordingTime.stop();
                recordedTime = 0;
                recordingActive = false;
                Notices.show(qsTr("Your scheduled recording has ended"), 3000, Notice.Center);
            }
        }
    }
    property string clockTime
    property string scheduledRecordingURL
    property string scheduledRecordingStationName
    property bool scheduledRecording
    property bool scheduledRecordingOverride: appSettings.getSystemSetting("scheduledRecordingOverride", "")===""?true:false
    property string scheduledRecordingStartTime: appSettings.getSystemSetting("schedRecordingStartTime", "");
    property string scheduledRecordingEndTime: appSettings.getSystemSetting("schedRecordingEndTime", "");
    property bool showRecentsOnHome
    property bool showFavsOnHome
    onShowRecentsOnHomeChanged: {
        if(showRecentsOnHome)appSettings.saveSystemSetting("showRecentsOnHome", "");
        else{
            appSettings.saveSystemSetting("showRecentsOnHome", "false");
        }
    }

    onShowFavsOnHomeChanged: {
        if(showFavsOnHome)appSettings.saveSystemSetting("showFavsOnHome", "");
        else{
            appSettings.saveSystemSetting("showFavsOnHome", "false");
        }
    }
    property bool startFromBuffer
    property int serverTimeout
    property int recordedBytes
    property bool sleepTimer
    onSleepTimerIntervalChanged: {
        appSettings.saveSystemSetting("sleepTimerInterval", sleepTimerInterval);
    }
    property string sleepTimerInterval: appSettings.getSystemSetting("sleepTimerInterval", 300000);
    property int recordedTime
    property string recordedFileSize
    property bool recordingActive
    signal audioBufferFull()
    property bool networkOnline

    Timer{
        id: recordingTime;
        interval: 1000;
        repeat: true;
        onTriggered:{
            recordedTime +=1000;
        }
    }

    Timer{
        id: sleepTimerLogic;
        running: sleepTimer;
        interval: sleepTimerInterval;
        onTriggered:{
       var fun = appSettings.getSystemSetting("sleepTimerFunction", "pause");
            if(fun === "pause"){
                audio.pause();
                sleepTimer = false;
            }
            else if(fun === "dropvolume"){
                audio.dropVolume(0.3);
                nightVolume = true;
                sleepTimer = false;
            }
            else if(fun === "closeapp"){
                if(recordingActive)
                toggleRecording();
                audio.stop();
                Qt.quit();
            }
        }
    }

    onRecordedBytesChanged: {
        if (isNaN(recordedBytes)) { return;}
        var bytes = recordedBytes;
        var units = [ ' bytes', ' KB', ' MB', ' GB', ' TB'];
        var amountOf2s = Math.floor(Math.log(+ bytes) / Math.log(2));
        if (amountOf2s < 1) {amountOf2s = 0;}
        var i = Math.floor(amountOf2s / 10);
        bytes = + bytes / Math.pow(2, 10 * i);
        if (bytes.toString().length > bytes.toFixed(1).toString().length) {bytes = bytes.toFixed(1);}
        recordedFileSize = bytes + units[i];
    }

    Timer{
        id: playLifeCounter;
        interval: 1000;
        running: audio.playbackState == Audio.PlayingState? true:false;
        repeat:true;
        onTriggered: {
            bigPlayCounter ++
        }
    }

    NumberAnimation{id: fadeOut; duration: 4000; target:audio; property: "volume"; from:1; }
    NumberAnimation{id: fadeIn; duration: 4000; target:audio; property: "volume"; from:0; }

    Audio {
        id: audio;
        audioRole: Audio.MusicRole

        function playPause(){
            if(audio.playbackState === Audio.PlayingState){
                audio.pause();
                volume = 0;
            }
            else  audio.play()
        }

        function killPlayback(){
            audio.stop();
            audio.source = ""
            resetMetaData();
            bubbleControls ? bubbleCircle.hide() : bottomBar.hide()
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

        property bool restart: true
        autoLoad: true
        autoPlay: startFromBuffer? false : true
        onPlaybackStateChanged: {
            if(playbackState == Audio.PlayingState){}
        }
        onStopped: {
            if(appSettings.getSystemSetting("fadeInAudio", "") === "true")volume = 0;
        }
        onPaused: {
            if(appSettings.getSystemSetting("fadeInAudio", "")==="true")volume = 0;
        }
        onPlaying: {
            volume = 0;
            if(appSettings.getSystemSetting("fadeInAudio", "")==="true"){
                audio.raiseVolume(1.0, 3000);
            }
         else{
                volume = 1;
            }
        }
        property string streamSource
        onBufferProgressChanged: {
            if(bufferProgress >= bufferThres && restart) {
                audioBufferFull();
                restart = false;
            }
        }
        // console.log("onBufferProgressChanged: " + bufferProgress)
        onError: {
            console.log("Audio Player Error:" + errorString);
            console.log("source: " + source);
            showErrorDialog(qsTr("Audio Player Error: ")  + errorString);
        }
        onStatusChanged: {
            console.log("Audio.status: " + status)
            switch(status) {
            case Audio.NoMedia:
                console.log("no media has been set.")
                break
            case Audio.Loading:
                console.log("the media is currently being loaded.")
                // Create history here to prevent false entries for stations which open but don't actually play anything

                var extension = qmlUtils.getExtension(logoURL);
                var namee;
                if(logoURL === ""){
                    namee = "";
                }
                else{
                    qmlUtils.dirCheckOrCreate(StandardPaths.data + "/HistoryImages/");
                    namee = StandardPaths.data + "/HistoryImages/"+ Math.random() + extension; imgDownloader.download(logoURL, namee);}
                    var histcreate = createTimer(window, 3000);
                    histcreate.triggered.connect(function() {
                    var newTitle = streamMetaText1;
                    if(streamMetaText1 === "")
                    if(audio.metaData.title == undefined) newTitle = "";

                    else newTitle = audio.metaData.title;
                    var itemnew = ShoutcastHistory.defaultItem();
                    itemnew.title = streamMetaText1;
                    itemnew.url =  audio.source;
                    itemnew.image = namee;ShoutcastHistory.createhistory(itemnew);
                    updateHistory();
                    });
                break
            case Audio.Loaded:
                console.log("the media has been loaded.")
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
                // workaround for streams which abruptly end for no apparent reason
                var oldURL = audio.source;
                audio.source = "";
                audio.source = oldURL;
                audio.play();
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
        onSourceChanged: {
            restart = true;
            streamSource = audio.source;
            if(!playerUI.open) bubbleControls ? bubbleCircle.show() : bottomBar.show()
        }
    }

    property string logoURL: "";
    property int retryAttempts;
    signal stationChanged(var stationInfo)
    signal stationChangeFailed(var stationInfo)

    function resetMetaData(){
        window.stationId = "";
        window.stationName = "";
        window.genreName = "";
        window.streamMetaText1 = "";
        window.streamMetaText2 = "";
        window.logoURL = "";
        window.bitrate = "";
    }

    onStationChanged: {
        resetMetaData();
        window.stationId = stationInfo.id
        window.stationName = stationInfo.name
        window.logoURL = stationInfo.logo ? stationInfo.logo : ""
        window.genreName = stationInfo.genre
        window.bitrate = stationInfo.br + "kbps"
        window.streamMetaText1 = stationInfo.name
        window.streamMetaText2=stationInfo.genre+ " - "+ stationInfo.br +"kbps"
        //  window.streamMetaText2 = (stationInfo.genre ? (stationInfo.genre + " - ") : "") + stationInfo.ct
        audio.source = stationInfo.stream;

    }
    function loadStation(stationId, info, tuneinBase, fromCarMode) {
        _loadStation(stationId, info, tuneinBase); if(fromCarMode) singleStream=true;
        else singleStream = false ;
    }

    function _loadStation(stationId, info, tuneinBase) {

        var sid=stationId; var inf= info; var base=tuneinBase;var m3uBase = tuneinBase["base-m3u"]
        if(!m3uBase) { console.log("Don't know how to retrieve playlist.: \n\m" + JSON.stringify(tuneinBase))}
        var xhr = new XMLHttpRequest
        var playlistUri = Shoutcast.TuneInBase
                + m3uBase
                + "?" + Shoutcast.getStationPart(stationId)
        xhr.open("GET", playlistUri)
        xhr.onreadystatechange = function() {
            if(xhr.readyState === XMLHttpRequest.DONE) {
                timer.destroy()
                var playlist = xhr.responseText;
                console.log("Playlist for stream: \n\n" + playlist)
                var streamURL
                streamURL = Shoutcast.extractURLFromM3U(playlist)
                console.log("URL: \n\n" + streamURL)
                if(streamURL.length > 0) {
                    info.stream = streamURL;
                    stationChanged(info);
                    retryAttempts = 0;
                }
                else {
                    // Retry load here in case server is returning 404, seems to happen randomly
                    if(retryAttempts<2){
                        var rettimer = createTimer(window, 2000); rettimer.triggered.connect(function() {
                            loadStation(sid, inf, base);
                            retryAttempts++;
                            rettimer.destroy();
                        });
                   }
                    else{
                        retryAttempts = 0;
                        console.log("Error could not find stream URL: \n\n" + playlistUri + "\n\n" + playlist + "\n\n");
                        showErrorDialog(qsTr("Failed to retrieve stream URL."));
                        stationChangeFailed(info);
                    }

                }
            }
        }

        var timer = createTimer(window, appSettings.getSystemSetting("apiTimeout", 5000))
        timer.triggered.connect(function() {
            if(xhr.readyState === XMLHttpRequest.DONE) return
            xhr.abort()
            showErrorDialog(qsTr("Server did not respond while retrieving stream URL."));
            console.log("Error timeout while retrieving stream URL: ");
            stationChangeFailed(info);
            timer.destroy();
        });
        xhr.send();
    }

    function loadTop500(onDone, onTimeout) {
        var xhr = new XMLHttpRequest
        var mime= parseInt(appSettings.getSystemSetting("mimeTypeFilter", 0));
        var uri = Shoutcast.Top500Base+ "?" + Shoutcast.DevKeyPart + "&" + Shoutcast.QueryFormat
        if(mime === 0){ uri += appSettings.getSystemSetting("stationSearchBirate", "");}
        else if(mime === 1)uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/mpeg") + appSettings.getSystemSetting("stationSearchBirate", "")
        else if(mime === 2) uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/aacp") + appSettings.getSystemSetting("stationSearchBirate", "")

        xhr.open("GET", uri)
        xhr.onreadystatechange = function() {
            if(xhr.readyState === XMLHttpRequest.DONE) {
                timer.destroy()
                onDone(xhr.responseText)
            }
        }
        var timer = createTimer(window, appSettings.getSystemSetting("apiTimeout", 5000))
        timer.triggered.connect(function() {
            if(xhr.readyState === XMLHttpRequest.DONE)
                return
            xhr.abort()
            onTimeout()
            timer.destroy()
        });
        xhr.send();
    }
    function createTimer(root, interval) {
        return Qt.createQmlObject("import QtQuick 2.0; Timer {interval: " + interval + "; repeat: false; running: true;}", root, "TimeoutTimer");
    }

    function getSearchNowPlayingURI(nowPlayingQuery) {
        var mime= parseInt(appSettings.getSystemSetting("mimeTypeFilter", 0))
        if(nowPlayingQuery.length === 0)return ""
        var uri = Shoutcast.NowPlayingSearchBase+ "?" + Shoutcast.DevKeyPart + "&" + Shoutcast.QueryFormat
        + "&" + Shoutcast.getLimitPart(appSettings.getSystemSetting("returnedLimit", 500))
        + appSettings.getSystemSetting("stationSearchBirate", "")

        if(mime === 1) uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/mpeg")
        else if(mime === 2)uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/aacp")
        uri += "&" + Shoutcast.getPlayingPart(nowPlayingQuery)
        return uri
    }

    function loadKeywordSearch(keywordQuery, onDone, onTimeout) {
        var mime = parseInt(appSettings.getSystemSetting("mimeTypeFilter", 0))
        var xhr = new XMLHttpRequest
        var uri = Shoutcast.KeywordSearchBase
        + "?" + Shoutcast.DevKeyPart+ "&" + Shoutcast.getLimitPart(appSettings.getSystemSetting("returnedLimit", 1000))
        + appSettings.getSystemSetting("stationSearchBirate", "")

        if(mime === 1) uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/mpeg")
        else if(mime === 2) uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/aacp")
        uri += "&" + Shoutcast.getSearchPart(keywordQuery)
        //console.log("loadKeywordSearch: " + uri)
        xhr.open("GET", uri)
        xhr.onreadystatechange = function() {
            if(xhr.readyState === XMLHttpRequest.DONE) {timer.destroy(); onDone(xhr.responseText);}
        }
        var timer = createTimer(window, 5000)
        timer.triggered.connect(function() {
            if(xhr.readyState === XMLHttpRequest.DONE)
                return
            xhr.abort();
            onTimeout();
            timer.destroy();
        });
        xhr.send();
    }

    function getStationByGenreURI(genreId) {
      var mime= parseInt(appSettings.getSystemSetting("mimeTypeFilter", 0))
      var uri = Shoutcast.StationSearchBase
                    + "?" + Shoutcast.getGenrePart(genreId)
                    + "&" + Shoutcast.DevKeyPart
                   + "&" + Shoutcast.getLimitPart(appSettings.getSystemSetting("returnedLimit", 500))
                         + appSettings.getSystemSetting("stationSearchBirate", "")
                   + "&" + Shoutcast.QueryFormat
      if(mime === 1)
          uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/mpeg")
       else if(mime === 2)
        uri += "&" + Shoutcast.getAudioTypeFilterPart("audio/aacp")
        return uri
    }

    function navToPrevNext(currentItem, navDirection, model, tuneinBase) {
        var item
        if(navDirection === -1 || navDirection === 1) {
            if(navDirection > 0 // next?
               && (currentItem + navDirection) < (model.count-1))
                navDirection++
            else if(navDirection < 0 // prev?
                      && (currentItem - navDirection) > 0)
                navDirection--
            else // reached the end
                navDirection = 0

            if(navDirection !== 0) {
                item = model.get(currentItem + navDirection)
                if(item)
                   loadStation(item.id, Shoutcast.createInfo(item), tuneinBase, false);
            }
        }
        return navDirection
    }

    function findStation(id, model) {
        for(var i=0;i<model.count;i++) {
            if(model.get(i).id === id)
                return i
        }
        return -1
    }

    function loadFromCustomModel(title, url, image, metaData2, bitrate){
        resetMetaData();
        audio.source = url;
        streamMetaText1 = title;
        streamMetaText2 = metaData2 + " - " + bitrate; logoURL = image? image : "";
    }

    function loadFromHome(title, url, image){
        singleStream = true;
        audio.source  =url;
        stationName = title;
        streamMetaText1 = title;
        logoURL = image? image : "";
    }

    function showMessageDialog(title, text) {
        Notices.show(text, 5000, Notice.Center);
    }

    function showErrorDialog(text) {
        Notices.show(text, 5000, Notice.Center);
    }

    property int stationId: -1
    property string stationName: ""
    property string genreName: ""
    property string metaText: genreName
    property string streamMetaText1: stationName
    property string streamMetaText2: ""
    property string bitrate: ""
    onAudioBufferFull: {if(audio.playbackState !== Audio.PlayingState) audio.play();}

ConnectionHelper {
    id: connectionHelper;
    onNetworkConnectivityEstablished: {
        networkOnline = true;
    }
    onNetworkConnectivityUnavailable: {
        networkOnline = false;
    }
}

function doBatteryAction(){
    var a = appSettings.getSystemSetting("batteryMonitorAction", "stop");
    if(a === "stop") audio.stop();
    else if (a === "quit") Qt.quit();
    else if (a === "voldown") {
        audio.dropVolume(0.3);
        batteryActionTriggered = "voldown";
    }
}

MceBatteryLevel {
    id: batteryLevel;
    onPercentChanged: {
        if(percent <= appSettings.getSystemSetting("batteryMonitorPerc", "20"))
            doBatteryAction();
    }
}

MceChargerState {
    id: chargerState;
    onChargingChanged: {
        if(charging)
            if(batteryActionTriggered.length>0){
                if(batteryActionTriggered === "voldown");
                audio.raiseVolume(1.0, 1500);
                batteryActionTriggered = "";
            }
    }
}

Component.onCompleted: {
    //Backwards compatability for MPRIS API changes in 4.4

    if(qmlUtils.getOSVersion() >= "4.4"){
    var component = Qt.createComponent("extraComponents/MPRISManager.qml");
    component.createObject(window);
}

    else{
        var componentt = Qt.createComponent("extraComponents/MPRISManagerLegacy.qml");
        componentt.createObject(window);
    }

    playerUIArtFullscreen = appSettings.getSystemSetting("playerUIArtFullscreen", "") === "" ? false : true;
    monitorBattery = appSettings.getSystemSetting("monitorBattery", "") === "" ? false : true;
    metaRefreshInterval = parseInt(appSettings.getSystemSetting("metaRefreshInterval", 5000));
    showFavsOnHome = appSettings.getSystemSetting("showFavsOnHome", "") === "" ? true : false;
    showRecentsOnHome = appSettings.getSystemSetting("showRecentsOnHome", "") === "" ? true : false;
    startFromBuffer = appSettings.getSystemSetting("startFromBuffer", "") === "" ? true : false;
    var timerr = createTimer(window, 500);
    timerr.triggered.connect(function() {

        if(appSettings.getSystemSetting("autoUpdateCheck", "")===""){
            create.createComponent(Qt.resolvedUrl("UpdateChecker.qml"))}
    })

    if(appSettings.getSystemSetting("rememberLastStation", "")==="true"){

        audio.source = appSettings.getSystemSetting("lastStationURL", "");
        audio.volume = 0.3;
        stationName = appSettings.getSystemSetting("lastStationTitle", "");
        logoURL = appSettings.getSystemSetting("lastStationImage", "");
        audio.raiseVolume(1, 3000)}
        var timer1 = createTimer(window, 1000);
        timer1.triggered.connect(function() {

        if(appSettings.getSystemSetting("frun", "") === ""){
            pageStack.push(Qt.resolvedUrl("pages/Tutorial/Step1.qml"));
        }
})
}
}
