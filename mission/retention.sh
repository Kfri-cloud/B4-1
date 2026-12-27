#!/bin/bash
# Run as agent-admin. Default mode previews changes.
set -euo pipefail
umask 007
src=/var/log/agent-app
dst=/var/log/monitor/agent-app/archive
mode=${1:---dry-run}
[[ $mode == --apply || $mode == --dry-run ]] || exit 2
[[ $(id -un) == agent-admin ]] || { echo "Run as agent-admin" >&2; exit 1; }
for dir in "$src" "$dst"; do
    [[ -d $dir && ! -L $dir && -r $dir && -w $dir && -x $dir ]] ||
        { echo "[WARNING] Missing or inaccessible: $dir" >&2; exit 1; }
done
exec 9>>"$src/monitor.log.lock"
flock -w 5 9 || exit 1
now=$(date +%s)
shopt -s nullglob
tmp=''
trap 'if [[ -n $tmp ]]; then rm -f -- "$tmp"; fi' EXIT
for f in "$src"/*.log; do
    [[ -f $f && ! -L $f ]] || continue
    (( now - $(stat -c %Y "$f") >= 604800 )) || continue
    printf 'ARCHIVE %q\n' "$f"
    [[ $mode == --apply ]] || continue
    tmp=$(mktemp "$dst/.pending-XXXXXXXX")
    gzip -c -- "$f" > "$tmp"
    gzip -t -- "$tmp"
    gzip -dc -- "$tmp" | cmp - "$f"
    ln -- "$tmp" "$dst/${f##*/}.$now.${tmp##*-}.gz"
    rm -- "$tmp"
    tmp=''
    rm -- "$f"
done
for f in "$dst"/*.gz; do
    [[ -f $f && ! -L $f ]] || continue
    (( now - $(stat -c %Y "$f") >= 2592000 )) || continue
    printf 'EXPIRE %q\n' "$f"
    if [[ $mode == --apply ]]; then rm -- "$f"; fi
done
echo "[OK] $mode"
