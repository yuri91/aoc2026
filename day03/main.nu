#!/usr/bin/env -S nu --stdin

const DEFAULT = path self input.txt

type Map = list
type Point = record<x: int, y: int>

def parse [ input: path ]: nothing -> Map {
  open $input | lines | each {|l| split chars | each {|c| $c == "#" | into int}}
}

def trees [ ]: Map -> list<Point> {
  enumerate
  | each {|row|
    $row.item
    | enumerate
    | where item == 1
    | each {|col| {x: $col.index, y: $row.index} }
  }
  | flatten
}

def squares [ --rotated ]: Map -> int {
  let $m = $in
  let $l = $m | length
  let trees = $m | trees
  $trees | enumerate | par-each {|it|
    let p = $it.item
    let after_p = $trees | skip ($it.index + 1)
    let candidates = if $rotated {
      $after_p | where x > $p.x and y <= $p.y + $p.x
    } else {
      $after_p | take while {|q| $q.y == $p.y}
    }
    $candidates | where {|q|
      let dx = $q.x - $p.x
      let dy = $q.y - $p.y
      ($q.y + $dx < $l
      and ($m | get ($q.y + $dx) | get ($q.x - $dy)) == 1
      and ($m | get ($p.y + $dx) | get ($p.x - $dy)) == 1)
    } | length
  } | math sum
}

def part1 [ ] {
  squares
}

def part2 [ ]: Map -> int {
  squares --rotated
}

def main [ input: path = $DEFAULT ] {
  let input = parse $input
  [ ($input | part1) ($input | part2) ]
}
