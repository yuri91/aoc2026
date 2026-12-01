# Advent of Code 2026

Vanilla JS (Node ≥ 18, ES modules, no dependencies).

## Layout

```
dayNN/solution.js   exports part1(input) and part2(input)
dayNN/input.txt     your puzzle input (gitignored)
dayNN/example.txt   paste the example from the puzzle here
lib/                shared helpers
template/           copied into each new day folder
```

## Usage

Put your session cookie (the `session` cookie from adventofcode.com in your
browser devtools) in `.session` at the repo root, or export `AOC_SESSION`.

```sh
node get-input.js        # today's puzzle (creates dayNN/ + downloads input)
node get-input.js 5      # a specific day
node run.js 5            # run day 5 on input.txt
node run.js 5 example.txt
```

Optionally set `AOC_USER_AGENT` to include your contact info, as AoC requests
for automated tools.
