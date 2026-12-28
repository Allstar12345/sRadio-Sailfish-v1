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
property bool showBusy
property bool canGoNext: currentItem < (stationsModel.count-1)
property bool canGoPrevious: currentItem > 0
property int navDirection: 0 // 0: none, -x: prev, +x: next
property var tuneinBase: ({})
property int currentItem: -1

Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}
color:"Black"

Component.onCompleted: {
    showBusy = true;
    reload();
    show();}


function show(){
    root.opacity = 1;
}

function hide(){
    root.opacity = 0;
}

Connections{
 target:carModeListLoader
 onGenreIdChanged: {
     showBusy = true;
     stationsModel.model.clear();
 }

onLoadingDone: {
    if(stationsModel.model.count === 0) {
        window.showErrorDialog(qsTr("SHOUTcast server returned no Stations"));
        console.log("SHOUTcast server returned no Stations");
    }
    else currentItem = window.findStation(window.stationId, stationsModel.model)
}
}


Connections {
    target: stationsModel

    onLoaded:{
        showBusy = false;
        currentItem = -1;
        tuneinBase = {}
            var b = stationsModel.keepObject[0]["base"]
            if(b)
                tuneinBase["base"] = b
            b = stationsModel.keepObject[0]["base-m3u"]
            if(b)
                tuneinBase["base-m3u"] = b
            b = stationsModel.keepObject[0]["base-xspf"]
            if(b)
                tuneinBase["base-xspf"] = b
            loadingDone();
            genreView.opacity=1;
    }


   onTimeout:{
       window.showErrorDialog(qsTr("SHOUTcast server did not respond"));
       console.log("SHOUTcast server did not respond");
   }

}
function reload() {
    showBusy = true;
    stationsModel.refresh();
}


JSONListModel {
    id: stationsModel
    source: window.getStationByGenreURI(genreId)
    query: "$..station"
    keepQuery: "$..tunein"
    orderField: "lc"
}


InfoLabel {
    id: noStationsLabel;
    anchors.fill: parent;
    horizontalAlignment: Text.AlignHCenter;
    verticalAlignment: Text.AlignVCenter;
    font.pixelSize: Theme.fontSizeLarge;
    visible: false;
    text: qsTr("No stations found");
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
    genreId = previousId;
    genreName = previousName;
    viewSource = hadKids? "CarModeSubGenre.qml" : "CarModeGenres.qml"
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
    text:window.genreName;
    id: secheader;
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

SilicaListView{
      anchors{
          bottom:parent.bottom;
          top: headerContainer.bottom;
          topMargin: Theme.paddingMedium
      }
      opacity: 0;
      width: parent.width;
      id: genreView
      Behavior on opacity {FadeAnimation{}}
      model: stationsModel.model
      delegate:  Component{
        id: bmDelegate;

        BackgroundItem{
        height: root.height / 5;
        id: bgitem;
        width: parent.width

        onClicked: {
            busyitem.running = true;
            window.loadStation(model.id, Shoutcast.createInfo(model), tuneinBase, true);
        }

        function getMetaString(model) {var mstr = "";if(model.lc)mstr += lc;
            var gstr = genreString(model)
            if(gstr.length > 0) {if(mstr.length > 0);mstr += ", ";mstr += gstr}
            if(model.mt) {if(mstr.length > 0);mstr += ", "; mstr += Shoutcast.getAudioType(model.mt);}
            if(model.br) {if(mstr.length > 0);mstr += "/"; mstr += model.br}
            return mstr
        }

        function genreString(model) {var str = "";if(model.genre)str += genre
            if(model.genre2)str += ", " + genre2
            if(model.genre3)str += ", " + genre3
            if(model.genre4)str += ", " + genre4
            if(model.genre5)str += ", " + genre5
            return str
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
            source: "../" + defaultPlaceholderImg
            opacity: busyitem.running ? 0 : 1
            Behavior on opacity {FadeAnimation{}}
        }
        BusyIndicator {
            id: busyitem;
            opacity: running? 1 : 0;
            size: BusyIndicatorSize.Medium
            Behavior on opacity {FadeAnimation{}}
            anchors.centerIn: image
            Connections{
               target: window;

               onStationChanged:{
                   busyitem.running = false;
               }

               onStationChangeFailed: {
                   busyitem.running = false;
               }
            }
        }


        Label{
        x: Theme.paddingMedium;
        anchors{
            left: image.right;
            verticalCenter: parent.verticalCenter;
            leftMargin: Theme.paddingMedium
        }
        font.pixelSize: Theme.fontSizeExtraLarge;
        text: name ? name : qsTr("No Name");
        color: "White"
        wrapMode: Text.Wrap;
        width: parent.width - image.width - Theme.paddingLarge;
        maximumLineCount: 2
        }
        }
      }
}
}
