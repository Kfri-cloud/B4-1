#!/bin/bash
set -eu
[[ -e /.dockerenv && ! -e /sys/class/net/eth0 && -f /lab/agent_app.py && $(id -un) == agent-admin ]] || exit 2
cd /opt/agent-app
log=/var/log/agent-app/monitor.log
bin/monitor.sh
echo "normal exit=$?"
actor=$(pgrep -u agent-admin -f '^python3 ./agent_app[.]py$')
[[ $(readlink /proc/"$actor"/cwd) == /opt/agent-app ]]
kill "$actor"
sleep 1
failure() {
    if bin/monitor.sh; then exit 2; else rc=$?; fi
    echo "$1 exit=$rc"
    test "$rc" = 1
}
failure absent
d=$(mktemp -d)
echo 'import time; time.sleep(20)' > "$d/agent_app.py"
python3 "$d/agent_app.py" &
child=$!
sleep 1
failure closed
kill "$child"
source env.sh
python3 ./agent_app.py > "$d/boot" &
sleep 1
cat "$d/boot"
bin/monitor.sh
echo "restarted exit=$?"
tail -4 "$log"
mkdir "$d/rotation"
sed "s|^log=.*|log=$d/rotation/monitor.log|" bin/monitor.sh > "$d/rotate"
cd "$d/rotation"
for n in {1..9}; do echo "$n" > "monitor.log.$n"; done
truncate -s 10000000 monitor.log
bash "$d/rotate"
stat -c '%n %s' monitor.log monitor.log.1
test "$(cat monitor.log.9)" = 8
test "$(stat -c %s monitor.log.1)" = 10000000
files=$(find . -name 'monitor.log*' ! -name '*.lock' -type f | wc -l)
test "$files" = 10
echo "PASS total=$files oldest=$(cat monitor.log.9)"
