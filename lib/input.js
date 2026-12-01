import { readFileSync } from 'node:fs';
import { join } from 'node:path';

/** Read `dir/name`, without the trailing newline. */
export function readInput(dir, name = 'input.txt') {
  const text = readFileSync(join(dir, name), 'utf8');
  return text.endsWith('\n') ? text.slice(0, -1) : text;
}
