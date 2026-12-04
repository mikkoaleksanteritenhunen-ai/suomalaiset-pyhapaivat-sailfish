#include "calendarexporter.h"

#include <QDateTime>
#include <QDesktopServices>
#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QStandardPaths>
#include <QTextStream>
#include <QUrl>

CalendarExporter::CalendarExporter(
    QObject *parent)
    : QObject(parent)
{
}

QString CalendarExporter::lastFilePath() const
{
    return m_lastFilePath;
}

QString CalendarExporter::lastError() const
{
    return m_lastError;
}

void CalendarExporter::setLastFilePath(
    const QString &filePath)
{
    if (m_lastFilePath == filePath)
        return;

    m_lastFilePath = filePath;
    emit lastFilePathChanged();
}

void CalendarExporter::setLastError(
    const QString &error)
{
    if (m_lastError == error)
        return;

    m_lastError = error;
    emit lastErrorChanged();
}

QString CalendarExporter::escapeIcsText(
    const QString &value) const
{
    QString escaped = value;

    /*
     * Kenoviiva täytyy käsitellä ensin,
     * jotta myöhemmin lisättyjä kenoviivoja
     * ei käsitellä uudelleen.
     */
    escaped.replace(
        QStringLiteral("\\"),
        QStringLiteral("\\\\"));

    escaped.replace(
        QStringLiteral("\r\n"),
        QStringLiteral("\\n"));

    escaped.replace(
        QLatin1Char('\n'),
        QStringLiteral("\\n"));

    escaped.replace(
        QLatin1Char('\r'),
        QStringLiteral("\\n"));

    escaped.replace(
        QStringLiteral(";"),
        QStringLiteral("\\;"));

    escaped.replace(
        QStringLiteral(","),
        QStringLiteral("\\,"));

    return escaped;
}

QString CalendarExporter::foldIcsLine(
    const QString &line) const
{
    /*
     * RFC 5545 suosittelee enintään 75 oktetin rivejä.
     * Tämä toteutus ei katkaise UTF-8-merkin keskeltä.
     */
    const QByteArray bytes = line.toUtf8();

    if (bytes.size() <= 75)
        return line;

    QString result;
    QByteArray remaining = bytes;
    bool firstLine = true;

    while (!remaining.isEmpty()) {
        int maximum =
            firstLine ? 75 : 74;

        int length =
            qMin(maximum, remaining.size());

        while (length > 0
               && length < remaining.size()
               && (static_cast<unsigned char>(
                       remaining.at(length))
                   & 0xC0) == 0x80) {
            --length;
        }

        if (length <= 0)
            length = qMin(maximum, remaining.size());

        if (!firstLine)
            result += QStringLiteral("\r\n ");

        result += QString::fromUtf8(
            remaining.constData(),
            length);

        remaining.remove(0, length);
        firstLine = false;
    }

    return result;
}

QString CalendarExporter::normalizedFileName(
    const QString &fileName) const
{
    QString safeName =
        QFileInfo(fileName).fileName();

    if (safeName.isEmpty())
        safeName =
            QStringLiteral(
                "suomalaiset-pyhapaivat.ics");

    if (!safeName.endsWith(
            QStringLiteral(".ics"),
            Qt::CaseInsensitive)) {
        safeName += QStringLiteral(".ics");
    }

    return safeName;
}

