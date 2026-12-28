import QtQuick 2.6
import Sailfish.Silica 1.0
import QtQuick.XmlListModel 2.0
import "../shoutcast.js" as Shoutcast
import "../"


Rectangle{
anchors.fill: parent;
z:11
opacity: 0
id: root;
property bool showBusy: true
property int currentItem: -1


JSONListModel {
    onCountChanged:{
        genreView.opacity = 1;
    }
    id: genresModel;
    source: Shoutcast.SecondaryGenreBase+ "?" + Shoutcast.getParentGenrePart(genreId)+ "&" + Shoutcast.DevKeyPart+ "&" + Shoutcast.QueryFormat;
    query: "$..genre.*"
}

Connections {
    target: genresModel
    onLoaded: {
        showBusy=false;
        if(genresModel.count === 0){
            if(retryAttempts<2){
                reload();
                genresModel.retryAttempts++;
            }
        }
        else{
            genresModel.retryAttempts = 0;
    if(genresModel.count===0) Notices.show(qsTr("SHOUTcast server did not respond"), 5000, Notice.Center);
        }
    }
    onTimeout: {
        showBusy = false;
        Notices.show(qsTr("SHOUTcast server did not respond"), 5000, Notice.Center);
        console.log("SHOUTcast server did not respond");
    }
}



Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}
color:"Black"
Component.onCompleted: {
    console.log(genreId)
    showBusy = true;
    genresModel.refresh();
    show();
}

function show(){
    root.opacity = 1;
}

function hide(){
    root.opacity = 0;}


function reload() {
    showBusy = true;
    genresModel.refresh();
}



InfoLabel {
    id: noStationsLabel;
    anchors.fill: parent;
    horizontalAlignment: Text.AlignHCenter;
    verticalAlignment: Text.AlignVCenter;
    font.pixelSize: Theme.fontSizeLarge;
    visible: false;
    text: qsTr("No genres found");
    color: Theme.secondaryColor;
}

Rectangle{
id: headerContainer;
color:"Black";
width:parent.width;
height: root.height / 6 + secheader.height;
z:1;
clip:true;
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
    text: window.genreName;
    id: secheader;
}
}

BusyIndicator {
    id: busyThingy;
    opacity: running? 1 : 0;
    size: BusyIndicatorSize.Large
    Behavior on opacity {FadeAnimation{}}
    anchors.centerIn: parent
    running: showBusy
}

SilicaListView{
      anchors{
          bottom:parent.bottom;
          top: headerContainer.bottom;
          topMargin: Theme.paddingMedium
      }
      opacity: 0;
      width:parent.width;
      id: genreView
      Behavior on opacity {FadeAnimation{}}
      model: genresModel.model

      function getRandomColor() {
        var letters = '0123456789ABCDEF';
        var color = '#';
        for (var i = 0; i < 6; i++) {
          color += letters[Math.floor(Math.random() * 16)];
        }
        return color;
      }

      delegate:  Component{
        id: bmDelegate;

        BackgroundItem{
        height: root.height / 5;
        id: bgitem;
        width: parent.width
        onClicked: {

        previousId = genreId;
            previousName = window.genreName;
            genreId = model.id;
            window.genreName = model.name;
            viewSource = "CarModeStations.qml";
        }

        Rectangle{
            id: colourBox;
            color: genreView.getRandomColor();
            height: parent.height/1.3;
            width: Theme.itemSizeExtraSmall/3.6;
            anchors{
                left:parent.left;
                leftMargin: Theme.paddingMedium;
                verticalCenter:parent.verticalCenter
            }
        }

        Label{
        x: Theme.paddingMedium;
        anchors{
            left: colourBox.right;
            verticalCenter: parent.verticalCenter;
            leftMargin: Theme.paddingLarge
        }
        font.pixelSize: Theme.fontSizeExtraLarge;
        color: "White"
        text: name ? name : qsTr("No Name");
        wrapMode: Text.Wrap;
        width: parent.width - colourBox.width - Theme.paddingLarge;
        maximumLineCount: 2
        }
        }
      }

}
}
