#ifndef calendarController_H
#define calendarController_H

#include <QObject>
#include <QString>
#include <QVariantMap>
#include <QtQml>
#include <auth.h>
// create calendar
// create category under calendar
// delete calendar
// change member permission

class CalendarController : public QObject {
  Q_OBJECT
  QML_ELEMENT
  Auth auth;

public:
  CalendarController();
  void getCalendar(QString calendarId);

  Q_INVOKABLE void createCategory(QString calendarId, QString name,
                                  QString colour);

signals:
  void createCategorySuccess(bool success);
};

#endif
