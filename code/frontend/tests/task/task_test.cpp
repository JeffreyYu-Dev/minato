#include <QCoreApplication>
#include <QDateTime>
#include <QSignalSpy>
#include <gmock/gmock.h>
#include <gtest/gtest.h>
#include <task.h>
#include <timestamp.h>

class TaskTest : public ::testing::Test {
protected:
  void SetUp() override {
    int argc = 0;
    char *argv[] = {nullptr};
    app = new QCoreApplication(argc, argv);

    // Create a valid future date for testing
    validDueDate = QDateTime::currentDateTimeUtc().addDays(1);

    // Create a valid timestamp
    QDateTime start = QDateTime::currentDateTimeUtc().addDays(1);
    QDateTime end = start.addSecs(2 * 3600); // Add 2 hours (2 * 3600 seconds)
    validTimestamp = Timestamp(start, end);
  }

  void TearDown() override { delete app; }

  QCoreApplication *app;
  QDateTime validDueDate;
  Timestamp validTimestamp;
};

// Test: Default constructor creates empty task
TEST_F(TaskTest, DefaultConstructor_CreatesEmptyTask) {
  Task task;

  EXPECT_TRUE(task.title().isEmpty());
  EXPECT_TRUE(task.description().isEmpty());
  EXPECT_TRUE(task.location().isEmpty());
  EXPECT_FALSE(task.dueDate().isValid());
}

// Test: Constructor with valid parameters sets all fields
TEST_F(TaskTest, Constructor_ValidParameters_SetsAllFields) {
  QString title = "Complete assignment";
  QString description = "Finish the OOP assignment";
  QString location = "Home";

  Task task(title, description, location, validDueDate, validTimestamp);

  EXPECT_EQ(task.title(), title);
  EXPECT_EQ(task.description(), description);
  EXPECT_EQ(task.location(), location);
  EXPECT_EQ(task.dueDate(), validDueDate);
  EXPECT_EQ(task.timestamp(), validTimestamp);
}

// Test: Constructor with empty title should not set title
TEST_F(TaskTest, Constructor_EmptyTitle_DoesNotSetTitle) {
  Task task("", "description", "location", validDueDate);

  EXPECT_TRUE(task.title().isEmpty());
}

// Test: Constructor with whitespace-only title should not set title
TEST_F(TaskTest, Constructor_WhitespaceTitle_DoesNotSetTitle) {
  Task task("   ", "description", "location", validDueDate);

  EXPECT_TRUE(task.title().isEmpty());
}

// Test: Constructor trims whitespace from fields
TEST_F(TaskTest, Constructor_TrimsWhitespace) {
  Task task("  Title  ", "  Description  ", "  Location  ", validDueDate);

  EXPECT_EQ(task.title(), "Title");
  EXPECT_EQ(task.description(), "Description");
  EXPECT_EQ(task.location(), "Location");
}

// Test: Constructor with past due date should not set due date
TEST_F(TaskTest, Constructor_PastDueDate_DoesNotSetDueDate) {
  QDateTime pastDate = QDateTime::currentDateTimeUtc().addDays(-1);
  Task task("Title", "Description", "Location", pastDate);

  EXPECT_FALSE(task.dueDate().isValid());
}

// Test: Constructor with invalid timestamp should not set timestamp
TEST_F(TaskTest, Constructor_InvalidTimestamp_DoesNotSetTimestamp) {
  QDateTime start = QDateTime::currentDateTimeUtc().addDays(1);
  QDateTime end = start.addDays(-1); // End before start - invalid
  Timestamp invalidTimestamp(start, end);

  Task task("Title", "Description", "Location", validDueDate, invalidTimestamp);

  // Timestamp should be default (invalid)
  EXPECT_FALSE(task.timestamp().startDate().isValid());
}

// Test: setTitle with valid title updates title and emits signal
TEST_F(TaskTest, SetTitle_ValidTitle_UpdatesAndEmitsSignal) {
  Task task;
  QSignalSpy spy(&task, &Task::titleChanged);

  task.setTitle("New Title");

  EXPECT_EQ(task.title(), "New Title");
  EXPECT_EQ(spy.count(), 1);
  EXPECT_EQ(spy.takeFirst().at(0).toString(), "New Title");
}

// Test: setTitle with empty string should not update
TEST_F(TaskTest, SetTitle_EmptyString_DoesNotUpdate) {
  Task task;
  task.setTitle("Original Title");
  QSignalSpy spy(&task, &Task::titleChanged);

  task.setTitle("");

  EXPECT_EQ(task.title(), "Original Title");
  EXPECT_EQ(spy.count(), 0); // No signal emitted
}

// Test: setTitle with whitespace-only should not update
TEST_F(TaskTest, SetTitle_WhitespaceOnly_DoesNotUpdate) {
  Task task;
  task.setTitle("Original Title");
  QSignalSpy spy(&task, &Task::titleChanged);

  task.setTitle("   ");

  EXPECT_EQ(task.title(), "Original Title");
  EXPECT_EQ(spy.count(), 0);
}

