/*Copyright (C) 2021 Allstar Software (Paul Wallace)*/

/*
  SPDX-FileCopyrightText: 2013-2016, 2018-2019 Kari Pihkala
  SPDX-FileCopyrightText: 2016 Malte Veerman
  SPDX-FileCopyrightText: 2019-2021 Mirian Margiani*/

#include "qmlutils.h"
#include <QDesktopServices>
#include <QProcess>
#include <QUrl>
#include <QDir>
#include <QFile>
#include <QQmlContext>
#include <QQmlEngine>
#include <QtQml>
#include <QtQuick>
#include <QStandardPaths>
#include <QTcpSocket>
#include "statfileinfo.h"

QString appVersion = "1.09 (16)";
bool testMode = false;


QMLUtils::QMLUtils()
{
  QObject::connect(qApp, SIGNAL(aboutToQuit()), this, SLOT(wantsToClose())); displayBlanking = new DisplayBlanking();

  if(testMode)
  {
     qDebug() << "** TEST MODE **";
     qDebug() << "App Version: " << appVersion;
     qDebug() << "OS Version: " << getOSVersion();
     qDebug() << "Arch: " << returnArchitecture();
     qDebug() << "Data Location: " << (QStandardPaths::writableLocation(QStandardPaths::DataLocation));
     qDebug() << "Cache Location: " << (QStandardPaths::writableLocation(QStandardPaths::CacheLocation));
     qDebug() << "Config Location: " << (QStandardPaths::writableLocation(QStandardPaths::AppConfigLocation));
     qDebug() << "** TEST MODE **\n";
  }

}

QString QMLUtils::configLocation(){

    return QStandardPaths::writableLocation(QStandardPaths::ConfigLocation);

}

bool QMLUtils::isTestMode(){

    return testMode;

}


QString QMLUtils::extractURLFromString(QString text){

    // Somehow find http link from text, extract it and return as QString
    return text;
}


// From Filebrowser app:
// https://github.com/ichthyosaurus/harbour-file-browser/blob/main/src/engine.cpp
QVariantList QMLUtils::externalDrives() const
{
    QVariantList devices;

    // from SailfishOS 2.2.0 onwards, "/media/sdcard" is
    // a symbolic link instead of a folder. In that case, follow the link
    // to the actual folder.
    QString sdcardFolder = "/media/sdcard";
    QFileInfo fileinfo(sdcardFolder);
    if (fileinfo.isSymLink()) sdcardFolder = fileinfo.symLinkTarget();

    // get sdcard dir candidates for "/media/sdcard" (or its symlink target)
    QStringList candidates = subdirs(sdcardFolder, true);

    // If the base folder is not already /run/media/USER, we add it too. This
    // is where OTG devices will be mounted.
    // Also, some users may have a symlink from "/media/sdcard/USER"
    // (not from "/media/sdcard"), which means no SD cards would be found before,
    // so we also get candidates for those users.
    QString expectedUserFolder = QString("/run/media/") + QDir::home().dirName();
    if (sdcardFolder != expectedUserFolder) candidates.append(subdirs(expectedUserFolder, true));

    // no candidates found, abort
    if (candidates.isEmpty()) return QVariantList();

    // remove all directories which are not mount points
    QMap<QString, QString> mps = mountPoints();
    QMutableStringListIterator i(candidates);
    while (i.hasNext()) {
        QString dirname = i.next();
        if (!mps.contains(dirname)) i.remove();
    }

    // all candidates eliminated, abort
    if (candidates.isEmpty()) return QVariantList();

    foreach (QString drive, candidates) {
        QVariantMap data;
        data.insert("path", drive);

        if (mps[drive].startsWith("/dev/mmc")) {
            data.insert("title", QObject::tr("SD card"));
        } else {
            data.insert("title", QObject::tr("Removable Media"));
        }

        devices << data;
    }
    qDebug() << devices;
    return devices;
}
// From Filebrowser app:
// https://github.com/ichthyosaurus/harbour-file-browser/blob/main/src/engine.cpp
 QStringList QMLUtils::subdirs(const QString &dirname, bool includeHidden = false)
{
    QDir dir(dirname);
    if (!dir.exists()) return QStringList();

    QDir::Filter hiddenFilter = includeHidden ? QDir::Hidden : static_cast<QDir::Filter>(0);
    dir.setFilter(QDir::AllDirs | QDir::NoDotAndDotDot | hiddenFilter);

    QStringList list = dir.entryList();
    QStringList abslist;
    foreach (QString relpath, list) {
        abslist.append(dir.absoluteFilePath(relpath));
    }
    return abslist;
}
 // From Filebrowser app:
 // https://github.com/ichthyosaurus/harbour-file-browser/blob/main/src/engine.cpp
