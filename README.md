# sRadio-Sailfish-v1
This is the source code for the legacy v1 of sRadio - Internet Radio for Saillfish OS



You can find the new supported v2 version here:
https://allstarsoftware.x10.mx/sradio-mobile.html#sailfish


The SHOUTcast API requires a private key, this is something you will need to get from them.

The key goes in:

qml/shoutcast.js 

in the

var DevKeyPart = "k=";

Your key goes after the k=



sRadio v1 is based on: https://github.com/wdehoog/shoutcast-sailfish