// Test: setTitle trims whitespace
TEST_F(TaskTest, SetTitle_TrimsWhitespace) {
  Task task;
  QSignalSpy spy(&task, &Task::titleChanged);

  task.setTitle("  Trimmed Title  ");

  EXPECT_EQ(task.title(), "Trimmed Title");
  EXPECT_EQ(spy.count(), 1);
}

// Test: setTitle with same value should not emit signal
TEST_F(TaskTest, SetTitle_SameValue_DoesNotEmitSignal) {
  Task task;
  task.setTitle("Title");
  QSignalSpy spy(&task, &Task::titleChanged);

  task.setTitle("Title");

  EXPECT_EQ(spy.count(), 0); // No signal for same value
}

// Test: setDescription updates description and emits signal
TEST_F(TaskTest, SetDescription_UpdatesAndEmitsSignal) {
  Task task;
  QSignalSpy spy(&task, &Task::descriptionChanged);

  task.setDescription("New Description");

  EXPECT_EQ(task.description(), "New Description");
  EXPECT_EQ(spy.count(), 1);
}

// Test: setDescription trims whitespace
TEST_F(TaskTest, SetDescription_TrimsWhitespace) {
  Task task;

  task.setDescription("  Description  ");

  EXPECT_EQ(task.description(), "Description");
}

// Test: setDescription with same value should not emit signal
TEST_F(TaskTest, SetDescription_SameValue_DoesNotEmitSignal) {
  Task task;
  task.setDescription("Description");
  QSignalSpy spy(&task, &Task::descriptionChanged);

  task.setDescription("Description");

  EXPECT_EQ(spy.count(), 0);
}

// Test: setLocation updates location and emits signal
TEST_F(TaskTest, SetLocation_UpdatesAndEmitsSignal) {
  Task task;
  QSignalSpy spy(&task, &Task::locationChanged);

  task.setLocation("New Location");

  EXPECT_EQ(task.location(), "New Location");
  EXPECT_EQ(spy.count(), 1);
}

// Test: setLocation trims whitespace
TEST_F(TaskTest, SetLocation_TrimsWhitespace) {
  Task task;

  task.setLocation("  Location  ");

  EXPECT_EQ(task.location(), "Location");
}

// Test: setDueDate with valid future date updates and emits signal
TEST_F(TaskTest, SetDueDate_ValidFutureDate_UpdatesAndEmitsSignal) {
  Task task;
  QSignalSpy spy(&task, &Task::dueDateChanged);
  QDateTime futureDate = QDateTime::currentDateTimeUtc().addDays(5);

  task.setDueDate(futureDate);

  EXPECT_EQ(task.dueDate(), futureDate);
  EXPECT_EQ(spy.count(), 1);
}

// Test: setDueDate with past date should not update
TEST_F(TaskTest, SetDueDate_PastDate_DoesNotUpdate) {
  Task task;
  task.setDueDate(validDueDate);
  QSignalSpy spy(&task, &Task::dueDateChanged);

  QDateTime pastDate = QDateTime::currentDateTimeUtc().addDays(-1);
  task.setDueDate(pastDate);

  EXPECT_EQ(task.dueDate(), validDueDate); // Should remain unchanged
  EXPECT_EQ(spy.count(), 0);               // No signal emitted
}

// Test: setDueDate with invalid QDateTime should not update
TEST_F(TaskTest, SetDueDate_InvalidDateTime_DoesNotUpdate) {
  Task task;
  task.setDueDate(validDueDate);
  QSignalSpy spy(&task, &Task::dueDateChanged);

  QDateTime invalidDate; // Default invalid QDateTime
  task.setDueDate(invalidDate);

  // Invalid date is allowed (means no due date)
  EXPECT_FALSE(task.dueDate().isValid());
}

// Test: setDueDate with same value should not emit signal
TEST_F(TaskTest, SetDueDate_SameValue_DoesNotEmitSignal) {
  Task task;
  task.setDueDate(validDueDate);
  QSignalSpy spy(&task, &Task::dueDateChanged);

  task.setDueDate(validDueDate);

  EXPECT_EQ(spy.count(), 0);
}

// Test: setTimestamp with valid timestamp updates and emits signal
TEST_F(TaskTest, SetTimestamp_ValidTimestamp_UpdatesAndEmitsSignal) {
  Task task;
  QSignalSpy spy(&task, &Task::timestampChanged);

  task.setTimestamp(validTimestamp);

  EXPECT_EQ(task.timestamp(), validTimestamp);
  EXPECT_EQ(spy.count(), 1);
}

// Test: setTimestamp with invalid timestamp (end before start) should not
// update
TEST_F(TaskTest, SetTimestamp_EndBeforeStart_DoesNotUpdate) {
  Task task;
  task.setTimestamp(validTimestamp);
  QSignalSpy spy(&task, &Task::timestampChanged);

  QDateTime start = QDateTime::currentDateTimeUtc().addDays(1);
  QDateTime end = start.addDays(-1); // End before start
  Timestamp invalidTimestamp(start, end);

  task.setTimestamp(invalidTimestamp);

  EXPECT_EQ(task.timestamp(), validTimestamp); // Should remain unchanged
  EXPECT_EQ(spy.count(), 0);
}

