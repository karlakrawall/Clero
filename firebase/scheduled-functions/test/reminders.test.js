const assert = require("node:assert/strict");
const test = require("node:test");

const { dueDeadlines, remindersFor } = require("../reminders");

const at = (iso) => ({ toDate: () => new Date(iso) });
const day = (text) => {
  const [year, month, d] = text.split("-").map(Number);
  return { year, month, day: d };
};
const FP = {
  id: "fp",
  name: "FP Submission",
  date: new Date("2027-01-03T01:00:00Z"),
};
const BIDDING = {
  id: "bid",
  name: "Bidding",
  date: new Date("2027-01-08T01:00:00Z"),
};
const FREE_DAY = {
  id: "free",
  name: "Long-term free day",
  date: new Date("2027-01-08T01:00:00Z"),
};
const titles = (user, today, deadlines = []) =>
  remindersFor(user, deadlines, day(today)).map(({ title }) => title);

test("finds the deadlines that are 3 days away in Switzerland", () => {
  const deadlines = [
    {
      id: "a",
      name: "\tShort-term free day",
      deadline: at("2027-01-22T01:00:00Z"),
    },
    // Midnight in Zurich is still the 21st in UTC.
    { id: "b", name: "Bidding", deadline: at("2027-01-21T23:00:00Z") },
    { id: "c", name: "Flight Request", deadline: at("2027-01-19T01:00:00Z") },
    { id: "d", name: "No date" },
  ];
  assert.deepEqual(dueDeadlines(deadlines, day("2027-01-19")), [
    { id: "b", name: "Bidding", date: new Date("2027-01-21T23:00:00Z") },
    {
      id: "a",
      name: "Short-term free day",
      date: new Date("2027-01-22T01:00:00Z"),
    },
  ]);
  assert.deepEqual(dueDeadlines(deadlines, day("2027-01-20")), []);
});

test("names one deadline, or joins several into one reminder", () => {
  const user = {
    notifyDeadlines: { fp: "monthly", bid: "monthly", free: "monthly" },
  };
  assert.deepEqual(remindersFor(user, [FP], day("2026-12-31")), [
    {
      title: "FP Submission in 3 days",
      body: "The last day is Sunday, 3 January.",
    },
  ]);
  assert.deepEqual(remindersFor(user, [BIDDING, FREE_DAY], day("2027-01-05")), [
    {
      title: "2 deadlines in 3 days",
      body: "Bidding and Long-term free day: the last day is Friday, 8 January.",
    },
  ]);
});

test("reminds only of the deadlines the user chose", () => {
  const due = [BIDDING, FREE_DAY];
  assert.deepEqual(titles({}, "2027-01-05", due), []);
  assert.deepEqual(titles({ notifyDeadlines: {} }, "2027-01-05", due), []);
  assert.deepEqual(
    titles({ notifyDeadlines: { free: "monthly" } }, "2027-01-05", due),
    ["Long-term free day in 3 days"],
  );
});

test("reminds once only before the date that was chosen", () => {
  const chosen = (iso) => ({ notifyDeadlines: { bid: at(iso) } });
  const due = (iso) => titles(chosen(iso), "2027-01-05", [BIDDING]);
  assert.deepEqual(due("2027-01-08T01:00:00Z"), ["Bidding in 3 days"]);
  // The date was corrected after the user chose it.
  assert.deepEqual(due("2027-01-10T01:00:00Z"), ["Bidding in 3 days"]);
  // The deadline has moved on to the next month.
  assert.deepEqual(due("2026-12-08T01:00:00Z"), []);
});

test("reminds of a calculated deadline, but not twice", () => {
  const user = {
    calculatedDeadlines: {
      a: { name: "Long-term Freeday", day: "08.01.2027" },
      b: { name: "Flight Request", day: "19.01.2027" },
    },
  };
  assert.deepEqual(titles(user, "2027-01-05"), ["Long-term Freeday in 3 days"]);
  assert.deepEqual(titles(user, "2027-01-16"), ["Flight Request in 3 days"]);
  assert.deepEqual(titles(user, "2027-01-06"), []);
  // The shared deadline is the same one.
  user.notifyDeadlines = { free: "monthly" };
  assert.deepEqual(titles(user, "2027-01-05", [FREE_DAY]), [
    "Long-term free day in 3 days",
  ]);
});

test("reminds of the recency 3 days before its FP deadline", () => {
  const user = {
    notifyDeadlines: { fp: "monthly" },
    AT_A320: true,
    recencyDateA320: "28.02.2027",
    AT_A220: true,
    recencyDateA220: "31.03.2027",
  };
  // The FP reminder is not sent twice.
  assert.deepEqual(remindersFor(user, [FP], day("2026-12-31")), [
    {
      title: "Plan your recency",
      body:
        "Airbus 320 recency ends on 28.02.2027. " +
        "The last day to submit your FP is Sunday, 3 January.",
    },
  ]);
  assert.deepEqual(titles(user, "2026-12-30"), []);
  assert.deepEqual(titles(user, "2027-01-31"), ["Plan your recency"]);
});

test("the FP deadline for a January expiry is in December", () => {
  const user = { recencyDateRGC: "31.01.2028" };
  assert.deepEqual(titles(user, "2027-11-30"), ["Plan your recency"]);
});

test("ignores aircraft the user no longer flies", () => {
  const user = { AT_A320: false, recencyDateA320: "28.02.2027" };
  assert.deepEqual(titles(user, "2026-12-31"), []);
});

test("reminds of the medical 30 and 3 days before it expires", () => {
  const user = { medicalDeadline: "30.01.2027" };
  assert.deepEqual(remindersFor(user, [], day("2026-12-31")), [
    {
      title: "Your medical expires in 30 days",
      body: "It is valid until 30.01.2027.",
    },
  ]);
  assert.deepEqual(titles(user, "2027-01-01"), []);
  assert.deepEqual(titles(user, "2027-01-27"), [
    "Your medical expires in 3 days",
  ]);
});

test("reminds of passport and US visa before the day to renew them", () => {
  const user = { passportDeadline: "19.05.2029", visaDeadline: "19.05.2029" };
  const reminders = [
    {
      title: "Renew your passport",
      body: "The renewal must be complete by 20.11.2028. Valid until 19.05.2029.",
    },
    {
      title: "Time to renew your US visa",
      body: "It is recommended to renew it by about 20.11.2028. Valid until 19.05.2029.",
    },
  ];
  assert.deepEqual(remindersFor(user, [], day("2028-10-21")), reminders);
  assert.deepEqual(remindersFor(user, [], day("2028-11-17")), reminders);
  // Not again when they expire.
  assert.deepEqual(titles(user, "2029-04-19"), []);
  assert.deepEqual(titles(user, "2029-05-16"), []);
});

test("skips dates that are missing or not real", () => {
  const user = {
    recencyDateRGC: "31.13.2027",
    medicalDeadline: "Invalid Date",
    passportDeadline: "",
  };
  assert.deepEqual(titles(user, "2026-12-31"), []);
});
