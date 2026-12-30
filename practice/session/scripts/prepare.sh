#!/bin/bash
set -euo pipefail
cd /opt/agent-app
test ! -e env.sh && test ! -e api_keys/t_secret.key && test ! -e bin/monitor.sh || exit 2
cat > env.sh <<'ENV'
export AGENT_HOME=/opt/agent-app
export AGENT_PORT=15034
export AGENT_UPLOAD_DIR="$AGENT_HOME/upload_files"
export AGENT_KEY_PATH="$AGENT_HOME/api_keys/t_secret.key"
export AGENT_LOG_DIR=/var/log/agent-app
ENV
chown root:agent-core env.sh
chmod 640 env.sh
sudo -u agent-admin bash -c 'echo b41-lab-only > api_keys/t_secret.key'
install -g agent-core -m 640 /tmp/rec41/agent_app.py .
install -o agent-dev -g agent-core -m 750 /tmp/rec41/{monitor,report,retention}.sh bin/
install -d -o agent-admin -g agent-core -m 2770 /var/log/monitor/agent-app/archive
echo 'agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status' > /tmp/rec41/ufw-rule
visudo -cf /tmp/rec41/ufw-rule
install -m 440 /tmp/rec41/ufw-rule /etc/sudoers.d/b4-1
visudo -c
sudo -u agent-admin bash -c 'source env.sh; env | grep ^AGENT_ | sort'
stat -c '%a %U %G %n' env.sh api_keys/t_secret.key bin/*.sh
sudo -u agent-test test ! -r api_keys/t_secret.key
echo 'agent-test: key access denied'
sudo -u agent-admin sudo -n /usr/sbin/ufw status | head -1
