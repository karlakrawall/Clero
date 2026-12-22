const assert = require("node:assert/strict");
const test = require("node:test");

const { updateCollection } = require("../update_collection");

const at = (iso) => ({ toDate: () => new Date(iso) });

function fakeDatabase(documents) {
  const writes = {};
  const queries = [];
  const docs = Object.entries(documents).map(([id, data]) => ({
    id,
    data: () => data,
    ref: { update: async (change) => (writes[id] = change) },
  }));
  const db = {
    collection: (name) => ({
      where: (...filter) => {
        queries.push([name, ...filter]);
        return { get: async () => ({ docs }) };
      },
    }),
  };
  return { db, writes, queries };
}

const run = (db, collection, field) =>
  updateCollection({
    db,
    collection,
    field,
    now: new Date("2027-01-20T12:00:00Z"),
    toTimestamp: (date) => date.toISOString(),
  });

test("moves past dates and leaves future ones alone", async () => {
  const { db, writes, queries } = fakeDatabase({
    past: { deadline: at("2027-01-08T01:00:00Z") },
    future: { deadline: at("2027-01-22T01:00:00Z") },
  });
  await run(db, "deadlines", "deadline");
  assert.deepEqual(queries, [["deadlines", "repeatsMonthly", "==", true]]);
  assert.deepEqual(writes, {
    past: { deadline: "2027-02-08T01:00:00.000Z" },
  });
});

test("a document without a date is reported but blocks no other", async () => {
  const { db, writes } = fakeDatabase({
    broken: {},
    past: { deadline: at("2027-01-08T01:00:00Z") },
  });
  await assert.rejects(run(db, "deadlines", "deadline"), /broken/);
  assert.deepEqual(Object.keys(writes), ["past"]);
});

test("events use their own day rules", async () => {
  const { db, writes } = fakeDatabase({
    payday: { name: "Payday", date: at("2027-01-08T00:00:00Z") },
  });
  await run(db, "Events", "date");
  assert.deepEqual(writes, { payday: { date: "2027-02-10T00:00:00.000Z" } });
});
