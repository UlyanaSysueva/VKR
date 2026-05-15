#ifndef LOGGER_H
#define LOGGER_H

#include <QObject>
#include <QFile>
#include <QTextStream>
#include <QDateTime>

class Logger : public QObject {
    Q_OBJECT

    public:
        static void log(const QString &tag, const QString &msg)
        {
            QFile file("/home/defaultuser/jamendo_debug.log");
            if (file.open(QIODevice::Append | QIODevice::Text)) {
                QTextStream out(&file);
                out << QDateTime::currentDateTime().toString("hh:mm:ss.zzz")
                    << " [" << tag << "] "
                    << msg << "\n";
            }
        }
};

#endif
