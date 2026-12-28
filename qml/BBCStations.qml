import QtQuick 2.6
import "shoutcast.js" as Shoutcast
import "shoutcastFavorites.js" as ShoutcastFavorites
import ImageDownloader 1.0
import QtQuick.XmlListModel 2.0
import Sailfish.Silica 1.0
import "extraComponents"

Page {
    id: bbcPage
    TouchBlocker{
        z:10;
        anchors.fill: parent;
        enabled: false;
        id: blocker
    }

    onStatusChanged: {
          if(status === PageStatus.Activating) {
              var timer = createTimer(bbcPage, (400));
                  timer.triggered.connect(function() {
                  if(genreView.count>0) genreView.opacity = 1;
                  showBusy = false;
            })

          }
          else{
              showBusy = true;
              reload();
          }
      }
    property int retryAttempts;
    property bool schedOpen;
    property alias underOpacity: genreView.opacity;
    property bool schedPopupOpen;
    objectName: "StationsPage"
    property int currentItem: -1
    property bool canGoNext: currentItem < (bbcModel.count-1)
    property bool canGoPrevious: currentItem > 0
    property int navDirection: 0 // 0: none, -x: prev, +x: next
    Component.onDestruction: {
        updateFavs();
    }
    property bool showBusy: false
    QtObject {id: create; property Component com: null;function createComponent (qmlfile){com = Qt.createComponent(qmlfile);com.createObject(bbcPage)} }
    ImageDownloader{id: imgDownloader;}

    Component.onCompleted: {
        showBusy = true;
        ShoutcastFavorites.openDB();
    }


    function reload() {
        showBusy = true;
        bbcModel.reload();
    }


    function generateStation(){
      resetMetaData();
      var pickedRandomNumber = Math.ceil(Math.random() * bbcModel.count -1);;
      console.log(pickedRandomNumber);
      genreView.currentIndex = pickedRandomNumber;
      genreView.currentItem.forceTrigger();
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
        if(status == XmlListModel.Ready || XmlListModel.Error) genreView.opacity = 1; showBusy = false;}
    }

    BusyIndicator {
        id: busyThingy;
        opacity: running? 1 : 0;
        size: BusyIndicatorSize.Large
        Behavior on opacity {FadeAnimation{}}
        anchors.centerIn: parent
        running: schedOpen ? false : showBusy
    }

    SilicaGridView {
        id: genreView
        opacity: 0;
        Behavior on opacity {FadeAnimation{}}
        model: bbcModel
        anchors.fill: parent
        cellWidth: largeScreen? carMode? parent.width/2 : parent.width/3 : compactMode? carMode? parent.width : parent.width/2 : parent.width/3;
        cellHeight:  compactMode? cellWidth/2.5 : cellWidth/3.5
        PullDownMenu {
            MenuItem{
            text: qsTr("Random station")
            onClicked: {
                generateStation();
           }
            }

            MenuItem {
                text: qsTr("Refresh");
                onClicked: reload();
            }
        }

        header: Column {
            id: lvColumn;
            width: parent.width - 2*Theme.paddingMedium
            x: Theme.paddingMedium
            anchors.bottomMargin: Theme.paddingLarge
            spacing: Theme.paddingLarge

            PageHeader {
                id: pHeader
                title: qsTr("BBC Stations")
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        delegate: GridItem {
            id: delegate
            width: genreView.cellWidth;
            height: menuOpen? genreView.cellHeight + iteme.height : genreView.cellHeight
            menu: iteme
            openMenuOnPressAndHold: false
            function forceTrigger(){
                playI.clicked();
            }
            Image{
                BusyIndicator{
                    size: BusyIndicatorSize.Small;
                    running: image.status == Image.Loading;
                    anchors{
                        centerIn: image
                    }
                }

            id: image;
            opacity: 0;
            Behavior on opacity{FadeAnimator{}}
            fillMode: Image.PreserveAspectFit;
            onStatusChanged: if (image.status == Image.Ready) {
                                 opacity = 1;
                             }
             else if (image.status == Image.Error) {
                                 source = carMode? "images/radio.svg?":"Image://theme/icon-m-media-radio?"+ Theme.highlightColor;
                             }
            source: model.image? model.image : carMode? "images/radio.svg?" : "Image://theme/icon-m-media-radio?" + Theme.highlightColor;
            sourceSize.width: genreView.cellHeight / 1.5;
            sourceSize.height: genreView.cellHeight / 1.5;
            width: sourceSize.width;
            height: sourceSize.height;
            anchors{
                verticalCenter: parent.verticalCenter;
                left: parent.left;
                leftMargin: Theme.paddingSmall
            }
            }

            Label {
                id: nameLabel;
                maximumLineCount: 2
                anchors{
                    left: image.right;
                    leftMargin: Theme.paddingLarge
                }
                anchors.verticalCenter: parent.verticalCenter
                color: Theme.primaryColor
                textFormat: Text.StyledText
                wrapMode: Text.Wrap
                truncationMode: TruncationMode.Fade
                width: parent.width - image.width - Theme.paddingLarge * 1.2
                text: title ? title : qsTr("No Name")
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
                if(model.genre3) str += ", " + genre3
                if(model.genre4)str += ", " + genre4
                if(model.genre5)str += ", " + genre5
                return str
            }

onClicked: {
    openMenu();
}

ContextMenu{
    id: iteme;

SilicaControl{
    width:parent.width;
    height: subLabel.lineCount>1 || titleLabel.lineCount>1 ? Theme.itemSizeExtraLarge*2.2 : Theme.itemSizeExtraLarge*1.8

 BusyIndicator{
     size: BusyIndicatorSize.Small;
     running: infoIMG.status == Image.Loading;
     anchors{
         centerIn: infoIMG
     }
 }

 Image{
     id: infoIMG;
     opacity: 0;
     Behavior on opacity{FadeAnimation{}}
     fillMode: Image.PreserveAspectFit;
     onStatusChanged:if(infoIMG.status == Image.Ready) opacity=1;
     else if (infoIMG.status == Image.Error) {
       source = "Image://theme/icon-m-media-radio?"+Theme.highlightColor;
      }

     source: iteme._expanded? model.image? model.image : "Image://theme/icon-m-media-radio?" + Theme.highlightColor : "";
     sourceSize.width: parent.height/4;
     sourceSize.height: parent.height/4;
     width: sourceSize.width;
     height: sourceSize.height;
     anchors{
         top:parent.top;
         topMargin: Theme.paddingMedium;
         horizontalCenter: parent.horizontalCenter
     }
 }

 Label {
     id: titleLabel;
     width: parent.width/1.2;
     maximumLineCount: 2;
     wrapMode: Text.Wrap;
     anchors{
         top: infoIMG.bottom;
         horizontalCenter: parent.horizontalCenter;
         topMargin: Theme.paddingLarge
     }
     horizontalAlignment: Text.AlignHCenter;
     verticalAlignment: Text.AlignVCenter;
     font.pixelSize: Theme.fontSizeMedium;
     text: title ? title : qsTr("No Name");
     color: Theme.secondaryColor;
 }
 Label {
     id: subLabel;
     width: parent.width/1.2;
     maximumLineCount: 2;
     wrapMode: Text.Wrap;
     anchors{
         top: titleLabel.bottom;
         horizontalCenter: parent.horizontalCenter;
         topMargin: Theme.paddingLarge}
     horizontalAlignment: Text.AlignHCenter;
     verticalAlignment: Text.AlignVCenter;
     font.pixelSize: Theme.fontSizeSmall;
     text: comments + " - " + bitrate;
     color: Theme.secondaryColor;
 }
}

MenuItem{
    id: playI;
    text:qsTr("Play Station");
    onClicked:{
        iteme.closeOnActivation = true;
        loadFromCustomModel(title, url, model.image, comments, bitrate);
        genreName = comments;
    }
}

MenuItem {
    id: fav;
    property string urlForFav;
    property string imgPath;
    BusyIndicator{
        Behavior on opacity{FadeAnimation{}
        }
        id: miniBusy;
        size: BusyIndicatorSize.Small;
        anchors{
            right: parent.right;
            rightMargin: Theme.paddingLarge;
            verticalCenter: parent.verticalCenter
        }
    }


  text: qsTr("Add to favourites")
  onClicked: {
      iteme.closeOnActivation = false;
      miniBusy.running = true;
      miniBusy.opacity = 1;
      var extension = qmlUtils.getExtension(model.image);
      qmlUtils.dirCheckOrCreate(StandardPaths.data + "/FavImgs/");
      imgPath = StandardPaths.data + "/FavImgs/"+ title + Math.random(10000) + extension;
      var namee;
      if(model.image === ""){
          namee = ""
      }
      else{
      qmlUtils.dirCheckOrCreate(StandardPaths.data + "/FavImgs/");
      imgPath = StandardPaths.data + "/FavImgs/"+ namee+ Math.random(10000) + extension;
      imgDownloader.download(model.image, namee);}
      var favscreate = createTimer(window, 3000);
      favscreate.triggered.connect(function() {
          var itemnew = ShoutcastFavorites.defaultItem();
          itemnew.title = title;
          itemnew.url =  url;
          itemnew.image = namee;
          ShoutcastFavorites.createFavorite(itemnew);
          miniBusy.running = false;
          miniBusy.opacity = 0;
          Notices.show(qsTr("Added to favourites\n")+ title, 2000, Notice.Center);
      })

  }
}

MenuItem{
    text:qsTr("Schedule Recording");
    onClicked: {
        scheduledRecordingStationName = title;
        scheduledRecordingURL = url;
        Qt.createComponent("ScheduledRecordingPopup.qml").createObject(bbcPage, {fromCustomModel : true})
    }
 }
     }
        }
        VerticalScrollDecorator {}
        Label {
            id: noStationsLabel;
            anchors.fill: parent;
            horizontalAlignment: Text.AlignHCenter;
            verticalAlignment: Text.AlignVCenter;
            font.pixelSize: Theme.fontSizeLarge;
            visible: false;
            text: qsTr("No stations found");
            color: Theme.secondaryColor;
        }
    }
}
