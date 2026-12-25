// Date rules for the scheduled functions. No Firebase code, so it can be
// tested without a project.

const { isHoliday } = require("./holidays");

// The functions run on servers set to UTC. Every calendar day here is a day in
// Switzerland, otherwise a deadline saved as midnight in Zurich counts as the
// day before.
const TIME_ZONE = "Europe/Zurich";

const formatter = new Intl.DateTimeFormat("en-CA", {
  timeZone: TIME_ZONE,
  hourCycle: "h23",
  year: "numeric",
  month: "2-digit",
  day: "2-digit",
  hour: "2-digit",
  minute: "2-digit",
  second: "2-digit",
});

/** The Swiss calendar date and time of day of `date`. `month` is 1 to 12. */
function toSwissTime(date) {
  const parts = {};
  for (const { type, value } of formatter.formatToParts(date)) {
    parts[type] = Number(value);
  }
  return parts;
}

function asUtc({ year, month, day, hour, minute, second }) {
  return Date.UTC(year, month - 1, day, hour, minute, second);
}

/** The moment at which clocks in Switzerland show `local`. */
function fromSwissTime(local) {
  const wanted = asUtc(local);
  let result = wanted;
  // The second pass corrects the offset around a daylight saving change.
  for (let i = 0; i < 2; i++) {
    result -= asUtc(toSwissTime(new Date(result))) - wanted;
  }
  return new Date(result);
}

function isBeforeDay(a, b) {
  return (
    Date.UTC(a.year, a.month - 1, a.day) < Date.UTC(b.year, b.month - 1, b.day)
  );
}

function addMonth(local) {
  const year = local.month === 12 ? local.year + 1 : local.year;
  const month = local.month === 12 ? 1 : local.month + 1;
  // The 31st becomes the last day of a shorter month, not a day in the next.
  const lastDay = new Date(Date.UTC(year, month, 0)).getUTCDate();
  return { ...local, year, month, day: Math.min(local.day, lastDay) };
}

/**
 * Moves `date` forward month by month until it is today or later. Returns null
 * if it does not need to move.
 */
function nextMonthlyDate(date, now) {
  const today = toSwissTime(now);
  let local = toSwissTime(date);
  if (!isBeforeDay(local, today)) return null;
  while (isBeforeDay(local, today)) {
    local = addMonth(local);
  }
  return fromSwissTime(local);
}

function isWorkingDay(local) {
  const weekday = new Date(
    Date.UTC(local.year, local.month - 1, local.day),
  ).getUTCDay();
  return weekday !== 0 && weekday !== 6 && !isHoliday(local);
}

/** The 10th, or the last working day before it. */
function payday(local) {
  let day = 10;
  while (!isWorkingDay({ ...local, day })) day--;
  return day;
}

// The events that have a fixed day in the month, by name.
const EVENT_DAYS = {
  Payday: payday,
  "Schedule publication": () => 16,
};

/**
 * The next date of the event `name`, or null if `date` is already right. An
 * event with a fixed day is also corrected when it is in the future. Any other
 * event keeps its day and moves on by month.
 */
function nextEventDate(name, date, now) {
  const dayOf = EVENT_DAYS[name?.trim()];
  if (!dayOf) return nextMonthlyDate(date, now);

  const today = toSwissTime(now);
  const current = toSwissTime(date);
  // Only the time of day is kept from the saved date.
  let next = { ...current, year: today.year, month: today.month, day: 1 };
  next.day = dayOf(next);
  if (isBeforeDay(next, today)) {
    next = addMonth({ ...next, day: 1 });
    next.day = dayOf(next);
  }
  const isRight = !isBeforeDay(current, next) && !isBeforeDay(next, current);
  return isRight ? null : fromSwissTime(next);
}

module.exports = { nextEventDate, nextMonthlyDate, toSwissTime };
