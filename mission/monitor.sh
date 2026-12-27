#!/bin/bash
# Ubuntu 22.04 | agent-admin | 매분 실행
set -euo pipefail
export LC_ALL=C PATH=/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin
umask 007
log=/var/log/agent-app/monitor.log
fail() { echo "[ERROR] $*" >&2; exit 1; }
warn() { echo "[WARNING] $*"; }

# 긴 바이너리 이름은 ps의 짧은 comm 대신 명령행 시작 부분에서 찾는다.
pattern='^([^ ]*/)?(agent-app-linux-(x86|arm64)|agent_app\.py)( |$)|^([^ ]*/)?python[0-9.]* +([^ ]*/)?agent_app\.py( |$)'
pid=$(pgrep -u "$(id -u)" -o -f "$pattern") || fail 'Agent process missing'
echo "[OK] PID=$pid"
ports=$(ss -H -ltn 'sport = :15034') || fail 'ss failed'
[[ -n "$ports" ]] || fail 'TCP 15034 not listening'
echo '[OK] TCP 15034 LISTEN'

if status=$(sudo -n /usr/sbin/ufw status 2>/dev/null); then
    case "$status" in
        *"Status: active"*) echo '[OK] UFW active' ;;
        *"Status: inactive"*) warn 'UFW inactive' ;;
        *) warn 'Unknown UFW status' ;;
    esac
else
    warn 'Cannot inspect UFW. Check sudoers.'
fi

# CPU 누적 시간을 1초 간격으로 읽는다. guest는 user/nice에 이미 포함된다.
# awk: CPU 2~9열 합계, idle+iowait 5~6열. MEM은 Total과 Available의 2열.
# df -P /는 2행 5열에서 %만 제거한다.
ticks() {
    awk 'NR==1 {for(i=2;i<=9;i++) t+=$i; printf "%.0f %.0f\n",t,$5+$6}' /proc/stat
}
read -r t0 i0 < <(ticks)
sleep 1
read -r t1 i1 < <(ticks)
(( t1 > t0 )) || fail 'Invalid CPU sample'
cpu=$(awk -v t="$((t1-t0))" -v i="$((i1-i0))" 'BEGIN{printf "%.1f",100*(t-i)/t}')
mem=$(awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2; ok=1}
    END{if(!ok || !t) exit 1; printf "%.1f",100*(t-a)/t}' /proc/meminfo) || fail 'Memory sample failed'
disk=$(df -P / | awk 'NR==2{sub(/%$/,"",$5);print $5}')
[[ "$disk" =~ ^[0-9]+$ ]] || fail 'Disk sample failed'

check() {
    echo "$1=$2%"
    if awk -v x="$2" -v y="$3" 'BEGIN{exit !(x>y)}'; then
        warn "$1 $2% > $3%"
    fi
}
check CPU "$cpu" 20
check MEM "$mem" 10
check DISK_USED "$disk" 80

# 현재 파일 하나와 이전 파일 아홉 개. 추가할 줄까지 포함해 크기 검사.
exec 9>>"$log.lock"
flock -w 5 9 || fail 'Log busy'
line="[$(date '+%F %T')] PID:$pid CPU:$cpu% MEM:$mem% DISK_USED:$disk%"
size=0
if [[ -f "$log" ]]; then size=$(stat -c %s "$log"); fi
if (( size + ${#line} + 1 > 10000000 )); then
    for ((n=8;n>=1;n--)); do
        if [[ -f "$log.$n" ]]; then mv -f -- "$log.$n" "$log.$((n+1))"; fi
    done
    mv -f -- "$log" "$log.1"
fi
printf '%s\n' "$line" >> "$log"
echo "[OK] $log"
