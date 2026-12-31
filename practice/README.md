# B4-1 직접 실습 기록

[처음 배우기](../study/basics.md) · [명령어 사전](../study/commands.md) · [이어지는 자동화](session/README.md)

**[공부 자료 · 직접 실습, 자동화 코드 해설, 복습 14문제](../study/README.md)**

[후속 실습 09~16 · 환경 변수, 앱 기동, cron 실측, 로그 관리](session/README.md)

**진행 지점 · SSH와 UFW 설정, 계정 분리, 공유 파일 수정 및 보호 디렉터리 접근 거부까지 확인**

Windows PowerShell에서 Docker의 Ubuntu 22.04.5 LTS 컨테이너를 실행했다. 아래는 직접 입력한 터미널 기록과 캡처 18장이다. 각 절을 펼치면 원문에서 발췌한 명령과 출력을 볼 수 있다. 프롬프트는 간략히 표시하고 개인 경로, 무관한 컨테이너, 반복 설치 메시지는 생략했다.

| 확인 항목 | 결과 | 증거 |
|---|---|---|
| SSH | 20022 LISTEN, permitrootlogin no | [통합 화면](images/04-listen.png) |
| UFW | 수신 기본 차단, 20022·15034/tcp 허용 | [적용 규칙](images/07-ufw.png) |
| 계정 | admin·dev는 두 그룹, test는 common만 추가 | [id](images/09-id.png) |
| 공유 | 660 파일에 dev와 test 모두 추가 성공 | [파일 권한](images/15-file.png) · [내용](images/17-content.png) |
| 접근 제한 | test의 키·로그 목록 조회 거부 | [차단 결과](images/18-denied.png) |

[기존 대체 앱 시험 보고서](../mission/수행내역서.md)는 별도 환경에서 실행한 기록이다. 두 환경의 GID와 PID는 다를 수 있다.

## 01 · Docker와 Ubuntu 준비

PowerShell에서 b4-1 컨테이너를 실행했다. 호스트 포트는 127.0.0.1에 연결했다. Ubuntu 안에서 root 계정, 현재 위치 /, x86_64 아키텍처를 확인했다.

![Ubuntu 22.04.5 LTS 버전 확인](images/01-ubuntu.png)

<details>
<summary>명령과 출력 보기 · 원문 10–11, 53–59, 96–103행</summary>

```text
PS> docker --version
Docker version 29.8.1, build 4a63305
PS> docker run -it --name b4-1 --cap-add=NET_ADMIN -p 127.0.0.1:20022:20022 -p 127.0.0.1:15034:15034 ubuntu:22.04 /bin/bash
# whoiam
bash: whoiam: command not found
# whoami
root
# pwd
/
# uname -m
x86_64
# cat /etc/os-release
PRETTY_NAME="Ubuntu 22.04.5 LTS"
NAME="Ubuntu"
VERSION_ID="22.04"
VERSION="22.04.5 LTS (Jammy Jellyfish)"
VERSION_CODENAME=jammy
```

</details>

## 02 · 패키지와 실행 경로

패키지 목록을 갱신하고 SSH·UFW·ACL·cron 도구를 설치했다. which 목록에서 빠진 ss는 03절의 실제 LISTEN 출력으로 확인했다.

![설치된 프로그램의 실행 경로](images/02-tools.png)

<details>
<summary>명령과 출력 보기 · 원문 111, 130–135, 702–712행</summary>

```text
# apt update
Fetched 50.6 MB in 11s (4520 kB/s)
Reading package lists... Done
Building dependency tree... Done
Reading state information... Done
8 packages can be upgraded. Run 'apt list --upgradable' to see them.
# DEBIAN_FRONTEND=noninteractive apt install -y openssh-server sudo ufw acl cron nano procps iproute2 unzip util-linux python3
# which sshd sudo ufw getfacl cron nano ps unzip flock python3
/usr/sbin/sshd
/usr/bin/sudo
/usr/sbin/ufw
/usr/bin/getfacl
/usr/sbin/cron
/usr/bin/nano
/usr/bin/ps
/usr/bin/unzip
/usr/bin/flock
/usr/bin/python3
```

