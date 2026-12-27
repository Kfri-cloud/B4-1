#!/bin/bash
# Only for a fresh disposable offline lab container, never for a host.
set -euo pipefail
[[ -e /.dockerenv && -f /lab/agent_app.py && ! -e /sys/class/net/eth0 && $(id -u) == 0 ]] || exit 2
cd /lab
source /etc/os-release
echo "$PRETTY_NAME $(uname -m)"
groupadd agent-common
groupadd agent-core
for u in agent-admin agent-dev agent-test; do
    useradd -m -s /bin/bash -G agent-common "$u"
done
for u in agent-admin agent-dev; do usermod -aG agent-core "$u"; done
for u in agent-admin agent-dev agent-test; do id "$u"; done
H=/opt/agent-app
install -d -m 751 -g agent-common "$H"
install -d -m 2750 -o agent-dev -g agent-core "$H/bin"
install -d -m 2770 -o agent-admin -g agent-common "$H/upload_files"
install -d -m 2770 -o agent-admin -g agent-core "$H/api_keys" /var/log/agent-app
setfacl -m d:u::rwx,d:g::rwx,d:o::--- "$H/upload_files" "$H/api_keys" /var/log/agent-app
getfacl -p "$H/upload_files" "$H/api_keys" /var/log/agent-app
sudo -u agent-test touch "$H/upload_files/qa"
for path in "$H/api_keys" /var/log/agent-app; do
    if sudo -u agent-test test -x "$path"; then exit 1; fi
    echo "QA denied $path"
done
install -o agent-dev -g agent-core -m 750 monitor.sh report.sh "$H/bin/"
stat -c '%U %G %a %n' "$H/bin/monitor.sh"
install -g agent-core -m 640 agent_app.py "$H/"
printf 'b41-lab-only\n' > "$H/api_keys/t_secret.key"
cat > "$H/env.sh" <<'ENV'
export AGENT_HOME=/opt/agent-app
export AGENT_PORT=15034
export AGENT_UPLOAD_DIR="$AGENT_HOME/upload_files"
export AGENT_KEY_PATH="$AGENT_HOME/api_keys/t_secret.key"
export AGENT_LOG_DIR=/var/log/agent-app
ENV
cat "$H/env.sh"
echo 'agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status' > /etc/sudoers.d/b4-1
chmod 440 /etc/sudoers.d/b4-1
visudo -c
printf 'module(load="imuxsock")\ncron.* /var/log/cron.log\n' > /tmp/lab-syslog.conf
rsyslogd -f /tmp/lab-syslog.conf
cron
sudo -u agent-admin bash -c 'cd /opt/agent-app && source env.sh && exec python3 ./agent_app.py' > /tmp/boot.log 2>&1 &
sleep 2
cat /tmp/boot.log
grep -q 'Agent READY' /tmp/boot.log
ss -ltnp 'sport = :15034'
sudo -u agent-admin "$H/bin/monitor.sh"
echo "manual exit=$?"
echo '* * * * * /opt/agent-app/bin/monitor.sh' | crontab -u agent-admin -
crontab -u agent-admin -l
date -Is
wc -l /var/log/agent-app/monitor.log
tail /var/log/agent-app/monitor.log
