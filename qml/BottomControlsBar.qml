/**
Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import "extraComponents"

DockedPanel {
        id: bottomBar
        _threshold: _isVertical ? height : width

       //_threshold: _isVertical ? (height*0.7) : (width*0.7)
       // property alias swipe: mouse

        /*function leftSwipe(){
            console.log("left swipe")
        }


        function rightSwipe(){
            console.log("right swipe")
        }*/



        Rectangle{Behavior on opacity{FadeAnimation{}}
        Behavior on width{NumberAnimation{easing.type: Easing.InOutQuart}}
        id: bufferProgressIndicator;
        width: (parent.width-20)* audio.bufferProgress;
        color: Theme.secondaryHighlightColor;
        opacity: audio.bufferProgress == 1.0 ? 0.0 : 0.5;
        height: parent.height;
        anchors{
            left:parent.left
        }
        }

        Rectangle{
            color: Theme.highlightColor;
            Behavior on opacity{FadeAnimation{duration:200}}
            anchors.fill: parent;
            opacity: miniMouse.pressed? 0.7 : 0;}

        MouseArea{
            id: miniMouse;
            anchors.fill: parent;
            enabled:true;
            onClicked: {
                showPlayerUI();
            }

            /*SwipeArea {
                   id: mouse
                   anchors.top: parent.top
                   x: 0
                   width: parent.width -  playPauseIcon.width
                   height: parent.height
                   swipeTreshold: 45

                   //onMove: content.x = (-root.width * currentIndex) + x

                   onSwipe: {
                        switch (direction) {
                        //case dirUp:

                        case dirDown:
                             console.log("Down");
                             break;

                        case dirLeft:
                           leftSwipe()
                           break

                        case dirRight:
                            rightSwipe
                            break
                        }
                    }

                    // prevent dragging [does not work]
                    drag.target: null

                    //onCanceled:  currentIndexChanged()
                }*/
        }

        function showPlayerUI(){
            hide();
            pageStack.push(playerUI);
        }

         animationDuration: 400
         width: parent.width
         height: carMode? Theme.itemSizeLarge : Theme.itemSizeMedium
         dock: Dock.Bottom

         BusyIndicator{
             size: BusyIndicatorSize.Small;
             running: miniImage.status == Image.Loading;
             anchors{centerIn: miniImage}}

         Image{
             onStatusChanged: if(miniImage.status == Image.Ready)
                                 opacity = 1;
             else if (miniImage.status == Image.Error) {
                      source = "Image://theme/icon-m-media-radio?" + Theme.highlightColor;
                             }
             source: logoURL ? logoURL: "Image://theme/icon-m-media-radio?" + Theme.highlightColor;
             anchors{
                 left: parent.left;
                 leftMargin: Theme.paddingSmall;
                 verticalCenter: parent.verticalCenter
             }
             id: miniImage;
             sourceSize.width: parent.height/1.3;
             sourceSize.height: parent.height/1.3;
             width: sourceSize.width;
             height: sourceSize.height;
         }

         Label{
             color: Theme.highlightColor;
             anchors{
                 top: parent.top;
                 topMargin: Theme.paddingSmall;
                 horizontalCenter: parent.horizontalCenter;
             }
             truncationMode: TruncationMode.Elide;
             wrapMode: Text.Wrap;
             maximumLineCount:1;
             width: parent.width/1.7;
             text: audio.streamSource.length >0? stationName? stationName: audio.metaData.title : "";
             horizontalAlignment: Text.AlignHCenter;
             fontSizeMode: Text.VerticalFit
         }

         Label{
             opacity: 0.8;
             anchors{
                 bottom: parent.bottom;
                 bottomMargin: Theme.paddingSmall;
                 horizontalCenter: parent.horizontalCenter;
             }
             truncationMode: TruncationMode.Elide;
             wrapMode: Text.Wrap;
             font.pixelSize: Theme.fontSizeSmall;
             maximumLineCount: 1;
             width: parent.width/1.7;
             text: streamMetaText1 === stationName? "" : streamMetaText1;
             horizontalAlignment: Text.AlignHCenter;
             fontSizeMode: Text.VerticalFit
         }

         IconButton {
             anchors{
                 right: parent.right;
                 verticalCenter: parent.verticalCenter;
                 rightMargin: Theme.paddingSmall
             }

             z: 1;
             id: playPauseIcon;
             icon.source: audio.playbackState == Audio.PlayingState? "image://theme/icon-m-pause?" + (pressed? Theme.highlightColor : Theme.primaryColor) : "image://theme/icon-m-play?"+ (pressed? Theme.highlightColor : Theme.primaryColor);
             onClicked: audio.playPause()
             onPressAndHold: {
                audio.killPlayback();
             }

         }

         BusyIndicator {
             id: busyIndicator;
             size: BusyIndicatorSize.Medium;
             anchors{
                 horizontalCenter: playPauseIcon.horizontalCenter;
                 verticalCenter: playPauseIcon.verticalCenter;
             }
             z: 0;
             running: audio.status === Audio.Loading || audio.status === Audio.Loaded || audio.status === Audio.Buffering
         }
     }
