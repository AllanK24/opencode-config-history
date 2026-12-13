#!/usr/bin/env bash
# Preview by default. Only these five files belong to this release.
set -euo pipefail
umask 077
cd -- "$(dirname -- "$0")"
cfg="${XDG_CONFIG_HOME:-$HOME/.config}/opencode"
files=(AGENTS.md opencode.jsonc agents/{discoverer,writer,reviewer}.md)
action=${1:-preview}
fail() { echo "$*" >&2; exit 1; }
case "$action" in
  preview|install) [[ $# -le 1 ]] || fail 'Unexpected arguments' ;;
  restore) [[ $# == 2 ]] || fail 'Specify the absolute backup path' ;;
  *) fail 'Usage: bash setup.sh [preview|install|restore /path/to/backup]' ;;
esac
sha256sum --quiet -c SHA256SUMS
[[ $cfg == /* ]] || fail 'Use an absolute XDG_CONFIG_HOME'
echo "Target: $cfg"
for dir in "$cfg" "$cfg/agents" "$cfg/backups"; do
  [[ ! -L $dir && ( ! -e $dir || -d $dir ) ]] || fail "Inspect this directory manually: $dir"
done
changed=0
for f in "${files[@]}"; do
  dest="$cfg/$f"
  [[ ! -L $dest && ( ! -e $dest || -f $dest ) ]] || fail "Inspect this file manually: $dest"
  if [[ ! -e $dest ]]; then
    state=new
  elif cmp -s "config/$f.snapshot" "$dest"; then
    state=identical
  else
    state=changed
  fi
  [[ $state == identical ]] || changed=1
  printf '%-10s %s\n' "$state" "$f"
done
if [[ $action == restore ]]; then
  backup=$2
  [[ $backup == "$cfg"/backups/portable-* && -O $backup && ! -L $backup ]] || fail 'Expected your own local backup'
  cmp -s SHA256SUMS "$backup/release" || fail 'Backup belongs to a different release'
  for f in "${files[@]}"; do
    dest="$cfg/$f"
    [[ -f $backup/$f || -f $backup/$f.absent ]] || fail "Incomplete backup: $f"
    if [[ -f $dest ]]; then
      cmp -s "$dest" "config/$f.snapshot" || cmp -s "$dest" "$backup/$f" || fail "Local edits in $f; merge manually"
    fi
  done
  for f in "${files[@]}"; do
    if [[ -f $backup/$f ]]; then
      cp -p --remove-destination "$backup/$f" "$cfg/$f"
    else
      rm -f -- "$cfg/$f"
    fi
  done
  echo 'Previous settings restored.'
  exit 0
fi
if [[ -e $cfg/opencode.json || -L $cfg/opencode.json ]]; then
  fail 'Found opencode.json. Merge your settings manually to avoid conflicting configurations.'
fi
[[ $action == install && $changed == 1 ]] || exit 0
mkdir -p "$cfg/agents" "$cfg/backups"
backup=$(mktemp -d "$cfg/backups/portable-$(date -u +%Y%m%dT%H%M%SZ)-XXXXXX")
mkdir "$backup/agents"
for f in "${files[@]}"; do
  if [[ -f $cfg/$f ]]; then
    cp -p "$cfg/$f" "$backup/$f"
  else
    touch "$backup/$f.absent"
  fi
done
cp SHA256SUMS "$backup/release"
printf 'Rollback: bash %q restore %q\n' "$PWD/setup.sh" "$backup"
for f in "${files[@]}"; do
  install -m 600 "config/$f.snapshot" "$cfg/$f"
done
echo 'Installed. Select the parent model and reasoning effort in OpenCode.'
