import { NotImplemented, parseCharList } from '../lib/utils.js';

const pat = [..."roygbv"];

function step(cur, i) {
    let d = i - (cur % pat.length);
    if (d <= 0)
      d += pat.length;
    return d;
}

function parse(input) {
  let program = parseCharList(input);
  return program.map(c => pat.indexOf(c));
}

export function part1(input) {
  return parse(input).reduce((acc, i) => acc + step(acc, i));
}

export function part2(input) {
  let program = parse(input);
  let buckets = [];
  for (const i of program) {
    buckets[i] = (buckets[i]|0) + 1;
  }
  let cur = 0;
  out:while(true) {
    for (let i = 0; i < pat.length; i++) {
      let candidate = (cur - i + pat.length) % pat.length;
      if (buckets[candidate]) {
        buckets[candidate]--;
        cur += step(cur, candidate);
        continue out;
      }
    }
    break;
  }
  return cur;
}
