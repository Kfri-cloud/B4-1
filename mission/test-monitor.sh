#!/bin/bash
# Isolated mock test: no real process, socket, UFW, cron or lock checks.
set -eu
kit=$(cd "$(dirname "$0")" && pwd)
bash -n "$kit/monitor.sh"
bash -n "$kit/report.sh"
d=$(mktemp -d "${TMPDIR:-/tmp}/b4-1.XXXXXX")
sed -e "s|^log=.*|log=$d/monitor.log|" -e "s|/proc/stat|$d/stat|" -e "s|/proc/meminfo|$d/mem|" -e 's/flock -w 5 9/true/' "$kit/monitor.sh" > "$d/test"
pgrep(){ [[ $mode != absent ]] && echo 123; }
ss(){ if [[ $mode != closed ]]; then echo LISTEN; fi; }
sudo(){ echo "Status: ${fw:-inactive}"; }
sleep(){ echo "cpu $busy 0 0 $((200-busy)) 0 0 0 0" > "$d/stat"; }
df(){ echo header; echo "root 100 80 20 $used% /"; }
run(){ echo 'cpu 0 0 0 100 0 0 0 0' > "$d/stat"; printf 'MemTotal: 1000\nMemAvailable: %s\n' "$avail" > "$d/mem"; bash "$d/test"; }
export -f pgrep ss sudo sleep df
export d mode busy=20 used=80 avail=900 fw=inactive
for mode in absent closed; do
    if run; then exit 2; else rc=$?; fi
    echo "$mode exit=$rc"
    test "$rc" = 1
    test ! -e "$d/monitor.log"
done
mode=ok
run > "$d/out"
echo "boundary exit=$?"
cat "$d/out"
test "$(grep -c WARNING "$d/out")" = 1
busy=21; used=81; avail=899
run > "$d/out"
echo "above exit=$?"
cat "$d/out"
test "$(grep -c WARNING "$d/out")" = 4
test "$(wc -l < "$d/monitor.log")" = 2
cat "$d/monitor.log"
bash "$kit/report.sh" "$d/monitor.log"
for n in {1..9}; do echo "$n" > "$d/monitor.log.$n"; done
truncate -s 10000000 "$d/monitor.log"
echo "before bytes=$(stat -c %s "$d/monitor.log") oldest=$(cat "$d/monitor.log.9")"
run > "$d/out"
test "$(stat -c %s "$d/monitor.log.1")" = 10000000
test "$(cat "$d/monitor.log.9")" = 8
test "$(wc -l < "$d/monitor.log")" = 1
files=$(find "$d" -name 'monitor.log*' ! -name '*.lock' -type f | wc -l)
test "$files" = 10
echo "after files=$files oldest=$(cat "$d/monitor.log.9") current_lines=1 backup1_bytes=10000000"
fw=active; busy=5; used=25; avail=950
run > "$d/out"
grep -F '[OK] UFW active' "$d/out"
test "$(grep -c WARNING "$d/out")" = 0
echo "active: warnings=0"
for metric in CPU MEM DISK_USED; do
    busy=20; used=80; avail=900
    case "$metric" in CPU) busy=21;; MEM) avail=899;; DISK_USED) used=81;; esac
    run > "$d/out"
    test "$(grep -c WARNING "$d/out")" = 1
    grep -F "[WARNING] $metric " "$d/out"
done
for word in first second; do
    echo "$word" > "$d/replace"
    echo "$word" >> "$d/append"
done
test "$(cat "$d/replace")" = second
test "$(wc -l < "$d/append")" = 2
echo "overwrite=$(cat "$d/replace") append=$(paste -sd, "$d/append")"
echo PASS
