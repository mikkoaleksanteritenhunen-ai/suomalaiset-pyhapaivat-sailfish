import QtQuick 2.6
import Sailfish.Silica 1.0
import Nemo.Configuration 1.0
import Nemo.Notifications 1.0

Page {
    id: page

    allowedOrientations: Orientation.All

    property bool pageReady: false
    property bool languageComboReady: false
    property bool holidayColorComboReady: false
    property bool flagDayColorComboReady: false
    property bool languageChanged: false
    property bool restartInProgress: false

    /*
     * ConfigurationValue lukee DConf-arvot asynkronisesti.
     * Pieni viive estää valitsimia kirjoittamasta oletusarvoja
     * ennen tallennettujen arvojen lukemista.
     */
    Timer {
        id: settingsReadyTimer
        interval: 150
        repeat: false
        onTriggered: {
            languageCombo.currentIndex = languageIndex()
            holidayColorCombo.currentIndex = holidayColorIndex()
            flagDayColorCombo.currentIndex = flagDayColorIndex()
            pageReady = true
            languageComboReady = true
            holidayColorComboReady = true
            flagDayColorComboReady = true
        }
    }

    /*
     * C++-pääohjelma lukee restartRequested-arvon
     * Qt.quit()-kutsun jälkeen ja käynnistää sovelluksen uudelleen.
     */
    Timer {
        id: applicationQuitTimer
        interval: 1000
        repeat: false
        onTriggered: Qt.quit()
    }

    ConfigurationValue { id: languageSetting; key: "/apps/suomalaisetpyhapaivat/language"; defaultValue: "system" }
    ConfigurationValue { id: restartRequestedSetting; key: "/apps/suomalaisetpyhapaivat/restartRequested"; defaultValue: false }
    ConfigurationValue { id: showStartupSummarySetting; key: "/apps/suomalaisetpyhapaivat/showStartupSummary"; defaultValue: true }
    ConfigurationValue { id: highlightHolidaysSetting; key: "/apps/suomalaisetpyhapaivat/highlightHolidays"; defaultValue: true }
    ConfigurationValue { id: highlightWeekendsSetting; key: "/apps/suomalaisetpyhapaivat/highlightWeekends"; defaultValue: true }
    ConfigurationValue { id: showFlagDaysSetting; key: "/apps/suomalaisetpyhapaivat/showFlagDays"; defaultValue: true }
    ConfigurationValue { id: showWeekNumbersSetting; key: "/apps/suomalaisetpyhapaivat/showWeekNumbers"; defaultValue: true }
    ConfigurationValue { id: highlightTodaySetting; key: "/apps/suomalaisetpyhapaivat/highlightToday"; defaultValue: true }
    ConfigurationValue { id: showNextHolidaySetting; key: "/apps/suomalaisetpyhapaivat/showNextHoliday"; defaultValue: true }
    ConfigurationValue { id: showNextFlagDaySetting; key: "/apps/suomalaisetpyhapaivat/showNextFlagDay"; defaultValue: true }
    ConfigurationValue { id: dimPastDaysSetting; key: "/apps/suomalaisetpyhapaivat/dimPastDays"; defaultValue: false }
    ConfigurationValue { id: largeCalendarSetting; key: "/apps/suomalaisetpyhapaivat/largeCalendar"; defaultValue: true }
    ConfigurationValue { id: liveSearchSetting; key: "/apps/suomalaisetpyhapaivat/liveSearch"; defaultValue: true }
    ConfigurationValue { id: showResultCountSetting; key: "/apps/suomalaisetpyhapaivat/showResultCount"; defaultValue: true }
    ConfigurationValue { id: highlightSearchTermsSetting; key: "/apps/suomalaisetpyhapaivat/highlightSearchTerms"; defaultValue: true }
    ConfigurationValue { id: holidayColorSetting; key: "/apps/suomalaisetpyhapaivat/holidayColor"; defaultValue: "#C62828" }
    ConfigurationValue { id: flagDayColorSetting; key: "/apps/suomalaisetpyhapaivat/flagDayColor"; defaultValue: "#005BBB" }
    ConfigurationValue { id: holidayNotificationSetting; key: "/apps/suomalaisetpyhapaivat/holidayNotification"; defaultValue: false }
    ConfigurationValue { id: flagDayNotificationSetting; key: "/apps/suomalaisetpyhapaivat/flagDayNotification"; defaultValue: false }
    ConfigurationValue { id: startupNotificationSetting; key: "/apps/suomalaisetpyhapaivat/startupNotification"; defaultValue: false }

    Notification {
        id: testNotification
        appName: qsTr("Suomalaiset Pyhäpäivät")
        summary: qsTr("Testi-ilmoitus")
        body: qsTr("Sovelluksen ilmoitukset toimivat.")
    }

    function settingBoolean(value, fallbackValue) {
        if (value === undefined || value === null)
            return fallbackValue
        if (typeof value === "boolean")
            return value
        if (typeof value === "number")
            return value !== 0

        var normalizedValue = String(value).toLowerCase().trim()
        if (normalizedValue === "true" || normalizedValue === "1"
                || normalizedValue === "yes" || normalizedValue === "on")
            return true
        if (normalizedValue === "false" || normalizedValue === "0"
                || normalizedValue === "no" || normalizedValue === "off"
                || normalizedValue === "")
            return false
        return fallbackValue
    }

    function normalizedLanguage(value) {
        if (value === undefined || value === null)
            return "system"
        var language = String(value).toLowerCase().trim()
        if (language === "no")
            language = "nb"
        switch (language) {
        case "fi": case "da": case "de": case "en": case "es":
        case "et": case "fr": case "it": case "nb": case "ru":
        case "sv": case "uk":
            return language
        default:
            return "system"
        }
    }

    function languageIndex() {
        switch (normalizedLanguage(languageSetting.value)) {
        case "fi": return 1
        case "da": return 2
        case "de": return 3
        case "en": return 4
        case "es": return 5
        case "et": return 6
        case "fr": return 7
        case "it": return 8
        case "nb": return 9
        case "ru": return 10
        case "sv": return 11
        case "uk": return 12
        default: return 0
        }
    }

    function languageCode(index) {
        switch (index) {
        case 1: return "fi"
        case 2: return "da"
        case 3: return "de"
        case 4: return "en"
        case 5: return "es"
        case 6: return "et"
        case 7: return "fr"
        case 8: return "it"
        case 9: return "nb"
        case 10: return "ru"
        case 11: return "sv"
        case 12: return "uk"
        default: return "system"
        }
    }

    function holidayColorValue() {
        var value = holidayColorSetting.value
        return value === undefined || value === null || String(value).trim().length === 0
                ? "#C62828" : String(value).toUpperCase()
    }

    function flagDayColorValue() {
        var value = flagDayColorSetting.value
        return value === undefined || value === null || String(value).trim().length === 0
                ? "#005BBB" : String(value).toUpperCase()
    }

    function holidayColorIndex() {
        switch (holidayColorValue()) {
        case "#EF6C00": return 1
        case "#7B1FA2": return 2
        case "#2E7D32": return 3
        default: return 0
        }
    }

    function flagDayColorIndex() {
        switch (flagDayColorValue()) {
        case "#039BE5": return 1
        case "#00838F": return 2
        case "#2E7D32": return 3
        default: return 0
        }
    }

    function setHolidayColor(index) {
        switch (index) {
        case 1: holidayColorSetting.value = "#EF6C00"; break
        case 2: holidayColorSetting.value = "#7B1FA2"; break
        case 3: holidayColorSetting.value = "#2E7D32"; break
        default: holidayColorSetting.value = "#C62828"; break
        }
    }

    function setFlagDayColor(index) {
        switch (index) {
        case 1: flagDayColorSetting.value = "#039BE5"; break
        case 2: flagDayColorSetting.value = "#00838F"; break
        case 3: flagDayColorSetting.value = "#2E7D32"; break
        default: flagDayColorSetting.value = "#005BBB"; break
        }
    }

    function resetSettings() {
        pageReady = false
        languageComboReady = false
        holidayColorComboReady = false
        flagDayColorComboReady = false
        settingsReadyTimer.stop()
        applicationQuitTimer.stop()

        languageSetting.value = "system"
        restartRequestedSetting.value = false
        showStartupSummarySetting.value = true
        highlightHolidaysSetting.value = true
        highlightWeekendsSetting.value = true
        showFlagDaysSetting.value = true
        showWeekNumbersSetting.value = true
        highlightTodaySetting.value = true
        showNextHolidaySetting.value = true
        showNextFlagDaySetting.value = true
        dimPastDaysSetting.value = false
        largeCalendarSetting.value = true
        liveSearchSetting.value = true
        showResultCountSetting.value = true
        highlightSearchTermsSetting.value = true
        holidayColorSetting.value = "#C62828"
        flagDayColorSetting.value = "#005BBB"
        holidayNotificationSetting.value = false
        flagDayNotificationSetting.value = false
        startupNotificationSetting.value = false

        languageChanged = true
        restartInProgress = false
        settingsReadyTimer.restart()
    }

    Component.onCompleted: {
        pageReady = false
        languageComboReady = false
        holidayColorComboReady = false
        flagDayColorComboReady = false
        languageChanged = false
        restartInProgress = false
        settingsReadyTimer.stop()
        applicationQuitTimer.stop()

        /* Tyhjennä edellisestä käynnistyksestä mahdollisesti jäänyt pyyntö. */
        restartRequestedSetting.value = false
        settingsReadyTimer.start()
    }

    SilicaFlickable {
        anchors.fill: parent
        contentHeight: contentColumn.height + Theme.paddingLarge

        PullDownMenu {
            MenuItem { text: qsTr("Palauta oletusasetukset"); onClicked: resetSettings() }
            MenuItem { text: qsTr("Etusivu"); onClicked: pageStack.clear() }
            MenuItem { text: qsTr("Haku"); onClicked: pageStack.push(Qt.resolvedUrl("SearchPage.qml")) }
            MenuItem { text: qsTr("Suomen liputuspäivät"); onClicked: pageStack.push(Qt.resolvedUrl("FlagDaysPage.qml")) }
            MenuItem { text: qsTr("Vuoden pyhäpäivät"); onClicked: pageStack.push(Qt.resolvedUrl("YearHolidaysPage.qml")) }
            MenuItem { text: qsTr("Tietoa sovelluksesta"); onClicked: pageStack.push(Qt.resolvedUrl("AboutPage.qml")) }
        }

        VerticalScrollDecorator {}

        Column {
            id: contentColumn
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader { title: qsTr("Asetukset") }
            SectionHeader { text: qsTr("Kieli") }

            ComboBox {
                id: languageCombo
                width: parent.width
                label: qsTr("Sovelluksen kieli")
                menu: ContextMenu {
                    MenuItem { text: qsTr("Järjestelmän kieli") }
                    MenuItem { text: "Suomi" }
                    MenuItem { text: "Dansk" }
                    MenuItem { text: "Deutsch" }
                    MenuItem { text: "English" }
                    MenuItem { text: "Español" }
                    MenuItem { text: "Eesti" }
                    MenuItem { text: "Français" }
                    MenuItem { text: "Italiano" }
                    MenuItem { text: "Norsk bokmål" }
                    MenuItem { text: "Русский" }
                    MenuItem { text: "Svenska" }
                    MenuItem { text: "Українська" }
                }
                onCurrentIndexChanged: {
                    if (!languageComboReady || currentIndex < 0 || currentIndex > 12)
                        return
                    var selectedLanguage = languageCode(currentIndex)
                    if (normalizedLanguage(languageSetting.value) === selectedLanguage)
                        return
                    languageSetting.value = selectedLanguage
                    languageChanged = true
                    restartInProgress = false
                    console.log("Kieliasetus tallennettu:", selectedLanguage)
                }
            }

            Label {
                visible: languageChanged
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: Theme.highlightColor
                text: qsTr("Kielivalinta on tallennettu. Sovellus käynnistetään uudelleen, jotta uusi kieli otetaan käyttöön.")
            }

            Button {
                visible: languageChanged
                enabled: !restartInProgress
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: restartInProgress ? qsTr("Käynnistetään uudelleen...") : qsTr("Käynnistä sovellus uudelleen")
                onClicked: {
                    if (restartInProgress)
                        return
                    restartInProgress = true
                    languageSetting.value = languageCode(languageCombo.currentIndex)
                    restartRequestedSetting.value = true
                    applicationQuitTimer.restart()
                }
            }

            BusyIndicator {
                visible: restartInProgress
                running: visible
                size: BusyIndicatorSize.Medium
                anchors.horizontalCenter: parent.horizontalCenter
            }

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                wrapMode: Text.WordWrap
                color: Theme.secondaryColor
                text: qsTr("Järjestelmän kieli käyttää laitteen kieliasetusta. Jos järjestelmän kielelle ei ole käännöstä, käytetään suomea.")
            }

            SectionHeader { text: qsTr("Kalenteri") }
            TextSwitch { text: qsTr("Näytä käynnistysyhteenveto"); checked: settingBoolean(showStartupSummarySetting.value, true); onClicked: showStartupSummarySetting.value = checked }
            TextSwitch { text: qsTr("Korosta pyhäpäivät"); checked: settingBoolean(highlightHolidaysSetting.value, true); onClicked: highlightHolidaysSetting.value = checked }
            TextSwitch { text: qsTr("Korosta viikonloput"); checked: settingBoolean(highlightWeekendsSetting.value, true); onClicked: highlightWeekendsSetting.value = checked }
            TextSwitch { text: qsTr("Näytä liputuspäivät"); checked: settingBoolean(showFlagDaysSetting.value, true); onClicked: showFlagDaysSetting.value = checked }
            TextSwitch { text: qsTr("Näytä viikkonumerot"); checked: settingBoolean(showWeekNumbersSetting.value, true); onClicked: showWeekNumbersSetting.value = checked }
            TextSwitch { text: qsTr("Korosta tämä päivä"); checked: settingBoolean(highlightTodaySetting.value, true); onClicked: highlightTodaySetting.value = checked }
            TextSwitch { text: qsTr("Näytä seuraava pyhäpäivä"); checked: settingBoolean(showNextHolidaySetting.value, true); onClicked: showNextHolidaySetting.value = checked }
            TextSwitch { text: qsTr("Näytä seuraava liputuspäivä"); checked: settingBoolean(showNextFlagDaySetting.value, true); onClicked: showNextFlagDaySetting.value = checked }
            TextSwitch { text: qsTr("Himmennä menneet päivät"); checked: settingBoolean(dimPastDaysSetting.value, false); onClicked: dimPastDaysSetting.value = checked }
            TextSwitch { text: qsTr("Suuri kalenteri"); checked: settingBoolean(largeCalendarSetting.value, true); onClicked: largeCalendarSetting.value = checked }

            SectionHeader { text: qsTr("Värit") }
            ComboBox {
                id: holidayColorCombo
                width: parent.width
                label: qsTr("Pyhäpäivän väri")
                menu: ContextMenu {
                    MenuItem { text: qsTr("Punainen") }
                    MenuItem { text: qsTr("Oranssi") }
                    MenuItem { text: qsTr("Violetti") }
                    MenuItem { text: qsTr("Vihreä") }
                }
                onCurrentIndexChanged: {
                    if (holidayColorComboReady && currentIndex >= 0 && currentIndex <= 3)
                        setHolidayColor(currentIndex)
                }
            }
            ComboBox {
                id: flagDayColorCombo
                width: parent.width
                label: qsTr("Liputuspäivän väri")
                menu: ContextMenu {
                    MenuItem { text: qsTr("Sininen") }
                    MenuItem { text: qsTr("Vaaleansininen") }
                    MenuItem { text: qsTr("Turkoosi") }
                    MenuItem { text: qsTr("Vihreä") }
                }
                onCurrentIndexChanged: {
                    if (flagDayColorComboReady && currentIndex >= 0 && currentIndex <= 3)
                        setFlagDayColor(currentIndex)
                }
            }

            SectionHeader { text: qsTr("Haku") }
            TextSwitch { text: qsTr("Hae kirjoitettaessa"); checked: settingBoolean(liveSearchSetting.value, true); onClicked: liveSearchSetting.value = checked }
            TextSwitch { text: qsTr("Näytä tulosten määrä"); checked: settingBoolean(showResultCountSetting.value, true); onClicked: showResultCountSetting.value = checked }
            TextSwitch { text: qsTr("Korosta hakusanat"); checked: settingBoolean(highlightSearchTermsSetting.value, true); onClicked: highlightSearchTermsSetting.value = checked }

            SectionHeader { text: qsTr("Ilmoitukset") }
            TextSwitch { text: qsTr("Pyhäpäiväilmoitukset"); checked: settingBoolean(holidayNotificationSetting.value, false); onClicked: holidayNotificationSetting.value = checked }
            TextSwitch { text: qsTr("Liputuspäiväilmoitukset"); checked: settingBoolean(flagDayNotificationSetting.value, false); onClicked: flagDayNotificationSetting.value = checked }
            TextSwitch { text: qsTr("Käynnistysilmoitus"); checked: settingBoolean(startupNotificationSetting.value, false); onClicked: startupNotificationSetting.value = checked }

            Button {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Lähetä testi-ilmoitus")
                onClicked: testNotification.publish()
            }
        }
    }
}
