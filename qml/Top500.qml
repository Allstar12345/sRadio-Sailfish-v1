/**
  Copyright (C) 2017 Willem-Jan de Hoog
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import "shoutcastFavorites.js" as ShoutcastFavorites
import QtQuick 2.6
import Sailfish.Silica 1.0
import QtQuick.XmlListModel 2.0
import "shoutcast.js" as Shoutcast
import ImageDownloader 1.0
import "extraComponents"


Page {
    id: top500Page;
    property bool showBirate;
    property bool schedOpen;
    property int retryAttempts;
    property alias underOpacity: genreView.opacity;
    property bool schedPopupOpen;
    property var schedId;
    property var schedInfo;
    property var schedBase;
    Behavior on opacity{FadeAnimation{}}

    StationLoadingPopupPebble{
    id: loadingPebble
    }

    QtObject {id: create; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(top500Page)} }

    TouchBlocker{
        z:10;
        anchors.fill: parent;
        enabled: false;
        id: blocker
    }

    function generateStation(){
      var pickedRandomNumber = Math.ceil(Math.random() * top500Model.count -1);;
      console.log(pickedRandomNumber);
      genreView.currentIndex = pickedRandomNumber;
      genreView.currentItem.forceTrigger();
      loadingPebble.running = true;
    }

    function getURLForSched(stationId, info, tuneinBase){
        var m3uBase = tuneinBase["base-m3u"]
        if(!m3uBase) { Notices.show(qsTr("Unable to load station at this time, scheduled recording unavailable"), 5000, Notice.Center);schedUnavailable();}
        var xhr = new XMLHttpRequest
        var playlistUri = Shoutcast.TuneInBase+ m3uBase+ "?" + Shoutcast.getStationPart(stationId)
        xhr.open("GET", playlistUri)
        xhr.onreadystatechange = function() {
            if(xhr.readyState === XMLHttpRequest.DONE) {
                timer.destroy()
                var playlist = xhr.responseText;
                console.log("Playlist for stream: \n\n" + playlist)
                var streamURL;
                streamURL = Shoutcast.extractURLFromM3U(playlist)
                console.log("URL: \n\n" + streamURL)
                if(streamURL.length > 0) {
                    scheduledRecordingURL=streamURL;
                    schedAvailable();
                }
                else {
                    // Retry load here in case server is returning 404, seems to happen randomly
                   if(retryAttempts<2){ var rettimer = createTimer(window, 1500); rettimer.triggered.connect(function() {getURLForSched(schedId, schedInfo, schedBase);retryAttempts++; rettimer.destroy();});}
                   else{retryAttempts=0;Notices.show(qsTr("Unable to load station at this time, scheduled recording unavailable"), 4000, Notice.Center);schedUnavailable();console.log("Error could not find stream URL: \n\n" + playlistUri + "\n\n" + playlist + "\n\n")}}
            }
        }
        var timer = createTimer(window, appSettings.getSystemSetting("apiTimeout", 6000))
        timer.triggered.connect(function() {
            if(xhr.readyState === XMLHttpRequest.DONE)return;
            xhr.abort(); retryAttempts=0;Notices.show(qsTr("Server did not respond while retrieving stream URL, scheduled recording unavailable"), 4000, Notice.Center);console.log("Error timeout while retrieving stream URL: \n\n"); timer.destroy();schedUnavilable();
        });
        xhr.send();
    }
    function openSchedPopup(){
        create.createComponent("ScheduledRecordingPopup.qml");
    }


    objectName: "TopStationsPage"
    ImageDownloader{id: imgDownload}
    property int currentItem: -1
    property bool showBusy: false
    property var tuneinBase: ({})
    property bool canGoNext: currentItem < (top500Model.count-1)
    property bool canGoPrevious: currentItem > 0
    property int navDirection: 0 // 0: none, -x: prev, +x: next
    allowedOrientations: decideOrientation()
    onCanGoNextChanged: {window.canGoForward=canGoNext}
    onCanGoPreviousChanged: {window.canGoPrevious= canGoPrevious;}
    onStatusChanged: {
       // console.log("Status:" + status)
        //console.log("model count" + top500Model.count)
        //console.log("view count" + genreView.count)

      if(status === PageStatus.Activating) {
          if(top500Model.count > 0) genreView.opacity = 1 ;
          showBusy = false;
      }

      else{
          showBusy = true;
          reload();
          }

     if(status === PageStatus.Deactivating) {
         genreView.opacity = 0;
     }
    }

    XmlListModel {
        id: top500Model
        query: "/stationlist/station"
        XmlRole { name: "name"; query: "string(@name)" }
        XmlRole { name: "mt"; query: "string(@mt)" }
        XmlRole { name: "id"; query: "@id/number()" }
        XmlRole { name: "br"; query: "@br/number()" }
        XmlRole { name: "genre"; query: "string(@genre)" }
        XmlRole { name: "ct"; query: "string(@ct)" }
        XmlRole { name: "lc"; query: "@lc/number()" }
        XmlRole { name: "logo"; query: "string(@logo)" }
        XmlRole { name: "genre2"; query: "string(@genre2)" }
        XmlRole { name: "genre3"; query: "string(@genre3)" }
        XmlRole { name: "genre4"; query: "string(@genre4)" }
        XmlRole { name: "genre5"; query: "string(@genre5)" }
        onStatusChanged: {
            if(status === XmlListModel.Ready) {
             if(top500Model.count === 0){showBusy = false;
             Notices.show(qsTr("SHOUTcast server returned no stations"), 4000, Notice.Center);}
            else {genreView.opacity=1;
                 showBusy = false;
                 currentItem = window.findStation(window.stationId, top500Model);}
            }
        }
    }

    XmlListModel {
        id: tuneinModel
        query: "/stationlist/tunein"
        XmlRole{ name: "base"; query: "@base/string()" }
        XmlRole{ name: "base-m3u"; query: "@base-m3u/string()" }
        XmlRole{ name: "base-xspf"; query: "@base-xspf/string()" }
        onStatusChanged: {
            if (status !== XmlListModel.Ready)
                return
            tuneinBase = {}
            if(tuneinModel.count > 0) {
                var b = tuneinModel.get(0)["base"]
                if(b)
                    tuneinBase["base"] = b
                b = tuneinModel.get(0)["base-m3u"]
                if(b)
                    tuneinBase["base-m3u"] = b
                b = tuneinModel.get(0)["base-xspf"]
                if(b)
                    tuneinBase["base-xspf"] = b
            }
        }
    }

    function reload() {
        genreView.opacity = 0;
        showBusy = true;
        currentItem = -1;
        window.loadTop500(function(xml) {
            top500Model.xml = xml;
            top500Model.reload();
            tuneinModel.xml = xml;
            tuneinModel.reload();
        }, function() {
            // timeout
            showBusy = false;
            Notices.show(qsTr("SHOUTcast server did not respond"), 4000, Notice.Center);
            console.log("SHOUTcast server did not respond");
        })
    }

    Connections {
        target: window
        onPreviousStation: {
            if(canGoPrevious) {
                navDirection = - 1;
                console.log("Changing from: "+top500Page.objectName);
                var item = top500Model.get(currentItem + navDirection);
                if(item)loadStation(item.id, Shoutcast.createInfo(item), tuneinBase, false);
            }
        }

        onNextStation: {
            if(canGoNext) {
                navDirection = 1;
                console.log("Changing from: "+top500Page.objectName);
                var item = top500Model.get(currentItem+ navDirection)
                if(item) loadStation(item.id, Shoutcast.createInfo(item), tuneinBase, false)
            }
        }
        onStationChanged: {
            loadingPebble.running = false;
            navDirection = 0;
            // station has changed look for the new current one
            currentItem = window.findStation(stationInfo.id, top500Model)
            console.log("Current Item " + currentItem)
        }
        onStationChangeFailed: {
            loadingPebble.running = false;

            if(navDirection !== 0)
                navDirection = window.navToPrevNext(currentItem, navDirection, top500Model, tuneinBase)
        }
    }

    BusyIndicator {
        id: busyThingy; opacity: running? 1:0; size: BusyIndicatorSize.Large
        Behavior on opacity {FadeAnimation{}}
        anchors.centerIn: parent
        running: schedOpen?false:showBusy
    }

    SilicaGridView {
        id: genreView
        opacity: 0;
        Behavior on opacity {FadeAnimation{}}
        model: top500Model
        anchors.fill: parent
        highlightFollowsCurrentItem: false
        cellWidth: largeScreen? carMode? parent.width/2 : parent.width/3 : compactMode ? carMode? parent.width : parent.width/2 : parent.width/3; cellHeight:  compactMode?cellWidth /2.5 : cellWidth/ 3.5
        PullDownMenu {
            MenuItem{
                text: qsTr("Filter bitrate");
                onClicked: {
                    showBirate =! showBirate;
                }
            }
            MenuItem{
                text: qsTr("Random station");
                onClicked: {
                    generateStation();
                }
            }

            MenuItem {
                text: qsTr("Refresh");
                onClicked: reload();
            }
        }
        header: Column {
            id: lvColumn;
            width: parent.width - 2*Theme.paddingMedium
            x: Theme.paddingMedium
            anchors.bottomMargin: Theme.paddingLarge
            spacing: Theme.paddingLarge
            PageHeader {
                id: pHeader
                title: qsTr("Top 500")
                anchors.horizontalCenter: parent.horizontalCenter
            }
           ComboBox{
           label:qsTr("Filter Bitrate");
           visible: showBirate;
           opacity: showBirate?1:0;
           Behavior on opacity {FadeAnimator{}}
           Component.onCompleted: {
               if(appSettings.getSystemSetting("birateFilterLabel", "")==="") currentIndex = 0;
               else currentIndex = parseInt(appSettings.getSystemSetting("birateFilterLabel", ""))
           }
           onCurrentIndexChanged:{
               appSettings.saveSystemSetting("birateFilterLabel", currentIndex);
           }
           menu:ContextMenu{
               MenuItemCustom{text:qsTr("No Filter");value:""; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("16Kbps"); value:"&br=16"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("24Kbps"); value:"&br=24"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("32Kbps"); value:"&br=32"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("48Kbps"); value:"&br=48"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("56Kbps"); value:"&br=56"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("64Kbps"); value:"&br=64"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("75Kbps"); value:"&br=75"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("80Kbps"); value:"&br=80"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("96Kbps"); value:"&br=96"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("128Kbps"); value:"&br=128"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("152Kbps"); value:"&br=152"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("160Kbps"); value:"&br=160"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("192Kbps"); value:"&br=192"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("256Kbps"); value:"&br=256"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
               MenuItemCustom{text:qsTr("320Kbps"); value:"&br=320"; onClicked: {appSettings.saveSystemSetting("stationSearchBirate", value);reload();}}
           }
           }
        }

        delegate: GridItem {
            id: delegate
            width:genreView.cellWidth;
            height: menuOpen? genreView.cellHeight + iteme.height : genreView.cellHeight
            menu:iteme
            openMenuOnPressAndHold: false
            function forceTrigger(){
                playI.clicked();
            }
            Image{id:image;
                opacity: busyitem.running ? 0 : 1
                Behavior on opacity {FadeAnimation{}}
                fillMode: Image.PreserveAspectFit;
                onStatusChanged: if (image.status == Image.Error) {source = carMode? "images/radio.svg?" : "Image://theme/icon-m-media-radio?"+ Theme.highlightColor;}source:carMode? "images/radio.svg?":"Image://theme/icon-m-media-radio?"+Theme.highlightColor;sourceSize.width: genreView.cellHeight/1.5; sourceSize.height: genreView.cellHeight/1.5;width:sourceSize.width; height: sourceSize.height; anchors{verticalCenter: parent.verticalCenter; left:parent.left; leftMargin: Theme.paddingSmall}}

            BusyIndicator {
                id: busyitem;
                opacity: running? 1 : 0;
                size: BusyIndicatorSize.Medium
                Behavior on opacity {FadeAnimation{}}
                anchors.centerIn: image
                Connections{
                    target:window;
                   onStationChanged:{
                       busyitem.running = false;
                   }
                   onStationChangeFailed: {
                       busyitem.running = false;
                   }
                }
            }

            Label {
                id: nameLabel
                maximumLineCount: 2
                anchors{
                    left: image.right;
                    leftMargin: Theme.paddingLarge
                }
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.primaryColor
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                truncationMode: TruncationMode.Fade
                width: parent.width - image.width - Theme.paddingLarge * 1.2
                text: name ? name : qsTr("No Name")
            }

            function getMetaString(model) {var mstr = ""; if(model.lc) mstr += lc;
                var gstr = genreString(model)
                if(gstr.length > 0) {if(mstr.length > 0);mstr += ", ";mstr += gstr}
                if(model.mt) {if(mstr.length > 0);mstr += ", "; mstr += Shoutcast.getAudioType(model.mt);}
                if(model.br) {if(mstr.length > 0);mstr += "/"; mstr += model.br}
                return mstr
            }

            function genreString(model) {var str = "";if(model.genre)str += genre
                if(model.genre2) str += ", " + genre2
                if(model.genre3) str += ", " + genre3
                if(model.genre4) str += ", " + genre4
                if(model.genre5) str += ", " + genre5
                return str
            }

onClicked: {
    openMenu();
}

ContextMenu{
    id: iteme;

SilicaControl{


    width: parent.width;
    height: subLabel.lineCount>1||titleLabel.lineCount>1? Theme.itemSizeExtraLarge*2.2: Theme.itemSizeExtraLarge*1.8

    BusyIndicator{
        size: BusyIndicatorSize.Small;
        running: infoIMG.status == Image.Loading;
        anchors{
            centerIn: infoIMG
        }
    }

    Image{
        id: infoIMG;
        opacity: 0;
        Behavior on opacity{FadeAnimation{}}
        fillMode: Image.PreserveAspectFit;
        onStatusChanged: if(infoIMG.status == Image.Ready) opacity = 1; else if (infoIMG.status == Image.Error) {
              source = "Image://theme/icon-m-media-radio?" + Theme.highlightColor;
               }
        source: iteme._expanded? logo? logo:  "Image://theme/icon-m-media-radio?" + Theme.highlightColor : "";
        sourceSize.width: parent.height/4;
        sourceSize.height: parent.height/4;
        width: sourceSize.width;
        height: sourceSize.height;
        anchors{
            top: parent.top;
            topMargin: Theme.paddingMedium;
            horizontalCenter: parent.horizontalCenter
        }
    }


    Label {
        id: titleLabel;
        width: parent.width/1.2;
        maximumLineCount: 2;
        wrapMode: Text.Wrap;
        anchors{
            top: infoIMG.bottom;
            horizontalCenter: parent.horizontalCenter;
            topMargin: Theme.paddingLarge
        }
        horizontalAlignment: Text.AlignHCenter;
        verticalAlignment: Text.AlignVCenter;
        font.pixelSize: Theme.fontSizeMedium;
        text: name? name: qsTr("No Name");
        color: Theme.secondaryColor;
    }

    Label {
        id: subLabel;
        width: parent.width/1.2;
        maximumLineCount: 2;
        wrapMode: Text.Wrap;
        anchors{
            top: titleLabel.bottom;
            horizontalCenter: parent.horizontalCenter;
            topMargin: Theme.paddingLarge
        }
        horizontalAlignment: Text.AlignHCenter;
        verticalAlignment: Text.AlignVCenter;
        font.pixelSize: Theme.fontSizeSmall;
        text: getMetaString(model);
        color: Theme.secondaryColor;
    }
}


MenuItem{
    id: playI;
    text: qsTr("Play Station");
    onClicked:{
        iteme.closeOnActivation = true;
        busyitem.running = true;
        window.loadStation(model.id, Shoutcast.createInfo(model), tuneinBase, false);
    }
}


MenuItem {
    id: fav;
    property string urlForFav;
    property string imgPath;

    BusyIndicator{
        Behavior on opacity{FadeAnimation{}}
        id: miniBusy;
        size: BusyIndicatorSize.Small;
        anchors{
        right:parent.right;
        rightMargin:Theme.paddingLarge;
        verticalCenter: parent.verticalCenter
        }
    }

    function getURL(stationId, info, tuneinBase){
        miniBusy.running = true;
        miniBusy.opacity = 1;
        var m3uBase = tuneinBase["base-m3u"]
        if(!m3uBase) {Notices.show(qsTr("Unable to add station to favourites"), 5000, Notice.Center);}
        var xhr = new XMLHttpRequest
        var playlistUri = Shoutcast.TuneInBase+ m3uBase+ "?" + Shoutcast.getStationPart(stationId)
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
                    urlForFav = streamURL;
                    var itemnew = ShoutcastFavorites.defaultItem();
                    if(logo === ""){
                        itemnew.image = logo? logo : "";
                        itemnew.title = name;
                        itemnew.url =  urlForFav;
                        ShoutcastFavorites.createFavorite(itemnew);
                        Notices.show(qsTr("Added to favourites\n")+ name, 2000, Notice.Center);
                        miniBusy.running = false;
                        miniBusy.opacity = 0;
                        updateFavs();
                    }

                    else{
                    var extension = qmlUtils.getExtension(logo);
                    qmlUtils.dirCheckOrCreate(StandardPaths.data + "/FavImgs/");
                    imgPath = StandardPaths.data + "/FavImgs/" + name + Math.random(10000) + extension;
                    imgDownload.download(logo, imgPath);
                        var timerr = createTimer(window, 3000);
                        timerr.triggered.connect(function() {
                            itemnew.image = fav.imgPath;
                            itemnew.title = name;
                            itemnew.url = fav.urlForFav;
                            ShoutcastFavorites.createFavorite(itemnew);

                            Notices.show(qsTr("Added to favourites\n")+ name, 2000, Notice.Center);
                            updateFavs();
                            miniBusy.running = false;
                            miniBusy.opacity = 0;
                            retryAttempts = 0;
                        })
                   }
              }
                else {
                    // Retry load here in case server is returning 404, seems to happen randomly
                   if(retryAttempts<2){
                       var rettimer = createTimer(window, 1500);
                       rettimer.triggered.connect(function() {
                           getURL(model.id, Shoutcast.createInfo(model), tuneinBase);
                           retryAttempts++;
                           rettimer.destroy();
                       });}


                   else{
                       retryAttempts = 0;
                       miniBusy.running = false;
                       miniBusy.opacity = 0;
                       Notices.show(qsTr("Failed to retrieve stream URL"), 4000, Notice.Center);
                       console.log("Error could not find stream URL: \n\n" + playlistUri + "\n\n" + playlist + "\n\n")}}
            }
        }
        var timer = createTimer(window, appSettings.getSystemSetting("apiTimeout", 5000))
        timer.triggered.connect(function() {
            if(xhr.readyState === XMLHttpRequest.DONE)return;
            xhr.abort();
            retryAttempts = 0;
            Notices.show(qsTr("Server did not respond while retrieving stream URL"), 4000, Notice.Center);
            console.log("Error timeout while retrieving stream URL: \n\n");
            timer.destroy();
        });
        xhr.send();
    }

  text: qsTr("Add to favourites")
  onClicked: {
      iteme.closeOnActivation = false;
      getURL(model.id, Shoutcast.createInfo(model), tuneinBase);
  }
}

MenuItem{
    text: qsTr("Schedule Recording");
    onClicked: {
        scheduledRecordingStationName = name;
        schedId = model.id;
        schedInfo = Shoutcast.createInfo(model);
        schedBase = tuneinBase;
        iteme.close();
        openSchedPopup();
    }
}


}
        }
        VerticalScrollDecorator {}
        Label {
            id: noStationsLabel;
            anchors.fill: parent;
            horizontalAlignment: Text.AlignHCenter;
            verticalAlignment: Text.AlignVCenter;
            font.pixelSize: Theme.fontSizeLarge;
            visible: false;
            text: qsTr("No stations found");
            color: Theme.secondaryColor;
        }
    }
}

