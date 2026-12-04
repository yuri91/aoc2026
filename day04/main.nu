#!/usr/bin/env -S nu --stdin

const DEFAULT = path self input.txt

def parse [ input: path ]: nothing -> list<list<string>> {
  open $input | lines | each {|l| $l | split chars }
}

def check-chunks [ n: int ]: list -> bool {
  let code = $in
  let last = ($code | length) - 1
  seq 0 ($n - 1) | all {|i|
    (seq $i $n $last | each {|j| $code | get $j } | uniq | where $it != "?" | length) <= 1
  }
}

def print-one [ ]: list<string> -> int {
  let code = $in
  1..($code | length) | where {|n| $code | check-chunks $n } | first
}

def part1 [ ]: list<list<string>> -> int {
  each {|l| print-one } | math sum
}

def part2 [ ]: list<list<string>> -> int {
  flatten | print-one
}

def main [ input: path = $DEFAULT ] {
  let input = parse $input
  [ ($input | part1) ($input | part2) ]
}
