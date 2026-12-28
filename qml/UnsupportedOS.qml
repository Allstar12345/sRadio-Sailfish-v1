import QtQuick 2.6
import Sailfish.Silica 1.0
import QMLUtils 1.0

ApplicationWindow {
QMLUtils{id:utils;}
Label{
anchors{
    top:parent.top;
    horizontalCenter:parent.horizontalCenter;
    topMargin: Theme.paddingLarge
}

width: parent.width/1.1;
wrapMode: Text.Wrap;
color:Theme.highlightColor;
verticalAlignment: Text.AlignVCenter;
horizontalAlignment: Text.AlignHCenter;
font.pixelSize: Theme.fontSizeExtraLarge;
text: "Sorry your version of Sailfish ("+ utils.getOSVersion() + ") is no longer supported by sRadio.\n\nPlease update your device if possible or download a supported version of sRadio";
}

Button{
    anchors{
        bottom:parent.bottom;
        bottomMargin: Theme.paddingLarge;
        horizontalCenter: parent.horizontalCenter
    }

text:"Download v1.03 " + utils.returnArchitecture();
onClicked: {
    Qt.openUrlExternally("https://allstarsoftware.co.uk/sRadioInternal/Updates/")
}
}
}
