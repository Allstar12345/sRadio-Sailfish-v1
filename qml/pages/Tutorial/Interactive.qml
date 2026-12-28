/**
Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import Sailfish.Silica 1.0
import AppSettings 1.0

Rectangle{
    z: 10
    AppSettings{id:settings}
    anchors.fill: parent;
    opacity: 0.95;
    function nextStep(){
        if(steps === 0){
            nextHintRotater.stop();
            nextHintRotateBlinker.stop();
            nextHint.opacity = 0;
            step2();
        }
        else if(steps === 1){
            step3();
        }
        else if(steps === 2){
            settings.saveSystemSetting("frun", "true");
            root.opacity = 0;
            root.destroy(1500);
        }
    }

    Behavior on opacity{FadeAnimation{}}
    MouseArea {
    id: globalMouseArea
    anchors.fill: parent
    preventStealing: true
    property real velocity: 0.0
    property int xStart: 0
    property int xPrev: 0
    property bool tracing: false
    onPressed: {
    xStart = mouse.x
    xPrev = mouse.x
    velocity = 0
    tracing = true
    }
    onPositionChanged: {
    if ( !tracing ) return
    var currVel = (mouse.x-xPrev)
    velocity = (velocity + currVel)/2.0
    xPrev = mouse.x
    if ( velocity < 15 && mouse.x < parent.width*0.2 ) {tracing = false;nextStep();}
    }

    onReleased: {tracing = false;if ( velocity > 15 && mouse.x < parent.width*0.2 ) {}}
    }

    property int steps;
    id: root;
    color: Theme.overlayBackgroundColor

    function step2(){
        steps++;
        fadeOut.stop();
        fadeIn.stop();
        hint.stop();
        intLabel.text = qsTr("You can find the app settings from the pulley menu, be sure to explore them");
        hint2.opacity = 1;
        hint2.start();
    }

    function step3(){
        steps++;
        hint2.stop();
        hint2.interactionMode = TouchInteraction.Swipe;
        hint2.direction = TouchInteraction.Right;
        intLabel.text = qsTr("Swipe on station artwork in the player UI for quick track changing");
        hint2.start();
        var timer = createTimer(root, (3000));
        timer.triggered.connect(function() {hint2.direction=TouchInteraction.Left})

    }
    Component.onCompleted: {
        hint.start();
        fadeOut.start();
    }

    IconButton{
        id: nextButton;
        z: 5;
        icon.source:"image://theme/icon-m-right";
        onClicked:{
            nextStep();
        }
        anchors{
            right:parent.right;
            top:parent.top;
            topMargin: Theme.paddingMedium;
            rightMargin: Theme.paddingMedium
        }
    }

    Image{

    Behavior on opacity{FadeAnimation{}}
    id: nextHint;
    anchors.centerIn: nextButton;
    sourceSize.width: nextButton.width - Theme.paddingMedium;
    sourceSize.height: nextButton.height - Theme.paddingMedium;
    width: sourceSize.width;
    height: sourceSize.height;
    source:"../../images/tail-spin.svg"
    }

    Timer{
        id: nextHintRotateBlinker;
        running: true;
        repeat: true;
        interval: 7000;
        onTriggered: {
            if(nextHint.opacity == 1){
                nextHint.opacity = 0;
            }
            else{
                nextHint.opacity = 1;
            }
        }
    }

    Timer{
        id: nextHintRotater;
        repeat: true;
        running: true;
        interval: 5;
        onTriggered:{
            nextHint.rotation ++
        }
    }

    TapInteractionHint {
        id: hint;
        z:5;
        loops: Animation.Infinite;
        anchors.centerIn: parent;
        anchors.verticalCenterOffset: 100;
    }

    TouchInteractionHint {
        z:5;
        anchors.verticalCenterOffset: 50;
        id: hint2;
        opacity: 0;

        Behavior on opacity {FadeAnimation{}}
        loops: Animation.Infinite;
        interactionMode: TouchInteraction.Pull;
        direction: TouchInteraction.Down;
    }

    InteractionHintLabel{
    y:Theme.paddingLarge;
    id: intLabel;
    text:"\n" + qsTr("When you play a station a controls bar will popup from the bottom of the screen, tap this for more controls and features")
    }

    Timer{
        id: fadeIn;
        interval: 1000
        onTriggered: {
            fadeOut.start();
        }
    }

    Timer{
        id: fadeOut;
        interval: 3000;
        onTriggered: {
            fadeIn.start();
        }
    }
}
