import { NotImplemented, parseIntList } from '../lib/utils.js';

function sortBuckets(input, ascending) {
  let buckets = [];
  for (let idx of parseIntList(input)) {
    buckets[idx] = { count: (buckets[idx]?.count??0) + 1, idx};

  }
  buckets.sort((a, b) => {
    return (b.count - a.count) * (ascending? 1 : -1);
  })
  return buckets.slice(0, 3).reduce((acc, x) => acc*x.idx, 1);
}
export function part1(input) {
  return sortBuckets(input, true);
}

export function part2(input) {
  return sortBuckets(input, false);
}
