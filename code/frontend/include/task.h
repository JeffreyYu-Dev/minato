#ifndef TASK_H
#define TASK_H

#include <QObject>
#include <QDateTime>
#include <QString>
#include <QtQml>
#include "timestamp.h"

class Task : public QObject {
  Q_OBJECT
  QML_ELEMENT

  Q_PROPERTY(QString title READ title WRITE setTitle NOTIFY titleChanged)
  Q_PROPERTY(QString description READ description WRITE setDescription NOTIFY descriptionChanged)
  Q_PROPERTY(QString location READ location WRITE setLocation NOTIFY locationChanged)
  Q_PROPERTY(QDateTime dueDate READ dueDate WRITE setDueDate NOTIFY dueDateChanged)
  Q_PROPERTY(Timestamp timestamp READ timestamp WRITE setTimestamp NOTIFY timestampChanged)

public:
  explicit Task(QObject *parent = nullptr);
  Task(const QString &title, const QString &description,
       const QString &location, const QDateTime &dueDate,
       const Timestamp &timestamp = Timestamp(),
       QObject *parent = nullptr);

  QString title() const;
  QString description() const;
  QString location() const;
  QDateTime dueDate() const;
  Timestamp timestamp() const;

  Q_INVOKABLE void setTitle(const QString &title);
  Q_INVOKABLE void setDescription(const QString &description);
  Q_INVOKABLE void setLocation(const QString &location);
  Q_INVOKABLE void setDueDate(const QDateTime &dueDate);
  Q_INVOKABLE void setTimestamp(const Timestamp &timestamp);

signals:
  void titleChanged(const QString &title);
  void descriptionChanged(const QString &description);
  void locationChanged(const QString &location);
  void dueDateChanged(const QDateTime &dueDate);
  void timestampChanged(const Timestamp &timestamp);

private:
  bool isTitleValid(const QString &title) const;
  bool isDueDateValid(const QDateTime &dueDate) const;

  QString m_title;
  QString m_description;
  QString m_location;
  QDateTime m_dueDate;
  Timestamp m_timestamp;
};

#endif // TASK_H