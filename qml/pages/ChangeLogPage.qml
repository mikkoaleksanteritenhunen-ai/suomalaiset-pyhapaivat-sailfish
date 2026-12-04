import QtQuick 2.6
import Sailfish.Silica 1.0

Page {
    id: page

    allowedOrientations: Orientation.All

    SilicaFlickable {
        id: flickable
        anchors.fill: parent
        contentHeight: changeLogColumn.height + Theme.paddingLarge

        VerticalScrollDecorator {
            flickable: flickable
        }

        Column {
            id: changeLogColumn
            width: parent.width
            spacing: Theme.paddingLarge

            PageHeader {
                title: qsTr("Muutosloki")
            }

            SectionHeader {
                text: qsTr("Versio 0.6")
            }

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                wrapMode: Text.WordWrap
                text: qsTr(
                    "• Päivitetty sovelluksen versioksi 0.6
" +
                    "• Korjattu asetussivun QML-syntaksivirheet
" +
                    "• Parannettu kielivalinnan tallennusta ja sovelluksen uudelleenkäynnistystä
" +
                    "• Lisätty ukrainan kieli kielivalikkoon
" +
                    "• Parannettu asetusten turvallista lukemista DConfista
" +
                    "• Lisätty asetusten palautus oletusarvoihin
" +
                    "• Korjattu iCalendar-viennin C++-taustapalvelun käyttöönotto
" +
                    "• Parannettu ICS-tiedostojen UTF-8-tukea ja koko päivän tapahtumia
" +
                    "• Parannettu vietyjen ICS-tiedostojen avaamista kalenterisovelluksessa
" +
                    "• Päivitetty CMake-rakennus kalenteriviennin ja käännösten tueksi
" +
                    "• Lisätty erillinen muutoslokisivu"
                )
            }

            SectionHeader {
                text: qsTr("Versio 0.5")
            }

            Label {
                width: parent.width - Theme.horizontalPageMargin * 2
                anchors.horizontalCenter: parent.horizontalCenter
                wrapMode: Text.WordWrap
                text: qsTr(
                    "• Päivitetty sovelluksen versioksi 0.5
" +
                    "• Lisätty uusi Vie kalenteriin -sivu
" +
                    "• Lisätty pyhäpäivien vienti iCalendar ICS -tiedostoon
" +
                    "• Lisätty liputuspäivien vienti iCalendar ICS -tiedostoon
" +
                    "• Lisätty pyhäpäivien ja liputuspäivien vienti samaan ICS-tiedostoon
" +
                    "• Lisätty vietävän vuoden valinta
" +
                    "• Lisätty vietävien tapahtumatyyppien valinta
" +
                    "• Lisätty ICS-tiedostonimen automaattinen muodostaminen
" +
                    "• Lisätty ICS-tiedostojen tallentaminen Downloads-hakemistoon
" +
                    "• Lisätty viedyn ICS-tiedoston avaaminen kalenterisovelluksessa
" +
                    "• Lisätty tapahtumille pysyvät UID-tunnisteet
" +
                    "• Lisätty tapahtumille iCalendar-kategoriat ja kuvaukset
" +
                    "• Lisätty koko päivän tapahtumien DTSTART- ja DTEND-arvot
" +
                    "• Lisätty UTF-8-tuki vietäville tapahtumatiedoille
" +
                    "• Lisätty CalendarExporter C++ -taustaluokka
" +
                    "• Lisätty calendarexporter.cpp-lähdetiedosto
" +
                    "• Lisätty calendarexporter.h-otsikkotiedosto
" +
                    "• Lisätty CalendarExportPage.qml-sivu
" +
                    "• Lisätty HolidayData.js-tapahtumalaskentakirjasto
" +
                    "• Lisätty kalenterivientisivu sovelluksen vetovalikkoon"
                )
            }

            Item {
                width: 1
                height: Theme.paddingLarge
            }
        }
    }
}
