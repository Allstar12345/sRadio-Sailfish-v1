import QtQuick 2.6
import Sailfish.Silica 1.0
import QtQuick.XmlListModel 2.0

Rectangle{
anchors.fill: parent; z:11
opacity: 0
id: root;
property bool showBusy
Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}
color:"Black"
Component.onCompleted: {
    show();
}

function show(){
    root.opacity = 1;
    showBusy = true;
}

function hide(){
    root.opacity = 0;
}

function reload() {
    showBusy = true;
    bbcModel.reload();
}

XmlListModel{
id: bbcModel
query: "/model/item"
source: "https://allstarsoftware.co.uk/sRadioInternalShared/customstationmodels/BBCStationsModel.xml"
XmlRole { name: "image"; query: "image/string()" }
XmlRole { name: "title"; query: "title/string()" }
XmlRole { name: "description"; query: "description/string()"}
XmlRole { name: "bitrate"; query: "bitrate/string()"}
XmlRole { name: "url"; query: "url/string()"}
XmlRole { name: "backupUrl"; query: "backupUrl/string()"}
XmlRole { name: "comments"; query: "comments/string()"}
onStatusChanged: {
    if(status == XmlListModel.Ready || XmlListModel.Error) {
    bbcView.opacity = 1;
    showBusy = false;
    }
}
}

BusyIndicator {
    id: busyThingy;
    opacity: running? 1:0;
    size: BusyIndicatorSize.Large
    Behavior on opacity {FadeAnimation{}}
    anchors.centerIn: parent
    running: showBusy
}

InfoLabel{
     id: info;
     opacity:0;
     anchors.centerIn: parent;
     Behavior on opacity{FadeAnimation{}}
     visible: bbcView.count > 0 ? false : true
     text:  qsTr("No stations")
 }

Rectangle{
id: headerContainer;
color: "Black";
width: parent.width;
height: root.height / 6 + secheader.height;
z: 1;
clip: true;
anchors.top: parent.top;

BackgroundItem{
height: parent.height - secheader.height
anchors.top: parent.top;
id: backBut
highlighted: true;
onClicked: {
    root.hide();
    viewSource = "CarModeGenres.qml";
}

Label{
    x: Theme.paddingMedium;
    anchors{
        centerIn:parent;
    }
font.pixelSize: Theme.fontSizeExtraLarge;
color: "White"
text:qsTr("Back")
}
}

SectionHeader{
    anchors{
        top: backBut.bottom;
    }
    text:qsTr("BBC Stations");
    id: secheader;
}

}
SilicaListView{
      anchors{
          bottom:parent.bottom;
          top: headerContainer.bottom;
          topMargin: Theme.paddingMedium
      }
      opacity: 0;
      width:parent.width;
      id: bbcView
      Behavior on opacity {FadeAnimation{}}
      model: bbcModel
      delegate:  Component{
        id: bmDelegate;

        BackgroundItem{
        height: root.height / 5;
        id: bgitem;
        width:parent.width
        onClicked: {
            loadFromHome(model.title, model.url, model.image);
        }

        Image {
            id: image;
            sourceSize.width: parent.height/1.5
            sourceSize.height: parent.height/1.5
            width: sourceSize.width
            height: sourceSize.height
            anchors {
                left: parent.left;
                verticalCenter: parent.verticalCenter;
                leftMargin: Theme.paddingMedium
            }
            asynchronous: true
            opacity: image.status == Image.Loading ? 0 : 1
            onStatusChanged: if (image.status == Image.Error) {
                                 source = "../" + defaultPlaceholderImg;
                             }
            source: model.image? model.image : "../" + defaultPlaceholderImg
        }

       BusyIndicator{
       size: BusyIndicatorSize.Medium;
       Behavior on opacity{FadeAnimation{}}
       opacity: running ? 1 : 0;
       running: image.status == Image.Loading;
       anchors{
           centerIn: image
       }
       }

        Label{
        x: Theme.paddingMedium;
        anchors{
            left: image.right;
            verticalCenter: parent.verticalCenter;
            leftMargin: Theme.paddingLarge
        }
        font.pixelSize: Theme.fontSizeExtraLarge;
        color: "White"
        text: model.title;
        wrapMode: Text.Wrap;
        width: parent.width - image.width - Theme.paddingLarge;
        maximumLineCount: 2
        }
        }
      }
}
}
