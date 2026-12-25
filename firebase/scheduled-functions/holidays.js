// Public holidays that can move Payday. No Firebase code, so it can be tested
// without a project. Days are { year, month, day } with `month` from 1 to 12.

/** Easter Sunday in the Gregorian calendar (anonymous algorithm), as UTC. */
function easterSunday(year) {
  const a = year % 19;
  const b = Math.floor(year / 100);
  const c = year % 100;
  const d = Math.floor(b / 4);
  const e = b % 4;
  const f = Math.floor((b + 8) / 25);
  const g = Math.floor((b - f + 1) / 3);
  const h = (19 * a + b - d - g + 15) % 30;
  const i = Math.floor(c / 4);
  const k = c % 4;
  const l = (32 + 2 * e + 2 * i - h - k) % 7;
  const m = Math.floor((a + 11 * h + 22 * l) / 451);
  const sum = h + l - 7 * m + 114;
  return Date.UTC(year, Math.floor(sum / 31) - 1, (sum % 31) + 1);
}

// 1 January, 2 January, 1 May, 1 August, 25 and 26 December.
const FIXED = ["1-1", "1-2", "5-1", "8-1", "12-25", "12-26"];

// Good Friday, Easter Monday, Ascension Day and Whit Monday.
const DAYS_FROM_EASTER = [-2, 1, 39, 50];

/** Whether `day` is a public holiday in the canton of Zurich. */
function isHoliday({ year, month, day }) {
  const fromEaster =
    (Date.UTC(year, month - 1, day) - easterSunday(year)) / 86400000;
  return (
    FIXED.includes(`${month}-${day}`) || DAYS_FROM_EASTER.includes(fromEaster)
  );
}

module.exports = { isHoliday };
