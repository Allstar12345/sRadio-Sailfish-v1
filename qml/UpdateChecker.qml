/**
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
import QtQuick 2.6
import UpdateManager 1.0
import Sailfish.Silica 1.0
    UpdateManager{
        id: up;
        property string currentBuild:"1.091"
         onResultFinished: {
            if(qmlUtils.getOSVersion() >= xResult["required_os"]){
            if(xResult["version"] > currentBuild){
                pageStack.push("pages/NewUpdatePage.qml", {
                updaterNewVersionNumber:xResult["version"],
                updaterNewAppVersionNumber : xResult["app_version"],
                updaterNewVersionURLARM : xResult["url_arm"],
                updaterNewVersionURLARM64 : xResult["url_arm64"],
                updaterNewVersionURLi386 : xResult["url_i386"] ,
                updaterNewVersionFileNameARM: xResult ["fileName_arm"],
                updaterNewVersionFileNameARM64: xResult ["fileName_arm64"],
                updaterNewVersionFileNamei386 : xResult["fileName_i386"] ,
                updaterNewVersionFileSize: xResult["fileSize"] ,
                updaterNewVersionDate:xResult["datereleased"],
                updaterNewVersionChangelog:xResult["changelog"],
                updaterNewVersionImage1Url:xResult["image1"],
                updaterNewVersionImage2Url:xResult["image2"],
                updaterNewVersionImage3Url:xResult["image3"] ,
                updaterNewVersionImage4Url:xResult["image4"],
                updaterNewVersionImage5Url:xResult["image5"],
                updaterNewVersionImage6Url:xResult["image6"]});
            }
            else{
                if(manualUpdateCheck){
                    Notices.show(qsTr("No updates available"), 3000, Notice.Center);
                    manualUpdateCheck = false;
                }
            }
            }
         }

         onErrorChecking: {
             if(manualUpdateCheck) Notices.show(qsTr("Unable to check for updates"), 5000, Notice.Center);
         }

       Component.onCompleted:{
           if(manualUpdateCheck){
               Notices.show(qsTr("Checking for updates"), 2000, Notice.Center);
           }
           checkForUpdates();
       }
        }
