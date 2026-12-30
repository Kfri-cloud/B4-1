#!/bin/bash
set -eu
cd /opt/agent-app
expect_error(){
  if bin/monitor.sh; then exit 2; else rc=$?; fi
  echo "$1 exit=$rc"
  test "$rc" = 1
}
expect_error absent
d=$(mktemp -d)
echo 'import time; time.sleep(15)' > "$d/agent_app.py"
python3 "$d/agent_app.py" &
child=$!
sleep 1
ps -p "$child" -o pid,args
ss -ltn 'sport = :15034'
expect_error closed
kill "$child"
rm -- "$d/agent_app.py"
rmdir "$d"
test ! -e /var/log/agent-app/monitor.log
echo 'No normal sample written on failure'
