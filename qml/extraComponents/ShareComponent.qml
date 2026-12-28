import Sailfish.Share 1.0
import QtQuick 2.6


ShareAction {
    property string toBeSharedPath
    Component.onCompleted:{
        shareAction.trigger();
    }
    id: shareAction
    mimeType: ""
    resources: [
             toBeSharedPath
         ]
 }
