/*Copyright (C) 2020 Allstar Software (Paul Wallace)*/

#include "downloadmanager.h"
#include <QFileInfo>
#include <QDebug>
#include <QDir>
#include "qmlutils.h"


DownloadManager::DownloadManager(QObject *parent) :
    QObject(parent),mCurrentReply(nullptr),mFile(nullptr),mDownloadSizeAtPause(0)
{
    mManager = new QNetworkAccessManager( this );
    appSetting = new Setting();
}



void DownloadManager::cancel(){
if(totalBytes ==0){
 qDebug()<< "Safe Cancelled";
 mCurrentReply->disconnect();
 mCurrentReply->abort();
}

else{
    mCurrentReply->disconnect();
    mCurrentReply->abort();
    mFile->close();
}
 qDebug () <<"Download cancelled";
  emit downloadCancelled();
}

void DownloadManager::downloadAppUpdate(QUrl url, QString fileName){
    qDebug() << "download: URL= " << url.toString();
    mDownloadSizeAtPause =0;
    mCurrentRequest = QNetworkRequest(url);
       if (fileName.isEmpty()) return;
    mFile = new QFile(fileName);
    qDebug() << fileName;
    mFile->open(QIODevice::ReadWrite);
    download(mCurrentRequest);
}

void DownloadManager::download(QUrl url, QString fileName)
{
        QUrl downloadUrl;
        qDebug() << "download: URL= " << url.toString();
        QString bob = appSetting->getSystemSetting("recordingLocation", "");
        QDir pathDir(bob);

        if (pathDir.exists())
        {
            mDownloadSizeAtPause =0;
            mCurrentRequest = QNetworkRequest(url);
               if (fileName.isEmpty()) return;
            mFile = new QFile(fileName);
            filePath = fileName;
            qDebug() << fileName;
            mFile->open(QIODevice::ReadWrite);
            download(mCurrentRequest);
        }

        else{
            emit dirNotExist();
            // QStandardPaths::writableLocation(QStandardPaths::MusicLocation)
            // For future, move from qml, add filename and recordlocation together to
        }

}


void DownloadManager::pause()
{
    qDebug() << "pause()";
    if( mCurrentReply == 0 ) {
        return;
    }
    disconnect(mCurrentReply,SIGNAL(finished()),this,SLOT(finished()));
    disconnect(mCurrentReply,SIGNAL(downloadProgress(qint64,qint64)),this,SLOT(downloadProgress(qint64,qint64)));
    disconnect(mCurrentReply,SIGNAL(error(QNetworkReply::NetworkError)),this,SLOT(error(QNetworkReply::NetworkError)));
    mCurrentReply->disconnect();
    mCurrentReply->abort();
    mFile->write( mCurrentReply->readAll());
    mCurrentReply = 0;
    emit downloadPaused();

}

void DownloadManager::resume()
{
    qDebug() << "resume()";

    mDownloadSizeAtPause = mFile->size();
    QByteArray rangeHeaderValue = "bytes=" + QByteArray::number(mDownloadSizeAtPause) + "-";
    mCurrentRequest.setRawHeader("Range",rangeHeaderValue);
    download(mCurrentRequest);
    emit downloadResumed();
}

void DownloadManager::download( QNetworkRequest& request )
{
    request.setPriority(QNetworkRequest::HighPriority);
    mCurrentReply = mManager->get(request);
    connect(mCurrentReply,SIGNAL(finished()),this,SLOT(finished()));
    connect(mCurrentReply,SIGNAL(downloadProgress(qint64,qint64)),this,SLOT(downloadProgress(qint64,qint64)));
    connect(mCurrentReply,SIGNAL(error(QNetworkReply::NetworkError)),this,SLOT(error(QNetworkReply::NetworkError)));
    emit downloadStarted();
}

void DownloadManager::finished()
{
    qDebug() << "finished";
    mFile->close();
    mFile = 0;
    mCurrentReply = 0;

  if(QMLUtils::getFileSize(filePath) < 150){
    emit recordFailed();
    QTimer::singleShot(5000, this, SLOT(failedCleanup()));
  }
    emit downloadComplete();
}

/*void DownloadManager::finished()
{
    qDebug() << "finished";
    mFile->close();
    mFile = 0;
    mCurrentReply = 0;
    emit downloadComplete();
}
*/
void DownloadManager::failedCleanup(){
    QMLUtils * util = new QMLUtils();
    util->deleteFile(filePath);
    util->deleteLater();
}

void DownloadManager::downloadProgress ( qint64 bytesReceived, qint64 bytesTotal )
{
    totalBytes=bytesReceived;
    if(QMLUtils::isTestMode()) {
        qDebug() << "Download Progress: Received=" << mDownloadSizeAtPause+bytesReceived <<": Total=" << mDownloadSizeAtPause+bytesTotal;
    }
    mFile->write( mCurrentReply->readAll() );
    int percentage = 0;
    if(bytesReceived == 0){
    mFile->close();
    mFile = 0;
    mCurrentReply->disconnect();
    mCurrentReply->abort();
    emit internalDownloadError();
    }

    else{
  percentage = ((mDownloadSizeAtPause+bytesReceived) * 100 )/ (mDownloadSizeAtPause+bytesTotal);}
  // int percentage =(float)bytesReceived/(float)bytesTotal;
  //qDebug() << "Percentage: " << percentage;

    emit progressPercentage(percentage);
     emit downloadStatus((float)bytesReceived/(float)bytesTotal);
     emit downloadedBytes (bytesReceived);

}

void DownloadManager::error(QNetworkReply::NetworkError code)
{
        mFile->close();
        mFile = 0;
        mCurrentReply->disconnect();
        mCurrentReply->abort();
        qDebug() << "Error:" << code;
        emit downloadError(code);

}
