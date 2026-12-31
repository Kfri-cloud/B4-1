# B4-1 실습 가이드

> [!IMPORTANT]
> **이 문서는 공식 앱을 준비한 새 Ubuntu 가상 머신용이다.** 기존 Windows Docker에서 공부한다면 [기존 컨테이너 절차](../study/step-a.md#s1-1)를 따른다. [두 환경의 명령과 경로 차이](../study/trace.md#where)를 먼저 확인한다.

[VM 명령어와 기호 해설](../study/symbols.md#vm) · [서버 점검 순서](../study/trace.md) · [19문항 지도](../study/review.md)

**[공부 자료 · 직접 실습, 자동화 코드 해설, 복습 14문제](../study/README.md)**

[4분 30초 발표 대본과 19문항 답변](발표.md) · [발표 화면 HTML](발표.html)

[후속 실습 09~16 · 환경 변수, 앱 기동, cron 실측, 로그 관리](../practice/session/README.md)

[직접 실습 기록 · 명령어와 캡처 18장](../practice/README.md)

[19문항 답변과 확인 자료](평가표.md) · [격리 시험 출력](시험기록.md)

[수행 내역서](수행내역서.md)

**실행 결과** · [수행 내역서](수행내역서.md)에 Ubuntu 22.04.5의 실측값을 수록했다. 대체 서비스로 시험했으며 공식 앱 자체는 검증 전이다.

- 공식 앱이 없으면 [컨테이너 재현 가이드](lab/README.md)를 따른다. 이 경우 아래 VM 설치 단계는 건너뛴다.
- 공식 앱이 있으면 아래 절차를 따른다. [증거 수집기](evidence.sh)의 출력에서 인증 정보와 개인 경로를 가린 뒤 본인 실측값으로 갱신한다.
- [운영 판단과 장애 대응](#operations)에서 각 설정의 이유를 확인한다.

Ubuntu 22.04 LTS **새 실습 VM의 로컬 콘솔**을 기준으로 한다. 기존 서버의 방화벽 규칙을 덮어쓰지 않는다. VM 스냅샷을 먼저 만들고 sudo 가능한 기존 일반 계정으로 작업한다. 매 단계의 출력은 [수행 내역서](수행내역서.md)에 기록한다.

## 1. 파일 준비

이 자료의 압축을 푼 폴더에 미션 페이지에서 받은 `agent-app.zip`을 넣고 그 폴더에서 터미널을 연다. 아래 명령은 한 터미널에서 순서대로 실행하고 오류가 나면 해당 단계에서 멈춘다.

```bash
pwd
ls -l monitor.sh report.sh agent-app.zip
uname -m
sudo apt update
sudo apt install openssh-server ufw acl cron unzip procps iproute2 util-linux
sudo systemctl enable --now ssh cron
unzip -l agent-app.zip
unzip -n agent-app.zip -d app-source
find app-source -type f
```

## 2. SSH와 UFW

기존 설정을 확인한다. 별도 Port 지시문이나 기존 허용 규칙이 있다면 새 실습 VM인지 확인한다. 기본 Ubuntu 22.04 ssh.service 기준이다.

```bash
sudo ufw show added
sudo grep -REi '^[[:space:]]*(Port |PermitRootLogin )' /etc/ssh/sshd_config /etc/ssh/sshd_config.d/
sudo ufw default deny incoming
sudo ufw allow 20022/tcp
sudo ufw allow 15034/tcp
printf 'Port 20022\nPermitRootLogin no\n' | sudo tee /etc/ssh/sshd_config.d/00-b4-1.conf
sudo sshd -t && sudo systemctl restart ssh
sudo sshd -T | grep -E '^(port|permitrootlogin) '
sudo ss -tuln | grep -E 'LISTEN.*:(22|20022)[[:space:]]'
sudo ss -ltnp | grep sshd
```

출력에 port 20022와 permitrootlogin no가 있는지 확인한다. 다른 터미널에서 `ssh -p 20022 기존계정@VM주소`로 로그인한 뒤 진행한다. 접속에 실패하면 콘솔에서 생성한 설정을 수정하고 sshd -t부터 다시 확인한다.

```bash
sudo ufw enable
sudo ufw status verbose
sudo ufw status numbered
```

허용 포트는 20022/tcp와 15034/tcp뿐이어야 한다. 기본 차단 정책은 이미 존재하는 허용 규칙을 제거하지 않는다.

## 3. 계정과 권한

이 가이드는 개인 홈을 공유하지 않도록 앱 기준 경로를 /opt/agent-app으로 정했다. 계정과 그룹 생성은 처음 한 번만 실행한다.

```bash
sudo groupadd agent-common
sudo groupadd agent-core
for u in agent-admin agent-dev agent-test; do
  sudo adduser --disabled-password --gecos "" "$u"
  sudo usermod -aG agent-common "$u"
done
sudo usermod -aG agent-core agent-admin
sudo usermod -aG agent-core agent-dev
for u in agent-admin agent-dev agent-test; do id "$u"; groups "$u"; done

H=/opt/agent-app
sudo install -d -o root -g agent-common -m 751 "$H"
sudo install -d -o agent-dev -g agent-core -m 2750 "$H/bin"
sudo install -d -o agent-admin -g agent-common -m 2770 "$H/upload_files"
sudo install -d -o agent-admin -g agent-core -m 2770 "$H/api_keys" /var/log/agent-app
sudo setfacl -m d:u::rwx,d:g::rwx,d:o::--- "$H/upload_files" "$H/api_keys" /var/log/agent-app
sudo getfacl "$H/upload_files" "$H/api_keys" /var/log/agent-app
sudo -u agent-test touch "$H/upload_files/test-ok"
sudo -u agent-test ls "$H/api_keys"
sudo -u agent-test ls /var/log/agent-app
```

마지막 두 줄은 Permission denied가 정상이다. 2770의 첫 숫자 2는 새 파일이 폴더의 그룹을 물려받게 한다. 기본 ACL은 파일 생성 시 허용된 범위에서 그룹 권한을 유지한다.

## 4. 앱과 스크립트 배치

**왜 위에서 751을 썼을까?** 기존 Docker 실습은 750이다. 이 VM 절차에서는 앱 그룹 밖의 일반 사용자도 정확한 경로로 current 링크를 조회할 수 있도록 상위 폴더에 통과 권한 1만 추가했다. 목록을 읽는 권한은 없고 키와 로그 디렉터리에는 별도 제한이 적용된다.

아래 명령은 제공 파일명이 미션 안내와 같은 경우에 사용한다. src가 비어 있으면 실제 파일명과 아키텍처를 먼저 확인한다.

```bash
H=/opt/agent-app
case "$(uname -m)" in
  x86_64) app=agent-app-linux-x86 ;;
  aarch64|arm64) app=agent-app-linux-arm64 ;;
  *) echo '지원 아키텍처 확인 필요' ;;
esac
src=$(find app-source -type f -name "$app" -print -quit)
printf '%s\n' "$src"
sudo install -o root -g agent-core -m 750 "$src" "$H/$app"
sudo ln -sfn "$app" "$H/current"
sudo tee "$H/env.sh" >/dev/null <<'ENV'
export AGENT_HOME=/opt/agent-app
export AGENT_PORT=15034
export AGENT_UPLOAD_DIR="$AGENT_HOME/upload_files"
export AGENT_KEY_PATH="$AGENT_HOME/api_keys/t_secret.key"
export AGENT_LOG_DIR=/var/log/agent-app
ENV
sudo -u agent-admin bash -c 'umask 007; read -rs -p "미션 PDF 4쪽의 키 내용 입력 후 Enter: " key && printf "%s\n" "$key" > /opt/agent-app/api_keys/t_secret.key'
sudo -u agent-dev tee "$H/bin/monitor.sh" < monitor.sh >/dev/null
sudo -u agent-dev chmod 750 "$H/bin/monitor.sh"
sudo install -o agent-dev -g agent-core -m 750 report.sh "$H/bin/report.sh"
sudo ls -l "$H/bin"
```

키 입력 중에는 화면에 문자가 표시되지 않는다. 실제 서비스 키나 키 파일을 공개하지 않는다. cron에서 방화벽 상태만 읽도록 `sudo visudo -f /etc/sudoers.d/b4-1`을 열어 다음 한 줄을 입력한다.

```text
agent-admin ALL=(root) NOPASSWD: /usr/sbin/ufw status
```

```bash
sudo visudo -c
sudo -u agent-admin sudo -n /usr/sbin/ufw status
mkdir -p -m 700 "$HOME/b4-1-evidence"
sudo -v
script -qefc 'sudo -u agent-admin bash -c "source /opt/agent-app/env.sh && cd /opt/agent-app && exec ./$(readlink /opt/agent-app/current)"' "$HOME/b4-1-evidence/boot.log"
```

다섯 검사 모두 [OK]이고 Agent READY가 나오면 이 창을 열어 둔다. 앱 파일명이 달라지면 monitor.sh의 pattern도 맞춰야 한다.

**Boot Sequence 판독 예시 · 실제 앱 출력은 별도 첨부**

첫 창의 `script -f`는 앱 실행 중에도 기록을 비운영 계정의 파일에 즉시 반영한다. 재시작하면 파일을 덮어쓰므로 이전 실행이 필요하면 먼저 복사한다.

```text
[1/5] Checking User Account        [OK]
[2/5] Verifying Environment Variables [OK]
[3/5] Checking Required Files      [OK]
[4/5] Checking Port Availability   [OK]
[5/5] Verifying Log Permission     [OK]
Agent READY
```

순서대로 일반 계정, 환경 변수 5개, 키 경로와 내용, 바인딩 전 포트 가용성, 로그 쓰기 권한을 확인한다. 마지막으로 실제 LISTEN과 로그 기록까지 대조해야 한다.

## 5. 두 번째 터미널에서 검증

```bash
sudo ss -ltnp 'sport = :15034'
sudo -u agent-admin pgrep -af '^([^ ]*/)?agent-app-linux-(x86|arm64)( |$)'
sudo -u agent-admin /opt/agent-app/bin/monitor.sh
echo "monitor exit=$?"
sudo -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
```

0.0.0.0:15034와 앱 PID를 대조한다. 스크립트는 agent-admin의 앱 프로세스와 TCP 수신 상태를 각각 검사한다. CPU는 1초간 전체 CPU 시간에서 idle과 iowait를 뺀 비율, 메모리는 MemAvailable을 제외한 비율, 디스크는 df의 / 사용률이다. 경고는 계속 진행하며 프로세스나 포트 실패는 1로 종료한다.

실패 테스트는 첫 창에서 Ctrl+C로 앱을 종료한 뒤 두 번째 창에서 스크립트와 echo "$?"를 다시 실행한다. 종료 코드 1을 확인하고 4단계 마지막 앱 실행 명령으로 다시 시작한다.

## 6. 매분 실행

`sudo -u agent-admin crontab -e`에서 기존 줄을 유지하고 아래 한 줄만 추가한다. 절대 경로로 파일을 지정하고 monitor.sh가 자체 PATH와 로그 경로를 정하므로 이 점검에는 로그인 셸의 AGENT_HOME이 필요 없다. 앱 기동 시에는 환경 설정을 따로 읽는다.

```cron
* * * * * /opt/agent-app/bin/monitor.sh
```

```bash
bash evidence.sh
sudo -u agent-admin /opt/agent-app/bin/report.sh
```

두 출력의 마지막 시각을 비교한다. 로그가 늘지 않으면 앱 실행 상태, systemctl status cron, sudo journalctl -u cron -n 20 순서로 확인한다. monitor.sh는 추가할 줄을 포함해 10,000,000바이트를 초과하기 전에 현재 로그를 순환한다. 현재 파일과 과거 9개를 유지한다. report.sh는 현재 로그의 유효한 행만 집계한다.

두 번째 창은 첫 창과 같은 일반 사용자로 열고 `mission` 폴더에서 실행한다. 수집기가 수동 점검을 한 번 실행한 뒤 BEFORE부터 75초간 기다린다. 이때 다른 창에서 monitor.sh를 실행하지 않는다. `~/b4-1-evidence/verification-*.md`에 저장된 원본은 로컬에 두고, 제출본에서는 다른 cron 작업, 개인 경로, 주소와 인증 정보를 가린다.

**로그 판독 예시 · 아래 숫자는 설명용 가상 값**

```text
BEFORE  wc -l = 12
[2026-12-27 14:00:14] PID:4321 CPU:2.4% MEM:9.8% DISK_USED:23%
AFTER   wc -l = 13
[2026-12-27 14:00:14] PID:4321 CPU:2.4% MEM:9.8% DISK_USED:23%
[2026-12-27 14:01:02] PID:4321 CPU:3.1% MEM:9.9% DISK_USED:23%
```

같은 inode에서 줄 수가 늘고 마지막 시각이 갱신되면 누적에 성공했다. 새 행의 시각과 `(agent-admin) CMD (/opt/agent-app/bin/monitor.sh)` 실행 시각도 대조한다. journal에 기록이 없다면 `sudo grep -F '(agent-admin) CMD (/opt/agent-app/bin/monitor.sh)' /var/log/syslog | tail`로 확인한다. inode가 바뀌었다면 순환 직전 기록은 monitor.log.1에 있다.

<a id="operations"></a>

## 7. 운영 판단과 장애 대응

### 접근 통제와 최소 권한 · #1~3, #11, #13~14

22번만 겨냥한 자동 로그인 시도는 SSH를 20022로 옮기면 줄어든다. 포트 난독화만으로 브루트포스 공격을 막을 수는 없다. `PermitRootLogin no`로 직접 관리자 접속을 막고 일반 계정에서 필요한 작업만 sudo로 수행한다. `sshd -T`의 port 20022와 permitrootlogin no, `ss -tuln`의 20022 LISTEN, 22번 sshd 부재를 함께 확인한다. UFW는 Status: active와 기본 수신 거부, 허용된 두 포트를 함께 검증한다.

| 대상 | 소유자 / 그룹 | 권한 | 운영 목적 |
|---|---|---|---|
| monitor.sh | agent-dev / agent-core | 750 | dev가 수정하고 admin이 그룹 권한으로 매분 실행한다. test는 실행할 수 없다. |
| upload_files | agent-admin / agent-common | 2770 | 세 계정이 공동으로 파일을 작성한다. |
| api_keys | agent-admin / agent-core | 2770 | QA 계정에서 키를 읽거나 바꿔 서비스 권한을 사용하는 위험을 줄인다. |
| /var/log/agent-app | agent-admin / agent-core | 2770 | 운영 정보 유출과 로그 변조를 줄여 장애 분석 기록을 보존한다. |

### 수집과 심각도 · #5~6, #9~10, #15~16

`pgrep`은 계정과 명령행으로 PID를 찾고 `ps -p PID -o user,pid,args`는 후보를 확인한다. `ss`는 iproute2에 포함되고 포트를 직접 필터링하므로 별도 net-tools 패키지의 netstat보다 이 환경에 적합하다. 프로세스 또는 LISTEN이 없으면 서비스 준비 실패로 exit 1을 반환해 정상 샘플로 오인하지 않도록 한다. UFW 비활성이나 자원 초과는 [WARNING] 후 수집을 계속해 장애 전후의 추세를 남긴다.

| 지표 | awk에서 읽는 값과 산식 | 경고 |
|---|---|---|
| CPU | /proc/stat 첫 행의 2~9열 합계와 5·6열 합계를 1초 간격으로 읽고 100 × (1 − Δidle·iowait합 / Δ전체)로 계산한다. guest 중복을 제외한다. | > 20% |
| MEM | /proc/meminfo에서 MemTotal과 MemAvailable의 둘째 열을 사용해 100 × (전체 − 가용) / 전체를 구한다. | > 10% |
| DISK_USED | df -P /의 두 번째 행 다섯째 열에서 끝의 %를 제거한다. | > 80% |

임계값과 같으면 경고를 내지 않는다. `printf '%s\n' "$line" >> /var/log/agent-app/monitor.log`는 이전 행을 보존한다. 단일 `>`로 열면 매번 기존 행이 사라져 시계열 분석이 불가능하다.

### 로그 순환 및 보존 정책 · #8, #12

**적용 방식** · Bash에서 flock으로 동시 쓰기를 직렬화하고 새 행과 줄바꿈을 포함해 10MB(10,000,000바이트)를 넘기 전에 순환한다. 가장 오래된 .9를 교체하고 기존 .1을 .2로, 현재 파일을 .1로 옮긴다. 현재 1개와 과거 9개, 총 10개를 유지한다. 잠금 파일은 로그 개수에서 제외한다.

**선택 근거** · logrotate는 예약 실행 시점에 크기를 검사하므로 검사 사이에 용량을 초과할 수 있다. 이 과제에서는 한 스크립트가 쓰기 직전에 검사할 수 있어 Bash 방식을 선택했다. 아래는 외부 관리로 전환할 때의 비교용 설정이다. 동일 파일에 두 방식을 동시에 적용하면 이름과 순환 순서가 충돌한다.

```text
/var/log/agent-app/monitor.log {
    size 10000000
    rotate 9
    su agent-admin agent-core
    create 0660 agent-admin agent-core
    missingok
    notifempty
}
```

### 웹 서버로 전환할 때 · #17

1. **프로세스** · Nginx라면 서비스 명칭과 master/worker 계정이 다르므로 기존 agent-admin 필터를 교체하고 `systemctl is-active nginx`와 worker 상태를 확인한다.
2. **포트** · 실제 설정에 맞춰 80/443 LISTEN 및 방화벽을 검토하고 HTTP 응답 코드와 TLS도 확인한다. 현재 미션의 포트 규칙은 그대로 둔다.
3. **로그와 임계값** · access.log와 error.log를 분리해 5xx 비율과 응답 지연을 관찰한다. 정상 시간대 및 피크 부하의 CPU·메모리 사용량과 디스크 증가 속도를 기준으로 경고값을 다시 정한다.

### 프로세스는 있지만 포트에 연결되지 않을 때 · #18

1. `sudo ss -ltnp 'sport = :15034'`로 소유 PID와 바인딩 주소를 확인한다. 다른 PID라면 포트 충돌을 조사한다. 현재 스크립트는 프로세스와 리스너를 독립적으로 검사하므로 PID 일치는 따로 확인한다.
2. LISTEN이 없다면 앱의 부팅 로그에서 bind 오류, 주소 사용 중, 환경 변수 오기, 기동 지연을 확인한다. 127.0.0.1에만 바인딩된 경우 외부 접속이 되지 않는다.
3. 로컬 LISTEN과 접속은 정상인데 외부만 실패하면 UFW, VM 포트 전달, 네트워크 경로 순으로 점검한다. 방화벽을 열어도 앱이 직접 수신 소켓을 만들지는 않는다.

### 로그 급증 대응 · #19

1. **즉시** · `df -h /`, `df -i /`, `sudo du -ah /var/log/agent-app | sort -h | tail`로 남은 공간과 원인을 확인한다. 오류 표본을 보존하고 중복 cron 등록과 반복 오류부터 해소한다.
2. **중기** · 순환 파일 크기와 개수, 쓰기 권한을 검증하고 보존이 필요한 자료는 별도 저장소에 압축 보관한다. 현재 로그를 무단 삭제하지 않는다.
3. **지속 관찰** · 분당 증가량과 남은 공간으로 고갈 예상 시간을 계산한다. 디스크 80% 초과, 기록 중단, 순환 실패 시 운영자가 확인하도록 알림을 연결한다.

## 참고 자료

- [Ubuntu logrotate 매뉴얼](https://manpages.ubuntu.com/manpages/jammy/man8/logrotate.8.html)
- [OpenSSH 서버 설정](https://man.openbsd.org/sshd_config)
- [ss 옵션과 필터](https://man7.org/linux/man-pages/man8/ss.8.html)

- [Ubuntu OpenSSH 설정](https://ubuntu.com/server/docs/how-to/security/openssh-server/)
- [Ubuntu 방화벽](https://ubuntu.com/server/docs/how-to/security/firewalls/)
- [기초 강의와 학습 목차](https://github.com/Kfri-cloud/B4-1)


## 8. 보너스 실습

report.sh는 인자 없이 현재 파일을 집계한다. 파일명 뒤에 로그와 동일한 시간대의 시작·종료 시각을 지정하면 양쪽 경계를 포함한다. 다음은 실습 기록에서 한 행을 선택한 구간이다.

```bash
sudo -u agent-admin /opt/agent-app/bin/report.sh /var/log/agent-app/monitor.log '2026-12-27 14:22:00' '2026-12-27 14:22:10'
sudo install -d -o agent-admin -g agent-core -m 2770 /var/log/monitor/agent-app/archive
sudo install -o agent-dev -g agent-core -m 750 retention.sh /opt/agent-app/bin/retention.sh
sudo -u agent-admin /opt/agent-app/bin/retention.sh --dry-run
```

[retention.sh](retention.sh)는 미리보기가 기본이다. 목록을 검토한 뒤에만 --apply로 실행한다. 수정 후 7일 이상 지난 /var/log/agent-app/*.log를 gzip으로 압축하고 무결성과 원본 일치를 확인한 뒤 원본을 제거한다. archive의 *.gz는 수정 후 30일부터 삭제한다. 파일명 끝이 .1~.9인 용량 백업은 이 정책의 대상이 아니다. 다른 프로그램이 쓰는 파일은 먼저 쓰기를 중지한다. 누락된 경로나 권한 부족은 경고와 함께 중단하며 대상이 없으면 변경 없이 종료한다.
