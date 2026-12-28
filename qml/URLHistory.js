/*
  Copyright (C) 2020 Allstar Software (Paul Wallace)
*/
.pragma library

// needs this import to fix for SailfishOS along wth   db = Sql.LocalStorage.
.import QtQuick.LocalStorage 2.0 as Sql

var db;
var searchcriteria = "";

function openDB()
{
    db =  Sql.LocalStorage.openDatabaseSync("urlhistory","1.0","Manual URL Database",10000000);
    createTable();
}

function createTable()
{
    db.transaction(
       function(tx) {
          tx.executeSql("CREATE TABLE IF NOT EXISTS manualurls (id INTEGER PRIMARY KEY AUTOINCREMENT, url TEXT, modified DATETIME)");
       }
    )
}

function dropTable()
{
    db.transaction(
       function(tx) {
          tx.executeSql("DROP TABLE IF EXISTS manualurls");
       }
    )
}

// creates a single history record
function createHistory(HistoryItem)
{
    db.transaction(
       function(tx) {
          tx.executeSql("INSERT INTO manualurls (url, modified) VALUES(?,?)",[HistoryItem.url, HistoryItem.modified]);
          console.debug("History Item Created");
       }
    )
}

function updateHistory(HistoryItem)
{
    db.transaction(
       function(tx) {
          tx.executeSql("UPDATE manualurls SET url = ?, modified = ? WHERE id = ?",[HistoryItem.url, HistoryItem.modified, HistoryItem.id]);
       }
    )
}

function deleteHistory(id)
{
    db.transaction(
       function(tx) {
          tx.executeSql("DELETE FROM manualurls WHERE id = ?", [id]);
       }
    )
}

function readHistoryListLimited(model, limit)
{
    model.clear();
    var sqlstring = ("SELECT id, url FROM manualurls LIMIT "+ [limit]);
    db.readTransaction(
       function(tx) {
          var rs;
          rs = tx.executeSql(sqlstring);
             for (var i = 0; i < rs.rows.length; i++) {
                model.append(rs.rows.item(i))
             }
       }
    )

}

function readHistoryList(model)
{
    model.clear();
    var sqlstring = "SELECT id, url FROM manualurls ";
    db.readTransaction(
       function(tx) {
          var rs;
          rs = tx.executeSql(sqlstring);
             for (var i = 0; i < rs.rows.length; i++) {
                model.append(rs.rows.item(i))
             }
       }
    )

}

function readHistoryItem(id) {
    var data = {}
    db.readTransaction(
       function(tx) {
          var rs = tx.executeSql("SELECT * FROM manualurls WHERE id=?", [id])
          if(rs.rows.length === 1) {
             data = rs.rows.item(0)
          }
       }
    )
    return data;
}

function defaultItem()
{
    return {url: "",  modified: new Date()}
}






