import QtQuick 2.6
import Sailfish.Silica 1.0
import "../shoutcastFavorites.js" as ShoutcastFavorites
import "../extraComponents"


Rectangle{
anchors.fill: parent;
z:10
opacity: 0
id: root;
Behavior on opacity {FadeAnimation{}}
TouchBlocker{
    anchors.fill: parent;
}
color:"Black"
Component.onCompleted: {
    show();
}

function show(){
    root.opacity = 0.95;
}

function hide(){
    closeList();
}

Flickable{
anchors.fill: parent;
contentHeight: column.height

Column{
    id: column;
    width: parent.width
    spacing: Theme.paddingMedium

    Rectangle{
    id: headerContainer;
    color: "Black";
    width: parent.width;
    height: root.height / column.children.length;

    BackgroundItem{
    anchors.fill: parent
    onClicked: {
        root.hide();
    }
    highlighted: true

    Label{
        x: Theme.paddingMedium;
        anchors{
            centerIn:parent;
        }
    font.pixelSize: Theme.fontSizeExtraLarge;
    color: "White"
    text: qsTr("Back")
    }
    }
    }

// For future, look into starred favourites maybe 5 max with right to left scroll like PlayerUI Quick Favs
SectionHeader{
    text: qsTr("Recent Favourites")
    visible: favsWidget.visible
}

RecentFavsWidget{
    id: favsWidget
    // Disable for landscape, not enough room on phones
    visible: compactMode? count === 0 ? false : true : false
}

BackgroundItem{
height: root.height / column.children.length
onClicked: {
    viewSource = "CarModeTop500.qml";
}

Label{
    x: Theme.paddingMedium;
    anchors{
        centerIn:parent;
    }
font.pixelSize: Theme.fontSizeExtraLarge;
color: "White"
text:qsTr("Top 500")
}
}

BackgroundItem{
height: root.height / column.children.length
onClicked: {
    viewSource = "CarModeGenres.qml";
}
Label{
    x: Theme.paddingMedium;
    anchors{
        centerIn:parent;
    }

font.pixelSize: Theme.fontSizeExtraLarge;
color: "White"
text:qsTr("Genres")
}
}

BackgroundItem{
height: root.height / column.children.length
onClicked: {
    viewSource = "CarModeFavourites.qml";
}

Label{
    x: Theme.paddingMedium;
    anchors{
        centerIn:parent;
    }
font.pixelSize: Theme.fontSizeExtraLarge;
color: "White"
text:qsTr("Favourites")
}
}

BackgroundItem{
height: root.height / column.children.length
onClicked: {
    viewSource = "CarModeHistory.qml";
}

Label{
    x: Theme.paddingMedium;
    anchors{
        centerIn: parent;
    }
font.pixelSize: Theme.fontSizeExtraLarge;
color: "White"
text:qsTr("History")
}

}

}

}

}
