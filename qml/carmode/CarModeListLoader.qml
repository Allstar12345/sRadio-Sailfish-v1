import QtQuick 2.6
import Sailfish.Silica 1.0
import "../extraComponents"


Rectangle{
anchors.fill: parent;
z:10
opacity: 0
id: carModeListLoaderUI;
property alias viewSource: carModeListLoader.source
function closeList(){
    carModeListLoaderUI.close();
}
Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}
color:"Black"
Component.onCompleted: {
    show();
}

function show(){
    carModeListLoaderUI.opacity = 1;
}

function close(){
    carModeListLoaderUI.opacity = 0;
    carModeListLoaderUI.destroy(300);
}

StationLoadingPopupPebble{}

Loader{
    anchors.fill: parent;
    id: carModeListLoader;
    asynchronous: true;
    source: "CarModeStationsPicker.qml";
    property string previousId;
    property string previousName;
    property bool hadKids;
    property string genreId;
    signal loadingDone
}
}
