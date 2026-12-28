import QtQuick 2.6
import Sailfish.Silica 1.0

Item {

Connections{
    target: tabs;
    onMovingChanged:{
        if(!tabs.moving)show();
    }
}
anchors.fill: parent;
id: advanced;
function show(){var timer = createTimer(advanced, (300));timer.triggered.connect(function() {
    advanced.visible = true;
    flickable.opacity = 1;
})
}

Component.onCompleted: {
    show();
}

SilicaFlickable{
    opacity: 0;
    id:flickable;
    width:parent.width;
    anchors{
        top:parent.top;
        bottom:parent.bottom
    }
    contentHeight: column.height;
    Behavior on opacity{OpacityAnimator{}}
    Column{
        width:parent.width;
        id: column;
        spacing: largeScreen ? Theme.paddingLarge: Theme.paddingMedium

        TextSwitch{
            text: qsTr("Auto check for updates")
            description: qsTr("sRadio will check for updates on startup")
            checked: appSettings.getSystemSetting("autoUpdateCheck", "") === ""? true : false
            onClicked: {
                if(appSettings.getSystemSetting("autoUpdateCheck", "") === ""){
                    appSettings.saveSystemSetting("autoUpdateCheck", "false");
                }
                else{
                    appSettings.saveSystemSetting("autoUpdateCheck", "");
                }
            }
        }

        Column{
            width:parent.width;
            spacing: -Theme.paddingMedium

            TextField{
                width: parent.width;
                placeholderText: qsTr("Enter Service name");
                text: appSettings.getSystemSetting("mprisServiceName", "allstar.sRadio");
                onTextChanged: {
                    appSettings.saveSystemSetting("mprisServiceName", text);
                }
            }

        Label{
            anchors{
                left:parent.left;
                leftMargin: Theme.paddingMedium
            }
            wrapMode: Text.Wrap;
            width: parent.width/1.1;
            opacity: 0.7;
            truncationMode: TruncationMode.Fade;
            text: qsTr("MPRIS service name, no need to change if you don't know what it does (restart required)");
            maximumLineCount:3;
            font.pixelSize: Theme.fontSizeExtraSmall
        }
        }

        Column{
            width:parent.width;
            spacing: - Theme.paddingMedium

        TextField{
        inputMethodHints: Qt.ImhDigitsOnly;
        width: parent.width;
        placeholderText: qsTr("Maximum 500");
        text: appSettings.getSystemSetting("returnedLimit", 500)
        onTextChanged: {
            if(text > "500"){
                text = "500"
            }
            else appSettings.saveSystemSetting("returnedLimit", text);
        }
        }

        Label{
            anchors{
                left:parent.left;
                leftMargin: Theme.paddingMedium
            }
            wrapMode: Text.Wrap;
            width: parent.width/1.1;
            opacity: 0.7;
            truncationMode: TruncationMode.Fade;
            text: qsTr("Maximum returned results");
            maximumLineCount:3;
            font.pixelSize: Theme.fontSizeExtraSmall
        }
        }
        Slider{
            valueText: Math.round(value/1000)+ " "+ qsTr("Seconds");
            stepSize: 1000;
            value: appSettings.getSystemSetting("apiTimeout", 5000);
            onValueChanged:{
                appSettings.saveSystemSetting("apiTimeout", value);
            }
            minimumValue: 2000;
            maximumValue: 30000;
            width: parent.width;
            label: qsTr("API query timeout")
        }


        Button{
            width: parent.width/1.1;
            anchors.horizontalCenter: parent.horizontalCenter;
            text: qsTr("Clear history artwork");
            onClicked: {
                var dialog = pageStack.push(Qt.resolvedUrl("../ClearHistoryArt.qml"));
            }

        }

        Button{
            width: parent.width/1.1;
            anchors.horizontalCenter: parent.horizontalCenter;
            text:qsTr("Help my playback is stuttering!");
            onClicked: {
                Qt.openUrlExternally("https://allstarsoftware.co.uk/sradioaudiofix");
            }
        }

        Button{
            width: parent.width/1.1;
            anchors.horizontalCenter: parent.horizontalCenter;
            text:qsTr("Keyboard shortcuts");
            onClicked: {
                pageStack.push("KeyboardShortcutsPage.qml");
            }
        }

        Button{
            width: parent.width/1.1;
            anchors.horizontalCenter: parent.horizontalCenter;
            text:qsTr("App permissions explained");
            onClicked: {
                pageStack.push("PermissionsExplainPage.qml");
            }
        }

    }
}
}
