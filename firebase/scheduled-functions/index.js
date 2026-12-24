const { initializeApp } = require("firebase-admin/app");
const { getFirestore, Timestamp } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");
const { defineBoolean } = require("firebase-functions/params");
const { onSchedule } = require("firebase-functions/v2/scheduler");

const { sendReminders } = require("./send_reminders");
const { updateCollection } = require("./update_collection");

initializeApp();

// Shortly after midnight, so that a passed date is replaced the next day.
const daily = {
  schedule: "every day 00:05",
  timeZone: "Europe/Zurich",
  retryCount: 3,
};

function run(collection, field) {
  return updateCollection({
    db: getFirestore(),
    collection,
    field,
    now: new Date(),
    toTimestamp: (date) => Timestamp.fromDate(date),
  });
}

exports.updateMonthlyDeadlines = onSchedule(daily, () =>
  run("deadlines", "deadline"),
);

// The collection name has a capital E. The app reads "Events".
exports.updateMonthlyEvents = onSchedule(daily, () => run("Events", "date"));

// Off unless a project turns it on. Until then the function only logs how many
// reminders would have been sent.
const remindersEnabled = defineBoolean("SEND_REMINDERS", { default: false });

exports.sendReminders = onSchedule(
  { schedule: "every day 09:00", timeZone: "Europe/Zurich", retryCount: 3 },
  async () => {
    await sendReminders({
      db: getFirestore(),
      messaging: getMessaging(),
      now: new Date(),
      send: remindersEnabled.value(),
    });
  },
);
