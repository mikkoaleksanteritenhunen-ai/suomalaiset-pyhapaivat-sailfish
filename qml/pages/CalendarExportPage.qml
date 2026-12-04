import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/HolidayData.js" as HolidayData

Page {
    id: page

    allowedOrientations: Orientation.All

    property int exportYear: (new Date()).getFullYear()
    property bool includeHolidays: true
    property bool includeFlagDays: true
    property string resultMessage: ""
    property bool exportSuccessful: false
    property bool exporting: false

    function pad2(value) {
        return value < 10 ? "0" + value : value.toString()
    }

    function icsDate(year, month, day) {
        return year.toString() + pad2(month) + pad2(day)
    }

    function makeUid(type, year, month, day) {
        return type + "-" + year + "-" + pad2(month) + "-"
                + pad2(day) + "@suomalaisetpyhapaivat"
    }

    function buildExportEvents() {
        var events = []

        for (var month = 1; month <= 12; ++month) {
            var dayCount = new Date(exportYear, month, 0).getDate()

            for (var day = 1; day <= dayCount; ++day) {
                if (includeHolidays) {
                    var holiday = HolidayData.holidayName(exportYear, month, day)

                    if (holiday !== undefined && holiday !== null && holiday !== "") {
                        events.push({
                            "uid": makeUid("holiday", exportYear, month, day),
                            "date": icsDate(exportYear, month, day),
                            "name": holiday,
                            "description": qsTr("Suomalainen pyhäpäivä"),
                            "category": qsTr("Pyhäpäivät")
                        })
                    }
                }

                if (includeFlagDays) {
                    var flagDay = HolidayData.flagDayName(exportYear, month, day)

                    if (flagDay !== undefined && flagDay !== null && flagDay !== "") {
                        events.push({
                            "uid": makeUid("flagday", exportYear, month, day),
                            "date": icsDate(exportYear, month, day),
                            "name": flagDay,
                            "description": qsTr("Suomen liputuspäivä"),
                            "category": qsTr("Liputuspäivät")
                        })
                    }
                }
            }
        }

        console.log("ICAL: muodostettu tapahtumamäärä:", events.length)
        return events
    }

    function exportFileName() {
        if (includeHolidays && includeFlagDays)
            return "suomen-pyha-ja-liputuspaivat-" + exportYear + ".ics"

        if (includeHolidays)
            return "suomen-pyhapaivat-" + exportYear + ".ics"

        return "suomen-liputuspaivat-" + exportYear + ".ics"
    }

    function exportCalendar() {
        console.log("ICAL: exportCalendar käynnistyi")

        resultMessage = qsTr("Vientiä valmistellaan...")
        exportSuccessful = false
        exporting = true

        if (!includeHolidays && !includeFlagDays) {
            resultMessage = qsTr("Valitse vähintään yksi vietävä tapahtumatyyppi.")
            exporting = false
            return
        }

        if (typeof calendarExporter === "undefined") {
            console.log("ICAL-VIRHE: calendarExporter puuttuu QML-kontekstista")
            resultMessage = qsTr("Kalenterin vientipalvelua ei ole rekisteröity sovellukseen.")
            exporting = false
            return
        }

        console.log("ICAL: calendarExporter löytyi")

        var events
        try {
            events = buildExportEvents()
        } catch (error) {
            console.log("ICAL-VIRHE: tapahtumien muodostaminen epäonnistui:", error)
            resultMessage = qsTr("Tapahtumien muodostaminen epäonnistui: %1").arg(error)
            exporting = false
            return
        }

        if (events.length === 0) {
            resultMessage = qsTr("Valitulle vuodelle ei löytynyt tapahtumia.")
            exporting = false
            return
        }

        var fileName = exportFileName()
        console.log("ICAL: tiedostonimi:", fileName)

        try {
            exportSuccessful = calendarExporter.exportEvents(fileName, events)
        } catch (error) {
            console.log("ICAL-VIRHE: exportEvents-kutsu epäonnistui:", error)
            resultMessage = qsTr("Vientipalvelun kutsuminen epäonnistui: %1").arg(error)
            exporting = false
            return
        }

        exporting = false

        console.log("ICAL: vientitulos:", exportSuccessful)
        console.log("ICAL: tallennuspolku:", calendarExporter.lastFilePath)
        console.log("ICAL: virhe:", calendarExporter.lastError)

        if (exportSuccessful) {
            resultMessage = qsTr("%1 tapahtumaa vietiin tiedostoon:\n%2")
                    .arg(events.length)
                    .arg(calendarExporter.lastFilePath)
        } else {
            resultMessage = calendarExporter.lastError !== ""
                    ? calendarExporter.lastError
                    : qsTr("iCalendar-tiedoston luominen epäonnistui ilman tarkempaa virheilmoitusta.")
        }
    }

    SilicaFlickable {
        id: flickable
        anchors.fill: parent
        contentHeight: exportColumn.height + Theme.paddingLarge

        VerticalScrollDecorator {
            flickable: flickable
        }

        Column {
            id: exportColumn
            width: parent.width
            spacing: Theme.paddingMedium

            PageHeader {
                title: qsTr("Vie kalenteriin")
            }

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                wrapMode: Text.WordWrap
                text: qsTr("Luo iCalendar-tiedosto valitun vuoden pyhäpäivistä, "
                           + "liputuspäivistä tai molemmista.")
            }

            SectionHeader {
                text: qsTr("Vuosi")
            }

            Row {
                id: yearRow
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: Theme.paddingSmall

                Button {
                    width: (yearRow.width - yearRow.spacing * 2) / 3
                    text: qsTr("Edellinen")
                    onClicked: {
                        exportYear -= 1
                        resultMessage = ""
                        exportSuccessful = false
                    }
                }

                Label {
                    width: (yearRow.width - yearRow.spacing * 2) / 3
                    height: parent.height
                    verticalAlignment: Text.AlignVCenter
                    horizontalAlignment: Text.AlignHCenter
                    font.bold: true
                    font.pixelSize: Theme.fontSizeLarge
                    text: exportYear.toString()
                }

                Button {
                    width: (yearRow.width - yearRow.spacing * 2) / 3
                    text: qsTr("Seuraava")
                    onClicked: {
                        exportYear += 1
                        resultMessage = ""
                        exportSuccessful = false
                    }
                }
            }

            Button {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Kuluva vuosi")
                onClicked: {
                    exportYear = (new Date()).getFullYear()
                    resultMessage = ""
                    exportSuccessful = false
                }
            }

            SectionHeader {
                text: qsTr("Vietävät tapahtumat")
            }

            TextSwitch {
                width: parent.width
                text: qsTr("Pyhäpäivät")
                description: qsTr("Lisää vuoden suomalaiset pyhäpäivät.")
                checked: includeHolidays
                onClicked: {
                    includeHolidays = checked
                    resultMessage = ""
                    exportSuccessful = false
                }
            }

            TextSwitch {
                width: parent.width
                text: qsTr("Liputuspäivät")
                description: qsTr("Lisää vuoden suomalaiset liputuspäivät.")
                checked: includeFlagDays
                onClicked: {
                    includeFlagDays = checked
                    resultMessage = ""
                    exportSuccessful = false
                }
            }

            SectionHeader {
                text: qsTr("Tiedosto")
            }

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WrapAnywhere
                color: Theme.secondaryColor
                text: exportFileName()
            }

            Button {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: exporting ? qsTr("Luodaan tiedostoa...")
                                : qsTr("Luo iCalendar-tiedosto")
                enabled: !exporting && (includeHolidays || includeFlagDays)
                onClicked: {
                    console.log("ICAL: vientipainiketta painettiin")
                    resultMessage = qsTr("Painikkeen painallus havaittiin. Vienti käynnistyy...")
                    exportSuccessful = false
                    exportCalendar()
                }
            }

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: exporting
                running: exporting
                size: BusyIndicatorSize.Medium
            }

            Label {
                visible: resultMessage !== ""
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WrapAnywhere
                color: exportSuccessful ? Theme.highlightColor : Theme.errorColor
                text: resultMessage
            }

            Button {
                visible: exportSuccessful
                         && typeof calendarExporter !== "undefined"
                         && calendarExporter.lastFilePath !== ""
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Avaa tiedosto kalenterissa")
                onClicked: {
                    console.log("ICAL: avataan tiedosto:", calendarExporter.lastFilePath)
                    if (!calendarExporter.openExportedFile()) {
                        exportSuccessful = false
                        resultMessage = calendarExporter.lastError
                    }
                }
            }

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                color: Theme.secondaryColor
                font.pixelSize: Theme.fontSizeSmall
                text: qsTr("Tiedosto tallennetaan laitteen Downloads-hakemistoon.")
            }

            Item {
                width: 1
                height: Theme.paddingLarge
            }
        }
    }
}
