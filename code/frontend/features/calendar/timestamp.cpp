#include "timestamp.h"

Timestamp::Timestamp(const QDateTime &start, const QDateTime &end)
    : m_startDate(start), m_endDate(end) {}

QDateTime Timestamp::startDate() const { return m_startDate; }

QDateTime Timestamp::endDate() const { return m_endDate; }

void Timestamp::setStartDate(const QDateTime &start) { m_startDate = start; }

void Timestamp::setEndDate(const QDateTime &end) { m_endDate = end; }

bool Timestamp::operator==(const Timestamp &other) const {
  return m_startDate == other.m_startDate && m_endDate == other.m_endDate;
}

bool Timestamp::operator!=(const Timestamp &other) const {
  return !(*this == other);
}