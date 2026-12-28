import QtQuick 2.6
import Sailfish.Silica 1.0
import "../shoutcastStationHistory.js" as ShoutcastHistory



Rectangle{
anchors.fill: parent;
z:11
opacity: 0
id: root;
Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}
color:"Black"
Component.onCompleted: {
    updateList();
    show();
}

function show(){
    root.opacity = 1;}


function hide(){
    root.opacity = 0;
}

function updateList()
{
    bmView.model = 0;
    ShoutcastHistory.readHistoryListFiltered(bmModel)
    bmView.model = bmModel;
    console.log(bmView.count);
    bmView.opacity = 1;
    info.opacity = 1;
}

InfoLabel{
     id: info;
     opacity:0;
     anchors.centerIn: parent;
     Behavior on opacity{FadeAnimation{}}
     visible: bmView.count > 0 ? false : true
     text:  qsTr("No history")
 }

ListModel {id: bmModel;}

Rectangle{
id: headerContainer;
color:"Black";
width:parent.width;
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
    viewSource = "CarModeStationsPicker.qml";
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
    text:qsTr("Your history");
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
      id: bmView
      Behavior on opacity {FadeAnimation{}}
      model: bmModel;
      delegate:  Component{
        id: bmDelegate;

        BackgroundItem{
        height: root.height / 5;
        id: bgitem;
        width:parent.width
        onClicked: {
            loadFromHome(model.title, model.url, model.image);
            root.hide();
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
            onStatusChanged: if (image.status == Image.Error) {
                                 source = "../" + defaultPlaceholderImg;
                             }
            source: model.image? model.image : "../" + defaultPlaceholderImg
        }


        Label{
        x: Theme.paddingMedium;
        anchors{
            left: image.right;
            verticalCenter: parent.verticalCenter;
            leftMargin: Theme.paddingMedium
        }
        font.pixelSize: Theme.fontSizeExtraLarge;
        text: model.title;
        color: "White"
        wrapMode: Text.Wrap;
        width: parent.width - image.width - Theme.paddingLarge;
        maximumLineCount: 2
        }
        }
      }

}
}
