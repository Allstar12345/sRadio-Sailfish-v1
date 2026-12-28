import QtQuick 2.6
import Sailfish.Silica 1.0
import "../shoutcastFavorites.js" as Favs
import "../shoutcastStationHistory.js" as History
import "../URLHistory.js" as URLHistory

 Dialog {
     orientation: decideOrientation()

     function reset(){
         appSettings.dropSettings();

         if(!favsSwitch.checked){
         Favs.openDB();
         Favs.dropTable();
         qmlUtils.removeDir(StandardPaths.data + "/HistoryImages")
         }

         if(!historySwitch.checked){
         History.openDB();
         History.dropTable();
         qmlUtils.removeDir(StandardPaths.data + "/FavImgs")
         }

         if(!manurlhist.checked){
         URLHistory.openDB();
         URLHistory.dropTable();
         }

         qmlUtils.restart();
     }

     Column {
         width: parent.width
         padding: Theme.paddingSmall

         DialogHeader {
             title: qsTr("Reset sRadio?");
             defaultAcceptText: qsTr("Reset")
         }

         TextSwitch{
         text: qsTr("Keep favourites")
         id: favsSwitch
         }

         TextSwitch{
         text: qsTr("Keep history")
         id: historySwitch
         }

         TextSwitch{
         text: qsTr("Keep custom URL history")
         id: manurlhist
         }
     }

     onDone: {if (result == DialogResult.Accepted) {
             reset();
         }
     }
 }
