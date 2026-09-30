#!/usr/bin/env bash
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
hook="$root/hooks/pre-commit"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

new_repo() {
  local dir=$1
  mkdir -p "$dir"
  git -C "$dir" init -q
  git -C "$dir" config user.name Tester
  git -C "$dir" config user.email tester
  mkdir -p "$dir/.git/hooks"
  cp "$hook" "$dir/.git/hooks/pre-commit"
  chmod +x "$dir/.git/hooks/pre-commit"
}

run_hook() {
  local dir=$1
  (cd "$dir" && .git/hooks/pre-commit)
}

stage_text() {
  local dir=$1 file=$2 text=$3
  printf '%b' "$text" > "$dir/$file"
  git -C "$dir" add "$file"
}

expect_pass() {
  local name=$1 dir=$2 file=$3 text=$4
  new_repo "$dir"
  stage_text "$dir" "$file" "$text"
  if run_hook "$dir" >/dev/null 2>&1; then
    printf 'ok %s\n' "$name"
  else
    printf 'not ok %s\n' "$name" >&2
    exit 1
  fi
}

expect_fail() {
  local name=$1 dir=$2 file=$3 text=$4
  new_repo "$dir"
  stage_text "$dir" "$file" "$text"
  if run_hook "$dir" >/dev/null 2>&1; then
    printf 'not ok %s\n' "$name" >&2
    exit 1
  else
    printf 'ok %s\n' "$name"
  fi
}

expect_pass "clean python" "$tmp/clean" "sample.py" $'import os\n\n\ndef main():\n    return 0\n'
expect_fail "trailing space" "$tmp/trailing" "notes.txt" $'value = 1 \n'
expect_fail "missing newline" "$tmp/newline" "notes.txt" $'value = 1'
expect_fail "python tab" "$tmp/pytab" "sample.py" $'def main():\n\treturn 0\n'
expect_pass "makefile recipe" "$tmp/make" "Makefile" $'all:\n\tprintf ok\n'
expect_pass "markdown hard break" "$tmp/markdown" "README.md" $'line one  \nline two\n'
printf 'all hook tests passed\n'
