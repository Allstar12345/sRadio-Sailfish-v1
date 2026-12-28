/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "shoutcastStationHistory.js" as ShoutcastHistory

Page {
    id: favsPage
    property string searchString;
    property bool filtered:appSettings.getSystemSetting("filterHistoryEntries", "") === "" ? true : false
    property bool keepSearchFieldFocus:true
    allowedOrientations: decideOrientation();
    Component.onCompleted: {
        var timer = createTimer(favsPage, (400));timer.triggered.connect(function() {
            ShoutcastHistory.openDB();
            updateList();
        })}

    RemorsePopup {
        id: deleteAllHist;
        onTriggered: {
            qmlUtils.removeDir(StandardPaths.data + "/HistoryImages");
            ShoutcastHistory.dropTable();
            ShoutcastHistory.openDB();
            updateList();}
    }

    function updateList(){
        bmView.model = 0;
        if(filtered){
            ShoutcastHistory.readHistoryListFiltered(bmModel)
        }

        else{
            ShoutcastHistory.readHistoryList(bmModel);
        }

        bmView.model = bmModel;
        console.log(bmView.count);
        bmView.opacity = 1;
        info.opacity = 1;
        updateHistory();
    }

    function updateSearch(){
        ShoutcastHistory.search(bmModel);
    }

    Column {
        id: headerContainer
        width: favsPage.width
        PageHeader {title: qsTr("Station History")}

        SearchField {
         visible: bmModel.count>=8? true: ShoutcastHistory.searchcriteria.length>0? true: false
         id: searchField;
         width: parent.width;
         EnterKey.enabled:true;
         EnterKey.iconSource: "image://theme/icon-m-search";
         EnterKey.onClicked:{
             ShoutcastHistory.searchcriteria = text;
             updateSearch();
         }
         onTextChanged: {
             if(text===""){
                 updateList();
             }
         }
         //Just search when enter pressed since it keeps loosing focus everytime a key is pressed -_-
        }
    }

   InfoLabel{
       id: info;
       opacity:0;
       anchors.centerIn: parent;
       Behavior on opacity{FadeAnimation{}}
       visible:bmView.count>0? false : true
       text:  qsTr("No history")
    }

        SilicaGridView {
            id: bmView
            opacity: 0;
            Behavior on opacity {FadeAnimation{}}
            anchors.fill: parent;
            model: bmModel;
            cellHeight:largeScreen? compactMode? parent.width/3 : parent.width/4 : compactMode? parent.width/2 : parent.width/3;
            cellWidth:largeScreen? parent.width/3 : compactMode? parent.width/2 : parent.width/3
            delegate:  Item{
                id: bmDelegate;
                GridView.onRemove: RemoveAnimation {target: bmDelegate}
                GridItem {
                    function remove() {remorseAction(qsTr("History item deleted"), function() {
                        ShoutcastHistory.deletehistory(model.id);
                        qmlUtils.deleteFile(model.image);
                        remove(index);var timer = createTimer(favsPage, (200));
                        timer.triggered.connect(function() {updateList();}) })
                    }
                    property variant myData: model
                    id: bmItem;
                    width: bmView.cellWidth;
                    height: bmView.cellHeight
                    onClicked: {
                        deletePopup? bmItem.remove() : networkOnline?loadFromHome(model.title, model.url, model.image): Notices.show(qsTr("No internet connection"), 5000, Notice.Center);
                    }
                    property bool deletePopup

                    onPressAndHold: {
                        deletePopup = true;
                        var timer = createTimer(favsPage, (3000));timer.triggered.connect(function() {deletePopup=false;})
                    }

                     Rectangle{
                         anchors.fill: parent;
                         color:"Transparent";
                         visible: bmItem.deletePopup

                     Rectangle{
                        Behavior on opacity {FadeAnimation{}}
                        anchors.centerIn: parent;
                        height: image.height;
                        width: image.width;
                        color:Theme.highlightBackgroundColor
                        opacity: bmItem.deletePopup? 0.5:0;
                        id: bkgrect
                        }

                     Image{
                     anchors.centerIn: parent;
                     z:1;
                     scale: bmItem.deletePopup? 1 : 0.92;
                     Behavior on scale{ScaleAnimator{}}
                     source: "image://theme/icon-m-delete?" + (pressed? Theme.highlightColor: Theme.primaryColor)}
                     }

                    Image {
                        id: image;
                        opacity: bmItem.deletePopup? 0 : 0.15;
                        Behavior on opacity {FadeAnimation{}}
                        sourceSize.width: parent.width/1.1
                        sourceSize.height: parent.height/1.1;
                        width: sourceSize.width;
                        height: sourceSize.width
                        anchors {
                            centerIn:parent
                        }
                        asynchronous: true
                        onStatusChanged: if (image.status == Image.Error) {
                                             source = defaultPlaceholderImg;
                                         }
                        source: model.image? model.image : defaultPlaceholderImg + (pressed? Theme.highlightColor: Theme.primaryColor)
                    }
                    Label {
                        Behavior on opacity {FadeAnimation{}}
                        id: title;
                        horizontalAlignment: Text.AlignHCenter;
                        text:model.title? model.title: model.url;
                        wrapMode: Text.Wrap;
                        width: parent.width/1.25;
                        maximumLineCount: model.title?3:2
                        anchors{centerIn: parent}
                        truncationMode: TruncationMode.Elide;
                        opacity: bmItem.deletePopup? 0:1;
                        color: highlighted ? Theme.highlightColor : Theme.primaryColor
                    }
                }
              }

        ListModel {id: bmModel }
              currentIndex: -1 // otherwise currentItem will steal focus
              header:  Item {
                id: header
                width: headerContainer.width
                height: headerContainer.height
                Component.onCompleted: headerContainer.parent = header
            }

            PullDownMenu{
                visible: bmView.count>0 ? true:false

                MenuItem{
                    text:filtered? qsTr("Show Duplicates") : qsTr("Hide Duplicates");
                    onClicked: {
                        if(filtered){
                            filtered = false;
                            appSettings.saveSystemSetting("filterHistoryEntries", "false");
                            updateList();
                        }

                        else{
                            filtered = true;
                            appSettings.saveSystemSetting("filterHistoryEntries", "");
                            updateList();
                        }
                    }
                }

                MenuItem{
                   text:qsTr("Clear History");
                   onClicked: {
                       deleteAllHist.execute(qsTr("History cleared"));
                   }
               }

               MenuLabel{
                   visible: bmView.count >0? true : false;
                   text: bmView.count + " " +qsTr("Played Stations")
               }
           }
            VerticalScrollDecorator {}

        }
}
