import QtQuick 2.6
import Sailfish.Silica 1.0
import QtMultimedia 5.6
import Sailfish.Silica.private 1.0

Page{
    id: visualisationViewer;
    z: Infinity;
    showNavigationIndicator: false
    orientation: decideOrientation()
    property bool showBottomBar;

    Component.onCompleted: {
        qmlUtils.keepScreenOn(true);
    }

    Connections{
        target: audio;
        function onPlaying(){}
    }

    Connections{
    target: window
    onChangeVisualisation:{
    visualisationLoader.source = appSettings.getSystemSetting("visualisationSource", "visualisations/FullscreenBars.qml");
    }
    }

    function hide(){
        qmlUtils.keepScreenOn(false);
        pageStack.pop();
    }

    property alias viewSource: visualisationLoader.source

    background: Rectangle{
        color:"Black"
    }

    function backspacePressed(){hide();}

    width: window.width;
    height: window.height


    Loader{
        FramerateMonitor{
        visible: qmlUtils.isTestMode();
        anchors.top:parent.top;
        }

        id: visualisationLoader;
        source: appSettings.getSystemSetting("visualisationSource", "visualisations/FullscreenBars.qml");
        anchors.fill: parent;
        asynchronous: true;

        MouseArea{
            anchors{
                bottom:parent.bottom
            }
            width:parent.width;
            height: controlsRect.height;
            id: mouse;
            onClicked: {
                controlsRect.opacity = 1; controlsRectTimer.start();
            }
        }

        Timer{
        running: true
        id: controlsRectTimer;
        interval: 3000;
        onTriggered: controlsRect.opacity = 0;
        }


       Rectangle{
           id: controlsRect;
           z:5
           Behavior on opacity{FadeAnimation{}}
           color: Qt.darker(Theme.highlightDimmerColor, 1.5);
           opacity: 1;
           width: parent.width;
           height: Theme.itemSizeLarge;
           anchors{
               bottom:parent.bottom
           }
       }

       IconButton{
           anchors{
               right: controlsRect.right;
               rightMargin: Theme.paddingMedium;
               verticalCenter:controlsRect.verticalCenter;
           }
           onClicked: {
               pageStack.push("pages/VisualisationsPickerPage.qml")
           }
           z: Infinity;
           opacity: controlsRect.opacity;
           id: settingsButton;
           icon.source: "image://theme/icon-m-setting";
       }

      IconButtonWithText {
          id: pp;
          z: Infinity;
          opacity: controlsRect.opacity;
          Behavior on opacity{FadeAnimation{}}
          text: getTimeFromMSec(audio.position);
          anchors.centerIn: controlsRect;
          source: audio.playbackState == Audio.PlayingState? "image://theme/icon-m-pause":"image://theme/icon-m-play";
          width: controlsRect.height-10;
          height: controlsRect.height-10;
          onClicked: {
              controlsRectTimer.restart();
              if(audio.playbackState == Audio.PlayingState){
                  audio.pause();
              }
              else{
                  audio.play();
              }
          }
      }

      IconButton{
          anchors{
              left: controlsRect.left;
              leftMargin: Theme.paddingMedium;
              verticalCenter:controlsRect.verticalCenter;
          }
          onClicked: {
              hide();
          }
          z:Infinity;
          opacity: controlsRect.opacity;
          id: closeBut;
          icon.source: "image://theme/icon-m-dismiss";
      }

    }
}