</details>

## 03 · SSH 설정과 수신 확인

설정을 백업한 뒤 nano에서 Port와 PermitRootLogin을 변경했다. sshd -t는 오류 없이 끝났고, sshd -T와 ss에서 20022 및 PID 3819를 확인했다. 일반 계정의 원격 접속 성공 여부는 이 기록에 포함되지 않는다.

![저장된 SSH 설정](images/03-config.png)

![SSH 유효 설정과 수신 포트 및 방화벽 상태](images/04-listen.png)

<details>
<summary>명령과 출력 보기 · 원문 839–841, 844–848, 851–852, 879, 884–892행</summary>

```text
# grep -E '^(#?Port|#?PermitRootLogin) ' /etc/ssh/sshd_config
#Port 22
#PermitRootLogin prohibit-password
# cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
# nano /etc/ssh/sshd_config
# grep -E '^(Port|PermitRootLogin) ' /etc/ssh/sshd_config
Port 20022
PermitRootLogin no
# mkdir -p /run/sshd
# sshd -t
# /usr/sbin/sshd
# sshd -T | grep port
port 20022
gatewayports no
# ss -tulnp
Netid   State    Recv-Q   Send-Q     Local Address:Port        Peer Address:Port   Process
tcp     LISTEN   0        128              0.0.0.0:20022            0.0.0.0:*       users:(("sshd",pid=3819,fd=3))
tcp     LISTEN   0        128                 [::]:20022               [::]:*       users:(("sshd",pid=3819,fd=4))
# sshd -T | grep permitrootlogin
permitrootlogin no
```

</details>

## 04 · 방화벽 정책

최초 상태는 inactive였고 등록 규칙은 없었다. 수신은 기본 거부하고 TCP 20022와 15034만 허용했다. IPv4와 IPv6에 각각 같은 규칙이 보인다. 15034는 당시 앱을 실행하기 전이라 LISTEN 목록에는 없었다.

![UFW 설정 전](images/05-before.png)

![두 포트 추가와 활성화](images/06-rules.png)

![기본 정책과 최종 허용 규칙](images/07-ufw.png)

<details>
<summary>명령과 출력 보기 · 원문 893–900, 904–906, 909–920, 923–934행</summary>

```text
# ufw status
Status: inactive
# ufw show added
Added user rules (see 'ufw status' for running firewall):
(None)
# ufw default deny incoming
Default incoming policy changed to 'deny'
(be sure to update your rules accordingly)
# ufw default allow outgoing
Default outgoing policy changed to 'allow'
(be sure to update your rules accordingly)
# ufw allow 20022/tcp
Rules updated
Rules updated (v6)
# ufw allow 15034/tcp
Rules updated
Rules updated (v6)
# ufw show added
Added user rules (see 'ufw status' for running firewall):
ufw allow 20022/tcp
ufw allow 15034/tcp
# ufw enable
Firewall is active and enabled on system startup
# ufw status verbose
Status: active
Logging: on (low)
Default: deny (incoming), allow (outgoing), deny (routed)
New profiles: skip

To                         Action      From
--                         ------      ----
20022/tcp                  ALLOW IN    Anywhere
15034/tcp                  ALLOW IN    Anywhere
20022/tcp (v6)             ALLOW IN    Anywhere (v6)
15034/tcp (v6)             ALLOW IN    Anywhere (v6)
```

</details>

## 05 · 사용자와 그룹

agent-core를 먼저 만들어 GID 1000, agent-common은 1001을 받았다. 계정 생성 직후 agent-admin의 기본 그룹은 1002였다. usermod -aG로 기존 그룹을 유지하며 필요한 보조 그룹을 추가했다.

