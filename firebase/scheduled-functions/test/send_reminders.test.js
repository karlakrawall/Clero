const assert = require("node:assert/strict");
const test = require("node:test");

const { sendReminders } = require("../send_reminders");

const MEDICAL_DUE = { medicalDeadline: "03.01.2027" };
const NOW = new Date("2026-12-31T08:00:00Z");

/** `phones` maps "user/token" to the token document. */
function setUp({
  users,
  phones,
  deadlines = {},
  answer = () => ({ success: true }),
}) {
  const tokens = Object.entries(phones).map(([path, data]) => {
    const [uid, id] = path.split("/");
    const doc = {
      id,
      data: () => ({ ...data }),
      ref: {
        parent: { parent: uid },
        update: async (change) => Object.assign(data, change),
        delete: async () => delete phones[path],
      },
    };
    return doc;
  });
  const db = {
    collection: () => ({
      get: async () => ({
        docs: Object.entries(deadlines).map(([id, data]) => ({
          id,
          data: () => data,
        })),
      }),
    }),
    collectionGroup: () => ({ get: async () => ({ docs: tokens }) }),
    getAll: async (...uids) =>
      uids.map((uid) => ({ exists: uid in users, data: () => users[uid] })),
    batch: () => {
      const changes = [];
      return {
        update: (ref, change) => changes.push(() => ref.update(change)),
        commit: async () => {
          for (const change of changes) await change();
        },
      };
    },
  };
  const sent = [];
  const messaging = {
    sendEach: async (messages) => ({
      responses: messages.map((message) => {
        const response = answer(message);
        if (response.success) sent.push(message.token);
        return response;
      }),
    }),
  };
  const run = (options) =>
    sendReminders({
      db,
      messaging,
      now: NOW,
      send: true,
      log() {},
      ...options,
    });
  return { run, sent, phones };
}

test("sends nothing while sending is switched off", async () => {
  const { run, sent, phones } = setUp({
    users: { a: MEDICAL_DUE },
    phones: { "a/1": {} },
  });
  assert.equal((await run({ send: false })).reminders, 1);
  assert.deepEqual(sent, []);
  assert.deepEqual(phones, { "a/1": {} });
});

test("reminds each phone once a day, and only if something is due", async () => {
  const { run, sent } = setUp({
    users: { a: MEDICAL_DUE, b: {} },
    phones: { "a/1": {}, "a/2": {}, "b/3": {}, "deleted/4": {} },
  });
  await run();
  await run();
  assert.deepEqual(sent, ["1", "2"]);
});

test("reminds of a deadline only the users who chose it", async () => {
  const { run, sent } = setUp({
    users: { a: { notifyDeadlines: { fp: "monthly" } }, b: {} },
    phones: { "a/1": {}, "b/2": {} },
    deadlines: {
      fp: {
        name: "FP Submission",
        deadline: { toDate: () => new Date("2027-01-03T01:00:00Z") },
      },
    },
  });
  await run();
  assert.deepEqual(sent, ["1"]);
});

test("a phone counts only for the user who registered it last", async () => {
  const registered = (millis) => ({ created_at: { toMillis: () => millis } });
  const { run, sent } = setUp({
    users: { old: MEDICAL_DUE, current: {} },
    phones: { "old/1": registered(1), "current/1": registered(2) },
  });
  await run();
  assert.deepEqual(sent, []);
});

test("forgets a phone that no longer has the app", async () => {
  const { run, phones } = setUp({
    users: { a: MEDICAL_DUE },
    phones: { "a/1": {} },
    answer: () => ({
      success: false,
      error: { code: "messaging/registration-token-not-registered" },
    }),
  });
  await run();
  assert.deepEqual(phones, {});
});

test("reports a failure and tries that phone again", async () => {
  let works = false;
  const { run, sent } = setUp({
    users: { a: MEDICAL_DUE },
    phones: { "a/1": {} },
    answer: () =>
      works
        ? { success: true }
        : { success: false, error: { code: "messaging/internal-error" } },
  });
  await assert.rejects(run(), /1 reminders could not be sent/);
  works = true;
  await run();
  assert.deepEqual(sent, ["1"]);
});
