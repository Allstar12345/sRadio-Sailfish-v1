/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6

  Item {
        id: screenSaver
        anchors.fill: parent
        visible: true

        Image {
            id: icon
            x: 0;
            y: 0;
            smooth:true
            sourceSize.height: parent.height/5;
            sourceSize.width: parent.height/5;
            width:sourceSize.width;
            height: sourceSize.height
            source: logoURL? logoURL : "../images/icon.svg"

            SequentialAnimation on x {
                id: xAnimation
                loops: Animation.Infinite
                property int from: 0
                property int to: screenSaver.width - icon.width
                property int duration: 15000
                running: screenSaver.visible

                PropertyAnimation {
                    from: xAnimation.from
                    to: xAnimation.to
                    duration: xAnimation.duration
                    easing.type: Easing.Linear
                }

                PropertyAnimation {
                    from: xAnimation.to
                    to: xAnimation.from
                    duration: xAnimation.duration
                    easing.type: Easing.Linear
                }
            }

            SequentialAnimation on y {
                id: yAnimation
                loops: Animation.Infinite
                property int from: 0
                property int to: screenSaver.height - icon.height
                property int duration: 9000
                running: screenSaver.visible

                PropertyAnimation {
                    from: yAnimation.from
                    to: yAnimation.to
                    duration: yAnimation.duration
                    easing.type: Easing.Linear
                }

                PropertyAnimation {
                    from: yAnimation.to
                    to: yAnimation.from
                    duration: yAnimation.duration
                    easing.type: Easing.Linear
                }
            }
        }
    }

