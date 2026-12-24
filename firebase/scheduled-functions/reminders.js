// Decides who gets which reminder on a given day. No Firebase code, so it can
// be tested without a project. Every day here is a calendar day in Switzerland,
// written as { year, month, day } with `month` from 1 to 12.

const { toSwissTime } = require("./rollover");

const DEADLINE_DAYS = 3;
const DOCUMENT_DAYS = [90, 30, 3];

// The field names are the ones the app writes, including the "Beoing" typo.
const AIRCRAFT = [
  { name: "Airbus 220", usedField: "AT_A220", dateField: "recencyDateA220" },
  { name: "Airbus 320", usedField: "AT_A320", dateField: "recencyDateA320" },
  {
    name: "Airbus 330/340",
    usedField: "AT_A330340",
    dateField: "recencyDateA330340",
  },
  { name: "Boeing 777", usedField: "AT_Beoing", dateField: "recencyDateBeoing" },
];

const DOCUMENTS = [
  { name: "medical", dateField: "medicalDeadline" },
  { name: "passport", dateField: "passportDeadline" },
  { name: "visa", dateField: "visaDeadline" },
];

const asUtc = ({ year, month, day }) => Date.UTC(year, month - 1, day);

const daysBetween = (from, to) => (asUtc(to) - asUtc(from)) / 86400000;

/** Reads a "dd.MM.yyyy" date. Null if it is missing or not a real date. */
function parseDate(text) {
  const match = /^(\d{2})\.(\d{2})\.(\d{4})$/.exec(text ?? "");
  if (!match) return null;
  const [day, month, year] = match.slice(1).map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  const isReal =
    date.getUTCMonth() === month - 1 && date.getUTCDate() === day;
  return isReal ? { year, month, day } : null;
}

/** For example "Sunday, 3 January". */
function formatDay(day) {
  const format = (options) =>
    new Intl.DateTimeFormat("en-GB", { timeZone: "UTC", ...options }).format(
      asUtc(day),
    );
  return `${format({ weekday: "long" })}, ${format({ day: "numeric", month: "long" })}`;
}

/**
 * The last FP in which a flight can still be requested before `expiry`: the
 * 3rd of the month before. Same rule as getRecencyFPDeadline in the app.
 */
function fpDeadline({ year, month }) {
  return month === 1
    ? { year: year - 1, month: 12, day: 3 }
    : { year, month: month - 1, day: 3 };
}

/** The names of the shared deadlines that are 3 days away. */
function dueDeadlines(deadlines, today) {
  return deadlines
    .filter(
      ({ name, deadline }) =>
        name &&
        deadline &&
        daysBetween(today, toSwissTime(deadline.toDate())) === DEADLINE_DAYS,
    )
    .map(({ name }) => name.trim())
    .sort();
}

function deadlineReminder(names, today) {
  if (names.length === 0) return [];
  const last = new Date(asUtc(today) + DEADLINE_DAYS * 86400000);
  const day = formatDay({
    year: last.getUTCFullYear(),
    month: last.getUTCMonth() + 1,
    day: last.getUTCDate(),
  });
  return names.length === 1
    ? [{ title: `${names[0]} in 3 days`, body: `The last day is ${day}.` }]
    : [
        {
          title: `${names.length} deadlines in 3 days`,
          body: `${names.join(" and ")}: the last day is ${day}.`,
        },
      ];
}

function recencyReminder(user, today) {
  const dates = [
    ...AIRCRAFT.filter(({ usedField }) => user[usedField] === true).map(
      ({ name, dateField }) => [`${name} recency`, user[dateField]],
    ),
    ["RGC", user.recencyDateRGC],
  ];
  const due = dates.filter(([, date]) => {
    const expiry = parseDate(date);
    return expiry && daysBetween(today, fpDeadline(expiry)) === DEADLINE_DAYS;
  });
  if (due.length === 0) return [];
  const day = formatDay(fpDeadline(parseDate(due[0][1])));
  const expiries = due.map(([name, date]) => `${name} ends on ${date}.`);
  return [
    {
      title: "Plan your recency in this FP",
      body: `${expiries.join(" ")} The last day to submit your FP is ${day}.`,
    },
  ];
}

function documentReminders(user, today) {
  return DOCUMENTS.flatMap(({ name, dateField }) => {
    const expiry = parseDate(user[dateField]);
    const days = expiry && daysBetween(today, expiry);
    return DOCUMENT_DAYS.includes(days)
      ? [
          {
            title: `Your ${name} expires in ${days} days`,
            body: `It is valid until ${user[dateField]}.`,
          },
        ]
      : [];
  });
}

/** All reminders for one user today. `names` comes from dueDeadlines. */
function remindersFor(user, names, today) {
  const recency = recencyReminder(user, today);
  // The recency reminder already names the FP deadline.
  const others =
    recency.length > 0
      ? names.filter((name) => name.toLowerCase() !== "fp submission")
      : names;
  return [
    ...recency,
    ...deadlineReminder(others, today),
    ...documentReminders(user, today),
  ];
}

module.exports = { dueDeadlines, remindersFor };
