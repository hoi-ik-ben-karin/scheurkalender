import {
  addDays, dateTitle, format, hasTop40, isSaturday, onDay, sameDay, today, top40Hit,
  withYear, years, TOP40_FIRST_YEAR, TOP40_LAST_YEAR,
} from './calendar.js';

const stage = document.getElementById('stage');
const page = document.getElementById('page');
const yearSelect = document.getElementById('year');
const todayButton = document.getElementById('today');
const reducedMotion = matchMedia('(prefers-reduced-motion: reduce)');

const data = { birthdays: [], artists: [], hits: [], error: '' };
let openedOn = today();
let selected = openedOn;

function el(tag, className, ...children) {
  const node = document.createElement(tag);
  if (className) node.className = className;
  node.append(...children);
  return node;
}

function link(text, url) {
  const node = el('a', 'source', text);
  if (/^https?:\/\//i.test(url)) node.href = url;
  node.target = '_blank';
  node.rel = 'noopener noreferrer';
  return node;
}

function artistCard(artist) {
  const image = el('img');
  image.src = artist.imageURL;
  image.alt = artist.name;
  image.addEventListener('error', () => image.remove());
  return el('div', 'artist', image, el('h3', '', artist.name),
    link(`Foto: ${artist.imageCredit} · ${artist.imageLicense}`, artist.imageSourceURL),
    link('Bron geboortedatum', artist.sourceURL));
}

function top40Section() {
  const section = el('section', 'top40', el('h2', '', 'Top 40 op zaterdag'));
  const entry = top40Hit(data.hits, selected);
  if (!hasTop40(selected.year)) {
    section.append(el('p', 'muted',
      `Top 40-gegevens zijn beschikbaar van ${TOP40_FIRST_YEAR} tot en met ${TOP40_LAST_YEAR}.`));
  } else if (entry?.kind === 'no-chart') {
    section.append(el('h3', '', 'Geen Top 40 verschenen'),
      el('p', 'muted', entry.note || 'Er verscheen geen Top 40 in deze week.'),
      link('Bron van de week', entry.sourceURL));
  } else if (entry?.title && entry?.artist) {
    section.append(el('h3', '', entry.title), el('p', '', entry.artist),
      el('p', 'muted', `Nummer 1 op ${dateTitle(entry)}`),
      link('Bron van de hitnotering', entry.sourceURL));
  } else if (entry) {
    section.append(el('p', 'muted', 'De Top 40-gegevens voor deze datum zijn onvolledig.'));
  } else {
    section.append(el('p', 'muted',
      `Nog geen geverifieerde Top 40-gegevens voor deze datum in ${selected.year}.`));
  }
  return section;
}

function render() {
  const birthdays = onDay(data.birthdays, selected);
  const artists = onDay(data.artists, selected);

  const heading = el('h1', '',
    el('span', 'month', format(selected, { month: 'long' }), ' ', String(selected.year)),
    el('span', 'day', String(selected.day)),
    el('span', 'weekday', format(selected, { weekday: 'long' })));
  heading.setAttribute('aria-label', dateTitle(selected));

  const body = el('div', 'body');
  if (data.error) body.append(el('p', 'error', data.error));
  if (birthdays.length) {
    body.append(el('section', 'birthdays', el('h2', '', 'Verjaardagen'),
      ...birthdays.map((person) => el('p', 'birthday', `${person.name} is jarig!`))));
  }
  if (artists.length) {
    body.append(el('section', '', el('h2', '', 'Artiesten'), ...artists.map(artistCard)));
  }
  if (!birthdays.length && !artists.length && !data.error) {
    body.append(el('p', 'muted empty', 'Geen verjaardagen op deze dag.'));
  }
  if (isSaturday(selected)) body.append(top40Section());

  page.replaceChildren(heading, body);
  page.scrollTop = 0;

  yearSelect.replaceChildren(...years(selected.year, today().year).map((year) => new Option(year, year)));
  yearSelect.value = String(selected.year);
  todayButton.disabled = sameDay(selected, today());
}

function tearAnimation() {
  stage.querySelectorAll('.torn').forEach((old) => old.remove());
  const torn = page.cloneNode(true);
  torn.removeAttribute('id');
  torn.removeAttribute('aria-live');
  torn.setAttribute('aria-hidden', 'true');
  torn.inert = true;
  torn.classList.add('torn');
  stage.append(torn);
  torn.animate([
    { transform: 'none', opacity: 1 },
    { transform: 'translate(-4%, 3%) rotate(-5deg)', opacity: 1, offset: 0.3 },
    { transform: 'translate(-45%, 85%) rotate(-24deg)', opacity: 0 },
  ], { duration: 520, easing: 'cubic-bezier(.45,.05,.7,.6)', fill: 'forwards' })
    .finished.catch(() => {}).then(() => torn.remove());
}

function show(date, motion) {
  if (sameDay(date, selected)) return;
  if (motion === 'tear' && !reducedMotion.matches) tearAnimation();
  selected = date;
  render();
  if (motion === 'back' && !reducedMotion.matches) {
    page.animate([
      { transform: 'translate(-20%, 25%) rotate(-9deg)', opacity: 0 },
      { transform: 'none', opacity: 1 },
    ], { duration: 280, easing: 'ease-out' });
  }
}

const next = () => show(addDays(selected, 1), 'tear');
const previous = () => show(addDays(selected, -1), 'back');

document.getElementById('tear').addEventListener('click', next);
document.getElementById('previous').addEventListener('click', previous);
todayButton.addEventListener('click', () => show(today(), 'back'));
yearSelect.addEventListener('change', () => show(withYear(selected, Number(yearSelect.value))));

document.addEventListener('keydown', (event) => {
  if (event.target === yearSelect || event.metaKey || event.ctrlKey || event.altKey) return;
  if (event.key === 'ArrowRight') next();
  if (event.key === 'ArrowLeft') previous();
});

let touch = null;
stage.addEventListener('touchstart', (event) => {
  touch = event.touches.length === 1
    ? { x: event.touches[0].clientX, y: event.touches[0].clientY } : null;
}, { passive: true });
stage.addEventListener('touchend', (event) => {
  if (!touch) return;
  const x = event.changedTouches[0].clientX - touch.x;
  const y = event.changedTouches[0].clientY - touch.y;
  touch = null;
  if (Math.abs(x) < 50 || Math.abs(x) < Math.abs(y) * 1.5) return;
  if (x < 0) next(); else previous();
}, { passive: true });

// Reopened from the home screen on a later day: move along to the new today.
document.addEventListener('visibilitychange', () => {
  if (document.hidden) return;
  const now = today();
  if (sameDay(now, openedOn)) return;
  openedOn = now;
  selected = now;
  render();
});

async function load(name) {
  const response = await fetch(`data/${name}.json`);
  if (!response.ok) throw new Error(name);
  return response.json();
}

async function start() {
  try {
    [data.birthdays, data.artists, data.hits] =
      await Promise.all(['birthdays', 'artists', 'top40hits'].map(load));
  } catch {
    data.error = 'De kalendergegevens konden niet worden geladen. Controleer je verbinding en open de app opnieuw.';
  }
  render();
}

start();
if ('serviceWorker' in navigator) navigator.serviceWorker.register('sw.js').catch(() => {});
