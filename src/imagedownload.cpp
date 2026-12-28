/*Copyright (C) 2020 Allstar Software (Paul Wallace)*/

#include "imagedownload.h"
#include <QFileInfo>
#include <QDebug>


ImageDownload::ImageDownload(QObject *parent) :
    QObject(parent),mCurrentReply(nullptr),mFile(nullptr),mDownloadSizeAtPause(0)
{
    mManager = new QNetworkAccessManager( this );
    //mManager->setRedirectPolicy(QNetworkRequest::NoLessSafeRedirectPolicy);
}



void ImageDownload::cancel(){
    mCurrentReply->disconnect();
    mCurrentReply->abort();
    mFile->close();
  emit downloadCancelled();
}

void ImageDownload::download( QUrl url, QString fileName)
{
        qDebug() << "download: URL=" <<url.toString();
         mDownloadSizeAtPause =0;
         mCurrentRequest = QNetworkRequest(url);
            if (fileName.isEmpty()) return;

         mFile = new QFile(fileName);
         qDebug() << fileName;
         mFile->open(QIODevice::ReadWrite);
         download(mCurrentRequest);

}


void ImageDownload::pause()
{
    qDebug() << "pause()";
    if( mCurrentReply == 0 ) {
        return;
    }
    disconnect(mCurrentReply,SIGNAL(finished()),this,SLOT(finished()));
    disconnect(mCurrentReply,SIGNAL(downloadProgress(qint64,qint64)),this,SLOT(downloadProgress(qint64,qint64)));
    disconnect(mCurrentReply,SIGNAL(error(QNetworkReply::NetworkError)),this,SLOT(error(QNetworkReply::NetworkError)));
   // disconnect(mCurrentReply,SIGNAL(sslErrors(const QList<QSslError> &errors)), this ,SLOT(sslErrors(const QList<QSslError> &errors)));


    mCurrentReply->disconnect();
    mCurrentReply->abort();
    mFile->write( mCurrentReply->readAll());
    mCurrentReply = 0;
    emit downloadPaused();

}

void ImageDownload::resume()
{
    qDebug() << "resume()";
    mDownloadSizeAtPause = mFile->size();
    QByteArray rangeHeaderValue = "bytes=" + QByteArray::number(mDownloadSizeAtPause) + "-";
    mCurrentRequest.setRawHeader("Range",rangeHeaderValue);
    download(mCurrentRequest);
    emit downloadResumed();
}

void ImageDownload::download( QNetworkRequest& request )
{
    request.setPriority(QNetworkRequest::HighPriority);
    mCurrentReply = mManager->get(request);
    connect(mCurrentReply,SIGNAL(finished()),this,SLOT(finished()));
    connect(mCurrentReply,SIGNAL(downloadProgress(qint64,qint64)),this,SLOT(downloadProgress(qint64,qint64)));
    connect(mCurrentReply,SIGNAL(error(QNetworkReply::NetworkError)),this,SLOT(error(QNetworkReply::NetworkError)));
   // connect(mCurrentReply,SIGNAL(sslErrors(const QList<QSslError> &errors)), this ,SLOT(sslErrors(const QList<QSslError> &errors)));
    emit downloadStarted();
}
void ImageDownload::sslErrors(const QList<QSslError> &errors){

qDebug() << errors;

}
void ImageDownload::finished()
{
    qDebug() << "finished";
    mFile->close();
    mFile = nullptr;
    mCurrentReply = nullptr;
    emit downloadComplete();
}

void ImageDownload::downloadProgress ( qint64 bytesReceived, qint64 bytesTotal )
{
    qDebug() << "Download Progress: Received=" << mDownloadSizeAtPause+bytesReceived <<": Total=" << mDownloadSizeAtPause+bytesTotal;
    mFile->write( mCurrentReply->readAll() );
    int percentage;
    if(bytesReceived == 0){ mFile->close();
    mFile = 0;
    mCurrentReply->disconnect();
    mCurrentReply->abort();
    emit internalDownloadError();}
    else{
  percentage = ((mDownloadSizeAtPause+bytesReceived) * 100 )/ (mDownloadSizeAtPause+bytesTotal);}
   // int percentage =(float)bytesReceived/(float)bytesTotal;
    qDebug() << "Percentage: " << percentage;
    emit progressPercentage(percentage);
     emit downloadStatus((float)bytesReceived/(float)bytesTotal);
     emit downloadedBytes (bytesReceived);

}

void ImageDownload::error(QNetworkReply::NetworkError code)
{
    mFile->close();
        mFile = nullptr;
        mCurrentReply->disconnect();
        mCurrentReply->abort();
     //   mCurrentReply = 0;
    qDebug() << "Error:" <<code;
    emit downloadError(code);

}
