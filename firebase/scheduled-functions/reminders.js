// Decides who gets which reminder on a given day. No Firebase code, so it can
// be tested without a project. Every day here is a calendar day in Switzerland,
// written as { year, month, day } with `month` from 1 to 12.

const { toSwissTime } = require("./rollover");

const DEADLINE_DAYS = 3;
// A deadline that has moved by more days than this is the next month's.
const SAME_DEADLINE_DAYS = 15;
const DOCUMENT_DAYS = [30, 3];

// The field names are the ones the app writes, including the "Beoing" typo.
const AIRCRAFT = [
  { name: "Airbus 220", usedField: "AT_A220", dateField: "recencyDateA220" },
  { name: "Airbus 320", usedField: "AT_A320", dateField: "recencyDateA320" },
  {
    name: "Airbus 330/340",
    usedField: "AT_A330340",
    dateField: "recencyDateA330340",
  },
  {
    name: "Boeing 777",
    usedField: "AT_Beoing",
    dateField: "recencyDateBeoing",
  },
];

// How many days before it expires a passport or US visa has to be renewed. The
// app shows the same date, see travel_document.dart.
const RENEWAL_DAYS = 180;

const asUtc = ({ year, month, day }) => Date.UTC(year, month - 1, day);

const daysBetween = (from, to) => (asUtc(to) - asUtc(from)) / 86400000;

/** Reads a "dd.MM.yyyy" date. Null if it is missing or not a real date. */
function parseDate(text) {
  const match = /^(\d{2})\.(\d{2})\.(\d{4})$/.exec(text ?? "");
  if (!match) return null;
  const [day, month, year] = match.slice(1).map(Number);
  const date = new Date(Date.UTC(year, month - 1, day));
  const isReal = date.getUTCMonth() === month - 1 && date.getUTCDate() === day;
  return isReal ? { year, month, day } : null;
}

/** The opposite of parseDate. */
function formatDate({ year, month, day }) {
  const pad = (number) => String(number).padStart(2, "0");
  return `${pad(day)}.${pad(month)}.${year}`;
}

function daysBefore(date, days) {
  const result = new Date(asUtc(date) - days * 86400000);
  return {
    year: result.getUTCFullYear(),
    month: result.getUTCMonth() + 1,
    day: result.getUTCDate(),
  };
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

/** The shared deadlines that are 3 days away, as { id, name, date }. */
function dueDeadlines(deadlines, today) {
  return deadlines
    .filter(
      ({ name, deadline }) =>
        name &&
        deadline &&
        daysBetween(today, toSwissTime(deadline.toDate())) === DEADLINE_DAYS,
    )
    .map(({ id, name, deadline }) => ({
      id,
      name: name.trim(),
      date: deadline.toDate(),
    }))
    .sort((a, b) => a.name.localeCompare(b.name));
}

/**
 * Whether the user wants to be notified: every month, or once, in which case
 * the choice is the date that the deadline had. See deadline_reminder.dart.
 */
function isChosen(choice, date) {
  if (choice === "monthly") return true;
  if (!choice?.toDate) return false;
  return Math.abs(date - choice.toDate()) < SAME_DEADLINE_DAYS * 86400000;
}

/**
 * The names of the calculated deadlines that are 3 days away. The user chose
 * them on the result page of the deadline calculator, see
 * calculated_deadline.dart.
 */
function dueCalculated(user, today) {
  return Object.values(user.calculatedDeadlines ?? {})
    .filter(({ day }) => {
      const date = parseDate(day);
      return date && daysBetween(today, date) === DEADLINE_DAYS;
    })
    .map(({ name }) => name)
    .sort();
}

/** The same for "Short-term Freeday" and "Short-term free day". */
const nameKey = (name) => name.toLowerCase().replace(/[^a-z]/g, "");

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
      title: "Plan your recency",
      body: `${expiries.join(" ")} The last day to submit your FP is ${day}.`,
    },
  ];
}

function medicalReminder({ medicalDeadline }, today) {
  const expiry = parseDate(medicalDeadline);
  const days = expiry && daysBetween(today, expiry);
  if (!DOCUMENT_DAYS.includes(days)) return [];
  return [
    {
      title: `Your medical expires in ${days} days`,
      body: `It is valid until ${medicalDeadline}.`,
    },
  ];
}

/** Reminds before the day to renew, not before the day of expiry. */
function renewalReminder(validUntil, today, title, rule) {
  const expiry = parseDate(validUntil);
  if (!expiry) return [];
  const renewBy = daysBefore(expiry, RENEWAL_DAYS);
  if (!DOCUMENT_DAYS.includes(daysBetween(today, renewBy))) return [];
  return [
    {
      title,
      body: `${rule} ${formatDate(renewBy)}. Valid until ${validUntil}.`,
    },
  ];
}

/**
 * All reminders for one user today. `deadlines` comes from dueDeadlines; only
 * those the user chose in the app are used.
 */
function remindersFor(user, deadlines, today) {
  const shared = deadlines
    .filter(({ id, date }) => isChosen(user.notifyDeadlines?.[id], date))
    .map(({ name }) => name);
  // A calculated deadline may be one of the shared ones.
  const names = [
    ...shared,
    ...dueCalculated(user, today).filter(
      (name) => !shared.some((other) => nameKey(other) === nameKey(name)),
    ),
  ];
  const recency = recencyReminder(user, today);
  // The recency reminder already names the FP deadline.
  const others =
    recency.length > 0
      ? names.filter((name) => name.toLowerCase() !== "fp submission")
      : names;
  return [
    ...recency,
    ...deadlineReminder(others, today),
    ...medicalReminder(user, today),
    ...renewalReminder(
      user.passportDeadline,
      today,
      "Renew your passport",
      "The renewal must be complete by",
    ),
    ...renewalReminder(
      user.visaDeadline,
      today,
      "Time to renew your US visa",
      "It is recommended to renew it by about",
    ),
  ];
}

module.exports = { dueDeadlines, remindersFor };
