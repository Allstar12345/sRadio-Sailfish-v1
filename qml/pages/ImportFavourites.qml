import QtQuick 2.6
import "../shoutcastFavorites.js" as ShoutcastFavorites
import QtQuick.XmlListModel 2.0
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0


Page {
    allowedOrientations: decideOrientation();
    id: importPage
    property bool fromFavsPage
    property string importSource
    property bool showBusy
    property int currentSaveIndex
    Component.onDestruction: {
        updateFavsPage();
        updateFavs();
    }
    Component.onCompleted: {
    ShoutcastFavorites.openDB();
    if(fromFavsPage === true){
    var timer = createTimer(page, (500)); timer.triggered.connect(function() {
        pageStack.push(filePickerPage);
    })
    }
    }

    function popImport(){
        var timer = createTimer(page, (300)); timer.triggered.connect(function() {
            pageStack.pop();
        })}


    Component {
                     id: filePickerPage
                     FilePickerPage {
                         nameFilters: [ '*.xml' ]
                         // Do this to prevent blank screen if user cancels picker
                         onStatusChanged: {
                             if(status == PageStatus.Inactive) if(importPage.visible) if(model.count === 0) importPage.popImport();
                         }
                         onSelectedContentPropertiesChanged: {
                             importSource = selectedContentProperties.filePath;
                         }
                     }
                 }

    function reload() {
        showBusy = true;
        model.reload();
    }

    function importAll(){
        view.opacity = 0.1;
        showBusy = true;
        next();
    }

    function next(){
        if(currentSaveIndex === model.count){
            showBusy = false;
            view.opacity = 1;
            console.log("Should have looped successfully.. " + currentSaveIndex + " -- " + model.count);
            Notices.show(qsTr("Favourites imported sucessfully"), 5000, Notice.Center);
            updateFavsPage();
        }
        else{
            var name = model.get(currentSaveIndex).name;
            var url = model.get(currentSaveIndex).url;
            var itemnew = ShoutcastFavorites.defaultItem();
            itemnew.image = "";
            itemnew.title = name;
            itemnew.url = url;
            ShoutcastFavorites.createFavorite(itemnew);
            currentSaveIndex++;
            next();
        }

    }

    XmlListModel{
    id: model
    query: "/model/item"
    source: importSource
    XmlRole { name: "name"; query: "name/string()" }
    XmlRole { name: "url"; query: "url/string()"}
    onStatusChanged: {if(status == XmlListModel.Ready || XmlListModel.Error)
      if(model.count > 0){
        showBusy = false;
        hint.opacity = 1;
        hint.start();
        hintLabel.opacity = 1;
        hintTimer.start();
        hintBackground.opacity = 1;
    }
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

    Timer{
    id: hintTimer;
    interval: 3000
    onTriggered: {
        hint.stop();
        hint.opacity = 0;
        hintLabel.opacity = 0;
        hintBackground.opacity = 0;
        view.opacity = 1;
    }
    }

    Rectangle{
    anchors.fill: parent;
    color:"Black"
    opacity: 0
    id: hintBackground
    z: 5
    Behavior on opacity {FadeAnimation{}}

    TouchInteractionHint {
        z:6;
        id: hint;
        opacity: 0;
        Behavior on opacity {FadeAnimation{}}
        loops: Animation.Infinite;
        interactionMode: TouchInteraction.Pull;
        direction: TouchInteraction.Down;
    }

    InteractionHintLabel{
    z: 6
    y: Theme.paddingLarge;
    opacity: 0
    Behavior on opacity {FadeAnimation{}}
    id: hintLabel;
    text:qsTr("Pull down to import all")
    }
    }




    SilicaListView {
        id: view
        opacity: 0;
        Behavior on opacity {FadeAnimation{}}
        model: model
        anchors.fill: parent


        PullDownMenu {
            MenuItem {
                text: qsTr("Import all");
            onClicked: {
                importAll();
            }
            }
        }

        header: Column {
            id: lvColumn;
            width: parent.width - 2 * Theme.paddingMedium
            x: Theme.paddingMedium
            anchors.bottomMargin: Theme.paddingLarge
            spacing: Theme.paddingLarge
            PageHeader {
                id: pHeader
                title: qsTr("Import favourites")
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }

        delegate: ListItem {
            height: Theme.itemSizeLarge
            id: delegate
            opacity: enabled ? 1 : 0.6
            Behavior on opacity {FadeAnimation{}}

            Icon{id: icon;
                source: "image://theme/icon-m-favorite";
                anchors{
                    verticalCenter: parent.verticalCenter;
                    left:parent.left;
                    leftMargin: Theme.paddingMedium
                }
            }

            Label {
                id: nameLabel;
                maximumLineCount: 1
                anchors{
                    left:icon.right;
                    leftMargin: Theme.paddingLarge;
                    verticalCenter: parent.verticalCenter
                }
                wrapMode: Text.Wrap
                truncationMode: TruncationMode.Fade
                width: parent.width
                text: name ? name : qsTr("No Name")
            }
            onClicked: {
                // import single
                // disable afterwards to prevent multiple entries
                var itemnew = ShoutcastFavorites.defaultItem();
                itemnew.image = "";
                itemnew.title = name;
                itemnew.url = url;
                ShoutcastFavorites.createFavorite(itemnew);
                Notices.show(qsTr("Added to favourites:\n") + name, 2000, Notice.Center);
                delegate.enabled = false;
            }

        }
    }
}