![세 계정의 홈과 Bash 셸](images/08-passwd.png)

![보조 그룹을 추가한 뒤의 id](images/09-id.png)

![core 두 명과 common 세 명](images/10-group.png)

<details>
<summary>명령과 출력 보기 · 원문 1028–1033, 1052–1055, 1058–1063, 1068–1095행</summary>

```text
# id
uid=0(root) gid=0(root) groups=0(root)
# ls -al /home
total 8
drwxr-xr-x 2 root root 4096 Apr 18  2022 .
drwxr-xr-x 1 root root 4096 Dec 30 10:13 ..
# groupadd agent-core
# grep agent /etc/group
agent-core:x:1000:
# groupadd agent-common
# grep agent /etc/group
agent-core:x:1000:
agent-common:x:1001:
# useradd -m -s /bin/bash agent-admin
# useradd -m -s /bin/bash agent-dev
# useradd -m -s /bin/bash agent-test
# ls -al /home
total 20
drwxr-xr-x 1 root        root        4096 Dec 30 11:04 .
drwxr-xr-x 1 root        root        4096 Dec 30 10:13 ..
drwxr-x--- 2 agent-admin agent-admin 4096 Dec 30 11:04 agent-admin
drwxr-x--- 2 agent-dev   agent-dev   4096 Dec 30 11:04 agent-dev
drwxr-x--- 2 agent-test  agent-test  4096 Dec 30 11:04 agent-test
# grep agent /etc/passwd
agent-admin:x:1000:1002::/home/agent-admin:/bin/bash
agent-dev:x:1001:1003::/home/agent-dev:/bin/bash
agent-test:x:1002:1004::/home/agent-test:/bin/bash
# id agent-admin
uid=1000(agent-admin) gid=1002(agent-admin) groups=1002(agent-admin)
# usermod -aG agent-common,agent-core agent-admin
# usermod -aG agent-common,agent-core agent-dev
# usermod -aG agent-common agent-test
# id agent-admin
uid=1000(agent-admin) gid=1002(agent-admin) groups=1002(agent-admin),1000(agent-core),1001(agent-common)
# id agent-dev
uid=1001(agent-dev) gid=1003(agent-dev) groups=1003(agent-dev),1000(agent-core),1001(agent-common)
# id agent-test
uid=1002(agent-test) gid=1004(agent-test) groups=1004(agent-test),1001(agent-common)
# grep agent /etc/group
agent-core:x:1000:agent-admin,agent-dev
agent-common:x:1001:agent-admin,agent-dev,agent-test
agent-admin:x:1002:
agent-dev:x:1003:
agent-test:x:1004:
```

</details>

## 06 · 경로와 소유권

AGENT_HOME을 현재 셸에 설정했다. 경로를 만든 직후 root 소유였던 디렉터리를 작업 역할에 맞춰 변경했다. 앱 루트는 750, bin은 2750, 공유·키·로그 경로는 2770이다.

![AGENT_HOME 확인](images/11-home.png)

![디렉터리 생성과 chown·chmod 전후 비교](images/12-permissions.png)

<details>
<summary>명령과 출력 보기 · 원문 1096–1139행</summary>

