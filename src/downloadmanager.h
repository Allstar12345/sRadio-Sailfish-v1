/*Copyright (C) 2020 Allstar Software (Paul Wallace)*/
#ifndef DOWNLOADMANAGER_H
#define DOWNLOADMANAGER_H

#include <QObject>
#include <QtNetwork/QNetworkAccessManager>
#include <QtNetwork/QNetworkRequest>
#include <QtNetwork/QNetworkReply>
#include <QFile>
#include "setting.h"


class DownloadManager : public QObject
{
    Q_OBJECT
public:
    explicit DownloadManager(QObject *parent = 0);

Q_SIGNALS:
    Q_INVOKABLE void downloadStatus(float currentStatus);
    Q_INVOKABLE void downloadPaused();
    Q_INVOKABLE void downloadResumed();
    Q_INVOKABLE void internalDownloadError();
// QT6 prep -- Use signals: instead of Q_SIGNALS to avoid using QML Connections on the recieving end
signals:
     void dirNotExist();
     void downloadComplete();
     void downloadStarted();
     void downloadCancelled();
     void progressPercentage( int percentage);
     void downloadError(QNetworkReply::NetworkError code);
     void downloadedBytes(qint64 bytesReceived);
     void recordFailed();



public slots:

     Q_INVOKABLE void cancel();
     Q_INVOKABLE void download(QUrl url, QString fileName);
     Q_INVOKABLE void downloadAppUpdate(QUrl url, QString fileName);
     Q_INVOKABLE void pause();
     Q_INVOKABLE void resume();
     Q_INVOKABLE void finished();
     void failedCleanup();



private slots:
   void download( QNetworkRequest& request );
    Q_INVOKABLE   void downloadProgress ( qint64 bytesReceived, qint64 bytesTotal );
     Q_INVOKABLE  void error ( QNetworkReply::NetworkError code );


private:

    QNetworkAccessManager* mManager;
    QNetworkRequest mCurrentRequest;
    QNetworkReply* mCurrentReply;
    QFile* mFile;
    Setting * appSetting;
    int mDownloadSizeAtPause;
    qint64 totalBytes;
    QString defaultFileName;
    QString fileName;
    QString filePath;

};

#endif // DOWNLOADMANAGER_H
