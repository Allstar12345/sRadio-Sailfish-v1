import QtQuick 2.6
import "../shoutcastFavorites.js" as ShoutcastFavorites
import Sailfish.Silica 1.0

Item {
Connections{
    target: window;
    onUpdateFavs:{
        update();
    }
}

id: favsQA;
width: parent.width;
height: Theme.itemSizeExtraLarge * 1.5
property alias count: model.count

Component.onCompleted: {
    ShoutcastFavorites.openDB();
    update();
}

function update(){
    miniGrid.model = 0;
    ShoutcastFavorites.readFavoriteListLimited(model, 10);
    miniGrid.model = model;
}

ListModel {id: model}

Label {
    anchors.fill: parent
    horizontalAlignment: Text.AlignHCenter
    verticalAlignment: Text.AlignVCenter
    visible: count === 0
    text: count === 0? qsTr("You have no favourites") : ""
    color: Theme.secondaryColor
}
ListView{
     enabled: networkOnline;
     id: miniGrid;
     opacity: networkOnline? 0.8 : 0.6
     spacing: Theme.paddingMedium
     anchors{
         left: parent.left;
         right:parent.right;
         rightMargin: count === 1? Theme.paddingMedium : Theme.paddingSmall;
         leftMargin:count === 1 ? Theme.paddingMedium : Theme.paddingSmall;
         verticalCenter: parent.verticalCenter;
         verticalCenterOffset: Theme.paddingMedium;
     }
     height: parent.height;
     width: parent.width
     flickableDirection: Flickable.HorizontalFlick
     orientation: ListView.Horizontal
     snapMode: ListView.SnapOneItem
     delegate: Component{
        Rectangle{
            MouseArea{
                anchors.fill:parent;
                id: mouse;
                onClicked: {
                    loadFromHome(model.title, model.url, model.image);
                    root.hide();
                }
            }

            opacity:0;
            Component.onCompleted: {
                opacity = 1;
            }
            Behavior on opacity{FadeAnimation{}}
            color: "Transparent"
            anchors.horizontalCenter: count === 1 ?parent.horizontalCenter : undefined
            anchors.verticalCenter: parent.verticalCenter
            width: miniGrid.width/3 - Theme.paddingSmall;
            height: miniGrid.width/3 - Theme.paddingSmall;
            Rectangle{
                Behavior on opacity{FadeAnimation{duration: 100}}
                anchors.fill: parent;
                color: Theme.highlightBackgroundColor;
                opacity: mouse.pressed? 0.5 : 0.05
            }
          Column{
              anchors.fill: parent;
              topPadding: Theme.paddingMedium;
              spacing: Theme.paddingSmall

              Image{
              BusyIndicator{
                  size: BusyIndicatorSize.Small;
                  running: image.status == Image.Loading;
                  anchors{
                      centerIn: parent
                  }
              }
              id: image;
              fillMode: Image.PreserveAspectFit;
              onStatusChanged: if (image.status == Image.Error) {
                                   source= "../images/radio.svg";
                               }
              source: model.image? "file://" + model.image: "../images/radio.svg";
              sourceSize.width: parent.height/1.9;
              sourceSize.height: parent.height/1.9;
              width:sourceSize.width;
              height: sourceSize.height;
              anchors{
                  horizontalCenter: parent.horizontalCenter
              }
              }

          Label {
                id: nameLabel;
                maximumLineCount: 2
                anchors{
                    horizontalCenter: parent.horizontalCenter
                }
                color: Theme.primaryColor;
                textFormat: Text.StyledText;
                wrapMode: Text.Wrap;
                verticalAlignment: Text.AlignVCenter;
                horizontalAlignment: Text.AlignHCenter;
                truncationMode: TruncationMode.Elide;
                width: parent.width/1.1;
                font.pixelSize: Theme.fontSizeExtraSmall;
                text: model.title ? model.title : qsTr("No Name");
            }
          }
        }
    }
}
}
