#!/usr/bin/env nu

const YEAR = 2026

const ROOT = path self .
const TEMPLATE = path self template/main.nu
const SESSION_FILE = path self .session

# Puzzles unlock at midnight US Eastern time, which is UTC-5 all December.
const UNLOCK_TIMEZONE = "-0500"

# The site asks automated clients to identify themselves.
const DEFAULT_USER_AGENT = "aoc2026-input-fetcher (nushell script)"

const BODY_CHARS_SHOWN = 200

# Stop the script with a one-line message instead of an error report.
def fail [message: string]: nothing -> nothing {
  print --stderr $"error: ($message)"
  exit 1
}

# The day to work on: `day` when given, otherwise the puzzle that unlocked today.
def resolve-day [day?: int]: nothing -> int {
  let day = $day | default {
    let today = date now | date to-timezone $UNLOCK_TIMEZONE | into record
    if $today.year != $YEAR or $today.month != 12 {
      fail $"it is not December ($YEAR): pass a day number"
    }
    $today.day
  }
  if $day not-in 1..25 { fail $"invalid day: ($day)" }
  $day
}

def session-cookie []: nothing -> string {
  let from_env = $env.AOC_SESSION? | default "" | str trim
  if ($from_env | is-not-empty) {
    $from_env
  } else if ($SESSION_FILE | path exists) {
    open --raw $SESSION_FILE | str trim
  } else {
    fail "no session cookie: set AOC_SESSION or create a .session file"
  }
}

# The site answers errors with a short text message, or with an HTML page
# that is not worth printing.
def error-detail []: string -> string {
  let body = $in | str trim
  if ($body starts-with "<") { "" } else { $body | str substring 0..<$BODY_CHARS_SHOWN }
}

def download-input [day: int]: nothing -> string {
  let headers = {
    Cookie: $"session=(session-cookie)"
    User-Agent: ($env.AOC_USER_AGENT? | default $DEFAULT_USER_AGENT)
  }
  let url = $"https://adventofcode.com/($YEAR)/day/($day)/input"
  let response = try {
    http get --full --allow-errors --raw --headers $headers $url
  } catch {|err|
    let reasons = $err.details.labels.text | str join ", "
    fail $"could not reach adventofcode.com: ($err.msg) \(($reasons))"
  }

  if $response.status != 200 {
    let detail = $response.body | error-detail
    match $response.status {
      404 => { fail $"day ($day) is not available yet \(404): ($detail)" }
      400 | 500 => { fail $"request rejected \(($response.status)): is the session cookie valid? ($detail)" }
      _ => { fail $"HTTP ($response.status): ($detail)" }
    }
  }
  $response.body
}

# Set up dayNN/: a solution copied from template/main.nu, an empty
# example.txt, and the puzzle input. Files that already exist are left alone.
#
# The session cookie for the download is read from AOC_SESSION, or from a
# `.session` file next to this script. It is the value of the `session`
# cookie that adventofcode.com sets in the browser.
def main [
  day?: int     # Day of the month (default: the puzzle that unlocked today)
  --force (-f)  # Download the input even if input.txt already exists
] {
  let day = resolve-day $day
  let name = $"day($day | fill --alignment right --character '0' --width 2)"
  let dir = $ROOT | path join $name
  mkdir $dir

  let solution = $dir | path join main.nu
  if ($solution | path exists) {
    print $"($name)/main.nu already exists"
  } else {
    cp $TEMPLATE $solution
    print $"created ($name)/main.nu"
  }

  let example = $dir | path join example.txt
  if not ($example | path exists) { "" | save $example }

  let input = $dir | path join input.txt
  if ($input | path exists) and not $force {
    print $"($name)/input.txt already exists \(use --force to download it again)"
    return
  }
  let text = download-input $day
  $text | save --force $input
  print $"saved ($name)/input.txt \(($text | str length --utf-8-bytes) bytes, ($text | lines | length) lines)"
}
