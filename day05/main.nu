#!/usr/bin/env -S nu --stdin

const DEFAULT = path self input.txt

def to-btn [ ]: string -> record {
  match $in {
    "[oct]" => {op: oct},
    "[bksp]" => {op: bksp},
    $x if ($x starts-with "[*") => ($x | parse "[*{a}]" | first | into int a | insert op mul),
    $x if ($x starts-with "[/") => ($x | parse "[/{a}]" | first | into int a | insert op div),
    $x if ($x | str contains "->") => ($x | parse "[{a}->{b}]" | first | insert op replace),
    $x => ($x | parse "[{a}]" | first | insert op append),
  }
}

def exec [ btn: record ]: string -> string {
  let s = $in
  let res = match $btn {
    { op: mul, a: $a } => {
      let n = $s | into int
      let n = $n * $a
      $n | into string
    },
    { op: div, a: $a } => {
      let n = $s | into int
      let n = $n // $a
      $n | into string
    },
    { op: replace, a: $a, b: $b } => ($s | str replace --all $a $b),
    { op: append, a: $a } => ([ $s $a ] | str join),
    { op: oct } => ($s | into int | format number | get octal | str substring 2..),
    { op: bksp } => ($s | str substring 0..-2 | if ($in | is-empty) { "0" } else { $in }),
  }
  if ($res | str length) > 4 { $s } else { $res }
}

def products [n: int]: list -> list<list> {
  let items = $in
  1..$n | reduce --fold [[]] {|_, acc|
    $acc | each {|seq| $items | each {|it| $seq | append $it } } | flatten
  }
}

def parse-input [ input: path ]: nothing -> list<record> {
  open $input | split row " " | each {|b| $b | to-btn}

}

def part1 [ ]: list<record> -> int {
  let btns = $in
  let sequences = 1..3 | each {|i| $btns | products $i} | flatten
  $sequences | each {|s| $s | reduce --fold "0" {|btn, acc| $acc | exec $btn} | into int } | uniq | math sum
}

def expand [ ]: list<record> -> list<int> {
  let btns = $in
  mut seen = [0]
  mut frontier = [0]
  while ($frontier | is-not-empty) {
    let known = $seen
    let next = $frontier | each {|x| $btns | each {|$b| $x | into string | exec $b | into int}} | flatten | uniq
    $frontier = $next | where $it not-in $known
    $seen = $seen | append $frontier
  }
  $seen
}

def part2 [ ]: list<record> -> int {
  let btns = $in
  $btns | expand | math sum
}

def main [ input: path = $DEFAULT ] {
  let input = parse-input $input
  [ ($input | part1) ($input | part2) ]
}
