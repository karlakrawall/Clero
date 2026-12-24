// Tries the reminders in the staging project, on a day of your choice:
//
//   node try_reminders.js 2026-12-31          shows how many would be sent
//   node try_reminders.js 2026-12-31 --send   sends them to the staging phones
//
// Run it in Google Cloud Shell. It can't reach the live project.

const PROJECT = "clero-staging-d1f0d";

const { applicationDefault, initializeApp } = require("firebase-admin/app");
const { getFirestore } = require("firebase-admin/firestore");
const { getMessaging } = require("firebase-admin/messaging");

const { sendReminders } = require("./send_reminders");

const [day, option] = process.argv.slice(2);
if (
  !/^\d{4}-\d{2}-\d{2}$/.test(day ?? "") ||
  (option !== undefined && option !== "--send")
) {
  console.error("Usage: node try_reminders.js 2026-12-31 [--send]");
  process.exit(1);
}

initializeApp({ credential: applicationDefault(), projectId: PROJECT });
const messaging = getMessaging();
// The default transport fails for a person's own Google account, because it
// does not say which project the request belongs to.
messaging.enableLegacyHttpTransport();

sendReminders({
  db: getFirestore(),
  messaging,
  now: new Date(`${day}T08:00:00Z`),
  send: option === "--send",
  repeat: true,
}).catch((error) => {
  console.error(error.message);
  process.exit(1);
});
