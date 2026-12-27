// Date and lookup rules, matching CalendarViewModel.swift in the iPhone app.
// Dates are plain { year, month, day } objects, so time zones and DST play no part.

export const TOP40_FIRST_YEAR = 1965;
export const TOP40_LAST_YEAR = 1989;

const toUTC = ({ year, month, day }) => new Date(Date.UTC(year, month - 1, day));

const fromUTC = (date) => ({
  year: date.getUTCFullYear(),
  month: date.getUTCMonth() + 1,
  day: date.getUTCDate(),
});

export function today(now = new Date()) {
  return { year: now.getFullYear(), month: now.getMonth() + 1, day: now.getDate() };
}

export function addDays(date, count) {
  return fromUTC(toUTC({ ...date, day: date.day + count }));
}

// 29 February becomes 1 March in a year that is not a leap year.
export function withYear(date, year) {
  return fromUTC(toUTC({ ...date, year }));
}

export function sameDay(a, b) {
  return a.year === b.year && a.month === b.month && a.day === b.day;
}

export function isSaturday(date) {
  return toUTC(date).getUTCDay() === 6;
}

export function onDay(people, date) {
  return people.filter((person) => person.month === date.month && person.day === date.day);
}

export function hasTop40(year) {
  return year >= TOP40_FIRST_YEAR && year <= TOP40_LAST_YEAR;
}

export function top40Hit(hits, date) {
  if (!isSaturday(date) || !hasTop40(date.year)) return undefined;
  return hits.find((hit) => sameDay(hit, date));
}

export function years(selectedYear, currentYear) {
  const first = Math.min(TOP40_FIRST_YEAR, selectedYear);
  const last = Math.max(currentYear, selectedYear);
  return Array.from({ length: last - first + 1 }, (_, index) => first + index);
}

export function format(date, options) {
  return new Intl.DateTimeFormat('nl-NL', { ...options, timeZone: 'UTC' }).format(toUTC(date));
}

export function dateTitle(date) {
  return format(date, { weekday: 'long', day: 'numeric', month: 'long', year: 'numeric' });
}
