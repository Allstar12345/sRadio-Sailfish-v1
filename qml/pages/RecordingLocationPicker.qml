/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
SPDX-FileCopyrightText: 2013-2016, 2018-2019 Kari Pihkala
SPDX-FileCopyrightText: 2016 Malte Veerman
SPDX-FileCopyrightText: 2019-2021 Mirian Margiani
*/

import QtQuick 2.6
import Sailfish.Silica 1.0
import Qt.labs.folderlistmodel 2.1


Page {
    id: page
    property string globalHeader: "Choose Location"
    property string currentFolder
    property var drives
    property bool drivesComboOpen
    signal resetStorageCombo

    ListModel{id: drivesModel}

    Component.onCompleted:
    {var timer = createTimer(page, (600)); timer.triggered.connect(function() {
       flickable1.opacity=1;
       var drives = qmlUtils.externalDrives();
        for (var d in drives) {
            drivesModel.append({"driveName": drives[d].title,"drivePath": drives[d].path,})
        }
    })
    }

    FolderListModel {
           id: folderModel
           rootFolder: StandardPaths.home
           folder: appSettings.getSystemSetting("recordingLocation", StandardPaths.music + "/Recordings")
           showFiles: false
           showDotAndDotDot: true
           showOnlyReadable: true
       }

    allowedOrientations: decideOrientation();

    Label{
        color: Theme.primaryColor;
        anchors.centerIn: parent;
        Behavior on opacity {FadeAnimation{}}
        text: qsTr("Pull down to select folder");
        visible: folderModel.count <= 2 ? true : false
        opacity: drivesComboOpen ? 0 : 1
    }


    SilicaListView {
        id: flickable1;
        opacity: 0;
        Behavior on opacity {FadeAnimation{}}
        anchors.fill: parent

            header: Column {
                id: lvColumn;
                width: parent.width - 2 * Theme.paddingMedium
                x: Theme.paddingMedium
                anchors.bottomMargin: Theme.paddingLarge
                spacing: Theme.paddingLarge

                PageHeader {
                    id: header;
                    anchors.horizontalCenter: parent.horizontalCenter;
                    title: qsTr(globalHeader)
                }

                ComboBox{

                Connections{
                    target: page;
                    onResetStorageCombo:{
                        storageCombo.currentIndex = 0;
                    }
                }
                id: storageCombo
                label: qsTr("Storage device:");
                visible: drivesModel.count > 0 ? true : false
                on_MenuOpenChanged:{
                    drivesComboOpen = _menuOpen;
                }

                menu: ContextMenu{
                   id: panel

                   MenuItem{
                       text:qsTr("Device");
                       onClicked: {
                           folderModel.folder = StandardPaths.home;
                       }
                   }

                   Repeater {
                         model: drivesModel
                         delegate: MenuItem {
                         text: qsTr(driveName)
                         onClicked: {
                            folderModel.folder = drivePath;
                         }
                         }
                   }
                }
                }

                SectionHeader{
                    visible: drivesModel.count > 0 ? true : false
                    text: qsTr("Folders:")
                }
        }

        populate: Transition {NumberAnimation { property: "opacity"; from: 0; to: 1.0; duration: 300 }}
        add: Transition {NumberAnimation { property: "opacity"; from: 0; to: 1.0; duration: 300 }}
        displaced: Transition {NumberAnimation { properties: "x,y"; duration: 300; easing.type: Easing.OutBounce }}

        PullDownMenu {
            MenuItem{
                text:qsTr("Reset location");
                onClicked: {
                    appSettings.saveSystemSetting("recordingLocation", StandardPaths.music+ "/Recordings");
                    resetStorageCombo();
                    folderModel.folder = StandardPaths.music + "/Recordings";
                    Notices.show(qsTr("Recordings location reset"), 2000, Notice.Center);}
            }

            // Doesn't work properly yet, as this file system from FolderListModel is stupid af
            //MenuItem{text:qsTr("New folder"); onClicked:{pageStack.push(Qt.resolvedUrl("../NewFolderDialog.qml"), {currentFolder: currentFolder}); }}

            MenuItem {
                     text: qsTr("Use this folder")
                     property string new1
                     onClicked:{
                         new1= folderModel.folder + "/Recordings";
                         var bob =  new1.substring(7, new1.length);
                         appSettings.saveSystemSetting("recordingLocation", bob);
                         console.log(appSettings.getSystemSetting("recordingLocation", StandardPaths.music + "/Recordings"));
                         pageStack.pop();
                     }
                        }

                    }
        Component {
          id: delegatee

          ListItem {
              Component.onCompleted: {}
              highlighted: title.text === ".."? true : false
              height: title.text === "." ? 0 : Theme.itemSizeSmall
              visible: title.text === "." ? false : true
              property variant myData: model
              id: item
              onClicked: {
                  if (folderModel.isFolder(index)) {
                      if(folderModel.get(index, "fileName") === ".."){
                          globalHeader = "Choose Folder";
                      }
                      else{
                          globalHeader = folderModel.get(index, "fileName");
                      }
                      page.currentFolder = folderModel.get(index, "fileURL");
                      folderModel.folder = folderModel.get(index, "fileURL");
              }

              }
              Label {
                  id: title
                  text: fileName
                  width: parent.width-30;
                  anchors{
                      left: parent.left;
                      leftMargin: Theme.paddingLarge
                  }
                  truncationMode: TruncationMode.Fade
                  color: Theme.primaryColor
                  anchors.verticalCenter: parent.verticalCenter
                  x: Theme.horizontalPageMargin
              }

          }
        }

        model: folderModel
        delegate: delegatee

    }

}
