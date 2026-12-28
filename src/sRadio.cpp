/*Copyright (C) 2020 Allstar Software (Paul Wallace)*/
#include <QtQuick>
#include <sailfishapp.h>
#include "setting.h"
#include <QQmlContext>
#include <QQmlEngine>
#include <QtQml>
#include <QFile>
#include <QTextStream>
#include <QTimer>
#include "qmlutils.h"
#include <QObject>
#include "customnetworkaccessfactory.h"
#include "imagedownload.h"
#include "downloadmanager.h"
#include "updater.h"


 QTextStream *out = nullptr;

 QString minimumOS = "4.0";

void logOutput(QtMsgType type, const QMessageLogContext &context, const QString &msg)
{
    QByteArray localMsg = msg.toLocal8Bit();
    QString debugdate = QDateTime::currentDateTime().toString("yyyy.MM.dd hh:mm:ss");

    switch (type) {
    case QtDebugMsg:{
        fprintf(stderr, "Debug: %s (%s:%u)\n", localMsg.constData(), context.file, context.line);
        break;
    }
    case QtInfoMsg:
        fprintf(stderr, "Info: %s (%s:%u, %s)\n", localMsg.constData(), context.file, context.line, context.function);
        break;
    case QtWarningMsg:
        fprintf(stderr, "Warning: %s (%s:%u, %s)\n", localMsg.constData(), context.file, context.line, context.function);
        break;
    case QtCriticalMsg:
        fprintf(stderr, "Critical: %s (%s:%u, %s)\n", localMsg.constData(), context.file, context.line, context.function);
        break;
    case QtFatalMsg:
        fprintf(stderr, "Fatal: %s (%s:%u, %s)\n", localMsg.constData(), context.file, context.line, context.function);
        break;
    }
     QFile outFile(QStandardPaths::writableLocation(QStandardPaths::AppDataLocation)+ "/debug.txt");
     outFile.open(QIODevice::WriteOnly | QIODevice::Append);
     QTextStream ts(&outFile);
     ts  << debugdate << "\n" <<  "\n"  <<localMsg << endl;
}


int main(int argc, char *argv[])
{
    QGuiApplication *app = SailfishApp::application(argc, argv);
    Setting* set = new Setting;
    if(set->getSystemSetting("logToFile", "")== "true"){
        qInstallMessageHandler(logOutput);
    }
    delete set;
    QQuickView *view = SailfishApp::createView();

    //Getting seg fault with custom NAM at the moment
    // CustomNetworkManagerFactory* myNetworkAccessManagerFactory = new CustomNetworkManagerFactory(app);
    // view->engine()->setNetworkAccessManagerFactory(myNetworkAccessManagerFactory);

    qmlRegisterType<Setting> ("AppSettings", 1, 0, "AppSettings");

    qmlRegisterType<QMLUtils> ("QMLUtils", 1, 0, "QMLUtils");

    qmlRegisterType<DownloadManager> ("DownloadManager", 1, 0, "DownloadManager");

    qmlRegisterType<Updater> ("UpdateManager", 1, 0, "UpdateManager");

    qmlRegisterType<ImageDownload> ("ImageDownloader", 1 , 0, "ImageDownloader");

    QCoreApplication::setOrganizationName(QStringLiteral("AllstarSoftware"));

    QCoreApplication::setApplicationName(QStringLiteral("sRadio"));

    if(QMLUtils::getOSVersion() < minimumOS){view->setSource(SailfishApp::pathTo("qml/UnsupportedOS.qml"));}

    else{
    view->setSource(SailfishApp::pathTo("qml/sRadio.qml"));}
    view->showFullScreen();
    return app->exec();
}


QString homePath(){return QDir::homePath();}
