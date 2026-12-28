/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import Qt.labs.folderlistmodel 2.1

Page {
    id: recPage;
    allowedOrientations: decideOrientation();



    RemorsePopup {
        id: deleteAllRec;
        onTriggered: {qmlUtils.removeDir(appSettings.getSystemSetting("recordingLocation", StandardPaths.music+ "/Recordings"))}
    }
    FolderListModel {
        id: folderModel
        folder: appSettings.getSystemSetting("recordingLocation", StandardPaths.music+ "/Recordings")
        nameFilters: ["*.mp3"]
        showDirs: false
        showOnlyReadable: true
        showFiles: true
        sortField: FolderListModel.Type
        onCountChanged: {bmView.opacity=1; }
    }

    Column {
        id: headerContainer;
        width: recPage.width;
        PageHeader {title: qsTr("Recordings")}
    }


   InfoLabel{
       id: info;
       opacity: bmView.count>0?0:1;
       anchors.centerIn: parent;
       Behavior on opacity{FadeAnimation{}}
       visible:bmView.count>0? false : true;
       text:qsTr("No recordings");}




   SilicaGridView {
            id: bmView
            opacity: 0; Behavior on opacity {FadeAnimation{}}
            anchors.fill: parent;
            model: folderModel;
            cellHeight: largeScreen? compactMode? parent.width/3 : parent.width/4 : compactMode? parent.width/2: parent.width/3 ; cellWidth:largeScreen? parent.width/3: compactMode?parent.width/2: parent.width/3


            delegate:  Item{
                        id: bmDelegate;
                         GridView.onRemove: RemoveAnimation {target: bmDelegate}

                         GridItem {
                              // remove(index) before updateList() for fade out transition
                              function remove() {
                                  remorseAction(qsTr("Recording Deleted"), function() {remove(index);
                                      var timer = createTimer(recPage, (200));
                                      timer.triggered.connect(function() {
                                          a = folderModel.get(index, "fileURL");
                                          qmlUtils.deleteFile(a.substring(7,a.length));});
                                  })
                              }
                              property variant myData: model
                              property string a
                              id: bmItem;
                              width: bmView.cellWidth;
                              height: bmView.cellHeight

                              onClicked: {
                                   audio.killPlayback();
                                   var bob = folderModel.get(index, "fileURL");
                                   pageStack.push(Qt.resolvedUrl("pages/RecordingsPlayer.qml"),{recordingURL: bob, recordingName : fileName});
                              }
                              property bool deletePopup
                              onPressAndHold: {
                                  deletePopup=true;
                                  var timer = createTimer(recPage, (3000));timer.triggered.connect(function() {
                                      deletePopup = false;
                                  })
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
                                   z:1;
                                   Behavior on scale{ScaleAnimator{}}
                                   source: "image://theme/icon-m-delete?" + (pressed? Theme.highlightColor: Theme.primaryColor)
                               }

                               Rectangle{
                                   anchors.bottom: parent.bottom;
                                   color: "white";
                                   width: parent.width;
                                   height: 0.8
                               }
                               }

                               Rectangle{
                               id: shareBox

                               MouseArea{
                                   id: shareMouse;
                                   anchors.fill: parent;
                                   z:5;
                                   onClicked: {
                                       // Sailfish Share for 4.2 and higher, old method for 4.0/4.1 compatability
                                       if(qmlUtils.getOSVersion() >= "4.2"){
                                       var component = Qt.createComponent("extraComponents/ShareComponent.qml");
                                       component.createObject(recPage, {toBeSharedPath : folderModel.get(index, "fileURL") , mimeType: "audio/mpeg"});
                               }

                                       else{
                                       pageStack.push(Qt.resolvedUrl("pages/LegacySharePage.qml"), {shareName: fileName, shareURL: folderModel.get(index, "fileURL")});
                                      }
                                   }
                               }

                               anchors.bottom: parent.bottom;
                               width: parent.width;
                               height: parent.height/2;
                               color: Qt.darker(Theme.highlightBackgroundColor, 1.2)
                               Image{
                                   scale: bmItem.deletePopup? shareMouse.containsPress? 0.95 : 1 : 0.92 ;
                                   anchors.centerIn: parent;
                                   z:1;
                                   Behavior on scale{ScaleAnimator{}}
                                   source: "image://theme/icon-m-share?" + (pressed? Theme.highlightColor: Theme.primaryColor)
                               }

                               }
                               }
                              Image {
                                  id: image;
                                  opacity: bmItem.deletePopup? 0 : 0.15;
                                  Behavior on opacity {FadeAnimation{}}
                                  sourceSize.width: parent.width/1.1
                                  sourceSize.height: parent.height/1.1
                                  width: sourceSize.width;
                                  height: sourceSize.height;
                                  anchors {
                                      centerIn:parent
                                  }
                                  asynchronous: true
                                  source: defaultPlaceholderImg
                              }
                              Label {
                                  Behavior on opacity {FadeAnimation{}}
                                  id: title;
                                  horizontalAlignment: Text.AlignHCenter;
                                  text: fileName;
                                  wrapMode: Text.Wrap;
                                  width: parent.width/1.25;
                                  maximumLineCount: 4
                                  anchors{centerIn: parent}
                                  truncationMode: TruncationMode.Elide;
                                  opacity: bmItem.deletePopup? 0:1;
                                  color: highlighted ? Theme.highlightColor : Theme.primaryColor
                              }
                          }
                        }
                currentIndex: -1 // otherwise currentItem will steal focus
                header:  Item {
                id: header
                width: headerContainer.width
                height: headerContainer.height
                Component.onCompleted: headerContainer.parent = header
            }

           PullDownMenu{
                visible: bmView.count>0 ?true:false
               MenuItem{
                   text:qsTr("Delete All Recordings")
                   onClicked: {deleteAllRec.execute(qsTr("Deleted all recordings"))}
               }
               MenuLabel{
                   visible: bmView.count>0?true:false;
                   text:bmView.count + " " + qsTr("Recordings")}
           }
            VerticalScrollDecorator {}
        }
}