```text
# export AGENT_HOME=/opt/agent-app
# echo $AGENT_HOME
/opt/agent-app
# mkdir -p "$AGENT_HOME/bin"
# mkdir -p "$AGENT_HOME/upload_files"
# mkdir -p "$AGENT_HOME/api_keys"
# mkdir -p /var/log/agent-app
# ls -al "$AGENT_HOME"
total 20
drwxr-xr-x 5 root root 4096 Dec 30 11:11 .
drwxr-xr-x 1 root root 4096 Dec 30 11:11 ..
drwxr-xr-x 2 root root 4096 Dec 30 11:11 api_keys
drwxr-xr-x 2 root root 4096 Dec 30 11:11 bin
drwxr-xr-x 2 root root 4096 Dec 30 11:11 upload_files
# ls -ld /var/log/agent-app
drwxr-xr-x 2 root root 4096 Dec 30 11:12 /var/log/agent-app
# chown agent-admin:agent-common /opt/agent-app/upload_files
# chown root:agent-common /opt/agent-app
# chown agent-dev:agent-core /opt/agent-app/bin
# chown agent-admin:agent-core /opt/agent-app/api_keys
# chown agent-admin:agent-core /var/log/agent-app
# ls -al "$AGENT_HOME"
ls -ld /var/log/agent-app
total 20
drwxr-xr-x 5 root        agent-common 4096 Dec 30 11:11 .
drwxr-xr-x 1 root        root         4096 Dec 30 11:11 ..
drwxr-xr-x 2 agent-admin agent-core   4096 Dec 30 11:11 api_keys
drwxr-xr-x 2 agent-dev   agent-core   4096 Dec 30 11:11 bin
drwxr-xr-x 2 agent-admin agent-common 4096 Dec 30 11:11 upload_files
drwxr-xr-x 2 agent-admin agent-core 4096 Dec 30 11:12 /var/log/agent-app
# chmod 750 /opt/agent-app
# chmod 2750 /opt/agent-app/bin
# chmod 2770 /opt/agent-app/upload_files
# chmod 2770 /opt/agent-app/api_keys
# chmod 2770 /var/log/agent-app
# ls -al "$AGENT_HOME"
total 20
drwxr-x--- 5 root        agent-common 4096 Dec 30 11:11 .
drwxr-xr-x 1 root        root         4096 Dec 30 11:11 ..
drwxrws--- 2 agent-admin agent-core   4096 Dec 30 11:11 api_keys
drwxr-s--- 2 agent-dev   agent-core   4096 Dec 30 11:11 bin
drwxrws--- 2 agent-admin agent-common 4096 Dec 30 11:11 upload_files
# ls -ld /var/log/agent-app
drwxrws--- 2 agent-admin agent-core 4096 Dec 30 11:12 /var/log/agent-app
```

</details>

## 07 · SetGID와 기본 ACL

SetGID는 새 파일에 상위 디렉터리의 그룹을 물려준다. 세 경로에 기본 ACL을 적용해 일반적인 파일 생성 시 그룹 쓰기를 허용했다. getfacl의 default 항목과 ls의 + 표시로 적용을 확인했다.

![공유·키·로그 경로의 ACL](images/13-acl.png)

![SetGID와 ACL 표시](images/14-flags.png)

<details>
<summary>명령과 출력 보기 · 원문 1140–1197행</summary>

```text
# getfacl /opt/agent-app/upload_files
getfacl: Removing leading '/' from absolute path names
# file: opt/agent-app/upload_files
# owner: agent-admin
# group: agent-common
# flags: -s-
user::rwx
group::rwx
other::---

# setfacl -m d:u::rwx,d:g::rwx,d:o::--- /opt/agent-app/upload_files
# setfacl -m d:u::rwx,d:g::rwx,d:o::--- /opt/agent-app/api_keys
# setfacl -m d:u::rwx,d:g::rwx,d:o::--- /var/log/agent-app
# getfacl -p /opt/agent-app/upload_files
getfacl -p /opt/agent-app/api_keys
getfacl -p /var/log/agent-app
# file: /opt/agent-app/upload_files
# owner: agent-admin
# group: agent-common
# flags: -s-
user::rwx
group::rwx
other::---
default:user::rwx
default:group::rwx
default:other::---

# file: /opt/agent-app/api_keys
# owner: agent-admin
# group: agent-core
# flags: -s-
user::rwx
group::rwx
other::---
default:user::rwx
default:group::rwx
default:other::---

# file: /var/log/agent-app
# owner: agent-admin
# group: agent-core
# flags: -s-
user::rwx
group::rwx
other::---
default:user::rwx
default:group::rwx
default:other::---

# ls -al "$AGENT_HOME"
ls -ld /var/log/agent-app
total 20
drwxr-x---  5 root        agent-common 4096 Dec 30 11:11 .
drwxr-xr-x  1 root        root         4096 Dec 30 11:11 ..
drwxrws---+ 2 agent-admin agent-core   4096 Dec 30 11:11 api_keys
drwxr-s---  2 agent-dev   agent-core   4096 Dec 30 11:11 bin
drwxrws---+ 2 agent-admin agent-common 4096 Dec 30 11:11 upload_files
drwxrws---+ 2 agent-admin agent-core 4096 Dec 30 11:12 /var/log/agent-app
```

