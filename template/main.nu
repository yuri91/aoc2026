#!/usr/bin/env -S nu --stdin

const DEFAULT = path self input.txt

def parse-input [ input: path ]: nothing -> list<string> {
  open $input | lines
}

def part1 [ ]: list<string> -> int {
  0
}

def part2 [ ]: list<string> -> int {
  0
}

def main [ input: path = $DEFAULT ] {
  let input = parse-input $input
  [ ($input | part1) ($input | part2) ]
}
