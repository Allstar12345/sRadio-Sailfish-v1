/**
 JSONListModel - a QML ListModel with JSON and JSONPath support
 *
 * Copyright (c) 2012 Romain Pokrzywka (KDAB) (romain@kdab.com)
 * Licensed under the MIT licence (http://opensource.org/licenses/mit-license.php)
 * Modified by Willem-Jan de Hoog
 * Modified by Allstar Software (Paul Wallace)
 */

import QtQuick 2.6
import "jsonpath.js" as JSONPath

Item {
    id: jsonListModel
    property int retryAttempts
    property string source: ""
    property string json: ""
    property string query: ""
    property string orderField: ""
    property string keepQuery: ""
    property var keepObject: null
    property ListModel model : ListModel { id: jsonModel }
    property alias count: jsonModel.count
    signal loaded
    signal timeout
    signal requestDone(string responseText)
    onSourceChanged: refresh()
    function refresh() {
        var xhr = new XMLHttpRequest;
        //console.log("source: " + source)
        xhr.open("GET", source)
        xhr.onreadystatechange = function() {if(xhr.readyState === XMLHttpRequest.DONE) {requestDone(xhr.responseText); timer.destroy();}}
        var timer = window.createTimer(jsonListModel, 5000)
        timer.triggered.connect(function() {
            if(xhr.readyState === XMLHttpRequest.DONE)return;
            xhr.abort(); timeout(); timer.destroy();
        });
        xhr.send();
    }

    onRequestDone: {
        json = responseText;
        updateJSONModel();
    }

    onQueryChanged: updateJSONModel()
    function updateJSONModel() {_updateJSONModel();loaded();}
    function _updateJSONModel() {
        jsonModel.clear();
        if ( json === "" )
            return
        var objectArray = parseJSONString(json, query);
        if(!objectArray)
            return
        if(orderField !== "") {
           objectArray.sort(function(a, b) {
               // reverse!
               return b[orderField] - a[orderField]
           })
        }
        for ( var key in objectArray ) {
            var jo = objectArray[key]
            jsonModel.append( jo )
        }
    }

    function parseJSONString(jsonString, jsonPathQuery) {
        var objectArray = JSON.parse(jsonString);
        if ( keepQuery !== "" )
            keepObject = JSONPath.jsonPath(objectArray, keepQuery);
        if ( jsonPathQuery !== "" )
            objectArray = JSONPath.jsonPath(objectArray, jsonPathQuery);
        return objectArray;
    }
}
