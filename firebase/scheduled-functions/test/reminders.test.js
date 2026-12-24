const assert = require("node:assert/strict");
const test = require("node:test");

const { dueDeadlines, remindersFor } = require("../reminders");

const at = (iso) => ({ toDate: () => new Date(iso) });
const day = (text) => {
  const [year, month, d] = text.split("-").map(Number);
  return { year, month, day: d };
};
const titles = (user, today, names = []) =>
  remindersFor(user, names, day(today)).map(({ title }) => title);

test("finds the deadlines that are 3 days away in Switzerland", () => {
  const deadlines = [
    { name: "\tShort-term free day", deadline: at("2027-01-22T01:00:00Z") },
    // Midnight in Zurich is still the 21st in UTC.
    { name: "Bidding", deadline: at("2027-01-21T23:00:00Z") },
    { name: "Flight Request", deadline: at("2027-01-19T01:00:00Z") },
    { name: "No date" },
  ];
  assert.deepEqual(dueDeadlines(deadlines, day("2027-01-19")), [
    "Bidding",
    "Short-term free day",
  ]);
  assert.deepEqual(dueDeadlines(deadlines, day("2027-01-20")), []);
});

test("names one deadline, or joins several into one reminder", () => {
  assert.deepEqual(remindersFor({}, ["FP Submission"], day("2026-12-31")), [
    {
      title: "FP Submission in 3 days",
      body: "The last day is Sunday, 3 January.",
    },
  ]);
  assert.deepEqual(
    remindersFor({}, ["Bidding", "Long-term free day"], day("2027-01-05")),
    [
      {
        title: "2 deadlines in 3 days",
        body: "Bidding and Long-term free day: the last day is Friday, 8 January.",
      },
    ],
  );
});

test("reminds of the recency 3 days before its FP deadline", () => {
  const user = {
    AT_A320: true,
    recencyDateA320: "28.02.2027",
    AT_A220: true,
    recencyDateA220: "31.03.2027",
  };
  // The FP reminder is not sent twice.
  assert.deepEqual(remindersFor(user, ["FP Submission"], day("2026-12-31")), [
    {
      title: "Plan your recency in this FP",
      body:
        "Airbus 320 recency ends on 28.02.2027. " +
        "The last day to submit your FP is Sunday, 3 January.",
    },
  ]);
  assert.deepEqual(titles(user, "2026-12-30"), []);
  assert.deepEqual(titles(user, "2027-01-31"), ["Plan your recency in this FP"]);
});

test("the FP deadline for a January expiry is in December", () => {
  const user = { recencyDateRGC: "31.01.2028" };
  assert.deepEqual(titles(user, "2027-11-30"), ["Plan your recency in this FP"]);
});

test("ignores aircraft the user no longer flies", () => {
  const user = { AT_A320: false, recencyDateA320: "28.02.2027" };
  assert.deepEqual(titles(user, "2026-12-31"), []);
});

test("reminds of documents 90, 30 and 3 days before they expire", () => {
  const user = {
    medicalDeadline: "31.03.2027",
    passportDeadline: "30.01.2027",
    visaDeadline: "03.01.2027",
  };
  assert.deepEqual(remindersFor(user, [], day("2026-12-31")), [
    {
      title: "Your medical expires in 90 days",
      body: "It is valid until 31.03.2027.",
    },
    {
      title: "Your passport expires in 30 days",
      body: "It is valid until 30.01.2027.",
    },
    {
      title: "Your visa expires in 3 days",
      body: "It is valid until 03.01.2027.",
    },
  ]);
  assert.deepEqual(titles(user, "2027-01-01"), []);
});

test("skips dates that are missing or not real", () => {
  const user = {
    recencyDateRGC: "31.13.2027",
    medicalDeadline: "Invalid Date",
    passportDeadline: "",
  };
  assert.deepEqual(titles(user, "2026-12-31"), []);
});
