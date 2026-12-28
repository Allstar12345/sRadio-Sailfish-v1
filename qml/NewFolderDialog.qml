/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0

Dialog {
    property string currentFolder
    canAccept: field.length > 0;
    id: newfolderDialog;
    allowedOrientations: decideOrientation();
    Rectangle{
        anchors.fill: parent;
        color:"Black";
        opacity: field.activeFocus?0.5:0;
        Behavior on opacity {FadeAnimation{}}
    }

    Column {
        width: parent.width;
        spacing:Theme.paddingSmall;
        id: column

        DialogHeader {title:qsTr("New folder")}

        TextField {
            color:activeFocus? "white": Theme.primaryColor;
            id: field;
            width: parent.width;
            placeholderText: qsTr("Enter new folder name here");
        }
    }

    onDone: {if (result == DialogResult.Accepted) {
      var bob =currentFolder.substring(8 , currentFolder.length);
      console.log(bob + "/" + field.text)
      qmlUtils.dirCheckOrCreateManual(bob + "/" + field.text);


        }
    }
}
