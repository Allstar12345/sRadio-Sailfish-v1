import QtQuick 2.6
import Sailfish.Silica 1.0
Item{
width: parent.width;
height: compactMode? carMode? page.height/5 : page.height/6.7 : carMode? page.height/3.2 : page.height/4.2;
Rectangle{Behavior on opacity{FadeAnimation{duration: 100}}
color:Theme.highlightBackgroundColor;
opacity: 0.05;
anchors.verticalCenter: parent.verticalCenter;
height: parent.height/1.3;
width: parent.width;}

GlassItem {
    id: glass;
    opacity: 1;
    color:"Red";
    Behavior on opacity {FadeAnimation{}}
    radius: 15;
    cache:false;
    anchors{
        verticalCenter: parent.verticalCenter;
        leftMargin: Theme.paddingMedium
    }
}

Label{
anchors{
    verticalCenter: parent.verticalCenter;
    left:glass.right;
    leftMargin: Theme.paddingMedium;
}
color:Theme.highlightColor;
font.pixelSize: Theme.fontSizeSmall;
text:qsTr("Time elapsed: " + getTimeFromMSec(recordedTime))
}

SecondaryButton{
    width: parent.width/3;
    text:qsTr("Stop");
    anchors{
        right:parent.right;
        rightMargin: Theme.paddingMedium;
        verticalCenter:parent.verticalCenter;
    }
    onClicked:{
        if(recordingActive){
            if(scheduledRecorder.running){
                toggleSchedRecording();
                Notices.show(qsTr("Recording stopped"), 3000, Notice.Center);
            }

            else{
                toggleRecording();
                Notices.show(qsTr("Recording stopped"), 3000, Notice.Center);
            }
        }
    }
}
}





