const { dueDeadlines, remindersFor } = require("./reminders");
const { toSwissTime } = require("./rollover");

// Firebase takes 500 messages at once, and one phone gets 5 at most.
const PHONES_AT_ONCE = 100;

// Firebase reports this for a phone that no longer has the app.
const PHONE_GONE = "messaging/registration-token-not-registered";

/**
 * Sends today's reminders to every phone that has notifications turned on.
 * Unless `send` is true, it only counts them. A phone is marked in its
 * `last_reminded` field first, so that a second run on the same day does not
 * send again; `repeat` turns that off for trying things out.
 */
async function sendReminders({
  db,
  messaging,
  now,
  send,
  repeat = false,
  log = console.log,
}) {
  const local = toSwissTime(now);
  const today = { year: local.year, month: local.month, day: local.day };
  const todayText = [local.year, local.month, local.day]
    .map((part) => String(part).padStart(2, "0"))
    .join("-");

  const allDeadlines = await db.collection("deadlines").get();
  const deadlines = dueDeadlines(
    allDeadlines.docs.map((doc) => ({ id: doc.id, ...doc.data() })),
    today,
  );

  const phones = newestPhones(
    (await db.collectionGroup("fcm_tokens").get()).docs,
  ).filter((phone) => repeat || phone.data().last_reminded !== todayText);

  const result = { phones: phones.length, reminders: 0, sent: 0, failed: 0 };
  for (let i = 0; i < phones.length; i += PHONES_AT_ONCE) {
    const batch = phones.slice(i, i + PHONES_AT_ONCE);
    const users = await db.getAll(...batch.map((doc) => doc.ref.parent.parent));
    const due = batch
      .map((phone, index) => ({
        phone,
        reminders: users[index].exists
          ? remindersFor(users[index].data(), deadlines, today)
          : [],
      }))
      .filter(({ reminders }) => reminders.length > 0);
    result.reminders += due.reduce((sum, d) => sum + d.reminders.length, 0);
    if (send && due.length > 0) {
      await sendBatch({ db, messaging, due, todayText, repeat, result });
    }
  }

  log(
    `${todayText}: ${result.phones} phones, ${result.reminders} reminders due, ` +
      (send
        ? `${result.sent} sent, ${result.failed} failed`
        : "sending is switched off"),
  );
  if (result.failed > 0) {
    throw new Error(`${result.failed} reminders could not be sent`);
  }
  return result;
}

/**
 * One entry per phone. After a logout without a connection, a phone can still
 * be listed under the previous user, who must not be reminded on it.
 */
function newestPhones(docs) {
  const newest = new Map();
  const time = (doc) => doc.data().created_at?.toMillis() ?? 0;
  for (const doc of docs) {
    const other = newest.get(doc.id);
    if (!other || time(doc) > time(other)) newest.set(doc.id, doc);
  }
  return [...newest.values()];
}

async function sendBatch({ db, messaging, due, todayText, repeat, result }) {
  if (!repeat) {
    const marks = db.batch();
    for (const { phone } of due) {
      marks.update(phone.ref, { last_reminded: todayText });
    }
    await marks.commit();
  }

  const messages = due.flatMap(({ phone, reminders }) =>
    reminders.map((notification) => ({
      phone,
      message: {
        token: phone.id,
        notification,
        apns: { payload: { aps: { sound: "default" } } },
      },
    })),
  );
  const { responses } = await messaging.sendEach(
    messages.map(({ message }) => message),
  );

  const outcomes = new Map();
  responses.forEach((response, index) => {
    const { phone } = messages[index];
    const outcome = outcomes.get(phone) ?? { sent: 0, failed: 0, gone: false };
    if (response.success) outcome.sent++;
    else if (response.error?.code === PHONE_GONE) outcome.gone = true;
    else outcome.failed++;
    outcomes.set(phone, outcome);
  });
  for (const [phone, outcome] of outcomes) {
    result.sent += outcome.sent;
    result.failed += outcome.failed;
    if (outcome.gone) {
      await phone.ref.delete();
    } else if (outcome.sent === 0 && !repeat) {
      // Nothing arrived, so the next try today may send again.
      await phone.ref.update({ last_reminded: null });
    }
  }
}

module.exports = { sendReminders };
