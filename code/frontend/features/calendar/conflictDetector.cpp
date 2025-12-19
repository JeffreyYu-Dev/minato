#include "conflictDetector.h"

#include <QDebug>
#include <QTime>
#include <QVariantMap>
#include <cmath>

namespace {
QTime timeFromHour(double hour) {
  const double clamped = (hour < 0.0) ? 0.0 : ((hour > 24.0) ? 24.0 : hour);
  int totalMinutes = static_cast<int>(std::round(clamped * 60.0));
  if (totalMinutes >= 24 * 60) {
    return QTime(23, 59);
  }
  const int h = totalMinutes / 60;
  const int m = totalMinutes % 60;
  return QTime(h, m);
}
} // namespace

ConflictDetector::ConflictDetector(QObject *parent) : QObject(parent) {}

QVariantList
ConflictDetector::detectConflicts(const QVariantList &events) const {
  QVariantList conflicts;

  // Convert QVariantList to std::vector of Event pointers for easier iteration
  std::vector<Event *> eventVector;
  for (const QVariant &eventVariant : events) {
    Event *event = qvariant_cast<Event *>(eventVariant);
    if (event) {
      eventVector.push_back(event);
    }
  }

  // Simple algorithm: loop through all pairs of events
  for (size_t i = 0; i < eventVector.size(); ++i) {
    for (size_t j = i + 1; j < eventVector.size(); ++j) {
      Event *event1 = eventVector[i];
      Event *event2 = eventVector[j];

      if (!event1 || !event2) {
        continue;
      }

      // Check if events overlap
      if (eventsOverlap(event1, event2)) {
        // Create a conflict pair
        QVariantMap conflict;
        conflict["event1"] = QVariant::fromValue(event1);
        conflict["event2"] = QVariant::fromValue(event2);
        conflicts.append(conflict);
      }
    }
  }

  return conflicts;
}

bool ConflictDetector::timestampsOverlap(const QDateTime &start1,
                                         const QDateTime &end1,
                                         const QDateTime &start2,
                                         const QDateTime &end2) const {
  // Simple overlap check: event1.start < event2.end && event2.start <
  // event1.end
  if (!start1.isValid() || !end1.isValid() || !start2.isValid() ||
      !end2.isValid()) {
    return false;
  }

  return (start1 < end2) && (start2 < end1);
}

bool ConflictDetector::eventsOverlap(Event *event1, Event *event2) const {
  if (!event1 || !event2) {
    return false;
  }

  // Get timestamps for both events
  const QList<Timestamp> timestamps1 = event1->timestamps();
  const QList<Timestamp> timestamps2 = event2->timestamps();

  // If both events have timestamps, check all pairs
  if (!timestamps1.isEmpty() && !timestamps2.isEmpty()) {
    for (const Timestamp &ts1 : timestamps1) {
      for (const Timestamp &ts2 : timestamps2) {
        if (timestampsOverlap(ts1.startDate(), ts1.endDate(), ts2.startDate(),
                              ts2.endDate())) {
          return true;
        }
      }
    }
  }
  // Fallback to date + startHour/endHour if no timestamps
  else if (!timestamps1.isEmpty()) {
    // event1 has timestamps, event2 uses date/hour
    QDate date2 = event2->date();
    if (date2.isValid()) {
      QTime startTime2 = timeFromHour(event2->startHour());
      QTime endTime2 = timeFromHour(event2->endHour());
      QDateTime start2(date2, startTime2);
      QDateTime end2(date2, endTime2);

      for (const Timestamp &ts1 : timestamps1) {
        if (timestampsOverlap(ts1.startDate(), ts1.endDate(), start2, end2)) {
          return true;
        }
      }
    }
  } else if (!timestamps2.isEmpty()) {
    // event2 has timestamps, event1 uses date/hour
    QDate date1 = event1->date();
    if (date1.isValid()) {
      QTime startTime1 = timeFromHour(event1->startHour());
      QTime endTime1 = timeFromHour(event1->endHour());
      QDateTime start1(date1, startTime1);
      QDateTime end1(date1, endTime1);

      for (const Timestamp &ts2 : timestamps2) {
        if (timestampsOverlap(start1, end1, ts2.startDate(), ts2.endDate())) {
          return true;
        }
      }
    }
  } else {
    // Both use date/hour
    QDate date1 = event1->date();
    QDate date2 = event2->date();
    if (date1.isValid() && date2.isValid() && date1 == date2) {
      QTime startTime1 = timeFromHour(event1->startHour());
      QTime endTime1 = timeFromHour(event1->endHour());
      QTime startTime2 = timeFromHour(event2->startHour());
      QTime endTime2 = timeFromHour(event2->endHour());

      QDateTime start1(date1, startTime1);
      QDateTime end1(date1, endTime1);
      QDateTime start2(date2, startTime2);
      QDateTime end2(date2, endTime2);

      return timestampsOverlap(start1, end1, start2, end2);
    }
  }

  return false;
}
