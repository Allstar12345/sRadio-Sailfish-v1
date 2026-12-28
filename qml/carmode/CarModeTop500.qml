import QtQuick 2.6
import Sailfish.Silica 1.0
import QtQuick.XmlListModel 2.0
import "../shoutcast.js" as Shoutcast



Rectangle{
anchors.fill: parent;
z:11
opacity: 0
id: root;
color: "black"
property int currentItem: -1
property bool showBusy: false
property var tuneinBase: ({})
property bool canGoNext: currentItem < (top500Model.count-1)
property bool canGoPrevious: currentItem > 0
property int navDirection: 0 // 0: none, -x: prev, +x: next

onCanGoNextChanged: {
    window.canGoForward = canGoNext
}

onCanGoPreviousChanged: {
    window.canGoPrevious = canGoPrevious;
}


XmlListModel {
    id: top500Model
    query: "/stationlist/station"
    XmlRole { name: "name"; query: "string(@name)" }
    XmlRole { name: "mt"; query: "string(@mt)" }
    XmlRole { name: "id"; query: "@id/number()" }
    XmlRole { name: "br"; query: "@br/number()" }
    XmlRole { name: "genre"; query: "string(@genre)" }
    XmlRole { name: "ct"; query: "string(@ct)" }
    XmlRole { name: "lc"; query: "@lc/number()" }
    XmlRole { name: "logo"; query: "string(@logo)" }
    XmlRole { name: "genre2"; query: "string(@genre2)" }
    XmlRole { name: "genre3"; query: "string(@genre3)" }
    XmlRole { name: "genre4"; query: "string(@genre4)" }
    XmlRole { name: "genre5"; query: "string(@genre5)" }
    onStatusChanged: {
      //  console.log ("xml status changed ")
        if(status === XmlListModel.Ready) {if(top500Model.count === 0){
         showBusy = false;
         Notices.show(qsTr("SHOUTcast server returned no stations"), 4000, Notice.Center);}

        else {
                genreView.opacity = 1;
             showBusy = false;
             currentItem = window.findStation(window.stationId, top500Model);}
        }
    }
}

XmlListModel {
    id: tuneinModel
    query: "/stationlist/tunein"
    XmlRole{ name: "base"; query: "@base/string()" }
    XmlRole{ name: "base-m3u"; query: "@base-m3u/string()" }
    XmlRole{ name: "base-xspf"; query: "@base-xspf/string()" }
    onStatusChanged: {
        if (status !== XmlListModel.Ready)
            return
        tuneinBase = {}
        if(tuneinModel.count > 0) {
            var b = tuneinModel.get(0)["base"]
            if(b)
                tuneinBase["base"] = b
            b = tuneinModel.get(0)["base-m3u"]
            if(b)
                tuneinBase["base-m3u"] = b
            b = tuneinModel.get(0)["base-xspf"]
            if(b)
                tuneinBase["base-xspf"] = b
        }
    }
}

Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}

Component.onCompleted: {
    showBusy = true;
    reload();
    show();
}

function show(){
    root.opacity = 1;
}

function hide(){
    root.opacity = 0;
}

function reload() {
    genreView.opacity = 0;
    showBusy = true;
    currentItem = -1;
    window.loadTop500(function(xml) {
        //console.log(xml)
        top500Model.xml = xml;
        top500Model.reload();
        tuneinModel.xml = xml;
        tuneinModel.reload();
    }, function() {
        // timeout
        showBusy = false;
        Notices.show(qsTr("SHOUTcast server did not respond"), 4000, Notice.Center);
        console.log("SHOUTcast server did not respond");
    })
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
color: "Black";
width: parent.width;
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
    viewSource = "CarModeStationsPicker.qml";
}

Label{
    x: Theme.paddingMedium;
    anchors{
        centerIn:parent;
    }
color: "White"
font.pixelSize: Theme.fontSizeExtraLarge;
text:qsTr("Back")
}
}

SectionHeader{
    anchors{
        top: backBut.bottom;
    }
    text:qsTr("Top 500");
    id: secheader;}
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
      model: top500Model;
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
               target:window;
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
        color: "White"
        text: name ? name : qsTr("No Name");
        wrapMode: Text.Wrap;
        width: parent.width - image.width - Theme.paddingLarge;
        maximumLineCount: 2
        }
        }
      }

}
}

