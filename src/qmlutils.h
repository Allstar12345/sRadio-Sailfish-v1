/*Copyright (C) 2020 Allstar Software (Paul Wallace)*/
#ifndef QMLUTILS_H
#define QMLUTILS_H

#include <QtCore/QObject>
#include <QDesktopServices>
#include <QDir>
#include <QQmlContext>
#include <QQmlEngine>
#include <QtQml>
#include <QQuickItem>
#include "displayblanking.h"


class QClipboard;
class QDeclarativeItem;
class QDeclarativeView;

class QMLUtils : public QObject
{
    Q_OBJECT
public:
    explicit QMLUtils();
    Q_INVOKABLE QString convertTime(QString time, QString timeFormat, QString convertFormatTo) const;
    Q_INVOKABLE static QString getOSVersion();
    Q_INVOKABLE void openURL(QString bob);
    Q_INVOKABLE void deleteFile(const QString file);
    Q_INVOKABLE static int getFileSize(QString file);
    Q_INVOKABLE void outputFile(QString fileName);
    Q_INVOKABLE void contentsCheck(QString direc);
    Q_INVOKABLE QString homePath();
    Q_INVOKABLE QString appHomePath();
    Q_INVOKABLE QString tempPath();
    Q_INVOKABLE void test(QString url);
    Q_INVOKABLE void restart() const;
    Q_INVOKABLE void imageToFile(QQuickItem *item, const QString &path);
    Q_INVOKABLE QString getFileName(QString file);
    Q_INVOKABLE QString getMimeType(QString url);
    Q_INVOKABLE QString getExtension(const QString url);
    Q_INVOKABLE QString withoutExtension(const QString url);
    Q_INVOKABLE QString withoutExtensionn(const QString url);
    Q_INVOKABLE bool checkIfLocal(QString a);
    Q_INVOKABLE bool isLocal(QString stringg);
    Q_INVOKABLE bool checkFileExists(QString path);
    Q_INVOKABLE bool checkInternetFileExists(const QUrl & url);
    Q_INVOKABLE void dirCheckOrCreate(QString path);
    Q_INVOKABLE QString roundImageCorners(QString filename, QString style, int quality);
     Q_INVOKABLE  void wantsToClose();
    Q_INVOKABLE bool removeDir(const QString & dirName);
    Q_INVOKABLE QString returnArchitecture();
    Q_INVOKABLE void keepScreenOn(bool on);
    Q_INVOKABLE void dirCheckOrCreateManual(QString path);
    Q_INVOKABLE void backupFavourites(QString name, QString url, QString path);
    Q_INVOKABLE void backupComplete(QString path);
    Q_INVOKABLE QString getAppVersion();
    Q_INVOKABLE QString extractURLFromString(QString text);
    Q_INVOKABLE QVariantList externalDrives() const;
    Q_INVOKABLE static bool isTestMode();
    Q_INVOKABLE QString configLocation();




Q_SIGNALS:
    void onlineStateChanged(bool isOnline);
    Q_INVOKABLE void onlineModeChanged(bool isOnline);
    Q_INVOKABLE void backspacePressed();
    Q_INVOKABLE void mediaTogglePressed();
    Q_INVOKABLE void mediaPlayPressed();
    Q_INVOKABLE void mediaPausePressed();
    Q_INVOKABLE void closing();
    Q_INVOKABLE void showBanner(QString message);
    Q_INVOKABLE void nextBackupItem();
    Q_INVOKABLE void backupCompleted();




private:
    QMap<QString, QString> mountPoints() const;
   static QStringList subdirs(const QString &dirname, bool includeHidden);


protected:
DisplayBlanking *displayBlanking;
};

#endif // QMLUTILS_H
