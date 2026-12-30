#!/bin/bash
set -eu
cd /opt/agent-app
d=$(mktemp -d)
mkdir "$d/rotation" "$d/logs" "$d/archive"
sed "s|^log=.*|log=$d/rotation/monitor.log|" bin/monitor.sh > "$d/rotate"
sed -e "s|^src=.*|src=$d/logs|" -e "s|^dst=.*|dst=$d/archive|" bin/retention.sh > "$d/age"
cd "$d/rotation"
for n in {1..9}; do echo "$n" > "monitor.log.$n"; done
truncate -s 10000000 monitor.log
echo 'BEFORE'
stat -c '%n %s bytes' monitor.log
echo "oldest marker=$(cat monitor.log.9)"
bash "$d/rotate" > "$d/output"
echo 'AFTER'
stat -c '%n %s bytes' monitor.log monitor.log.1
test "$(cat monitor.log.9)" = 8
test "$(stat -c %s monitor.log.1)" = 10000000
files=$(find . -name 'monitor.log*' ! -name '*.lock' -type f | wc -l)
test "$files" = 10
echo "PASS total=$files oldest marker=$(cat monitor.log.9)"
echo sample > "$d/logs/old.log"
touch -d '8 days ago' "$d/logs/old.log"
echo stay > "$d/logs/new.log"
echo expired | gzip > "$d/archive/expired.gz"
touch -d '31 days ago' "$d/archive/expired.gz"
bash "$d/age"
test -f "$d/logs/old.log" && test -f "$d/archive/expired.gz"
bash "$d/age" --apply
test ! -f "$d/logs/old.log"
test ! -f "$d/archive/expired.gz"
test "$(gzip -dc "$d"/archive/old.log.*.gz)" = sample
test -s "$d/logs/new.log"
echo 'PASS: 8d compressed, 31d expired, fresh log preserved'
echo "Sandbox $d"