bool CalendarExporter::exportEvents(
    const QString &fileName,
    const QVariantList &events)
{
    setLastError(QString());
    setLastFilePath(QString());

    if (events.isEmpty()) {
        setLastError(
            tr("Tiedostoon ei ole vietäviä tapahtumia."));
        return false;
    }

    QString downloadsPath =
        QStandardPaths::writableLocation(
            QStandardPaths::DownloadLocation);

    if (downloadsPath.isEmpty()) {
        downloadsPath =
            QDir::homePath()
            + QStringLiteral("/Downloads");
    }

    QDir downloadsDirectory(downloadsPath);

    if (!downloadsDirectory.exists()
            && !downloadsDirectory.mkpath(
                QStringLiteral("."))) {
        setLastError(
            tr("Downloads-hakemiston luominen "
               "epäonnistui: %1")
            .arg(downloadsPath));

        return false;
    }

    const QString targetPath =
        downloadsDirectory.filePath(
            normalizedFileName(fileName));

    QFile file(targetPath);

    if (!file.open(
            QIODevice::WriteOnly
            | QIODevice::Truncate
            | QIODevice::Text)) {
        setLastError(
            tr("Tiedoston kirjoittaminen "
               "epäonnistui: %1")
            .arg(file.errorString()));

        return false;
    }

    QTextStream stream(&file);
    stream.setCodec("UTF-8");

    const QString stamp =
        QDateTime::currentDateTimeUtc()
        .toString(QStringLiteral(
            "yyyyMMdd'T'HHmmss'Z'"));

    const QString productId =
        QStringLiteral(
            "-//Suomalaiset Pyhapaivat"
            "//Calendar Export//FI");

    QStringList lines;

    lines
        << QStringLiteral("BEGIN:VCALENDAR")
        << QStringLiteral("VERSION:2.0")
        << QStringLiteral("PRODID:")
           + productId
        << QStringLiteral(
               "CALSCALE:GREGORIAN")
        << QStringLiteral(
               "METHOD:PUBLISH")
        << QStringLiteral(
               "X-WR-CALNAME:"
               "Suomen pyhä- ja liputuspäivät");

    for (QVariantList::const_iterator iterator =
             events.constBegin();
         iterator != events.constEnd();
         ++iterator) {
        const QVariantMap event =
            iterator->toMap();

        QString uid =
            event.value(
                QStringLiteral("uid"))
            .toString()
            .trimmed();

        QString date =
            event.value(
                QStringLiteral("date"))
            .toString()
            .trimmed();

        const QString name =
            event.value(
                QStringLiteral("name"))
            .toString();

        const QString description =
            event.value(
                QStringLiteral("description"))
            .toString();

        const QString category =
            event.value(
                QStringLiteral("category"))
            .toString();

        /*
         * Hyväksy sekä YYYYMMDD että vanha YYYY-MM-DD.
         */
        date.remove(QLatin1Char('-'));

        if (date.length() != 8
                || name.trimmed().isEmpty()) {
            continue;
        }

        if (uid.isEmpty()) {
            uid =
                QStringLiteral("event-")
                + date
                + QLatin1Char('-')
                + QString::number(
                    qHash(name))
                + QStringLiteral(
                    "@suomalaisetpyhapaivat");
        }

        const QDate eventDate =
            QDate::fromString(
                date,
                QStringLiteral("yyyyMMdd"));

        if (!eventDate.isValid())
            continue;

        const QString endDate =
            eventDate.addDays(1)
            .toString(
                QStringLiteral("yyyyMMdd"));

        lines
            << QStringLiteral("BEGIN:VEVENT")
            << QStringLiteral("UID:")
               + escapeIcsText(uid)
            << QStringLiteral("DTSTAMP:")
               + stamp
            << QStringLiteral(
                   "DTSTART;VALUE=DATE:")
               + date
            << QStringLiteral(
                   "DTEND;VALUE=DATE:")
               + endDate
            << QStringLiteral("SUMMARY:")
               + escapeIcsText(name);

        if (!description.isEmpty()) {
            lines
                << QStringLiteral(
                       "DESCRIPTION:")
                   + escapeIcsText(
                       description);
        }

        if (!category.isEmpty()) {
            lines
                << QStringLiteral(
                       "CATEGORIES:")
                   + escapeIcsText(
                       category);
        }

        lines
            << QStringLiteral(
                   "TRANSP:TRANSPARENT")
            << QStringLiteral(
                   "STATUS:CONFIRMED")
            << QStringLiteral(
                   "END:VEVENT");
    }

    lines
        << QStringLiteral("END:VCALENDAR");

    for (QStringList::const_iterator iterator =
             lines.constBegin();
         iterator != lines.constEnd();
         ++iterator) {
        stream
            << foldIcsLine(*iterator)
            << QStringLiteral("\r\n");
    }

    stream.flush();

    if (stream.status() != QTextStream::Ok) {
        file.close();
        file.remove();

        setLastError(
            tr("Tiedoston sisällön "
               "kirjoittaminen epäonnistui."));

        return false;
    }

    file.close();

    if (file.error() != QFile::NoError) {
        setLastError(
            tr("Tiedoston sulkeminen "
               "epäonnistui: %1")
            .arg(file.errorString()));

        return false;
    }

    setLastFilePath(targetPath);
    return true;
}

bool CalendarExporter::openExportedFile()
{
    setLastError(QString());

    if (m_lastFilePath.isEmpty()) {
        setLastError(
            tr("Avattavaa tiedostoa ei ole."));
        return false;
    }

    if (!QFileInfo::exists(m_lastFilePath)) {
        setLastError(
            tr("Tiedostoa ei löytynyt: %1")
            .arg(m_lastFilePath));
        return false;
    }

    const bool opened =
        QDesktopServices::openUrl(
            QUrl::fromLocalFile(
                m_lastFilePath));

    if (!opened) {
        setLastError(
            tr("Tiedostolle ei löytynyt "
               "sopivaa avaavaa sovellusta."));
        return false;
    }

    return true;
}
