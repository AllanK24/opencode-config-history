#!/usr/bin/env bash
# Publish a reviewed, dated directory. Never read a user's live configuration.
set -euo pipefail
cd -- "$(dirname -- "$0")"
name=${1:-}
[[ $name =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}-[a-z0-9][a-z0-9.-]*$ ]] || {
  echo 'Usage: bash pack.sh YYYY-MM-DD-model' >&2
  exit 1
}
archive="$name.tar.gz"
for path in "$name/SHA256SUMS" "$archive" "$archive.sha256"; do
  [[ ! -e $path && ! -L $path ]] || { echo "Already published: $path" >&2; exit 1; }
done
for dir in "$name" "$name/config" "$name/config/agents"; do
  [[ -d $dir && ! -L $dir ]] || { echo "Expected a directory: $dir" >&2; exit 1; }
done
files=(README.md setup.sh config/{AGENTS.md,opencode.jsonc}.snapshot config/agents/{discoverer,writer,reviewer}.md.snapshot)
for file in "${files[@]}"; do
  [[ -f $name/$file && ! -L $name/$file ]] || { echo "Expected a file: $file" >&2; exit 1; }
done
umask 027
(
  cd "$name"
  sha256sum "${files[@]}" > SHA256SUMS
  chmod 640 "${files[@]}" SHA256SUMS
  chmod 2750 . config config/agents
)
tar --owner=0 --group=0 -czf "$archive" "$name/SHA256SUMS" "${files[@]/#/$name/}"
sha256sum "$archive" > "$archive.sha256"
sha256sum -c "$archive.sha256"
