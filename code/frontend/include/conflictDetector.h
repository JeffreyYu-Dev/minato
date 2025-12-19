#ifndef CONFLICTDETECTOR_H
#define CONFLICTDETECTOR_H

#include <QDateTime>
#include <QObject>
#include <QPair>
#include <QVariantList>
#include <QtQml>
#include <vector>

#include "event.h"

class ConflictDetector : public QObject {
  Q_OBJECT
  QML_ELEMENT

public:
  explicit ConflictDetector(QObject *parent = nullptr);

  // Simple conflict detection: two events conflict if their times overlap
  // Returns a list of conflicting event pairs
  Q_INVOKABLE QVariantList detectConflicts(const QVariantList &events) const;

private:
  // Check if two timestamps overlap
  // Simple check: ts1.start < ts2.end && ts2.start < ts1.end
  bool timestampsOverlap(const QDateTime &start1, const QDateTime &end1,
                         const QDateTime &start2, const QDateTime &end2) const;

  // Check if two events have overlapping timestamps
  bool eventsOverlap(Event *event1, Event *event2) const;
};

#endif // CONFLICTDETECTOR_H
