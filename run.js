#!/usr/bin/env node
// Run a day's solution: node run.js <day> [inputfile]
import { existsSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { readInput } from './lib/input.js';
import { NotImplemented } from './lib/utils.js';

const [day, file = 'input.txt'] = process.argv.slice(2);
if (!day) {
  console.error('usage: node run.js <day> [inputfile]');
  process.exit(1);
}

const root = dirname(fileURLToPath(import.meta.url));
const dayDir = join(root, `day${String(day).padStart(2, '0')}`);
const script = join(dayDir, 'solution.js');
if (!existsSync(script)) {
  console.error(`no solution at ${script}`);
  process.exit(1);
}

const solution = await import(pathToFileURL(script).href);
const input = readInput(dayDir, file);

for (const part of ['part1', 'part2']) {
  const t = performance.now();
  try {
    const answer = solution[part](input);
    console.log(`${part}: ${answer}  (${(performance.now() - t).toFixed(1)} ms)`);
  } catch (e) {
    if (!(e instanceof NotImplemented)) throw e;
    console.log(`${part}: not implemented`);
  }
}
