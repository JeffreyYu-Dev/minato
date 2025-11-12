#ifndef TIMESTAMP_H
#define TIMESTAMP_H

#include <QDateTime>
#include <QList>
#include <QMetaType>

class Timestamp {

public:
  Timestamp() = default;
  Timestamp(const QDateTime &start, const QDateTime &end);

  QDateTime startDate() const;
  QDateTime endDate() const;

  void setStartDate(const QDateTime &start);
  void setEndDate(const QDateTime &end);

  bool operator==(const Timestamp &other) const;
  bool operator!=(const Timestamp &other) const;

private:
  QDateTime m_startDate;
  QDateTime m_endDate;
};

using TimestampList = QList<Timestamp>;

Q_DECLARE_METATYPE(Timestamp)
Q_DECLARE_METATYPE(TimestampList)

#endif // TIMESTAMP_H

