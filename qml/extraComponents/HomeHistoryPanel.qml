/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "../shoutcastStationHistory.js" as ShoutcastHistory
import "../shoutcastFavorites.js" as ShoutcastFavorites


Item {
    id: histPanel;
    clip: true;
    Behavior on opacity{FadeAnimation{}}
    function update(){
        miniGrid.model = 0;
        ShoutcastHistory.readHistoryListLimited(model, appSettings.getSystemSetting("homeRecentsLimit", 50));
        miniGrid.model = model;
        console.log("History Model Count: " + model.count);
        opacity = 1;
    }
    ListModel {id: model}
    property alias count: model.count;
    visible: showRecentsOnHome? count>0 : false;
    Component.onCompleted: {
        ShoutcastHistory.openDB();
        update();
    }
    width:page.width;
    height: compactMode? carMode? page.height/5 : page.height/6.7 : carMode? page.height/3.2 : page.height/ 4.2;
    opacity: 0;
    Behavior on opacity{FadeAnimation{}}

    Connections{
        target: window;
        onUpdateHistory:{
            update();
        }
    }

    Rectangle{

    MouseArea{
        enabled: firstRunner.opacity > 0;
        anchors.fill: parent;
        onClicked: {
            firstRunner.opacity=0;
            firstRunner.destroy(4000)
        }
    }

    Component.onCompleted: {var timerr = createTimer(histPanel, (1000));timerr.triggered.connect(function() {check();})}

    function check(){
        if(count>0){
            var bob = appSettings.getSystemSetting("firstRunHomePanels", "");
            if(bob<="1"){
                bob++;
                appSettings.saveSystemSetting("firstRunHomePanels", bob);
                opacity = 0.9;
                var timer = createTimer(histPanel, (5000));
                timer.triggered.connect(function() {
                    opacity=0;
                    firstRunner.destroy(2000);
                })
            }
        }
    }

    z:10;
    id: firstRunner;
    anchors.fill: parent;
    color:Theme.darkPrimaryColor;
    opacity: 0;
    Behavior on opacity{FadeAnimation{}}

    Label{
        anchors.centerIn: parent;
        font.pixelSize: Theme.fontSizeLarge;
        text:qsTr("Slide left for more items");
    }

    }
   ListView{
         enabled:networkOnline
         id: miniGrid;
         opacity:networkOnline? 0.8 : 0.6;
         spacing:Theme.paddingMedium
         anchors{
             left: parent.left;
             right: parent.right;
             rightMargin: count ===1 ? Theme.paddingMedium : Theme.paddingSmall;
             leftMargin:count ===1 ? Theme.paddingMedium : Theme.paddingSmall;
             verticalCenter:parent.verticalCenter
         }
         height:parent.height;
         width: parent.width
         flickableDirection: Flickable.HorizontalFlick
         orientation: ListView.Horizontal
         snapMode: ListView.SnapOneItem
         delegate: Component{

            Item{
                id: mainItem
                property bool altFunctions

                Rectangle{
                 anchors.fill: parent;
                 color:"Transparent";
                 visible: altFunctions

                 Rectangle{

                 Behavior on opacity {FadeAnimation{}}
                 anchors.fill: parent
                 color: Qt.darker(Theme.highlightBackgroundColor, 1.2)
                 opacity: altFunctions? 0.95 : 0
                 }



                 Rectangle{
                 id: recordBox;
                 width: parent.width/2
                 height: parent.height
                 anchors{
                    left:parent.left;
                   verticalCenter: parent.verticalCenter
                 }

                 color: Qt.darker(Theme.highlightBackgroundColor, 1.2)

                 function recordStation(){
                     if(recordingActive){
                         downloadManager.cancel();
                         recordingTime.stop();
                         recordedTime = 0;
                         recordingActive = false;
                     }
                     else{
                         qmlUtils.dirCheckOrCreate(appSettings.getSystemSetting("recordingLocation", StandardPaths.music+ "/Recordings"));
                         downloadManager.download(model.url, appSettings.getSystemSetting("recordingLocation", StandardPaths.music+ "/Recordings")+ "/" + model.title + "-" + Qt.formatDateTime(new Date(), "dd-MM-yy") + "-" + Qt.formatDateTime(new Date(), "hh-mm-ss") + ".mp3");
                     }
                 }

                 MouseArea{
                     id: recordMouse;
                     anchors.fill: parent;
                     z:5;
                     onClicked: {
                         altFunctions = false;
                         recordBox.recordStation();
                     }
                 }


                 Image{
                     scale: altFunctions? recordMouse.containsPress? 0.95 : 1 : 0.92 ;
                     anchors.centerIn: parent;
                     z:1;
                     Behavior on scale{ScaleAnimator{}}
                     source: "image://theme/icon-m-call-recording-off?" + (pressed? Theme.highlightColor: Theme.primaryColor)
                 }

                 }



                 Rectangle{
                     z:1
                     color:"white";
                     width:1;
                     height:parent.height/1.2;
                     anchors.centerIn: parent
                 }


                 Rectangle{
                 id: favsBox;
                 width: parent.width/2
                 height: parent.height
                 anchors{
                     right: parent.right;
                     verticalCenter: parent.verticalCenter
                 }
                 color: Qt.darker(Theme.highlightBackgroundColor, 1.2)

                 function addFav(){
                     ShoutcastFavorites.openDB();
                     var itemnew = ShoutcastFavorites.defaultItem();
                     itemnew.title = model.title;
                     itemnew.url =  model.url;
                     itemnew.image = model.image === "" ? "" : model.image;
                     ShoutcastFavorites.createFavorite(itemnew);
                     updateFavs();
                     Notices.show(qsTr("Added to favourites:\n") + model.title, 2000, Notice.Center);
                 }
                 MouseArea{
                     id: favsMouse;
                     anchors.fill: parent;
                     z:5;
                     onClicked: {
                         altFunctions = false;
                         favsBox.addFav();
                     }
                 }


                 Image{
                     scale: altFunctions? favsMouse.containsPress? 0.95 : 1 : 0.92;
                     anchors.centerIn: parent;
                     z: 1;
                     Behavior on scale{ScaleAnimator{}}
                     source: "image://theme/icon-m-favorite?" + (pressed? Theme.highlightColor: Theme.primaryColor)
                 }
                 }
             }

                BusyIndicator{
                    size: BusyIndicatorSize.Small;
                    visible: running
                    id: busy
                    running: image.status == Image.Loading;
                    anchors{
                        centerIn: image
                    }
                }

                MouseArea{
                    anchors.fill: parent;
                    id: mouse;
                    enabled: altFunctions ? false : true
                    onClicked: {
                       loadFromHome(model.title, model.url, model.image);
                    }
                    onPressAndHold: {
                        altFunctions = true;
                        var timer = createTimer(histPanel, (3000)); timer.triggered.connect(function() {
                        altFunctions = false;
                        })
                    }
                }
                opacity: 0;
                Component.onCompleted: {
                    opacity = 1;
                }
                Behavior on opacity{FadeAnimation{}}
                anchors.verticalCenter: parent.verticalCenter
                width: compactMode? count===1? miniGrid.width : miniGrid.width/2 - Theme.paddingSmall : count=== 2 ? miniGrid.width/2 - Theme.paddingSmall : count===1? miniGrid.width : miniGrid.width/3 - Theme.paddingSmall;
                height: miniGrid.height/1.3
                Rectangle{
                    Behavior on opacity{FadeAnimation{duration: 100}}
                    anchors.fill: parent;
                    color:Theme.highlightBackgroundColor;
                    opacity: mouse.pressed? 0.5 : 0.05
                }

              Image{
                  id: image;
                  opacity: altFunctions ? 0 : 1
                  Behavior on opacity{FadeAnimation{}}
                  fillMode: Image.PreserveAspectFit;
                  onStatusChanged: if (image.status == Image.Error) {
                                       source="Image://theme/icon-m-media-radio?"+ Theme.highlightColor;
                                       busy.running = false;
                                   }
                  source: model.image? model.image : "Image://theme/icon-m-media-radio?"+ Theme.highlightColor;
                  sourceSize.width: parent.height/1.6;
                  sourceSize.height: parent.height/1.6;
                  width: sourceSize.width;
                  height: sourceSize.height;
                  anchors{
                      verticalCenter: parent.verticalCenter;
                      left: parent.left;
                      leftMargin: Theme.paddingSmall
                  }
              }
              Label {
                    id: nameLabel;
                    opacity: altFunctions ? 0 : 1
                    Behavior on opacity{FadeAnimation{}}
                    maximumLineCount: 2
                    anchors{
                        verticalCenter: parent.verticalCenter;
                        left: image.right;
                        leftMargin: Theme.paddingSmall
                    }
                    color: Theme.primaryColor;
                    textFormat: Text.StyledText;
                    wrapMode: Text.Wrap;
                    truncationMode: TruncationMode.Elide;
                    width: parent.width - image.width - Theme.paddingMedium*1.2;
                    font.pixelSize: Theme.fontSizeSmall;
                    text: model.title ? model.title : qsTr("No Name");
                }
            }


        }
    }

}
