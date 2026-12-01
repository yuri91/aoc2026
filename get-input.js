#!/usr/bin/env node
// Download an Advent of Code 2026 puzzle input and scaffold the day's folder.
//
//   node get-input.js [day]        (day defaults to today's date in December)
//   node get-input.js 3 --force    (re-download even if input.txt exists)
//
// Session cookie: set AOC_SESSION, or put the cookie value in a `.session`
// file at the repo root (it's gitignored). Get it from your browser's
// devtools: adventofcode.com -> Cookies -> `session`.
import { existsSync, mkdirSync, readFileSync, writeFileSync, copyFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const YEAR = 2026;
const root = dirname(fileURLToPath(import.meta.url));
const args = process.argv.slice(2);
const force = args.includes('--force');
const dayArg = args.find((a) => !a.startsWith('-'));

function fail(msg) {
  console.error(`error: ${msg}`);
  process.exit(1);
}

let day;
if (dayArg) {
  day = Number(dayArg);
} else {
  // Puzzles unlock at midnight US Eastern (UTC-5).
  const est = new Date(Date.now() - 5 * 3600 * 1000);
  if (est.getUTCFullYear() !== YEAR || est.getUTCMonth() !== 11) fail('not December 2026; pass a day number');
  day = est.getUTCDate();
}
if (!Number.isInteger(day) || day < 1 || day > 25) fail(`invalid day: ${dayArg}`);

const dd = String(day).padStart(2, '0');
const dayDir = join(root, `day${dd}`);
const inputPath = join(dayDir, 'input.txt');
const solPath = join(dayDir, 'solution.js');

mkdirSync(dayDir, { recursive: true });
if (!existsSync(solPath)) {
  copyFileSync(join(root, 'template', 'solution.js'), solPath);
  console.log(`created day${dd}/solution.js`);
}
if (!existsSync(join(dayDir, 'example.txt'))) writeFileSync(join(dayDir, 'example.txt'), '');

if (existsSync(inputPath) && !force) {
  console.log(`day${dd}/input.txt already exists (use --force to re-download)`);
  process.exit(0);
}

let session = process.env.AOC_SESSION?.trim();
const sessionFile = join(root, '.session');
if (!session && existsSync(sessionFile)) session = readFileSync(sessionFile, 'utf8').trim();
if (!session) fail('no session cookie: set AOC_SESSION or create a .session file');

const url = `https://adventofcode.com/${YEAR}/day/${day}/input`;
const res = await fetch(url, {
  headers: {
    Cookie: `session=${session}`,
    // AoC asks automated tools to identify themselves; set AOC_USER_AGENT to add your contact.
    'User-Agent': process.env.AOC_USER_AGENT ?? 'aoc2026-input-fetcher (vanilla node script)',
  },
});

if (!res.ok) {
  let body = (await res.text()).trim();
  body = body.startsWith('<') ? '' : body.slice(0, 200);
  if (res.status === 404) fail(`day ${day} not available yet (404): ${body}`);
  if (res.status === 400 || res.status === 500) fail(`request rejected (${res.status}) - is your session cookie valid/expired? ${body}`);
  fail(`HTTP ${res.status}: ${body}`);
}

const text = await res.text();
writeFileSync(inputPath, text);
console.log(`saved day${dd}/input.txt (${text.length} bytes, ${text.trimEnd().split('\n').length} lines)`);