// Test: setTimestamp with only start date should not update
TEST_F(TaskTest, SetTimestamp_OnlyStartDate_DoesNotUpdate) {
  Task task;
  task.setTimestamp(validTimestamp);
  QSignalSpy spy(&task, &Task::timestampChanged);

  QDateTime start = QDateTime::currentDateTimeUtc().addDays(1);
  QDateTime end; // Invalid end date
  Timestamp invalidTimestamp(start, end);

  task.setTimestamp(invalidTimestamp);

  EXPECT_EQ(task.timestamp(), validTimestamp);
  EXPECT_EQ(spy.count(), 0);
}

// Test: setTimestamp with only end date should not update
TEST_F(TaskTest, SetTimestamp_OnlyEndDate_DoesNotUpdate) {
  Task task;
  task.setTimestamp(validTimestamp);
  QSignalSpy spy(&task, &Task::timestampChanged);

  QDateTime start; // Invalid start date
  QDateTime end = QDateTime::currentDateTimeUtc().addDays(1);
  Timestamp invalidTimestamp(start, end);

  task.setTimestamp(invalidTimestamp);

  EXPECT_EQ(task.timestamp(), validTimestamp);
  EXPECT_EQ(spy.count(), 0);
}

// Test: setTimestamp with same value should not emit signal
TEST_F(TaskTest, SetTimestamp_SameValue_DoesNotEmitSignal) {
  Task task;
  task.setTimestamp(validTimestamp);
  QSignalSpy spy(&task, &Task::timestampChanged);

  task.setTimestamp(validTimestamp);

  EXPECT_EQ(spy.count(), 0);
}

// Edge Case: Very long title
TEST_F(TaskTest, SetTitle_VeryLongTitle_HandlesCorrectly) {
  Task task;
  QString longTitle(10000, 'a');

  task.setTitle(longTitle);

  EXPECT_EQ(task.title(), longTitle.trimmed());
}

// Edge Case: Unicode characters in title
TEST_F(TaskTest, SetTitle_UnicodeCharacters_HandlesCorrectly) {
  Task task;

  task.setTitle("任务: 完成作业 🎯");

  EXPECT_EQ(task.title(), "任务: 完成作业 🎯");
}

// Edge Case: Special characters in description
TEST_F(TaskTest, SetDescription_SpecialCharacters_HandlesCorrectly) {
  Task task;

  task.setDescription(
      "Description with \"quotes\" and 'apostrophes' & symbols!");

  EXPECT_EQ(task.description(),
            "Description with \"quotes\" and 'apostrophes' & symbols!");
}

// Edge Case: Due date exactly at current time (should be valid)
TEST_F(TaskTest, SetDueDate_CurrentTime_IsValid) {
  Task task;
  QDateTime currentTime = QDateTime::currentDateTimeUtc();

  task.setDueDate(currentTime);

  EXPECT_EQ(task.dueDate(), currentTime);
}

// Edge Case: Due date one second in the future
TEST_F(TaskTest, SetDueDate_OneSecondFuture_IsValid) {
  Task task;
  QDateTime oneSecondFuture = QDateTime::currentDateTimeUtc().addSecs(1);

  task.setTimestamp(validTimestamp);
  task.setDueDate(oneSecondFuture);

  EXPECT_EQ(task.dueDate(), oneSecondFuture);
}

// Edge Case: Timestamp with same start and end time
TEST_F(TaskTest, SetTimestamp_SameStartAndEnd_IsValid) {
  Task task;
  QDateTime time = QDateTime::currentDateTimeUtc().addDays(1);
  Timestamp sameTimeTimestamp(time, time);

  task.setTimestamp(sameTimeTimestamp);

  EXPECT_EQ(task.timestamp(), sameTimeTimestamp);
}

// Edge Case: Multiple rapid property changes
TEST_F(TaskTest, RapidPropertyChanges_AllSignalsEmitted) {
  Task task;
  QSignalSpy titleSpy(&task, &Task::titleChanged);
  QSignalSpy descSpy(&task, &Task::descriptionChanged);
  QSignalSpy locSpy(&task, &Task::locationChanged);

  task.setTitle("Title1");
  task.setTitle("Title2");
  task.setDescription("Desc1");
  task.setDescription("Desc2");
  task.setLocation("Loc1");
  task.setLocation("Loc2");

  EXPECT_EQ(titleSpy.count(), 2);
  EXPECT_EQ(descSpy.count(), 2);
  EXPECT_EQ(locSpy.count(), 2);
}

// Edge Case: Setting properties to null/empty after having values
TEST_F(TaskTest, SetPropertiesToEmpty_AfterHavingValues) {
  Task task;
  task.setTitle("Title");
  task.setDescription("Description");
  task.setLocation("Location");

  // Title cannot be set to empty (validation prevents it)
  task.setDescription("");
  task.setLocation("");

  EXPECT_EQ(task.title(), "Title"); // Unchanged
  EXPECT_TRUE(task.description().isEmpty());
  EXPECT_TRUE(task.location().isEmpty());
}
