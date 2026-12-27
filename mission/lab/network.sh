#!/bin/bash
set -euo pipefail
[[ -e /.dockerenv && ! -e /sys/class/net/eth0 && -f /lab/agent_app.py ]] || exit 2
mkdir -p /run/sshd
printf 'Port 20022\nPermitRootLogin no\n' > /etc/ssh/sshd_config.d/00-b4-1.conf
sshd -t
sshd -T | grep -E '^(port|permitrootlogin) '
/usr/sbin/sshd
ss -tulnp | grep -E 'sshd|15034'
ssh-keygen -q -t ed25519 -N '' -f /tmp/b41-client
install -d -m 700 -o agent-admin /home/agent-admin/.ssh
install -m 600 -o agent-admin /tmp/b41-client.pub /home/agent-admin/.ssh/authorized_keys
login=(ssh -o BatchMode=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=/tmp/b41-hosts -i /tmp/b41-client -p 20022 agent-admin@127.0.0.1 whoami)
"${login[@]}"
ufw default deny incoming
ufw allow 20022/tcp
ufw allow 15034/tcp
ufw --force enable
ufw status verbose
"${login[@]}"
sudo -u agent-admin sudo -n /usr/sbin/ufw status