QMap<QString, QString> QMLUtils::mountPoints() const
{
    // read /proc/mounts and return all mount points for the filesystem
    QFile file("/proc/mounts");
    if (!file.open(QFile::ReadOnly | QFile::Text))
        return QMap<QString, QString>();

    QTextStream in(&file);
    QString result = in.readAll();

    // split result to lines
    QStringList lines = result.split(QRegExp("[\n\r]"));

    // get columns
    QMap<QString, QString> paired;
    foreach (QString line, lines) {
        QStringList columns = line.split(QRegExp("\\s+"), QString::SkipEmptyParts);
        if (columns.count() < 6) continue; // sanity check
        paired[columns.at(1)] = columns.at(0);
    }

    return paired;
}


QString QMLUtils::getAppVersion(){
    return appVersion;
}

void QMLUtils::backupComplete(QString path){
    QFile file(path);
    if (!file.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text))
   return;
    QTextStream out(&file);
    out << "\n</model>";
    backupCompleted();
}



void QMLUtils::backupFavourites(QString name, QString url, QString path){
    if(!checkFileExists(path))
    {
        QFile file(path);
        if (!file.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text))
       return;
        QTextStream out(&file);
        out << "<model>\n";
        file.close();
        file.deleteLater();
        backupFavourites(name, url, path);
    }
    else{
    name.replace(QString("'"), QString(""));

 QString newName = path;

 QFile file(newName);

  if (!file.open(QIODevice::WriteOnly | QIODevice::Append | QIODevice::Text))
 return;

  QTextStream out(&file);
  out <<  "<item> " << "<name>" << name << "</name>" << "<url>" << url  << "</url>" <<  "</item>" << endl ;
   file.close();
   file.deleteLater();
   nextBackupItem();
}
}




void QMLUtils::dirCheckOrCreateManual(QString path)
{

    QDir dir(path);

    if (!dir.exists()) {
        dir.mkpath(path);
    }
    else {
        showBanner("Unable to create folder, folder may already exist or you may not have permission");
    }

}



QString QMLUtils::convertTime(QString time, QString timeFormat, QString convertFormatTo) const{
    QString strValue = time;
    QString format = timeFormat;
    QDateTime dt = QDateTime::fromString (strValue, format);

    //qDebug() << dt;
   // qDebug() << dt.toString();
    qDebug() << dt.toString(convertFormatTo);
   // qDebug() << dt.toString("h:mm a");
    return dt.toString(convertFormatTo);
}



QString QMLUtils::getOSVersion(){QString str = QSysInfo::productVersion().remove(3, 8);return str;}


QString QMLUtils::returnArchitecture(){return QSysInfo::buildCpuArchitecture();}


void QMLUtils::wantsToClose(){
emit closing();
removeDir(QStandardPaths::writableLocation(QStandardPaths::DataLocation) + "/Temp/");
}


void QMLUtils::keepScreenOn(bool on){displayBlanking->setPreventBlanking(on);}


bool QMLUtils::removeDir(const QString & dirName)
{
    bool result = true;
    QDir dir(dirName);
    if (dir.exists(dirName)) {
        Q_FOREACH(QFileInfo info, dir.entryInfoList(QDir::NoDotAndDotDot | QDir::System | QDir::Hidden | QDir::AllDirs | QDir::Files, QDir::DirsFirst)) {
            if (info.isDir()) {result = removeDir(info.absoluteFilePath()); }
            else { result = QFile::remove(info.absoluteFilePath()); }
            if (!result) { return result; }
        }
        result = dir.rmdir(dirName);
    }
    return result;
}


QString QMLUtils::roundImageCorners(QString filename, QString style, int quality){

   // qDebug() << "Painter source: " << filename;
    QImage image(filename);
    QImage out(image.width(), image.height(), QImage::Format_ARGB32);
    out.fill(Qt::transparent);
    QBrush brush(image);
    QPen pen;
    pen.setColor(Qt::transparent);
    pen.setJoinStyle(Qt::RoundJoin);
    QPainter painter(&out);
    painter.setBrush(brush);
    painter.setPen(pen);
    if(style=="normal"){ painter.drawRoundedRect(0, 0, image.width(), image.height(), 0, 0);}
    else if(style=="curved"){ painter.drawRoundedRect(0, 0, image.width(), image.height(), 25, 25);}
    else if(style=="circle"){ painter.drawRoundedRect(0, 0, image.width(), image.height(), image.height()/2,  image.height()/2);}
    //30-35 seems about right
    dirCheckOrCreate((QStandardPaths::writableLocation(QStandardPaths::DataLocation)+ "/Temp/"));
    QString savePath = (QStandardPaths::writableLocation(QStandardPaths::DataLocation) + "/Temp/" + getFileName(filename)+ ".png");
    out.save(savePath, "PNG", quality);
    return savePath;
}

void QMLUtils::dirCheckOrCreate(QString path)
{
    QDir dir(path);
    if (!dir.exists()) {
        dir.mkpath(path);
    }
}

