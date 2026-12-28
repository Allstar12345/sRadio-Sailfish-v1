/**
Copyright (C) 2022 Allstar Software (Paul Wallace)
*/

import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: about;
    allowedOrientations: decideOrientation();

    SilicaFlickable{
        anchors.fill: parent

        PullDownMenu{
        MenuItem{
        text: appSettings.getSystemSetting("logToFile", "") === ""? qsTr("Debug mode (for bug reporting only)") : qsTr("Disable debug mode");
         onClicked:{
             if(appSettings.getSystemSetting("logToFile", "") === ""){
                 qmlUtils.showBanner(qsTr("Log Output will be saved to") + ":\n" + StandardPaths.data);
                 remorse.execute("Debug mode enabled, restarting", 10000)
             }
             else{
                 remorse.execute(qsTr("Debug mode disabled, restarting"), 10000) }
         }
        }
        }

    PageHeader {
        id: header;
        title: qsTr("About sRadio")
    }
            ComboBox{
                id: aboute
                anchors{
                    horizontalCenter:parent.horizontalCenter;
                    top:header.bottom;
                    topMargin: Theme.paddingSmall
                }
                label:"Contact/Credits"
                menu:ContextMenu{

                    MenuItem{
                        text:qsTr("Contact Email");
                        onClicked:{
                            Qt.openUrlExternally("mailto:contact@allstarsoftware.co.uk?subject=sRadio For Sailfish")
                        }
                    }

                    MenuItem{
                        text:qsTr("Buy me a beer");
                        onClicked:{
                            Qt.openUrlExternally("https://www.paypal.com/cgi-bin/webscr?cmd=_s-xclick&hosted_button_id=PZZP6QDKVSN9A")
                        }
                    }

                    MenuItem{
                        text:qsTr("Youtube");
                        onClicked: {
                            Qt.openUrlExternally("https://www.youtube.com/channel/UCPzRDBnfgvQVRslv48fmehw")
                        }
                    }

                    MenuItem{
                        text:qsTr("Twitter");
                        onClicked:{
                            Qt.openUrlExternally("https://twitter.com/paulwallace1234")
                        }
                    }

                    MenuItem{
                        text:qsTr("Facebook");
                        onClicked:{
                            Qt.openUrlExternally("https://facebook.com/AllstarSoftware")
                        }
                    }

                    MenuItem{
                        text:qsTr("Based on Shoutcast Sailfish API and logic code");
                        onClicked:{
                            Qt.openUrlExternally("https://github.com/wdehoog/shoutcast-sailfish")
                        }
                    }

                    MenuItem{
                        text:qsTr("External drives code from File Browser");
                        onClicked:{
                            Qt.openUrlExternally("https://github.com/ichthyosaurus/harbour-file-browser/")
                        }
                    }

                    MenuItem{
                        text:qsTr("Jolla Pioneer Fans Group");
                        onClicked: {
                            Qt.openUrlExternally("https://www.facebook.com/groups/jollapioneer/")
                        }
                    }

                    MenuItem{
                        text:qsTr("sRadio for Windows");
                        onClicked:{
                            Qt.openUrlExternally("https://allstarsoftware.co.uk/sradiowindows")
                        }
                    }

                    MenuItem{
                        text:qsTr("Special thanks to Marko Suominen");
                        onClicked: {
                            Qt.openUrlExternally("https://fi.linkedin.com/in/marko-suominen-15ab6b39")
                        }
                    }

                    MenuItem{
                        text:qsTr("Special thanks Jörg (ziellos)");
                        onClicked: {
                            Qt.openUrlExternally("https://forum.sailfishos.org/u/ziellos/")
                        }
                    }

                    MenuItem{
                        text:qsTr("Special thanks to Sebastian Matkovich");
                    }

                    MenuItem{
                        text:qsTr("Spinner SVG by SamHerbert");
                        onClicked:{
                            Qt.openUrlExternally("https://github.com/SamHerbert/SVG-Loaders");
                        }
                    }

                }
       }

       Image{
           opacity: aboute._menuOpen? 0:1;
           id: icon;
           Behavior on opacity{FadeAnimation{}}
           anchors.centerIn: parent;
           source:"images/icon.svg";
           sourceSize.width: Screen.width/2.7;
           sourceSize.height: Screen.width/2.7;
           width: sourceSize.width;
           height: sourceSize.height;}

        Label{
            id: label;
            opacity: aboute._menuOpen? 0:1;
            Behavior on opacity{FadeAnimation{}}
            anchors{
                horizontalCenter: parent.horizontalCenter;
                top: icon.bottom;
                topMargin:Theme.paddingLarge
            }
            text: qmlUtils.getAppVersion();
        }

        RemorsePopup {
            id: remorse;
            onTriggered: {
                if(appSettings.getSystemSetting("logToFile", "") === ""){
                    appSettings.saveSystemSetting("logToFile", "true");
                }
                else{
                    appSettings.saveSystemSetting("logToFile", "");
                }
                qmlUtils.restart();}
      }
}
}
