#Copyright (C) 2022 Allstar Software (Paul Wallace)


TARGET = sRadio
CONFIG += link_pkgconfig sailfishapp
CONFIG += sailfishapp
QT        += dbus
PKGCONFIG += mlite5
#PKGCONFIG += nemonotifications-qt5
PKGCONFIG += keepalive

QT += core gui quick qml network multimedia



SOURCES += src/sRadio.cpp \
    src/customnetworkaccessfactory.cpp \
    src/downloadmanager.cpp \
    src/imagedownload.cpp \
    src/qmlutils.cpp \
    src/settings.cpp \
    src/statfileinfo.cpp \
    src/updater.cpp

DISTFILES += qml/sRadio.qml \
    qml/AboutPage.qml \
    qml/BBCStations.qml \
    qml/BottomControlsBar.qml \
    qml/ClearHistoryArt.qml \
    qml/CustomTabButton.qml \
    qml/CustomTabButtonRow.qml \
    qml/CustomTabView.qml \
    qml/EditFavouriteDialog.qml \
    qml/EnterURLDialog.qml \
    qml/FavouritesPage.qml \
    qml/FloatingControlsButton.qml \
    qml/Genres.qml \
    qml/HistoryPage.qml \
    qml/IconButtonWithText.qml \
    qml/MainPage.qml \
    qml/MenuItemCustom.qml \
    qml/NewFolderDialog.qml \
    qml/PlayerUI.qml \
    qml/PlayerUIArtItem.qml \
    qml/PlayerUILandscape.qml \
    qml/PlayerUIPortrait.qml \
    qml/PlayerUIQuickFavsItem.qml \
    qml/RecordingProgressWidget.qml \
    qml/RecordingsPage.qml \
    qml/ScheduledRecordingPopup.qml \
    qml/SearchPage.qml \
    qml/SettingsBasePage.qml \
    qml/SleepTimerPopup.qml \
    qml/StationsPage.qml \
    qml/SubGenres.qml \
    qml/Top500.qml \
    qml/URLHistory.js \
    qml/UnsupportedOS.qml \
    qml/UpdateChecker.qml \
    qml/Utils.js \
    qml/VisualisationViewer.qml \
    qml/carmode/CarModeBBC.qml \
    qml/carmode/CarModeFavourites.qml \
    qml/carmode/CarModeGenres.qml \
    qml/carmode/CarModeHistory.qml \
    qml/carmode/CarModeListLoader.qml \
    qml/carmode/CarModeStations.qml \
    qml/carmode/CarModeSubGenre.qml \
    qml/carmode/CarModeTop500.qml \
    qml/carmode/RecentFavsWidget.qml \
    qml/cover/CoverPage.qml \
    qml/extraComponents/HomeFavouritesPanel.qml \
    qml/extraComponents/HomeFavouritesPanelTablet.qml \
    qml/extraComponents/HomeHistoryPanel.qml \
    qml/extraComponents/HomeHistoryPanelTablet.qml \
    qml/extraComponents/MPRISManager.qml \
    qml/extraComponents/MPRISManagerLegacy.qml \
    qml/extraComponents/ShareComponent.qml \
    qml/extraComponents/StationLoadingPopupPebble.qml \
    qml/extraComponents/SwipeArea.qml \
    qml/extraComponents/visPickerTutorial.qml \
    qml/pages/AdvancedSettings.qml \
    qml/pages/BackupAndRestoreFavourites.qml \
    qml/pages/BackupFavourites.qml \
    qml/pages/CustomiseSettings.qml \
    qml/pages/ImportFavourites.qml \
    qml/pages/KeyboardShortcutsPage.qml \
    qml/pages/LegacySharePage.qml \
    qml/pages/NewUpdatePage.qml\
    qml/pages/PermissionsExplainPage.qml \
    qml/pages/PlayerUIRecordingsLandscape.qml \
    qml/pages/PlayerUIRecordingsPortrait.qml \
    qml/pages/RecordingLocationPicker.qml \
    qml/pages/RecordingsPlayer.qml \
    qml/pages/Settings.qml \
    qml/pages/StationInfoPage.qml \
    qml/pages/Tutorial/Interactive.qml \
    qml/pages/Tutorial/Step2.qml \
    qml/pages/VisualisationsPickerPage.qml \
    qml/paths.js \
    qml/visualisations/Bounce.qml \
    qml/visualisations/Circles.qml \
    qml/visualisations/Dots.qml \
    qml/visualisations/FloatingGlass.qml \
    qml/visualisations/FullscreenBars.qml \
    qml/visualisations/GlassDots.qml \
    qml/visualisations/NowPlayingTextFloat.qml \
    qml/visualisations/extras/GlassDot.qml \
    qml/visualisations/pickerItems/Bounce.qml \
    qml/visualisations/pickerItems/Circles.qml \
    qml/visualisations/pickerItems/Dots.qml \
    qml/visualisations/pickerItems/FullscreenBars.qml \
    qml/visualisations/pickerItems/GlassDots.qml \
    qml/visualisations/pickerItems/NowPlayingTextFloat.qml \
    rpm/sRadio.changes.in \
    rpm/sRadio.changes.run.in \
    rpm/sRadio.spec \
    rpm/sRadio.yaml \
    translations/*.ts \
    sRadio.desktop

SAILFISHAPP_ICONS = 86x86 108x108 128x128 172x172

# to disable building translations every time, comment out the
# following CONFIG line
CONFIG += sailfishapp_i18n

# German translation is enabled as an example. If you aren't
# planning to localize your app, remember to comment out the
# following TRANSLATIONS line. And also do not forget to
# modify the localized app name in the the .desktop file.
#TRANSLATIONS += translations/sRadio-de.ts

HEADERS += \
    src/customnetworkaccessfactory.h \
    src/displayblanking.h \
    src/downloadmanager.h \
    src/imagedownload.h \
    src/qmlutils.h \
    src/setting.h \
    src/statfileinfo.h \
    src/updater.h
