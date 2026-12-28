import QtQuick 2.6
import Sailfish.Silica 1.0

 Dialog {
     Column {
         width: parent.width

         DialogHeader {
             title: qsTr("Clear History Artwork?");
             defaultAcceptText: qsTr("Clear")
         }

         Label{
             x: Theme.horizontalPageMargin;
             width: parent.width/1.1;
             truncationMode: TruncationMode.Elide;
             wrapMode: Text.Wrap;
             text: qsTr("Clear history artwork if you have duplicates which are taking up space")
         }
     }
     onDone: {
     if (result == DialogResult.Accepted) {

    if(qmlUtils.removeDir(StandardPaths.data + "/HistoryImages"));
    Notices.show(qsTr("History Artwork Cleared"), Notice.Short, Notice.Center);
         }
     }
 }
