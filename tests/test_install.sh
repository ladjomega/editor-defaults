#!/usr/bin/env bash
set -eu

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

repo="$tmp/repo"
mkdir -p "$repo"
git -C "$repo" init -q
git -C "$repo" config user.name Tester
git -C "$repo" config user.email tester

"$root/install.sh" "$repo" >/dev/null
[ -f "$repo/.editorconfig" ]
[ -x "$repo/.git/hooks/pre-commit" ]

printf 'custom = true\n' > "$repo/.editorconfig"
"$root/install.sh" "$repo" >/dev/null
grep -q 'custom = true' "$repo/.editorconfig"

"$root/install.sh" --force "$repo" >/dev/null
grep -q 'root = true' "$repo/.editorconfig"
printf 'install tests passed\n'
