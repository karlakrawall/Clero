// Date rules for the scheduled functions. No Firebase code, so it can be
// tested without a project.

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
 * if it does not need to move. `adjustDay` can pick another day of the month.
 */
function nextMonthlyDate(date, now, adjustDay = (local) => local) {
  const today = toSwissTime(now);
  let local = toSwissTime(date);
  if (!isBeforeDay(local, today)) return null;
  while (isBeforeDay(local, today)) {
    local = adjustDay(addMonth(local));
  }
  return fromSwissTime(local);
}

/** The day rules of the events that have a fixed day in the month. */
function adjustEventDay(name) {
  return (local) => {
    if (name === "Schedule publication") return { ...local, day: 15 };
    if (name === "Payday") {
      // The 10th, or the Friday before if that is a weekend.
      const weekday = new Date(
        Date.UTC(local.year, local.month - 1, 10),
      ).getUTCDay();
      const day = weekday === 6 ? 9 : weekday === 0 ? 8 : 10;
      return { ...local, day };
    }
    return local;
  };
}

module.exports = { adjustEventDay, nextMonthlyDate, toSwissTime };
