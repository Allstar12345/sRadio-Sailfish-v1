/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Silica.private 1.0
import "pages"
Page {
    visible:false
    allowedOrientations: decideOrientation();
    id: settingsBase;
    Component.onCompleted: {var timer = createTimer(settingsBase, (200));timer.triggered.connect(function() {settingsBase.visible=true; flickable.opacity=1;})}
    SilicaFlickable{
        opacity: 0;
        id:flickable;
        width:parent.width;
        anchors{
            top:parent.top;
            bottom:parent.bottom;
        }

        Behavior on opacity{FadeAnimation{}}

        PullDownMenu{
            MenuItem{
                text:qsTr("About sRadio");
                onClicked: {pageStack.push(Qt.resolvedUrl("AboutPage.qml"))
                }
            }
            MenuItem{
                text:qsTr("Reset sRadio");
                onClicked: {pageStack.push(Qt.resolvedUrl("dialogs/ResetDialog.qml"))
                }
            }
            MenuItem{
                enabled: networkOnline;
                text:qsTr("Check for updates");
                onClicked: {manualUpdateCheck=true; create.createComponent(Qt.resolvedUrl("UpdateChecker.qml"))
                }
            }
        }

    CustomTabView {
        //Custom property for slideable.cacheExpiry
        slideableCacheExpiry: 0
        id: tabs;
        anchors.fill: parent;
            header: Column {
                width: parent.width
                CustomTabButtonRow {
                    //Smaller Tab buttons, looks better but doesn't center well
                   // _buttonFontSize: Theme.fontSizeMedium
                    x: compactMode ? Theme.paddingMedium : Theme.paddingLarge * 2
                    Repeater {
                       model: [qsTr("Settings"), qsTr("Customise"), qsTr("Advanced")]
                        CustomTabButton {
                            onClicked:{tabs.moveTo(model.index)}
                            title: modelData
                            tabIndex: model.index
                        }
                    }
                }
            }

            model: [tab1View, tab2View, tab3View]
            Component {
                id: tab1View
                Settings{}
            }
            Component {
                id: tab2View
               CustomiseSettings {}
            }
            Component {
                id: tab3View
                AdvancedSettings {}
            }
        }
    }
}
