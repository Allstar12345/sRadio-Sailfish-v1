import QtQuick 2.0
import Sailfish.Silica 1.0
import Sailfish.Pickers 1.0


Page {
    id: page
    allowedOrientations: decideOrientation();
    property string importsource

    Component {
                     id: filePickerPage
                     FilePickerPage {
                         nameFilters: [ '*.xml' ]
                         onSelectedContentPropertiesChanged: {
                             importsource = selectedContentProperties.filePath; bob();
                         }
                     }
                 }

    function bob(){
        var timer = createTimer(page, (800)); timer.triggered.connect(function() {
            pageStack.push(Qt.createComponent("ImportFavourites.qml").createObject(null, {"importSource": importsource}));
        })
    }

    SilicaFlickable{
    anchors.fill: parent

            PageHeader {
                id: header
                title: qsTr("Backup & import")
            }

            Item {
                width: parent.width
                height: parent.height


                Column {
                    id: columnn
                    spacing: Theme.paddingLarge

                    anchors {
                       centerIn: parent
                    }

                    Button{
                    text: qsTr("Backup favourites");
                    onClicked: {pageStack.push(Qt.resolvedUrl("BackupFavourites.qml"));}}

                    Button{
                    text: qsTr("Import favourites");
                    onClicked: {
                        pageStack.push(filePickerPage);
                    }}

            }

}

}
}
