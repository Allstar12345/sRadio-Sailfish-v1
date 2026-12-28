import QtQuick 2.6


Rectangle{
  id:root;
  function changeColour(){var letters = '0123456789ABCDEF'.split('');var color = '#';for (var i = 0; i < 6; i++ ) {color += letters[Math.round(Math.random() * 15)];} return color;}
  Component.onCompleted: {
      opacity = 1;
  }
  opacity: 0;
  color:changeColour();
  Behavior on opacity{OpacityAnimator{}}
  x: Math.floor(Math.random() * (parent.width - 20 + 1));
  y: Math.floor(Math.random() * (parent.height - 20+ 1));
  height: 5;
  width: 5;

Timer{
    id: killTimer;
    running: true;
    interval: 7000;
    onTriggered: {
        opacity=0;
        root.destroy(400);
    }
}
}
