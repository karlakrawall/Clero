const assert = require("node:assert/strict");
const test = require("node:test");

const { nextEventDate, nextMonthlyDate } = require("../rollover");

const next = (date, now) =>
  nextMonthlyDate(new Date(date), new Date(now))?.toISOString() ?? null;

const nextEvent = (name, date, now) =>
  nextEventDate(name, new Date(date), new Date(now))?.toISOString() ?? null;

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

/** Payday in `month`, as the function finds it on the 1st of that month. */
const paydayIn = (month) =>
  nextEvent("Payday", "2020-01-10T01:00:00Z", `${month}-01T12:00:00Z`).slice(
    0,
    10,
  );

test("Payday is the 10th", () => {
  assert.equal(paydayIn("2027-02"), "2027-02-10");
});

test("Payday is the Friday before a weekend", () => {
  assert.equal(paydayIn("2027-01"), "2027-01-08"); // the 10th is a Sunday
  assert.equal(paydayIn("2027-04"), "2027-04-09"); // the 10th is a Saturday
});

test("Payday is the last working day before a holiday", () => {
  assert.equal(paydayIn("2020-04"), "2020-04-09"); // Good Friday
  assert.equal(paydayIn("2023-04"), "2023-04-06"); // Easter Monday
  assert.equal(paydayIn("2018-05"), "2018-05-09"); // Ascension Day
  assert.equal(paydayIn("2019-06"), "2019-06-07"); // Whit Monday
});

test("Payday stays until its day is over, then moves on", () => {
  const date = "2027-01-08T00:00:00Z";
  assert.equal(nextEvent("Payday", date, "2027-01-08T22:59:00Z"), null);
  assert.equal(
    nextEvent("Payday", date, "2027-01-08T23:05:00Z"),
    "2027-02-10T00:00:00.000Z",
  );
});

test("Schedule publication is always the 16th, also on a weekend", () => {
  const name = "Schedule publication";
  // 16 January 2027 is a Saturday.
  const date = "2027-01-16T00:00:00Z";
  assert.equal(nextEvent(name, date, "2027-01-16T12:00:00Z"), null);
  assert.equal(
    nextEvent(name, date, "2027-01-17T12:00:00Z"),
    "2027-02-16T00:00:00.000Z",
  );
  assert.equal(
    nextEvent(name, "2026-12-16T00:00:00Z", "2026-12-17T12:00:00Z"),
    "2027-01-16T00:00:00.000Z",
  );
});

test("a wrong date in the future is corrected", () => {
  assert.equal(
    nextEvent(
      "Schedule publication",
      "2027-01-15T00:00:00Z",
      "2026-12-25T12:00:00Z",
    ),
    "2027-01-16T00:00:00.000Z",
  );
});

test("any other event keeps its day", () => {
  assert.equal(
    nextEvent("Crew meeting", "2027-01-05T00:00:00Z", "2027-01-06T12:00:00Z"),
    "2027-02-05T00:00:00.000Z",
  );
});
