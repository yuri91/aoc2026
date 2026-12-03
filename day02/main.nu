#!/usr/bin/env -S nu --stdin

const DEFAULT = path self input.txt

const PAT = "roygbv"
const LEN = $PAT | str length

def parse [ input ]: nothing -> list<int> {
  open $input | str trim | split chars | each {|c| $PAT | str index-of $c }
}

def step [cur: int, i: int]: nothing -> int {
  ($i - $cur - 1) mod $LEN + 1
}

def part1 [ ]: list<int> -> int {
  reduce {|value, acc| $acc + (step $acc $value) }
}

def part2 [ ]: list<int> -> int {
  let program = $in
  let buckets = 0..<$LEN | each {|c| $program | where $it == $c | length }
  let next = {|cur, buckets|
    0..<$LEN
    | each {|back| ($cur - $back) mod $LEN }
    | where {|c| ($buckets | get $c) > 0 }
    | get 0?
  }
  generate {|state|
    let c = do $next $state.cur $state.buckets
    if $c == null {
      {out: $state.cur }
    } else {
      {next: {
        cur: ($state.cur + (step $state.cur $c)),
        buckets: ($state.buckets | update $c {|n| $n - 1 }).
      }}
    }
  } { cur: 0, buckets: $buckets}
  | first
}

def main [ input: path = $DEFAULT ] {
  let program = parse $input
  [ ($program | part1) ($program | part2) ]
}
