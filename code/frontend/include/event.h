#ifndef EVENT_H
#define EVENT_H

#include <QDate>
#include <QDateTime>
#include <QList>
#include <QObject>
#include <QString>
#include <QVariantList>
#include <QtQml>

#include "timestamp.h"

class Event : public QObject {
  Q_OBJECT
  QML_ELEMENT

  Q_PROPERTY(QString title READ title WRITE setTitle NOTIFY titleChanged)
  Q_PROPERTY(QString description READ description WRITE setDescription NOTIFY
                 descriptionChanged)
  Q_PROPERTY(
      QString location READ location WRITE setLocation NOTIFY locationChanged)
  Q_PROPERTY(
      QList<Timestamp> timestamps READ timestamps NOTIFY timestampsChanged)
  Q_PROPERTY(QDate date READ date WRITE setDate NOTIFY dateChanged)
  Q_PROPERTY(double startHour READ startHour WRITE setStartHour NOTIFY
                 startHourChanged)
  Q_PROPERTY(double endHour READ endHour WRITE setEndHour NOTIFY endHourChanged)
  Q_PROPERTY(QString categoryId READ categoryId WRITE setCategoryId NOTIFY
                 categoryIdChanged)
  Q_PROPERTY(QString categoryName READ categoryName WRITE setCategoryName NOTIFY
                 categoryNameChanged)
  Q_PROPERTY(
      QString dueDate READ dueDate WRITE setDueDate NOTIFY dueDateChanged)

public:
  explicit Event(QObject *parent = nullptr);
  Event(const QString &title, const QString &description,
        const QString &location,
        const QList<Timestamp> &timestamps = QList<Timestamp>(),
        const QDate &date = QDate(), double startHour = 0.0,
        double endHour = 0.0, const QString &categoryId = QString(),
        const QString &categoryName = QString(),
        const QString &dueDate = QString(), QObject *parent = nullptr);

  QString title() const;
  QString description() const;
  QString location() const;
  QList<Timestamp> timestamps() const;
  QDate date() const;
  double startHour() const;
  double endHour() const;
  QString categoryId() const;
  QString categoryName() const;
  QString dueDate() const;

  Q_INVOKABLE void addTimestamp(const Timestamp &timestamp);
  Q_INVOKABLE bool removeTimestamp(const Timestamp &timestamp);
  Q_INVOKABLE bool updateTimestamp(const Timestamp &timestamp);
  Q_INVOKABLE void clearTimestamps();
  Q_INVOKABLE QVariantList timestampsAsVariantList() const;

  void setTitle(const QString &title);
  void setDescription(const QString &description);
  void setLocation(const QString &location);
  Q_INVOKABLE void setDate(const QDate &date);
  Q_INVOKABLE void setStartHour(double hour);
  Q_INVOKABLE void setEndHour(double hour);
  Q_INVOKABLE void setCategoryId(const QString &categoryId);
  Q_INVOKABLE void setCategoryName(const QString &categoryName);
  Q_INVOKABLE void setDueDate(const QString &dueDate);

signals:
  void titleChanged(const QString &title);
  void descriptionChanged(const QString &description);
  void locationChanged(const QString &location);
  void timestampsChanged(const QList<Timestamp> &timestamps);
  void dateChanged(const QDate &date);
  void startHourChanged(double hour);
  void endHourChanged(double hour);
  void categoryIdChanged(const QString &categoryId);
  void categoryNameChanged(const QString &categoryName);
  void dueDateChanged(const QString &dueDate);

private:
  int indexOfTimestamp(const Timestamp &timestamp) const;
  bool isTitleValid(const QString &title) const;
  bool isTimestampValid(const Timestamp &timestamp) const;
  void updateTimestampRange();
  void syncFromFirstTimestamp();
  static double hourFraction(const QDateTime &dateTime);

  QString m_title;
  QString m_description;
  QString m_location;
  QList<Timestamp> m_timestamps;
  QDate m_date;
  double m_startHour{0.0};
  double m_endHour{0.0};
  QString m_categoryId;
  QString m_categoryName;
  QString m_dueDate;
};

#endif // EVENT_H