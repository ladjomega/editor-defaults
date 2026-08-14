#!/usr/bin/env bash
set -eu

usage() {
  printf 'usage: %s [--force] [target-repo]\n' "${0##*/}"
}

force=0
target=""

while [ "$#" -gt 0 ]; do
  case "$1" in
    --force) force=1 ;;
    -h|--help) usage; exit 0 ;;
    --*) usage >&2; exit 2 ;;
    *) target=$1 ;;
  esac
  shift
done

target=${target:-.}
if [ ! -d "$target/.git" ]; then
  printf 'not a git repository: %s\n' "$target" >&2
  exit 1
fi

root=$(cd "$(dirname "$0")" && pwd)
config="$target/.editorconfig"
hook="$target/.git/hooks/pre-commit"

if [ -e "$config" ] && [ "$force" -ne 1 ]; then
  printf 'keeping existing %s (use --force to replace)\n' "$config"
else
  cp "$root/.editorconfig" "$config"
  printf 'installed %s\n' "$config"
fi

mkdir -p "$target/.git/hooks"
cp "$root/hooks/pre-commit" "$hook"
chmod +x "$hook"
printf 'installed %s\n' "$hook"
