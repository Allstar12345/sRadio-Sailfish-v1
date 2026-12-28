/**
  Copyright (C) 2021 Allstar Software (Paul Wallace)
*/

import QtQuick 2.6
import Sailfish.Silica 1.0


GlassItem{
  id: root;
  radius: 15;
  cache: false;
  Component.onCompleted: {
      scale = 1;
      opacity = 0.8;
  }
  scale: 0.8;
  opacity: 0;
  color: changeColour();
  Behavior on opacity{FadeAnimation{}}
  Behavior on scale{ScaleAnimator{}}
  x: Math.floor(Math.random() * (parent.width - 20 + 1)) + 1
  y: Math.floor(Math.random() * (parent.height - 20 + 1)) + 1
  height: Math.round(50 + Math.random() * 150);
  width: height

  function changeColour(){var letters = '0123456789ABCDEF'.split('');var color = '#';for (var i = 0; i < 6; i++ ) {color += letters[Math.round(Math.random() * 15)];} return color;}


Timer{
    id: killTimer;
    running: true;
    interval: 5000;
    onTriggered: {
        opacity = 0;
        root.destroy(400);
    }
}
}
