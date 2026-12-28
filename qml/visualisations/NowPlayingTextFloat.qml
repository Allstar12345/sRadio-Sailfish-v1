import QtQuick 2.6
import Sailfish.Silica 1.0


Item{
    property bool isInPicker: parent.objectName === "pickerLoader"
    anchors.fill: parent;
    id:root
    Component.onCompleted: {
        decidePosition();
        forceActiveFocus();
    }

    function decidePosition(){
    holder.y =Math.floor(Math.random() * ( visualisationLoader.height - holder.height + 1)) + 1
    holder.x = Math.floor(Math.random() * ( visualisationLoader.width - holder.width*2)) + 1
    }

    Timer{
        id: autoMover;
        running: true;
        repeat: true;
        interval: 5000;
        onTriggered:{decidePosition();}
    }

    Item{
        id: holder;
        height: label.height + label2.height + label.anchors.topMargin;

Label{
    anchors{
        top:parent.top;
        horizontalCenter: holder.horizontalCenter;
    }
    wrapMode: Text.Wrap;
    horizontalAlignment: Text.AlignHCenter;
    fontSizeMode: Text.VerticalFit
    id:label;
    color: Theme.highlightColor
    width: holder.height/2;
    font.pixelSize: Theme.fontSizeLarge;
    text: audio.streamSource.length > 0? stationName ? stationName : audio.metaData.title : isInPicker? qsTr("Station name") : qsTr("No information available");
}

Label{
    anchors{
        top:label.bottom;
        topMargin:10;
        horizontalCenter: holder.horizontalCenter;
    }
    id: label2;
    width: holder.height;
    font.pixelSize: Theme.fontSizeMedium;
    text: streamMetaText1;
    wrapMode: Text.Wrap;
    horizontalAlignment: Text.AlignHCenter;
    fontSizeMode: Text.VerticalFit;
}
    }

}