</details>

## 08 · 계정을 바꿔 권한 검증

agent-admin이 만든 test.txt의 소유 그룹은 agent-common, 권한은 660이었다. dev와 test가 같은 파일에 한 줄씩 추가했다. agent-test로 api_keys와 로그 폴더의 목록을 조회하자 두 곳 모두 Permission denied가 출력됐다.

![테스트 파일의 그룹과 권한](images/15-file.png)

![두 사용자가 파일에 추가](images/16-write.png)

![두 행이 보존된 결과](images/17-content.png)

![키와 로그 폴더 목록 조회 거부](images/18-denied.png)

<details>
<summary>명령과 출력 보기 · 원문 1198–1210행</summary>

```text
# sudo -u agent-admin touch /opt/agent-app/upload_files/test.txt
# ls -l /opt/agent-app/upload_files
total 0
-rw-rw---- 1 agent-admin agent-common 0 Dec 30 11:16 test.txt
# sudo -u agent-dev bash -c 'echo "Hello Dev" >> /opt/agent-app/upload_files/test.txt'
# sudo -u agent-test bash -c 'echo "Hello Test" >> /opt/agent-app/upload_files/test.txt'
# cat /opt/agent-app/upload_files/test.txt
Hello Dev
Hello Test
# sudo -u agent-test ls /opt/agent-app/api_keys
ls: cannot open directory '/opt/agent-app/api_keys': Permission denied
# sudo -u agent-test ls /var/log/agent-app
ls: cannot open directory '/var/log/agent-app': Permission denied
```

</details>

## 실습 중 해결한 오류

| 현상 | 원인과 해결 |
|---|---|
| invalid reference format | 이미지 태그 구분자는 하나다. ubuntu::22.04를 ubuntu:22.04로 고쳤고 로컬 이미지 목록을 확인했다. |
| docker run requires at least 1 argument | 옵션 다음에 ubuntu:22.04와 /bin/bash를 붙였다. |
| No such file or directory | /ect, /hom, /user/sbin 대신 /etc, /home, /usr/sbin을 사용했다. |
| 셸에 >만 표시 | 따옴표 짝이 맞지 않았다. 입력을 취소하고 작은따옴표를 양쪽에 사용했다. |
| sshd-T 명령을 찾지 못함 | 명령과 옵션을 띄어 sshd -T로 실행했다. |
| groupadd: invalid option | agent -common을 agent-common으로 수정했다. 이미 만든 그룹은 다시 만들 필요가 없다. |

## 후속 실습 현황

[Codex 실행 기록과 해설](session/README.md) · 같은 b4-1 컨테이너에서 이어서 진행했다.

- [x] env.sh에 환경 변수 5개 저장 및 agent-admin 확인
- [x] 실습용 키 권한과 대체 앱 기동 5단계, 15034 수신 확인
- [x] 정상과 장애 두 경우, 로그 누적 및 순환 확인
- [x] cron 매분 실행 및 115초 동안 두 행 증가 확인
- [x] 통계 구간 필터와 임시 로그 보존 정책 시험
- [ ] 제공 앱 확보 후 공식 부팅 검사 및 실측 기록

[환경 설정과 실행 가이드](../mission/README.md) · [19개 평가 문항](../mission/평가표.md)
