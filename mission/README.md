# B4-1 실습 가이드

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
sudo ss -ltnp | grep sshd
```

출력에 port 20022와 permitrootlogin no가 있는지 확인한다. 다른 터미널에서 `ssh -p 20022 기존계정@VM주소`로 로그인한 뒤 진행한다. 접속에 실패하면 콘솔에서 생성한 설정을 수정하고 sshd -t부터 다시 확인한다.

```bash
sudo ufw enable
sudo ufw status verbose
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
for u in agent-admin agent-dev agent-test; do id "$u"; done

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
sudo -u agent-admin bash -c 'source /opt/agent-app/env.sh; cd "$AGENT_HOME" && exec "./$(readlink current)"'
```

다섯 검사 모두 [OK]이고 Agent READY가 나오면 이 창을 열어 둔다. 앱 파일명이 달라지면 monitor.sh의 pattern도 맞춰야 한다.

## 5. 두 번째 터미널에서 검증

```bash
sudo ss -ltnp 'sport = :15034'
sudo -u agent-admin /opt/agent-app/bin/monitor.sh
echo "$?"
sudo -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
```

0.0.0.0:15034와 앱 PID를 대조한다. 스크립트는 agent-admin의 앱 프로세스와 TCP 수신 상태를 각각 검사한다. CPU는 1초간 전체 CPU 시간에서 idle과 iowait를 뺀 비율, 메모리는 MemAvailable을 제외한 비율, 디스크는 df의 / 사용률이다. 경고는 계속 진행하며 프로세스나 포트 실패는 1로 종료한다.

실패 테스트는 첫 창에서 Ctrl+C로 앱을 종료한 뒤 두 번째 창에서 스크립트와 echo "$?"를 다시 실행한다. 종료 코드 1을 확인하고 4단계 마지막 앱 실행 명령으로 다시 시작한다.

## 6. 매분 실행

`sudo -u agent-admin crontab -e`에서 기존 줄을 유지하고 아래 한 줄만 추가한다. 경로가 절대경로라 로그인 셸의 환경 변수가 필요 없다.

```cron
* * * * * /opt/agent-app/bin/monitor.sh
```

```bash
sudo -u agent-admin crontab -l
sudo -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
sleep 75
sudo -u agent-admin tail -n 3 /var/log/agent-app/monitor.log
sudo -u agent-admin /opt/agent-app/bin/report.sh
```

두 출력의 마지막 시각을 비교한다. 로그가 늘지 않으면 앱 실행 상태, systemctl status cron, sudo journalctl -u cron -n 20 순서로 확인한다. monitor.sh는 추가할 줄을 포함해 10,000,000바이트를 초과하기 전에 현재 로그를 순환한다. 현재 파일과 과거 9개를 유지한다. report.sh는 현재 로그의 유효한 행만 집계한다.

## 참고 자료

- [Ubuntu OpenSSH 설정](https://ubuntu.com/server/docs/how-to/security/openssh-server/)
- [Ubuntu 방화벽](https://ubuntu.com/server/docs/how-to/security/firewalls/)
- [기초 강의와 학습 목차](https://github.com/Kfri-cloud/B4-1)
