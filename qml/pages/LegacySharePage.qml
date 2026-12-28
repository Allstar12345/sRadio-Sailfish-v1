import Sailfish.Silica 1.0
import Sailfish.TransferEngine 1.0
import QtQuick 2.6
// This is for pre SFOS 4.2 which uses the new Sailfish Share API
Page {
    id: page
    property string shareName
    property string shareURL
    allowedOrientations: Orientation.All
    ShareMethodList {
           anchors.fill: parent
           header: PageHeader {
               title: "Share"
           }
           content: {
               "name": shareName,
               "data": shareURL,
               "type": "audio/mpeg",
               "icon": ""
           }
           filter: type

       }
}
