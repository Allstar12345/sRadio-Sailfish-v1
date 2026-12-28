/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Silica.private 1.0
import "shoutcastFavorites.js" as ShoutcastFavorites
import Sailfish.Silica.Background 1.0

Page{
    Component.onCompleted: {
        ShoutcastFavorites.openDB();
    }

    QtObject {id: playerCreate; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(playerUI)} }

    Shortcut {
        sequence: "f";
        enabled: playerUI.open;
        context: Qt.ApplicationShortcut;
        onActivated: {
            addToFavs();
        }
    }

    Shortcut {
        sequence: "c";
        enabled: playerUI.open?carModeToggle:false;
        context: Qt.ApplicationShortcut;
        onActivated: {
            carMode = !carMode;
        }
    }

    background:FilteredImage{
    id: backgroundImage
    onStatusChanged: if (backgroundImage.status == Image.Error) {
                         source = defaultPlaceholderImg;
                     }

    Behavior on opacity{FadeAnimation{}}
        opacity: carMode ? 0.4 : playerUIArtFullscreen? 0.4 : 0;
        source:carMode? logoURL? logoURL : defaultPlaceholderImg : playerUIArtFullscreen? logoURL? logoURL : defaultPlaceholderImg : ""
        filters: Filters["glassBlurDark"];
    }

         navigationStyle: PageNavigation.Vertical;
         backNavigation: false;

         Connections{
             target:window;
             function onCarModeChanged() {
                 if(carMode){
                     if(appSettings.getSystemSetting("noDimForCar", "")==="true"){
                         qmlUtils.keepScreenOn(true);
                     }
                 }
                 else qmlUtils.keepScreenOn(false);
             }
         }

         allowedOrientations: decideOrientation();
         signal favsBusy(bool status)
         id: playerUI;

         property bool open;

         function carModeStations(){
             playerCreate.createComponent("carmode/CarModeListLoader.qml");
         }

         function hide(){
             loader.opacity = 0;
             pageStack.pop();
         }

         function addToFavs(){
             var itemnew = ShoutcastFavorites.defaultItem();
             favsBusy(true);
             if(logoURL === ""){
                 itemnew.image = "";
                 itemnew.title = stationName? stationName : audio.metaData.title;
                 itemnew.url = audio.streamSource;
                 ShoutcastFavorites.createFavorite(itemnew);
                 Notices.show(qsTr("Added to favourites:\n") + stationName, 2000, Notice.Center);
                 favsBusy(false);
             }
             else{

                 if(qmlUtils.isLocal(logoURL)){
                     itemnew.image = logoURL;
                     itemnew.title = stationName;
                     itemnew.url =  audio.streamSource;
                     ShoutcastFavorites.createFavorite(itemnew);
                     Notices.show(qsTr("Added to favourites:\n")+ stationName, 2000, Notice.Center);
                     favsBusy(false);
                 }
                 else{

             var extension = qmlUtils.getExtension(logoURL);
             qmlUtils.dirCheckOrCreate(StandardPaths.data + "/FavImgs/");
             var imgPath = StandardPaths.data + "/FavImgs/" + stationName + Math.random(10000) + extension;
             imgDownloader.download(logoURL, imgPath);
             var timerr = createTimer(window, 3000);
             timerr.triggered.connect(function() {
                 itemnew.image= imgPath;
                 itemnew.title = stationName;
                 itemnew.url = audio.streamSource;
                 ShoutcastFavorites.createFavorite(itemnew);
                 Notices.show(qsTr("Added to favourites:\n")+ stationName, 2000, Notice.Center);
                 favsBusy(false);
              })}
             }
             updateFavs();
         }
         onStatusChanged: {
                if(status == PageStatus.Active){
                    open = true; var timer = createTimer(playerUI, (100));
                    timer.triggered.connect(function() {
                        loader.opacity=1;
                    })}

                else if(status==PageStatus.Inactive){
                    open = false;
                    loader.opacity=0;
                }
         }

         TouchBlocker{
             z:10;
             anchors.fill: parent;
             enabled: false;
             id: blocker
         }

         Behavior on opacity{FadeAnimation{}}

         QtObject {id: creator; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(playerUI)} }

         Loader{
             anchors.fill: parent;
             asynchronous: true;
             id: loader;
             opacity: 0;
             Behavior on opacity {FadeAnimation{}}
             source: compactMode? "PlayerUIPortrait.qml" : "PlayerUILandscape.qml"
         }
     }
