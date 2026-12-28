/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Silica.private 1.0
Item{
    anchors.fill:parent


    // start car mode
Item{
    anchors.fill: parent;
    opacity: carMode?1:0;
    id: carLayout;
    Behavior on opacity{FadeAnimation{}}

   Image{
       id: glassTextureImageCar;
       opacity: 0.2;
       source: "image://theme/graphic-shader-texture";
       anchors{
           fill:parent;
       }
       fillMode: Image.Tile;
       horizontalAlignment: Image.AlignLeft;
       verticalAlignment: Image.AlignTop;
   }

Image{
    opacity: 0.10;
    id: fullscreenArtCar;
    anchors.fill: parent;
    source: carMode? logoURL : ""
}


Label{
    id: mainLabelCar;
    color:Theme.highlightColor;
    font.pixelSize: Theme.fontSizeExtraLarge*1.2;
    anchors{
        top:parent.top;
        topMargin: Theme.paddingLarge;
        horizontalCenter: parent.horizontalCenter;
    }
    truncationMode: TruncationMode.Elide;
    wrapMode: Text.Wrap;
    width: parent.width/1.2;
    text: audio.streamSource.length>0?stationName?  stationName: audio.metaData.title : "";
    maximumLineCount:2;
    horizontalAlignment: Text.AlignHCenter;
    fontSizeMode: Text.VerticalFit
}

Label{
    id: subLabelCar;
    opacity: 0.9;
    font.pixelSize: Theme.fontSizeMedium;
    anchors{
        top: mainLabelCar.bottom;
        topMargin: Theme.paddingLarge;
        horizontalCenter: parent.horizontalCenter;
    }
    truncationMode: TruncationMode.Elide;
    wrapMode: Text.Wrap;
    width: parent.width/1.2;
    text: streamMetaText1===stationName?"": streamMetaText1;
    maximumLineCount:2;
    horizontalAlignment: Text.AlignHCenter;
    fontSizeMode: Text.VerticalFit
}

Label{
    id: timeLabelCar;
    Behavior on opacity {FadeAnimation{}}
    opacity: busyIndicatorCar.running? 0:1;
    text: getTimeFromMSec(audio.position);
    anchors{
        bottom:playPauseCar.top;
        bottomMargin: Theme.paddingMedium;
        horizontalCenter: playPauseCar.horizontalCenter
    }
    font.pixelSize: Theme.fontSizeLarge;
    color:Theme.highlightColor;
    horizontalAlignment: Text.AlignHCenter;
    fontSizeMode: Text.VerticalFit
}

//play pause button
Icon{
    Behavior on opacity {FadeAnimation{}}
    opacity: busyIndicator.running?0:0.9;
    id: playPauseCar;
    Behavior on color{ColorAnimation{duration:50}}
    color: mouse.pressed? Theme.highlightColor: Theme.primaryColor;
    width: sourceSize.width;
    height: sourceSize.height;
    sourceSize.width: subLabelCar.text>0?parent.height/4.5:parent.height/3.5;
    sourceSize.height: subLabelCar.text>0?parent.height/4.5:parent.height/3.5;
    source: audio.playbackState === Audio.PlayingState? "images/pause_carMode.svg?": "images/play_carMode.svg";
    MouseArea{
        anchors.fill: parent;
        id: mouse;
        onClicked: audio.playPause();
    }

 anchors{
     bottom: pickerButton.top;
     horizontalCenter: parent.horizontalCenter;
     bottomMargin: subLabelCar.text.length>0? Theme.paddingMedium : Theme.paddingLarge
 }
}


BusyIndicator {
    id: busyIndicatorCar;
    opacity: running?1:0;
    Behavior on opacity {FadeAnimation{}}
    size: BusyIndicatorSize.Large;
    anchors{
        centerIn: playPauseCar
    }
    z: 0;
    running: audio.status === Audio.Loading || audio.status === Audio.Loaded || audio.status === Audio.Buffering
}


//picker button
Icon{
    id: pickerButton;
    Behavior on opacity {FadeAnimation{}}
    opacity:0.9;
    Behavior on color{ColorAnimation{duration:50}}
    color: mousepicker.pressed? Theme.highlightColor: Theme.primaryColor;
    width: sourceSize.width;
    height: sourceSize.height;
    sourceSize.width: playPauseCar.height/1.5;
    sourceSize.height: playPauseCar.height/1.5;
    source: "images/list.svg";
    MouseArea{
        anchors.fill: parent;
        id: mousepicker;
        onClicked: {
            playerUI.carModeStations();
        }
    }
    anchors{
        bottom:parent.bottom;
        horizontalCenter: parent.horizontalCenter;
        bottomMargin: subLabelCar.text.length>0?Theme.paddingSmall : Theme.paddingLarge*1.5
    }
}

//close button
Icon{
    Behavior on opacity {FadeAnimation{}}
    opacity: 0.9;
    Behavior on color{ColorAnimation{duration:50}}
    color: mouse1.pressed? Theme.highlightColor : Theme.primaryColor;
    width: sourceSize.width;
    height: sourceSize.height;
    sourceSize.width: playPauseCar.height/1.5;
    sourceSize.height:playPauseCar.height/1.5;
    source: "images/close_carMode.svg";
    MouseArea{
        anchors.fill: parent;
        id: mouse1;
        onClicked: if(appSettings.getSystemSetting("carMode", "") === "true"){
                       bubbleControls? bubbleCircle.show() : bottomBar.show();
                       playerUI.hide();
                   }
                   else carMode = false;}
    anchors{
        bottom: parent.bottom;
        left: parent.left;
        leftMargin: Theme.paddingLarge;
        bottomMargin: subLabelCar.text.length >0? Theme.paddingSmall : Theme.paddingLarge *1.5
    }
}

//record button
Icon{
    Behavior on opacity {FadeAnimation{}}
    opacity: 0.9;
    Behavior on color{ColorAnimation{duration:50}}
    color: mouse2.pressed? Theme.highlightColor : Theme.primaryColor;
    width: sourceSize.width;
    height: sourceSize.height;
    sourceSize.width: playPauseCar.height/1.5;
    sourceSize.height: playPauseCar.height/1.5;
    source:"images/record_carMode.svg";
    MouseArea{
        anchors.fill: parent;
        id: mouse2;
        onClicked:{
            if(recordingActive){
                if(scheduledRecorder.running){
                    toggleSchedRecording();
                }
                else{
                    toggleRecording();
                }
            }
            else{
                toggleRecording();
            }
        }
    }

    anchors{
        bottom: parent.bottom;
        right: parent.right;
        rightMargin: Theme.paddingLarge;
        bottomMargin: subLabelCar.text.length >0? Theme.paddingSmall : Theme.paddingLarge *1.5
    }


    GlassItem {
        Behavior on opacity {FadeAnimation{}}
        color: "Red";
        radius: 15;
        cache: false;
        anchors.centerIn: parent;
        opacity: recordingActive ? 7  : 0;
    }
}

//next button

Icon{
    Behavior on opacity {FadeAnimation{}}
    opacity:0.9;
    visible:singleStream?false:true;
    enabled: canGoPrevious;
    Behavior on color{ColorAnimation{duration:50}}
    color: mouse3.pressed? Theme.highlightColor : Theme.primaryColor;
    width: sourceSize.width;
    height: sourceSize.height;
    sourceSize.width: playPauseCar.height/1.2;
    sourceSize.height: playPauseCar.height/1.2;
    source: "images/next_carMode.svg";
    MouseArea{
        anchors.fill: parent;
        id: mouse3;
        onClicked: previousStation();
    }
    anchors{
        bottom: parent.bottom;
        left: playPauseCar.right;
        leftMargin: Theme.paddingLarge;
        bottomMargin: subLabelCar.text.length >0? Theme.paddingSmall : Theme.paddingLarge * 1.5
    }
}

//previous button
Icon{
    Behavior on opacity {FadeAnimation{}}
    opacity:0.9;
    visible: singleStream? false : true;
    enabled: canGoForward;
    Behavior on color{ColorAnimation{duration:50}}
    color: mouse4.pressed? Theme.highlightColor: Theme.primaryColor;
    width: sourceSize.width;
    height: sourceSize.height;
    sourceSize.width: playPauseCar.height/1.2;
    sourceSize.height: playPauseCar.height/1.2;
    source:"images/previous_carMode.svg";
    MouseArea{
        anchors.fill: parent;
        id: mouse4;
        onClicked:nextStation();
    }

    anchors{
        bottom: parent.bottom;
        right: playPauseCar.left;
        rightMargin: Theme.paddingLarge;
        bottomMargin: subLabelCar.text.length >0? Theme.paddingSmall : Theme.paddingLarge * 1.5
    }
}
}
 //end car mode



SilicaFlickable{
    visible: carMode ? false : true
    anchors.fill: parent;
    id: flickableLandscape;
    opacity: carMode?  0:1;
    Behavior on opacity{FadeAnimation{}}

    Image{
        opacity: 0.15;
        id: fullscreenArt;
        anchors.fill: parent;
        visible: playerUIArtFullscreen;
        source: playerUIArtFullscreen? logoURL:"";
    }



    PullDownMenu{
        MenuItem{
            text:qsTr("Settings");
            onClicked: {
                pageStack.push("SettingsBasePage.qml")
            }
        }

        MenuItem{
            text: qsTr("Station info")
            onClicked: {
                pageStack.push("pages/StationInfoPage.qml")
            }
        }
    }

    Rectangle{
        id: leftSwipeInd;
        Behavior on opacity{FadeAnimation{duration:400}}
        function flash(){
            opacity = 0.6;
            var timer = createTimer(leftSwipeInd, (200));
            timer.triggered.connect(function() {
                leftSwipeInd.opacity=0;
            });
        }
        opacity: 0;
        color: Theme.highlightColor;
        width: Theme.itemSizeExtraSmall;
        height: glassTextureImage.height;
        anchors{
            left: glassTextureImage.left;
            verticalCenter: glassTextureImage.verticalCenter;
        }
    }
    Rectangle{
        id: rightSwipeInd;
        Behavior on opacity{FadeAnimation{duration:400}}
        function flash(){
            opacity = 0.6;
            var timer = createTimer(leftSwipeInd, (200));
            timer.triggered.connect(function() {
                rightSwipeInd.opacity=0;
            });
        }
        opacity: 0;
        color: Theme.highlightColor;
        width: Theme.itemSizeExtraSmall;
        height: glassTextureImage.height;
        anchors{
            right: glassTextureImage.right;
            verticalCenter: glassTextureImage.verticalCenter;
        }
    }

    Image {
         id: glassTextureImage;
         visible: playerUIArtFullscreen? false : true;
         opacity: 0.2;
         width: parent.width/2;
         source: "image://theme/graphic-shader-texture"
         Behavior on opacity { FadeAnimation { duration: 200 } }
         anchors{
             left: parent.left;
             top: parent.top;
             bottom: parent.bottom
         }
         fillMode: Image.Tile
         horizontalAlignment: Image.AlignLeft
         verticalAlignment: Image.AlignTop
     }

       ListModel{
           id: playerUIModel;
       ListElement{url: "extraComponents/PlayerUIArtItem.qml"}
       ListElement{url: "extraComponents/PlayerUIQuickFavsItem.qml"}
       }

       Item{
           Rectangle{
           Connections{
               target: playerUI;
               onOpenChanged:{if(playerUI.open)var timerr = createTimer(playerUI, (2000));timerr.triggered.connect(function() {firstRunner.check();})}
           }

           MouseArea{
               enabled: firstRunner.opacity>0;
               anchors.fill: parent;
               onClicked: {
                   firstRunner.opacity=0;
                   firstRunner.destroy(4000)
               }
           }

           function check(){
               var bob = appSettings.getSystemSetting("firstRunPlayerUI", "");
               if(bob<="1"){
                   bob++;
                   appSettings.saveSystemSetting("firstRunPlayerUI", bob);
                   opacity = 1;
                   var timer = createTimer(playerUI, (5000));
                   timer.triggered.connect(function() {
                       opacity = 0;
                       firstRunner.destroy(2000)
                   })
               }
           }

           z: 10;
           id: firstRunner;
           anchors.fill: parent;
           color:Theme.darkPrimaryColor;
           opacity: 0;
           Behavior on opacity{FadeAnimation{}}

           Label{
               anchors.centerIn: parent;
               color: Theme.highlightColor;
               font.pixelSize: Theme.fontSizeMedium;
               text:qsTr("Swipe up on artwork for favourites");
           }
           }

           id: qaBase;
           anchors.centerIn: glassTextureImage;
           visible: playerUIArtFullscreen? false : true;
           width: glassTextureImage.width;
           height: glassTextureImage.height;

          ListView{
              cacheBuffer: 0;
              boundsBehavior: ListView.StopAtBounds;
              clip:true;
              height: qaBase.height;
              width: qaBase.width;
              model: playerUIModel;
              flickableDirection: Flickable.VerticalFlick;
              orientation: ListView.Vertical;
              snapMode: ListView.SnapOneItem

              delegate: Loader{
                  asynchronous: true;
                  width: qaBase.width;
                  height: qaBase.height;
                  source:model.url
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
            bottom:subLabel.text.length>0? subLabel.top : timeLabel.top;
            bottomMargin: Theme.paddingLarge;
            horizontalCenter: parent.horizontalCenter;
        }

        truncationMode: TruncationMode.Elide;
        wrapMode: Text.Wrap;
        width: parent.width/1.2;
        text: audio.streamSource.length>0?stationName?  stationName: audio.metaData.title : "";
        maximumLineCount: 2;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit
    }

    Label{
        id: subLabel;
        opacity: 0.8;
        font.pixelSize: Theme.fontSizeSmall;
        anchors{
            bottom: timeLabel.top;
            bottomMargin: Theme.paddingLarge*1.5;
            horizontalCenter: parent.horizontalCenter;
        }
        truncationMode: TruncationMode.Elide;
        wrapMode: Text.Wrap;
        width: parent.width/1.2;
        text: streamMetaText1 === stationName? "" : streamMetaText1;
        maximumLineCount:3;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit
    }

    Label{
        id: timeLabel;
        Behavior on opacity {FadeAnimation{}}
        opacity: busyIndicator.running? 0:1;
        text: getTimeFromMSec(audio.position);
        anchors{
            bottom: playPause.top;
            bottomMargin: Theme.paddingMedium;
            horizontalCenter: playPause.horizontalCenter
        }
        font.pixelSize: Theme.fontSizeSmall;
        color:Theme.highlightColor;
        horizontalAlignment: Text.AlignHCenter;
        fontSizeMode: Text.VerticalFit
    }

    IconButton{
        GlassItem {
            Behavior on opacity {FadeAnimation{}}
            color: Theme.highlightColor;
            radius: 15;
            cache:false;
            anchors.centerIn: parent;
            opacity: sleepTimer ? 7 : 0;
        }

        onClicked:{
            creator.createComponent(Qt.resolvedUrl("SleepTimerPopup.qml"))
        }

        icon.source: "image://theme/icon-m-timer?" + (pressed? Theme.highlightColor: Theme.primaryColor);
        anchors{
            right: singleStream? playPause.left:previousButton.left;
            rightMargin:largeScreen? singleStream? Theme.paddingLarge*3.5 : Theme.paddingLarge : singleStream ? Theme.paddingLarge*3 : Theme.paddingMedium;
            verticalCenter: playPause.verticalCenter
        }
    }

    IconButton{
        id: previousButton;
        onClicked:{
            previousStation();
        }
        anchors{
            right: playPause.left;
            rightMargin: largeScreen? Theme.paddingLarge*1.2 : Theme.paddingLarge;
            verticalCenter: playPause.verticalCenter
        }
        visible:singleStream? false : true;
        enabled: canGoPrevious;
        icon.source: "image://theme/icon-m-previous?" + (pressed? Theme.highlightColor: Theme.primaryColor)
    }

    IconButton{
        id: playPause;
        icon.source: audio.playbackState === Audio.PlayingState? "image://theme/icon-l-pause?"+ (pressed? Theme.highlightColor: Theme.primaryColor): "image://theme/icon-l-play?" + (pressed? Theme.highlightColor: Theme.primaryColor);
        onClicked: audio.playPause();
        anchors{
            bottom:subControlsRow.top;
            horizontalCenter: parent.horizontalCenter;
            bottomMargin: subLabel.text.length>0 ? Theme.paddingLarge * 5.5 : Theme.paddingLarge * 5
        }
    }

    IconButton{
        GlassItem {
            Behavior on opacity {FadeAnimation{}}
            color: Theme.highlightColor;
            radius: 15;
            cache: false;
            anchors.centerIn: parent;
            height: parent.height +5;
            width: parent.width +5;
            opacity: audio.muted ? 7 : 0;
        }

        onClicked:{
            audio.muted? audio.muted = false : audio.muted = true
        }
        height: Theme.iconSizeMedium / 1.1
        width: Theme.iconSizeMedium / 1.1
        icon.source: "image://theme/icon-m-speaker-mute?" + (pressed? Theme.highlightColor: Theme.primaryColor);
        anchors{
            horizontalCenter: parent.horizontalCenter
            top: playPause.bottom;
            topMargin: Theme.paddingLarge * 1.5
        }
    }

    BusyIndicator {
        id: busyIndicator;
        opacity: running?1:0;
        Behavior on opacity {FadeAnimation{}}
        size: BusyIndicatorSize.Large;
        anchors{
            horizontalCenter: playPause.horizontalCenter;
            verticalCenter: playPause.verticalCenter;
        }
        z: 0;
        running: audio.status === Audio.Loading || audio.status === Audio.Loaded || audio.status === Audio.Buffering
    }

    Label{
        id: recordTimeLabel;
        Behavior on opacity {FadeAnimation{}}
        opacity: recordingActive ? 1 : 0;
        text: getTimeFromMSec(recordedTime);
        anchors{
            bottom:recordButton.top;
            bottomMargin: Theme.paddingMedium;
            horizontalCenter: recordButton.horizontalCenter;
        }
        font.pixelSize: Theme.fontSizeSmall;
        color:Theme.highlightColor;
        horizontalAlignment: Text.AlignHCenter;
    }

    IconButton{
        id: nextButton;
        onClicked:{
            nextStation();
        }
        anchors{
            left: playPause.right;
            leftMargin: largeScreen? Theme.paddingLarge*1.2 : Theme.paddingLarge;
            verticalCenter: playPause.verticalCenter
        }
        visible:singleStream?false:true;
        enabled: canGoForward;
        icon.source: "image://theme/icon-m-next?"+(pressed? Theme.highlightColor: Theme.primaryColor)
    }

    IconButton{
        GlassItem {
            Behavior on opacity {FadeAnimation{}}
            color: "Red";
            radius: 15;
            cache:false;
            anchors.centerIn: parent;
            opacity: recordingActive? 7:0;
        }

       onClicked:{
           if(recordingActive){
               if(scheduledRecorder.running){
                   toggleSchedRecording();
               }
               else{
                   toggleRecording();
               }
           }
           else{
               toggleRecording();
           }
       }
       id: recordButton;
       icon.source: "image://theme/icon-m-call-recording-off?" + (pressed? Theme.highlightColor: Theme.primaryColor);
       anchors{
           left: singleStream?playPause.right:nextButton.right;
           leftMargin: largeScreen? singleStream? Theme.paddingLarge*3.5 : Theme.paddingLarge : singleStream? Theme.paddingLarge*3 : Theme.paddingMedium;
           verticalCenter: playPause.verticalCenter
       }
    }

   Row{
       id: subControlsRow;
       spacing:largeScreen? Theme.paddingLarge*1.2 : Theme.paddingMedium;
       anchors{
           horizontalCenter: parent.horizontalCenter;
           bottom:parent.bottom;
           bottomMargin: Theme.paddingMedium
       }

   IconButton{
       onClicked:{
           bubbleControls? bubbleCircle.show() : bottomBar.show();
           playerUI.hide();
       }
       icon.source: "image://theme/icon-m-dismiss?"+ (pressed? Theme.highlightColor: Theme.primaryColor);
   }

   IconButton{
       onClicked:{pageStack.push(Qt.resolvedUrl("VisualisationViewer.qml"))}
       icon.source: "images/visualisations.svg?" + (pressed? Theme.highlightColor: Theme.primaryColor);
   }

   IconButton{
       GlassItem {
           opacity:0;
           id: fglass;
           function flashBusy(){
               fglass.opacity=1;
               busyTimer.start();
           }

           function stopBusy(){
               busyTimer.stop();
               fglass.opacity=0;
           }

           Timer {
               id: busyTimer;
               interval: 500;
               repeat: true;
               onTriggered: {
                   if(fglass.opacity===0.5)fglass.opacity=1;
                   else{
                       fglass.opacity=0.5;
                   }
               }
           }
           Behavior on opacity {FadeAnimation{}}
           color: Theme.highlightColor;
           radius: 15;
           cache:false;
           anchors.centerIn: parent;
       }
       icon.source:"image://theme/icon-m-favorite";
       onClicked: {
           addToFavs();
       }
       Connections{
           target:playerUI;
           onFavsBusy:{
               if(status)fglass.flashBusy();
               else fglass.stopBusy()
           }
       }
   }

   IconButton{
       visible:carModeToggle;
       onClicked:{
           carMode=true;
       }
       icon.source: "image://theme/icon-m-car?"+ (pressed? Theme.highlightColor: Theme.primaryColor);
   }

   IconButton{
       GlassItem{
           color:Theme.highlightColor;
           Behavior on opacity {FadeAnimation{}}
           radius: 15;
           cache: false;
           anchors.centerIn: parent;
           height: parent.height + 5;
           width: parent.width + 5;
           opacity: nightVolume ? 0.7 : 0;
       }

   onClicked:{
       nightVolume = !nightVolume
   }
   icon.source: "image://theme/icon-m-night?"+ (pressed? Theme.highlightColor: Theme.primaryColor);
   }
   }
    }
}
}
