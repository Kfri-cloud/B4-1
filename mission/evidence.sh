#!/bin/bash
# Run as the original sudo-capable VM user, in the second terminal.
set -eu
umask 077
export LC_ALL=C
dir="$HOME/b4-1-evidence"
mkdir -p "$dir"
sudo -v
file=$(mktemp "$dir/verification-XXXXXX.md")
echo "저장 위치 $file"
exec > >(tee "$file") 2>&1
echo '# B4-1 실측 기록'
date -Is
run() {
    local rc=0
    printf '\n$ '
    printf '%q ' "$@"
    printf '\n'
    "$@" || rc=$?
    echo "exit=$rc"
}
section() { printf '\n```\n\n## %s\n\n```text\n' "$1"; }
echo '## 1. SSH'
echo '```text'
run sudo sshd -t
run bash -o pipefail -c 'sudo sshd -T | grep -E "^(port|permitrootlogin) "'
run sudo ss -tulnp
section '2. UFW'
run sudo ufw status verbose
section '3. 계정과 그룹'
for u in agent-admin agent-dev agent-test; do run id "$u"; run groups "$u"; done
section '4. 파일 권한과 ACL'
run sudo stat -c '%A %a %U %G %n' /opt/agent-app/bin/monitor.sh
run sudo getfacl /opt/agent-app/{upload_files,api_keys} /var/log/agent-app
for path in /opt/agent-app/{upload_files,api_keys} /var/log/agent-app; do
    run sudo -u agent-test test -w "$path"
    run sudo -u agent-test test -x "$path"
done
section '5. Boot Sequence'
if [[ -s "$dir/boot.log" ]]; then
    run grep -aE 'Boot|\[[1-5]/5\]|\[OK\]|Agent READY' "$dir/boot.log"
else
    echo '부팅 기록 없음. 첫 창에서 앱을 실행한 후 다시 수집하세요.'
fi
section '6. PID, LISTEN 및 수동 실행 종료 코드'
run sudo ss -ltnp 'sport = :15034'
run sudo -u agent-admin /opt/agent-app/bin/monitor.sh
log=/var/log/agent-app/monitor.log
snapshot() {
    run date -Is
    run sudo stat -c '%i %s %y' "$log"
    run sudo wc -l "$log"
    run sudo tail -n 4 "$log"
}
section '7. monitor.log 누적 기록'
snapshot
section '8. cron 등록과 자동 실행'
run systemctl is-active cron
run sudo -u agent-admin crontab -l
# Leave a small gap after the manual sample.
sleep 3
since=$(date '+%F %T')
echo 'BEFORE'
snapshot
echo '75초 동안 수동 실행 금지'
sleep 75
echo 'AFTER'
snapshot
run bash -o pipefail -c 'sudo journalctl --since "$1" -t CRON --no-pager | grep -F "(agent-admin) CMD (/opt/agent-app/bin/monitor.sh)"' _ "$since"
echo '```'
