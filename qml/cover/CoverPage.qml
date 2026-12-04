import QtQuick 2.6
import Sailfish.Silica 1.0
import "../js/HolidayData.js" as HolidayData

CoverBackground {
    id: cover

    /*
     * Näytettävä päivämäärä tallennetaan millisekunteina.
     * Tämä toimii luotettavasti Sailfish OS:n Qt 5 -ympäristössä.
     */
    property double displayedDateTime: 0
    property bool followCurrentDate: true

    property string selectedHolidayName: ""
    property string selectedFlagDayName: ""

    property double nextHolidayDateTime: -1
    property string nextHolidayName: ""

    property double nextFlagDayDateTime: -1
    property string nextFlagDayName: ""

    property real flagProgress: 0.0
    property bool flagRaised: false

    readonly property bool selectedDateHasHoliday:
            selectedHolidayName.length > 0

    readonly property bool selectedDateHasFlagDay:
            selectedFlagDayName.length > 0

    readonly property bool selectedDateHasEvent:
            selectedDateHasHoliday ||
            selectedDateHasFlagDay

    readonly property bool displayedDateIsToday:
            sameDate(
                dateFromMilliseconds(displayedDateTime),
                new Date()
            )

    function validDate(dateValue) {
        return dateValue !== undefined &&
               dateValue !== null &&
               typeof dateValue.getTime === "function" &&
               !isNaN(dateValue.getTime())
    }

    function dateFromMilliseconds(milliseconds) {
        var dateValue = new Date(milliseconds)

        if (!validDate(dateValue))
            return new Date()

        return dateValue
    }

    function startOfDay(dateValue) {
        var safeDate = dateValue

        if (!validDate(safeDate))
            safeDate = new Date()

        return new Date(
            safeDate.getFullYear(),
            safeDate.getMonth(),
            safeDate.getDate(),
            0,
            0,
            0,
            0
        )
    }

    function sameDate(firstDate, secondDate) {
        if (!validDate(firstDate) ||
                !validDate(secondDate)) {
            return false
        }

        return firstDate.getFullYear() ===
                   secondDate.getFullYear() &&
               firstDate.getMonth() ===
                   secondDate.getMonth() &&
               firstDate.getDate() ===
                   secondDate.getDate()
    }

    function dateWithOffset(dateValue, days) {
        if (!validDate(dateValue))
            return new Date()

        return new Date(
            dateValue.getFullYear(),
            dateValue.getMonth(),
            dateValue.getDate() + days,
            0,
            0,
            0,
            0
        )
    }

    function pad2(value) {
        return value < 10
                ? "0" + value
                : value.toString()
    }

    function formatDate(dateValue) {
        if (!validDate(dateValue))
            return ""

        return pad2(dateValue.getDate()) + "." +
               pad2(dateValue.getMonth() + 1) + "." +
               dateValue.getFullYear()
    }

    function holidayNameForDate(dateValue) {
        if (!validDate(dateValue))
            return ""

        /*
         * HolidayData.holidayName() käyttää kuukausia 1–12.
         * JavaScript Date käyttää kuukausia 0–11.
         */
        var name = HolidayData.holidayName(
            dateValue.getFullYear(),
            dateValue.getMonth() + 1,
            dateValue.getDate()
        )

        if (name === undefined || name === null)
            return ""

        return String(name)
    }

    function flagDayNameForDate(dateValue) {
        if (!validDate(dateValue))
            return ""

        var name = HolidayData.flagDayName(
            dateValue.getFullYear(),
            dateValue.getMonth() + 1,
            dateValue.getDate()
        )

        if (name === undefined || name === null)
            return ""

        return String(name)
    }

    function findNextHoliday(startDate) {
        if (!validDate(startDate)) {
            return {
                name: "",
                dateTime: -1
            }
        }

        var searchDate = startOfDay(startDate)
        var maximumDays = 366 * 5

        for (var index = 0;
                index <= maximumDays;
                index++) {
            var name = holidayNameForDate(searchDate)

            if (name.length > 0) {
                return {
                    name: name,
                    dateTime: searchDate.getTime()
                }
            }

            searchDate = dateWithOffset(
                searchDate,
                1
            )
        }

        return {
            name: "",
            dateTime: -1
        }
    }

    function findNextFlagDay(startDate) {
        if (!validDate(startDate)) {
            return {
                name: "",
                dateTime: -1
            }
        }

        var searchDate = startOfDay(startDate)
        var maximumDays = 366 * 5

        for (var index = 0;
                index <= maximumDays;
                index++) {
            var name = flagDayNameForDate(searchDate)

            if (name.length > 0) {
                return {
                    name: name,
                    dateTime: searchDate.getTime()
                }
            }

            searchDate = dateWithOffset(
                searchDate,
                1
            )
        }

        return {
            name: "",
            dateTime: -1
        }
    }

    function updateCover() {
        var selectedDate = startOfDay(
            dateFromMilliseconds(displayedDateTime)
        )

        if (!validDate(selectedDate)) {
            console.log(
                "CoverPage: virheellinen näytettävä päivämäärä"
            )
            return
        }

        displayedDateTime = selectedDate.getTime()

        /*
         * Valitun päivän tiedot haetaan HolidayData.js-tiedostosta.
         */
        selectedHolidayName =
                holidayNameForDate(selectedDate)

        selectedFlagDayName =
                flagDayNameForDate(selectedDate)

        /*
         * Seuraavat tapahtumat etsitään valittua päivää
         * seuraavasta kalenteripäivästä lähtien.
         */
        var followingDate = dateWithOffset(
            selectedDate,
            1
        )

        var holidayResult =
                findNextHoliday(followingDate)

        var flagDayResult =
                findNextFlagDay(followingDate)

        nextHolidayName = holidayResult.name
        nextHolidayDateTime = holidayResult.dateTime

        nextFlagDayName = flagDayResult.name
        nextFlagDayDateTime = flagDayResult.dateTime

        console.log(
            "CoverPage: päivä:",
            formatDate(selectedDate),
            "pyhäpäivä:",
            selectedHolidayName,
            "liputuspäivä:",
            selectedFlagDayName,
            "seuraava pyhäpäivä:",
            nextHolidayName,
            "seuraava liputuspäivä:",
            nextFlagDayName
        )

        restartFlagAnimation()
    }

    function moveToNextDay() {
        var currentDate = startOfDay(
            dateFromMilliseconds(displayedDateTime)
        )

        var nextDate = dateWithOffset(
            currentDate,
            1
        )

        if (!validDate(nextDate)) {
            console.log(
                "CoverPage: seuraavaan päivään siirtyminen epäonnistui"
            )
            return
        }

        followCurrentDate = false
        displayedDateTime = nextDate.getTime()

        console.log(
            "CoverPage: siirrytään päivään:",
            formatDate(nextDate)
        )

        updateCover()
    }

    function moveToToday() {
        var today = startOfDay(new Date())

        followCurrentDate = true
        displayedDateTime = today.getTime()

        console.log(
            "CoverPage: palataan päivään:",
            formatDate(today)
        )

        updateCover()
    }

    function restartFlagAnimation() {
        raiseTimer.stop()

        flagProgress = 0.0
        flagRaised = false

        if (selectedDateHasFlagDay &&
                status === Cover.Active) {
            raiseTimer.start()
        }
    }

    Component.onCompleted: {
        var today = startOfDay(new Date())

        displayedDateTime = today.getTime()
        followCurrentDate = true

        console.log(
            "CoverPage: alustetaan päivälle:",
            formatDate(today)
        )

        updateCover()
    }

    onStatusChanged: {
        if (status === Cover.Active) {
            if (followCurrentDate) {
                var today = startOfDay(new Date())
                displayedDateTime = today.getTime()
            }

            updateCover()
        } else {
            raiseTimer.stop()
        }
    }

    Timer {
        id: raiseTimer

        interval: 90
        repeat: true
        running: false

        onTriggered: {
            if (!cover.selectedDateHasFlagDay) {
                raiseTimer.stop()

                cover.flagProgress = 0.0
                cover.flagRaised = false
                return
            }

            if (cover.flagProgress < 1.0) {
                cover.flagProgress = Math.min(
                    1.0,
                    cover.flagProgress + 0.06
                )
            } else {
                raiseTimer.stop()
                cover.flagRaised = true
            }
        }
    }

    Timer {
        id: dateChangeTimer

        interval: 60000
        repeat: true
        running: true

        onTriggered: {
            if (!cover.followCurrentDate)
                return

            var actualDate =
                    cover.startOfDay(new Date())

            var displayedDate =
                    cover.dateFromMilliseconds(
                        cover.displayedDateTime
                    )

            if (!cover.sameDate(
                        displayedDate,
                        actualDate)) {
                cover.displayedDateTime =
                        actualDate.getTime()

                cover.updateCover()
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#123C52"
    }

    /*
     * Liputuspäivän tausta ja lipunnostoanimaatio.
     */
    Item {
        id: flagAnimationBackground

        anchors.fill: parent
        visible: cover.selectedDateHasFlagDay
        opacity: 0.68

        Rectangle {
            anchors.fill: parent
            color: "#78B8D8"
        }

        Rectangle {
            x: 12
            y: 28
            width: 32
            height: 8
            color: "#E8F4F8"
        }

        Rectangle {
            x: 22
            y: 20
            width: 22
            height: 8
            color: "#E8F4F8"
        }

        Rectangle {
            x: 44
            y: 28
            width: 18
            height: 8
            color: "#E8F4F8"
        }

        Rectangle {
            x: 0
            y: parent.height - 70
            width: parent.width
            height: 70
            color: "#3F8F3A"
        }

        Rectangle {
            x: 0
            y: parent.height - 25
            width: parent.width
            height: 25
            color: "#775238"
        }

        Item {
            id: pole

            x: Math.round(parent.width * 0.64)
            y: 24
            width: 8
            height: parent.height - 60

            Rectangle {
                x: 2
                y: 3
                width: 4
                height: parent.height - 3
                color: "#EEEEEE"
            }

            Rectangle {
                x: 1
                y: 0
                width: 6
                height: 6
                color: "#FFD34E"
            }

            Rectangle {
                x: 7
                y: 9
                width: 1
                height: parent.height - 20
                color: "#FFF1C7"
            }

            Item {
                x: 7

                y: (pole.height - 49) *
                   (1.0 - cover.flagProgress) + 8

                width: 58
                height: 35

                Rectangle {
                    anchors.fill: parent
                    color: "white"

                    border.width: 1
                    border.color: "#CCCCCC"
                }

                Rectangle {
                    x: 0
                    y: 14
                    width: parent.width
                    height: 7
                    color: "#003580"
                }

                Rectangle {
                    x: 18
                    y: 0
                    width: 7
                    height: parent.height
                    color: "#003580"
                }
            }
        }

        Item {
            x: pole.x - 42
            y: parent.height - 112
            width: 38
            height: 56

            Rectangle {
                x: 12
                y: 0
                width: 16
                height: 16
                color: "#F2C49B"
            }

            Rectangle {
                x: 8
                y: 0
                width: 20
                height: 5
                color: "#5A3A24"
            }

            Rectangle {
                x: 9
                y: 16
                width: 22
                height: 22
                color: "#D73A31"
            }

            Rectangle {
                x: 28
                y: 20
                width: 10
                height: 5
                color: "#F2C49B"

                SequentialAnimation on y {
                    running:
                            cover.status === Cover.Active &&
                            cover.selectedDateHasFlagDay &&
                            !cover.flagRaised

                    loops: Animation.Infinite

                    NumberAnimation {
                        from: 19
                        to: 27
                        duration: 180
                    }

                    NumberAnimation {
                        from: 27
                        to: 19
                        duration: 180
                    }
                }
            }

            Rectangle {
                x: 10
                y: 38
                width: 7
                height: 18
                color: "#263A5A"
            }

            Rectangle {
                x: 24
                y: 38
                width: 7
                height: 18
                color: "#263A5A"
            }
        }
    }

    Column {
        anchors.fill: parent
        anchors.margins: Theme.paddingSmall
        spacing: 3

        /*
         * Nykyinen tai käyttäjän valitsema päivä.
         * Tämä laatikko näkyy aina.
         */
        Rectangle {
            width: parent.width
            height: selectedDayColumn.height + 10
            radius: Theme.paddingSmall
            color: Theme.rgba("#071E2A", 0.90)

            Column {
                id: selectedDayColumn

                x: 6
                y: 5
                width: parent.width - 12
                spacing: 1

                Label {
                    width: parent.width
                    color: "#FFD34E"
                    font.bold: true
                    font.pixelSize: Theme.fontSizeExtraSmall

                    text: cover.displayedDateIsToday
                          ? qsTr("Tänään")
                          : qsTr("Valittu päivä")
                }

                Label {
                    width: parent.width
                    color: Theme.primaryColor
                    font.bold: true
                    font.pixelSize: Theme.fontSizeSmall

                    text: cover.formatDate(
                        cover.dateFromMilliseconds(
                            cover.displayedDateTime
                        )
                    )
                }

                Label {
                    width: parent.width
                    visible: cover.selectedDateHasEvent
                    height: visible ? implicitHeight : 0
                    wrapMode: Text.WordWrap
                    maximumLineCount: 3
                    elide: Text.ElideRight
                    font.bold: true
                    font.pixelSize: Theme.fontSizeSmall

                    text: {
                        if (cover.selectedDateHasHoliday &&
                                cover.selectedDateHasFlagDay) {
                            if (cover.selectedHolidayName ===
                                    cover.selectedFlagDayName) {
                                return cover.selectedHolidayName
                            }

                            return cover.selectedHolidayName +
                                   "\n" +
                                   cover.selectedFlagDayName
                        }

                        if (cover.selectedDateHasHoliday)
                            return cover.selectedHolidayName

                        if (cover.selectedDateHasFlagDay)
                            return cover.selectedFlagDayName

                        return ""
                    }
                }

                Label {
                    width: parent.width
                    visible: cover.selectedDateHasEvent
                    height: visible ? implicitHeight : 0
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeExtraSmall

                    text: cover.selectedDateHasHoliday &&
                          cover.selectedDateHasFlagDay
                          ? qsTr("Pyhäpäivä ja liputuspäivä")
                          : cover.selectedDateHasHoliday
                            ? qsTr("Pyhäpäivä")
                            : cover.selectedDateHasFlagDay
                              ? qsTr("Liputuspäivä")
                              : ""
                }

                Label {
                    width: parent.width
                    visible: !cover.selectedDateHasEvent
                    height: visible ? implicitHeight : 0
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeExtraSmall
                    text: qsTr("Ei pyhä- tai liputuspäivää")
                }
            }
        }

        /*
         * Seuraava pyhäpäivä.
         */
        Rectangle {
            width: parent.width
            height: nextHolidayColumn.height + 10
            radius: Theme.paddingSmall
            color: Theme.rgba("#071E2A", 0.84)

            Column {
                id: nextHolidayColumn

                x: 6
                y: 5
                width: parent.width - 12
                spacing: 1

                Label {
                    width: parent.width
                    color: Theme.highlightColor
                    font.bold: true
                    font.pixelSize: Theme.fontSizeExtraSmall
                    text: qsTr("Seuraava pyhäpäivä")
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.bold: true
                    font.pixelSize: Theme.fontSizeSmall

                    text: cover.nextHolidayName.length > 0
                          ? cover.nextHolidayName
                          : qsTr("Ei tulevaa pyhäpäivää")
                }

                Label {
                    width: parent.width
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeExtraSmall

                    text: cover.nextHolidayDateTime >= 0
                          ? cover.formatDate(
                                cover.dateFromMilliseconds(
                                    cover.nextHolidayDateTime
                                )
                            )
                          : ""
                }
            }
        }

        /*
         * Seuraava liputuspäivä.
         */
        Rectangle {
            width: parent.width
            height: nextFlagDayColumn.height + 10
            radius: Theme.paddingSmall
            color: Theme.rgba("#071E2A", 0.84)

            Column {
                id: nextFlagDayColumn

                x: 6
                y: 5
                width: parent.width - 12
                spacing: 1

                Row {
                    width: parent.width
                    spacing: 4

                    Item {
                        width: 28
                        height: 17

                        Rectangle {
                            anchors.fill: parent
                            color: "white"
                        }

                        Rectangle {
                            x: 0
                            y: 7
                            width: parent.width
                            height: 4
                            color: "#003580"
                        }

                        Rectangle {
                            x: 9
                            y: 0
                            width: 4
                            height: parent.height
                            color: "#003580"
                        }
                    }

                    Label {
                        width: parent.width - 32
                        color: "#79BFFF"
                        font.bold: true
                        font.pixelSize: Theme.fontSizeExtraSmall
                        text: qsTr("Seuraava liputuspäivä")
                    }
                }

                Label {
                    width: parent.width
                    wrapMode: Text.WordWrap
                    maximumLineCount: 2
                    elide: Text.ElideRight
                    font.bold: true
                    font.pixelSize: Theme.fontSizeSmall

                    text: cover.nextFlagDayName.length > 0
                          ? cover.nextFlagDayName
                          : qsTr("Ei tulevaa liputuspäivää")
                }

                Label {
                    width: parent.width
                    color: Theme.secondaryColor
                    font.pixelSize: Theme.fontSizeExtraSmall

                    text: cover.nextFlagDayDateTime >= 0
                          ? cover.formatDate(
                                cover.dateFromMilliseconds(
                                    cover.nextFlagDayDateTime
                                )
                            )
                          : ""
                }
            }
        }
    }

    CoverActionList {
        enabled: true

        /*
         * Palauta tähän päivään.
         */
        CoverAction {
            iconSource: "image://theme/icon-cover-refresh"

            onTriggered: {
                cover.moveToToday()
            }
        }

        /*
         * Siirry seuraavaan kalenteripäivään.
         */
        CoverAction {
            iconSource: "image://theme/icon-cover-next"

            onTriggered: {
                cover.moveToNextDay()
            }
        }
    }
}
