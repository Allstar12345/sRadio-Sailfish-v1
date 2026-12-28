import QtQuick 2.6
import "../shoutcastFavorites.js" as ShoutcastFavorites
import QtQuick.XmlListModel 2.0
import Sailfish.Silica 1.0

Page {
    allowedOrientations: decideOrientation();
    Component.onCompleted: {
        ShoutcastFavorites.openDB();
        updateList();
    }
    property int currentSaveIndex
    property string backupName: StandardPaths.documents + "/" + "sRadio-favourites-backup-" + Qt.formatDateTime(new Date(), "dd-MM-yy") + "-" + Qt.formatDateTime(new Date(), "hh-mm") + ".xml"
    property string backupSmallName: "sRadio-favourites-backup-" + Qt.formatDateTime(new Date(), "dd-MM-yy") + "-" + Qt.formatDateTime(new Date(), "hh-mm") + ".xml"
    id: importPage
    property bool showBusy

    function updateList()
    {
       ShoutcastFavorites.readFavoriteList(bmModel);
    }

    function backup(){
        showBusy = true;
        next();
    }

    function next(){
        if(currentSaveIndex === bmModel.count){
            console.log("Should have looped successfully.. " + currentSaveIndex + " -- " + bmModel.count);
            qmlUtils.backupComplete(backupName);
        }
        else{
            var name = bmModel.get(currentSaveIndex).title;
            var url = bmModel.get(currentSaveIndex).url
            qmlUtils.backupFavourites(name, url, backupName); currentSaveIndex++; next();

        }
    }

    ListModel {id: bmModel;}

    Connections{
        target: qmlUtils;
        onBackupCompleted:{
        showBusy = false;
        locationLabel.opacity = 1;
        button.enabled = false;
        button.opacity = 0;
        }
    }

    QtObject {id: create; property Component com: null; function createComponent (qmlfile){com = Qt.createComponent(qmlfile); com.createObject(importPage)} }


    BusyIndicator {
        id: busyThingy;
        opacity: running? 1:0;
        size: BusyIndicatorSize.Large
        Behavior on opacity {FadeAnimation{}}
        anchors {
            bottom: button.top;
            bottomMargin: Theme.paddingLarge
        }
        running: showBusy
    }

    Column {
        id: headerContainer
        PageHeader {
            title: qsTr("Backup favourites")
        }
    }
     InfoLabel {
         opacity: 0;
         id:locationLabel
         Behavior on opacity {FadeAnimation{}}
         anchors{
             centerIn: parent;
         }
         text: qsTr("Backup saved to Documents folder: " + backupSmallName)

    }
    Button{
    id: button
    anchors.centerIn: parent;
    Behavior on opacity {FadeAnimation{}}
    enabled: bmModel.count <1 ? false : true
    text: qsTr("Backup (" + bmModel.count+ ")" + " favourites");
    onClicked: {
        backup();
    }
    }
}