bool QMLUtils::checkInternetFileExists(const QUrl & url){
    QTcpSocket socket;
    socket.connectToHost(url.host(), 80);
    if (socket.waitForConnected()) {
    socket.write("HEAD " + url.path().toUtf8() + " HTTP/1.1\r\n"
    "Host: " + url.host().toUtf8() + "\r\n"
    "\r\n");
    if (socket.waitForReadyRead()) {
    QByteArray bytes = socket.readAll();
    if (bytes.contains("200 OK"))
    return true;
    }
    }
    return false;
    }


bool QMLUtils::checkFileExists(QString path)
{
    QFileInfo checkFile(path);
    if (checkFile.exists() && checkFile.isFile()) {
        return true;
    } else {
        return false;
    }
}

bool QMLUtils::isLocal(QString stringg){
    if(stringg.startsWith("http")) return false;
    else return true;
}

void QMLUtils::test(QString url){
    QPixmap pixmap(url);
      QImage image = pixmap.toImage();
      QRgb col;
      QMap<QRgb,int> rgbcount;
      QRgb greatest = 0;

      int width = pixmap.width();
      int height = pixmap.height();

      int count = 0;

      for (int i = 0; i < width; ++i)
      {
          for (int j = 0; j < height; ++j)
          {
              col = image.pixel(i, j);
              if (rgbcount.contains(col)) {
                  rgbcount[col] = rgbcount[col] + 1;
              }
              else  {
                  rgbcount[col] = 1;
              }

              if (rgbcount[col] > count)  {
                  greatest = col;
                  count = rgbcount[col];
              }

          }
      }
      qDebug() << count << greatest;

}

bool QMLUtils::checkIfLocal(QString a){
  if(a.startsWith("file:/"))  return true;
  else return false;
}

QString QMLUtils::getExtension(const QString url){
   QFileInfo fi(url);
   return "." + fi.suffix();
}

QString QMLUtils::withoutExtension(const QString url){
    QFile f(url);
    QFileInfo fileInfo(f.fileName());
    QString filename(fileInfo.fileName());
    f.close();
    return filename.left(filename.lastIndexOf("."));
    }

QString QMLUtils::withoutExtensionn(const QString url){
    QString filename(url);
    return filename.left(filename.lastIndexOf("."));
    }

QString QMLUtils::getMimeType(QString url){
    QMimeDatabase db;
    QMimeType mime = db.mimeTypeForFile(url, QMimeDatabase::MatchContent);
    return mime.name();
}

QString QMLUtils::getFileName(QString file)
{
QFile f(file);
QFileInfo fileInfo(f.fileName());
QString filename(fileInfo.fileName());
f.close();
QString croped_fileName = filename.section(".", 0, 0);
return croped_fileName;
}

void QMLUtils::imageToFile(QQuickItem *item, const QString &path){

    auto grabResult = item->grabToImage();

     connect(grabResult.data(), &QQuickItemGrabResult::ready, [=]() {
         qDebug () << "Ready?";
         qDebug()<<path;

    qDebug() << "worked? " << grabResult->saveToFile(path);

          //grabResult->image() gives the QImage associated if you want to use it directly in the program
      });
}


void QMLUtils::outputFile(QString fileName)
{

    QFile inputFile(fileName);
    if (inputFile.open(QIODevice::ReadOnly)) {
        QTextStream in(&inputFile);
        while (!in.atEnd()) {
            QString line = in.readLine();
            qDebug() << "Output: " << line;

        }
        inputFile.close();

    }

}
void QMLUtils::contentsCheck(QString direc)
{
    QDir dir(direc);

    QFileInfoList files = dir.entryInfoList();
foreach (QFileInfo file, files) {
    if (file.isDir()) {
        qDebug() << "DIR: " << file.fileName();
    } else {
        qDebug() << "FILE: " << file.fileName();
    }
}

}

int QMLUtils::getFileSize(QString file)
{
int size = 0;
QFile myFile(file);
if (myFile.open(QIODevice::ReadOnly)) {
size = myFile.size(); //when file does open.
myFile.close();
return size;
}
else return 0;
}
void QMLUtils::openURL(QString bob){

    QDesktopServices::openUrl(bob);
}

QString QMLUtils::appHomePath(){
    QDir dir(QDir::homePath()+ "/AllstarSoftware/sRadio/favimgs");
    if (!dir.exists())
        dir.mkpath(".");

    QString bob=QDir::homePath();
    QString final = bob + "/AllstarSoftware/sRadio/favimgs";
    return final;

}
QString QMLUtils::homePath()
{

return QDir::homePath();

}
QString QMLUtils::tempPath()
{

return QDir::tempPath();

}

void QMLUtils::restart() const
{
   QProcess::startDetached(QGuiApplication::applicationFilePath());
    exit(12);
}



void QMLUtils::deleteFile(const QString file)
{
QFile filer(file);

if (!filer.open(QIODevice::ReadWrite)) {
qDebug() << "couldn't open file ReadWrite";
// return false;
} else {
filer.remove(file);
qDebug() << "Removed";

}
}




