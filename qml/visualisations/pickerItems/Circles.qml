import QtQuick 2.6
import Sailfish.Silica 1.0
import "../"

Item {
    MouseArea{
        anchors.fill: parent;
        onClicked: {
            if(selected) selected = false;
            else clearSelected();
            selected=true
        }
    }
    height: parent.height;
    width: parent.width;

    Rectangle{
        anchors.centerIn: parent;
        height: parent.height;
        width: compactMode? parent.width/1.1 : parent.width/1.3;
        color: "Black";
        border.color: Qt.darker(Theme.secondaryHighlightColor);
        border.width: 0.5
        clip: true

        Text{
            id: text
            clip: true
            fontSizeMode: Text.VerticalFit;
            text: qsTr("Circles");
            font.bold: true;
            font.pointSize: Theme.fontSizeMedium;
            color:Theme.highlightColor;

        anchors{
        bottom: parent.bottom;
        bottomMargin: Theme.paddingMedium;
        horizontalCenter: parent.horizontalCenter
    }
    }

        Loader{
            objectName: "pickerLoader"
            id: visualisationLoader;
            source: "../Circles.qml"
            width: parent.width
            anchors{
                bottom:parent.bottom;
                bottomMargin: text.height + text.anchors.bottomMargin + Theme.paddingMedium;
                top:parent.top
            }
            asynchronous: true;
        }
    }

}
