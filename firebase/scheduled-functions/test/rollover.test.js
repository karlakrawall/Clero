const assert = require("node:assert/strict");
const test = require("node:test");

const { adjustEventDay, nextMonthlyDate } = require("../rollover");

const next = (date, now, name) =>
  nextMonthlyDate(
    new Date(date),
    new Date(now),
    name && adjustEventDay(name),
  )?.toISOString() ?? null;

test("a deadline stays until its day is over in Switzerland", () => {
  const deadline = "2027-01-08T01:00:00Z";
  assert.equal(next(deadline, "2027-01-07T12:00:00Z"), null);
  assert.equal(next(deadline, "2027-01-08T22:59:00Z"), null);
  assert.equal(
    next(deadline, "2027-01-08T23:05:00Z"),
    "2027-02-08T01:00:00.000Z",
  );
});

test("midnight in Zurich keeps its day", () => {
  // 19 January, 00:00 in Zurich. The old code moved this to 18 February.
  assert.equal(
    next("2027-01-18T23:00:00Z", "2027-01-20T00:00:00Z"),
    "2027-02-18T23:00:00.000Z",
  );
});

test("the time of day survives daylight saving changes", () => {
  assert.equal(
    next("2027-03-18T23:00:00Z", "2027-03-20T00:00:00Z"),
    "2027-04-18T22:00:00.000Z",
  );
  assert.equal(
    next("2027-10-18T22:00:00Z", "2027-10-20T00:00:00Z"),
    "2027-11-18T23:00:00.000Z",
  );
});

test("December moves into the next year", () => {
  assert.equal(
    next("2026-12-22T01:00:00Z", "2026-12-23T01:00:00Z"),
    "2027-01-22T01:00:00.000Z",
  );
});

test("a date that is months behind catches up in one run", () => {
  assert.equal(
    next("2026-07-19T00:00:00Z", "2026-12-22T12:00:00Z"),
    "2027-01-19T01:00:00.000Z",
  );
});

test("the 31st becomes the last day of a shorter month", () => {
  assert.equal(
    next("2027-01-31T01:00:00Z", "2027-02-01T01:00:00Z"),
    "2027-02-28T01:00:00.000Z",
  );
});

test("Payday is the 10th or the Friday before a weekend", () => {
  const payday = (date, now) => next(date, now, "Payday");
  // 10 January 2027 is a Sunday, 10 April 2027 is a Saturday.
  assert.equal(
    payday("2026-12-10T00:00:00Z", "2026-12-11T12:00:00Z"),
    "2027-01-08T00:00:00.000Z",
  );
  assert.equal(
    payday("2027-01-08T00:00:00Z", "2027-01-09T12:00:00Z"),
    "2027-02-10T00:00:00.000Z",
  );
  assert.equal(
    payday("2027-03-10T00:00:00Z", "2027-03-11T12:00:00Z"),
    "2027-04-08T23:00:00.000Z",
  );
});

test("Schedule publication is always the 15th", () => {
  assert.equal(
    next("2027-01-14T01:00:00Z", "2027-01-16T12:00:00Z", "Schedule publication"),
    "2027-02-15T01:00:00.000Z",
  );
});
