#!/usr/bin/env -S nu --stdin

const DEFAULT = path self input.txt

def parse [ input: path = $DEFAULT ]: string -> list<int> {
  open $input | lines | into int
}

def top-product [ --rarest ]: list<int> -> int {
  uniq --count
  | sort-by count --reverse=(not $rarest)
  | first 3
  | get value
  | reduce --fold 1 {|value, acc| $value * $acc }
}

def part1 [ ]: list<int> -> int {
  top-product
}

def part2 [ ]: list<int> -> int {
  top-product --rarest
}

def main [ input: path = $DEFAULT] {
  let input = parse $input
  [ ($input | part1) ($input | part2) ]
}
