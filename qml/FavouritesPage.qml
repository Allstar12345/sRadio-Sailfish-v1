/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "shoutcastFavorites.js" as ShoutcastFavorites

Page {
    id: favsPage
    property string searchString
    property bool keepSearchFieldFocus: true
    allowedOrientations: decideOrientation();

    // DO NOT add updateFavs() signal to this pages connections !!! causes weird loop & crash...

    Connections{
        target: window;
        onUpdateFavsPage:{
            updateList();
        }
    }

    Component.onCompleted: {var timer = createTimer(favsPage, (400)); timer.triggered.connect(function() {
        ShoutcastFavorites.openDB();
        updateList();
    })
    }

    RemorsePopup {
        id: deleteAllFavs;
        onTriggered: {
            qmlUtils.removeDir(StandardPaths.data + "/FavImgs");
            ShoutcastFavorites.dropTable();
            ShoutcastFavorites.openDB();
            updateList();
        }
    }

    function updateList()
    {
        bmView.model = 0;
        ShoutcastFavorites.readFavoriteList(bmModel);
        bmView.model = bmModel;
        console.log(bmView.count);
        bmView.opacity = 1;
        info.opacity = 1;
        updateFavs();
    }

    function updateSearch(){
        ShoutcastFavorites.search(bmModel);
    }

    Column {
        id: headerContainer
        width: favsPage.width

        PageHeader {
            title: qsTr("Favourite Stations")
        }

        SearchField {
         visible: bmModel.count >= 8 ? true : ShoutcastFavorites.searchcriteria.length > 0? true : false
         id: searchField;
         width: parent.width;
         EnterKey.enabled:true;
         EnterKey.iconSource: "image://theme/icon-m-search";
         EnterKey.onClicked:{
             ShoutcastFavorites.searchcriteria = text;
             updateSearch();
         }
         onTextChanged: {
             if(text === ""){
                 updateList();
             }
         }
         //Just search when enter pressed since it keeps loosing focus everytime a key is pressed -_-
        }
    }
   InfoLabel{
       id: info;
       opacity: 0;
       anchors.centerIn: parent;
       Behavior on opacity{FadeAnimation{}}
       visible: bmView.count > 0 ? false : true
       text:  qsTr("No favourites")
    }

        SilicaGridView {
            id: bmView
            opacity: 0;
            Behavior on opacity {FadeAnimation{}}
            anchors.fill: parent;
            model: bmModel;
            cellHeight: largeScreen ? compactMode ? parent.width/3 : parent.width/4 : compactMode ? parent.width/2 : parent.width/3;
            cellWidth: largeScreen ? parent.width/3 : compactMode? parent.width/2 : parent.width/3;
            delegate:  Item{
              id: bmDelegate;
               GridView.onRemove: RemoveAnimation {target: bmDelegate}

               GridItem {
                    // remove(index) before updateList() for fade out transition
                    function remove() {remorseAction(qsTr("Favourite deleted"), function() {
                        ShoutcastFavorites.deleteFavorite(model.id);
                        remove(index);var timer = createTimer(favsPage, (200));
                        timer.triggered.connect(function() {
                            updateList();}
                        )}
                    )
                    }
                    property variant myData: model
                    id: bmItem;
                    width: bmView.cellWidth;
                    height: bmView.cellHeight

                    onClicked: {
                    if(!deletePopup) if(networkOnline){
                            loadFromHome(model.title, model.url, model.image);
                        }
                     else{
                            Notices.show(qsTr("No internet connection"), 5000, Notice.Center);
                        }
                    }
                    property bool deletePopup
                    onPressAndHold: {
                        deletePopup = true;
                        var timer = createTimer(favsPage, (3000));timer.triggered.connect(function() {
                            deletePopup = false;
                            ;})}

                    Rectangle{
                        anchors.fill: parent;
                        color: "Transparent";
                        visible: bmItem.deletePopup

                        Rectangle{
                        Behavior on opacity {FadeAnimation{}}
                        anchors.centerIn: parent;
                        height: image.height;
                        width: image.width;
                        color: Theme.highlightBackgroundColor
                        opacity: bmItem.deletePopup? 0.5:0;
                        }

                     Rectangle{
                     id: deleteBox;

                     MouseArea{
                         id: deleteMouse;
                         anchors.fill: parent;
                         z:5;
                         onClicked: {
                             bmItem.remove();
                         }
                     }
                     anchors.top: parent.top;
                     width: parent.width;
                     height: parent.height/2;
                     color: Qt.darker(Theme.highlightBackgroundColor, 1.2)

                     Image{
                         scale: bmItem.deletePopup? deleteMouse.containsPress? 0.95 : 1 : 0.92 ;
                         anchors.centerIn: parent;
                         z: 1;
                         Behavior on scale{ScaleAnimator{}}
                         source: "image://theme/icon-m-delete?" + (pressed? Theme.highlightColor: Theme.primaryColor)
                     }

                     Rectangle{
                         anchors.bottom: parent.bottom;
                         color:"white";
                         width:parent.width;
                         height:0.8;
                     }
                     }

                     Rectangle{
                     id: editBox
                     MouseArea{
                         id: editMouse;
                         anchors.fill: parent;
                         z:5;
                         onClicked: {
                             pageStack.push(Qt.createComponent("EditFavouriteDialog.qml").createObject(null, {"itemID": model.id, "titleContent" : model.title, "urlContent": model.url, "imageContent" : model.image}));
                             bmItem.deletePopup = false;
                     }
                     }

                     anchors.bottom: parent.bottom;
                     width: parent.width;
                     height: parent.height/2;
                     color: Qt.darker(Theme.highlightBackgroundColor, 1.2)

                     Image{
                         scale: bmItem.deletePopup? editMouse.containsPress? 0.95 : 1 : 0.92 ;
                         anchors.centerIn: parent;
                         z:1;
                         Behavior on scale{ScaleAnimator{}}
                         source: "image://theme/icon-m-edit?" + (pressed? Theme.highlightColor: Theme.primaryColor)
                     }
                     }
                     }
                    Image {
                        id: image;
                        opacity: bmItem.deletePopup? 0 : 0.20;
                        Behavior on opacity {FadeAnimation{}}
                        sourceSize.width: parent.width/1.1
                        sourceSize.height: parent.height/1.1
                        width: sourceSize.width
                        height: sourceSize.height
                        anchors {
                            centerIn: parent
                        }
                        asynchronous: true
                        onStatusChanged: if (image.status == Image.Error) {
                                             source = defaultPlaceholderImg;
                                         }
                        source: model.image? model.image : defaultPlaceholderImg + (pressed? Theme.highlightColor : Theme.primaryColor)
                    }
                    Label {
                        Behavior on opacity {FadeAnimation{}}
                        id: title;
                        horizontalAlignment: Text.AlignHCenter;
                        text: model.title;
                        wrapMode: Text.Wrap;
                        width: parent.width/1.25;
                        maximumLineCount: 3
                        anchors{
                            centerIn: parent
                        }
                        truncationMode: TruncationMode.Elide;
                        opacity: bmItem.deletePopup? 0 : 1;
                        color: highlighted ? Theme.highlightColor : Theme.primaryColor
                    }
                }
              }

        ListModel {id: bmModel;}
                currentIndex: -1 // otherwise currentItem will steal focus
                header:  Item {
                id: header
                width: headerContainer.width
                height: headerContainer.height
                Component.onCompleted: headerContainer.parent = header
            }

            PullDownMenu{
                // disable pulldown menu while searching to avoid weird bug reported by flyboy
                enabled: searchField.text.length > 0 ? false : true


               MenuItem{
               text: bmView.count > 0 ? qsTr("Backup & import") : qsTr("Import favourites");
               onClicked: {
                 if(bmView.count > 0){
                     pageStack.push(Qt.resolvedUrl("pages/BackupAndRestoreFavourites.qml"))
                 }
                 else{
                     pageStack.push(Qt.createComponent("pages/ImportFavourites.qml").createObject(null, {"fromFavsPage": true}));
                 }
               }
               }


               MenuItem{
                   visible:  bmView.count > 1 ? true : false
                   text: qsTr("Delete all favourites")
                   onClicked: {
                       deleteAllFavs.execute(qsTr("Deleted all favourites"));
                   }
               }
               MenuLabel{
                   visible: bmView.count > 1 ? true : false;
                   text: bmView.count + " "+ qsTr("Favourite stations")
               }
           }
            VerticalScrollDecorator {}

        }
}
