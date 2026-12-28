/**
Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "../"

Page {
    id: page
    allowedOrientations: Orientation.All
    backNavigation: false
    function manualCompactMode(){
        if(orientation===0)compactMode=true;
        else if(orientation===1)compactMode=true;
        else if(orientation===2)compactMode=false;
        else if(orientation===4)compactMode=true;
        else if(orientation===8)compactMode=false;
        else{compactMode=true;}
    }

    Component.onCompleted: {
        manualCompactMode();
    }

            PageHeader {
                id: header;
                property int tapped;
                title: qsTr("How sRadio uses permissions");
                MouseArea{
                    anchors.fill: parent;
                    onClicked:if(parent.tapped === 3){
                                  appSettings.saveSystemSetting("frun", "true");
                                  pageStack.pop();
                              }
                              else{parent.tapped++}
                }
            }

            SilicaFlickable{
            id:flickable;
            width: parent.width
            anchors{
            top:header.bottom
            bottom: button.top;
            bottomMargin: Theme.paddingSmall
            }
            contentHeight: column.height;
            Behavior on opacity{FadeAnimation{}}

            Column{
                width:parent.width;
                id: column;
                spacing: largeScreen? Theme.paddingLarge * 1.5 : compactMode? Theme.paddingLarge : Theme.paddingMedium

                DetailItem {
                label:qsTr("Internet");
                value:qsTr("This permission allows access to the internet through WLAN or mobile data");
                }

                DetailItem {
                label: qsTr("Play and record audio");
                value:qsTr("This allows audio to be played, the record permission is not used but is bundled together by Jolla");
                }

                DetailItem {
                label:qsTr("User directories");
                value:qsTr("This permission allows access the Documents, Downloads, Music, Pictures, Public and Video folders");
                }

                DetailItem {
                label:qsTr("Removable media");
                value:qsTr("This permission allows access to SD cards and any external drives connected via USB");
                }
           }
        }


            Button{
                z: 1
                clip: true
                id: button
                text:qsTr("Next")
                anchors{
                    bottom:parent.bottom;
                    bottomMargin: Theme.paddingMedium;
                    horizontalCenter: parent.horizontalCenter
                }

                onClicked: {
                    pageStack.pop();
                    startInteractiveTut();
                }
            }
}
