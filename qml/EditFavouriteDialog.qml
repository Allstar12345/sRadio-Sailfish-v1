import QtQuick 2.6
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0
import "shoutcastFavorites.js" as ShoutcastFavorites

 Dialog {
     property string titleContent
     property string urlContent
     property string imageContent
     property string itemID
     Component.onCompleted: {
         overideStackResize = true;
     }

     Component.onDestruction: {
         overideStackResize = false;
     }

     allowedOrientations: decideOrientation();

     Component {
       id: imagePickerPage
     ImagePickerPage {
         onSelectedContentPropertiesChanged: {
              imageContent = selectedContentProperties.filePath;
         }

     }
     }

     Flickable{
         anchors.fill: parent;
         contentHeight: column.height;
     Column {
        id: column;
        width: parent.width;
        spacing: Theme.paddingLarge

        DialogHeader {
            title:qsTr("Edit Favourite");
            defaultAcceptText: qsTr("Save")
        }

         Column {
             width: parent.width;
             spacing: Theme.paddingLarge;
             bottomPadding: Theme.paddingLarge * 3


         Image{

         Behavior on opacity {FadeAnimation{}}
         width: imageContent === "" ? undefined : parent.width/4
         height: imageContent === "" ? undefined : parent.width/4
         anchors{horizontalCenter: parent.horizontalCenter}
         opacity: 0.8;
         source: imageContent === "" ? "image://theme/icon-l-image" : imageContent
        }


         Row{
         anchors.horizontalCenter: parent.horizontalCenter
         Button{
             text: qsTr("Reset Image");
             visible: imageContent === ""? false : true;
             onClicked: {
                 imageContent = "";
             }
         }

         // Need this for button padding as Row padding property isn't working, god knows why
         Item{
             width: Theme.paddingMedium;
             height: 1
         }

         Button{
             text: qsTr("Change image");
             onClicked: {
                 pageStack.push(imagePickerPage);
             }
         }
         }

         }

         TextField{
             id: titleBox;
             text: titleContent;
             width:parent.width - Theme.paddingSmall
         }

         TextField{
             id: urlBox;
             text: urlContent;
             width: parent.width - Theme.paddingSmall
         }

 }
 }

 onDone: {
     if (result == DialogResult.Accepted) {
                   ShoutcastFavorites.openDB();
                   var itemsave = ShoutcastFavorites.readFavoriteItem(itemID);
                   itemsave.title = titleBox.text;
                   itemsave.url = urlBox.text;
                   itemsave.image = imageContent;
                   ShoutcastFavorites.updateFavourite(itemsave);
                   updateFavsPage();
                   Notices.show(qsTr("Favourite Updated"), Notice.Short, Notice.Center);
     }
 }
 }

