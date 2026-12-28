/**
Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import "URLHistory.js" as URLHistory

Dialog {
    canAccept: urlField.length>0;
    id: urlDialog;
    allowedOrientations: decideOrientation();

    function updateList(){
        bmView.model = 0;
        URLHistory.readHistoryList(bmModel);
        bmView.model = bmModel;
    }

    Rectangle{
        anchors.fill: parent;
        color: "Black";
        opacity: urlField.activeFocus? 0.5 : 0;
        Behavior on opacity {FadeAnimation{}}
    }

    Column {
        width: parent.width;
        spacing:Theme.paddingSmall;
        id: column

        DialogHeader {
            title:qsTr("Stream URL")
        }
        TextField {
            color: activeFocus? "white": Theme.primaryColor;
            id: urlField;
            width: parent.width;
            placeholderText: qsTr("Please use direct URL to the stream");
            inputMethodHints: Qt.ImhUrlCharactersOnly;
            text: appSettings.getSystemSetting("lastManualURL", "")
        }

        SectionHeader{
            opacity: urlField.activeFocus? 0.6 : 1;
            visible: bmModel.count>0? true : false;
            id: headerr;
            text: qsTr("History");
        }
    }

     SilicaListView {
         anchors{
             top: column.bottom;
             topMargin: Theme.paddingSmall;
             bottom: parent.bottom;
         }

         Component.onCompleted: {
             URLHistory.openDB();
             updateList();
         }

         id: bmView;
         width: parent.width;
         model: bmModel;
         delegate: bmDelegate;

     ListModel {id: bmModel;}

     }

   Component {
       id: bmDelegate
       ListItem {
           id: bmItem;
           menu: longPressMenu;
           opacity: urlField.activeFocus? 0.6 : 1

           function remove() {
               remorseAction(qsTr("Item Deleted"), function() {
                   URLHistory.deleteHistory(model.id);
                   remove(index);
                   var timer = createTimer(urlDialog, (200));timer.triggered.connect(function() {updateList();})
               })
           }

           onClicked: {
               loadFromHome("", model.url, "");
               urlDialog.accept();
           }

           Component {
                      id: longPressMenu
                      ContextMenu {
                          MenuItem {
                              text: qsTr("Copy to input");
                              onClicked: {
                                  urlField.text = model.url;
                              }
                          }

                          MenuItem{
                              text:qsTr("Delete");
                              onClicked: {
                                  bmItem.remove();
                              }
                          }
                      }
          }


          Label {
              id: urll;
              text: model.url;
              width: parent.width/1.2;
              anchors{
                  left: parent.left;
                  leftMargin: Theme.paddingLarge
                  verticalCenter: parent.verticalCenter
              }
              truncationMode: TruncationMode.Fade;
              color: highlighted ? Theme.highlightColor : Theme.primaryColor;
              x: Theme.horizontalPageMargin;
          }
       }
     }

   function loadURL(){
       var itemnew = URLHistory.defaultItem();
       itemnew.url =  urlField.text;
       URLHistory.createHistory(itemnew);
       appSettings.saveSystemSetting("lastManualURL", urlField.text);
       loadFromHome("", urlField.text, "");
   }

    onDone: {
        if (result == DialogResult.Accepted) {

            // Add http:// if http or https is not included in URL

            var reg = RegExp(/http:/);
            var regs = RegExp(/https:/);

            if(urlField.text.match(reg)){
                loadURL();
            }
            else if(urlField.text.match(regs)){
                console.log( "contains " + regs); loadURL();
            }

            else{
                var bob = urlField.text;
                urlField.text= "http://" + bob; loadURL();
            }
        }

    }
}
