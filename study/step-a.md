# Docker · Ubuntu · SSH · UFW

[공부방](README.md) · [1부 요약](hands-on.md) · [다음 →](step-b.md)

> PowerShell 표시가 없는 실행 명령은 실습용 Ubuntu의 root 셸 기준이다. 초기 설정을 이미 마쳤다면 조회 단계로 이동한다. 코드 발췌와 설정 내용은 읽기용이다.

[STEP 1-1 Docker 상태와 이미지 확인](#s1-1)

[STEP 2-1 Ubuntu 안에서 내 위치 확인](#s2-1)

[STEP 3-1 실습 도구 준비](#s3-1)

[STEP 4-1 SSH 설정 파일 편집](#s4-1)

[STEP 4-2 설정값과 실제 수신 구분](#s4-2)

[STEP 5-1 UFW 방화벽](#s5-1)

<a id="s1-1"></a>

## STEP 1-1. Docker 상태와 이미지 확인

Windows PowerShell에서 실습 환경이 이미 있는지 확인한다.

> **IP 주소와 포트는 어떻게 다를까?**
>
> 같은 컴퓨터에서 SSH와 앱을 동시에 실행하면 어디로 연결할지 어떻게 구별할까? **IP 주소**는 네트워크에서 접속할 위치를, **포트**는 그 주소에서 연결할 서비스의 번호를 나타낸다. 이 실습에서는 두 서비스 모두 TCP를 쓴다.
>
> - `127.0.0.1:20022` → 내 Windows에서 SSH로 접속할 때 쓰는 주소
> - `127.0.0.1:15034` → 같은 컴퓨터에서 실습 앱에 연결할 때 쓰는 주소
>
> **Docker 포트 연결**을 왼쪽부터 읽어 보자. `-p 127.0.0.1:20022:20022`에서 첫 번째 20022는 Windows가 받는 포트, 두 번째는 컨테이너에 전달할 포트다. 두 번호는 달라도 된다. 예를 들어 `127.0.0.1:30022:20022`로 만들었다면 Windows에서는 30022로 접속하고 컨테이너 안의 SSH는 여전히 20022에서 기다린다.
>
> **휴대폰에서 같은 주소를 쓰면?** 127.0.0.1은 명령을 실행하는 기기 자신을 가리킨다. 휴대폰에서 입력하면 휴대폰 자신을 찾는다.

### ① Docker가 응답하는지 확인

```powershell
docker --version
docker ps -a
docker images
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `docker` | 실행할 프로그램 |
| `--version` | 설치한 클라이언트 버전 표시 |
| `ps` | 컨테이너 목록 조회 |
| `-a` | 중지된 컨테이너도 포함 |
| `images` | 내려받은 이미지 목록 조회 |

**결과 읽기**

ubuntu:22.04가 images에 있어도 실행 중이라는 뜻은 아니다. ps 결과에서 b4-1의 STATUS가 Up이면 ③으로 간다.

### ② 새 실습 환경 만들기 · 최초 한 번만

```powershell
docker run -it --name b4-1 --cap-add=NET_ADMIN -p 127.0.0.1:20022:20022 -p 127.0.0.1:15034:15034 ubuntu:22.04 /bin/bash
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `run` | 이미지에서 새 컨테이너를 만들고 시작 |
| `-i` | 키보드 입력을 받을 수 있게 유지 |
| `-t` | 대화형 터미널 할당 |
| `--name` | 컨테이너 이름을 b4-1로 지정 |
| `--cap-add=NET_ADMIN` | 컨테이너의 방화벽 설정 실습에 필요한 네트워크 관리 권한 추가 |
| `-p` | Windows 주소와 포트를 컨테이너 포트에 연결 |
| `127.0.0.1` | Windows 자기 컴퓨터에서만 접속 |
| `20022:20022` | 왼쪽은 Windows SSH 포트, 오른쪽은 Ubuntu SSH 포트 |
| `15034:15034` | 앱 포트도 같은 방식으로 연결 |
| `ubuntu:22.04` | 이미지 이름과 버전 태그 |
| `/bin/bash` | 시작할 셸 |

**결과 읽기**

root@…:/#가 보이면 Ubuntu에 들어온 상태다. 이때는 바로 STEP 2-1로 간다. 이미지 이름이 빠지면 requires at least 1 argument가 뜬다.

### ③ 기존 환경에 다시 들어가기

```powershell
docker exec -it b4-1 /bin/bash
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `exec` | 실행 중인 환경에서 새 명령 시작 |
| `-it` | 대화형 입력과 터미널 사용 |
| `b4-1` | 이전에 만든 컨테이너 |
| `/bin/bash` | 안에서 열 셸 |

**결과 읽기**

Exited라면 PowerShell에서 `docker start b4-1`을 먼저 실행한다. [서비스 재시작 확인 순서](../practice/session/README.md)도 참고한다.

---

<a id="s2-1"></a>

## STEP 2-1. Ubuntu 안에서 내 위치 확인

실습 환경과 Windows의 파일 경로를 혼동하지 않도록 사용자와 운영체제를 확인한다.

### ① 사용자와 디렉터리 읽기

```bash
whoami
pwd
ls -al /
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `whoami` | 현재 명령을 실행하는 사용자 |
| `pwd` | 현재 작업 디렉터리의 절대 경로 |
| `ls` | 목록 조회 |
| `-a` | 점으로 시작하는 숨김 항목도 포함 |
| `-l` | 권한, 소유자, 그룹, 크기 등 표시 |
| `/` | Linux 최상위 디렉터리 |

**결과 읽기**

실습에서는 root와 /가 출력됐다. 목록의 첫 글자 d는 디렉터리, l은 심볼릭 링크다. /home은 사용자 홈을 모아 놓는 곳이다.

### ② 배포판과 CPU 아키텍처 구별하기

```bash
cat /etc/os-release
uname -m
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `cat` | 파일 내용 출력 |
| `/etc/os-release` | 운영체제 배포판 정보가 담긴 파일 |
| `uname` | 시스템 정보 조회 |
| `-m` | 시스템의 하드웨어 아키텍처 표시 |

**결과 읽기**

[실습 화면](../practice/images/01-ubuntu.png)에서 Ubuntu 22.04.5 LTS를 확인했다. x86_64는 아키텍처다. /ect 대신 /etc로 입력해야 한다.

---

<a id="s3-1"></a>

## STEP 3-1. 실습 도구 준비

새로운 Ubuntu 컨테이너를 준비할 때 쓴 명령이다. 이미 설치했다면 ②만 확인한다.

### ① 패키지 목록 갱신과 설치

```bash
apt update
DEBIAN_FRONTEND=noninteractive apt install -y openssh-server sudo ufw acl cron nano procps iproute2 unzip util-linux python3
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `apt` | Ubuntu 패키지 관리 도구 |
| `update` | 설치 가능한 패키지 목록 갱신 |
| `DEBIAN_FRONTEND=noninteractive` | 이번 명령에서 대화형 설정 질문을 줄임 |
| `install` | 나열한 패키지 설치 |
| `-y` | 설치 확인 질문에 자동 동의 |
| `openssh-server` | SSH 접속을 받는 sshd 제공 |
| `sudo` | 다른 사용자 권한으로 명령 실행 |
| `ufw` | 방화벽 관리 |
| `acl` | getfacl과 setfacl 제공 |
| `cron` | 예약 작업 실행 |
| `nano` | 터미널 편집기 |
| `procps` | ps와 pgrep 제공 |
| `iproute2` | ss로 소켓 조회 |
| `unzip` | ZIP 압축 해제 |
| `util-linux` | flock으로 파일 잠금 |
| `python3` | 실습용 대체 앱 실행 |

**결과 읽기**

업그레이드할 수 있는 패키지가 있다는 안내는 설치 실패를 의미하지 않는다. 설치가 끝나고 프롬프트가 돌아오면 다음으로 간다.

### ② 명령 이름과 파일 경로 연결하기

```bash
which sshd sudo ufw getfacl cron nano ps ss unzip flock python3
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `which` | 검색 경로에서 실행 파일 위치 찾기 |
| `sshd` | SSH 서버 프로그램 |
| `ss` | 소켓 상태를 조회하는 프로그램 |

**결과 읽기**

각 이름 사이를 띄운다. [도구 확인 화면](../practice/images/02-tools.png)에서 sshd는 /usr/sbin/sshd다. 경로가 나오는 것만으로 실행 중인지 알 수는 없다.

---

<a id="s4-1"></a>

## STEP 4-1. SSH 설정 파일 편집

기존 설정을 보관하고 두 줄을 수정한 과정이다. 설정이 끝난 환경에서는 4-2부터 확인한다.

> **SSH와 sshd** · SSH는 네트워크를 통해 다른 컴퓨터에 로그인하고 명령을 실행하는 암호화 통신 방식이다. 접속을 요청하는 프로그램은 `ssh`, 서버에서 연결을 기다리는 프로그램은 `sshd`다. 이번에는 기본 포트 22를 20022로 바꿨으므로 접속하는 쪽도 20022를 지정해야 한다.

### ① 원본을 보관하고 nano 열기

```bash
cp -n /etc/ssh/sshd_config /etc/ssh/sshd_config.bak
nano /etc/ssh/sshd_config
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `cp` | 파일 복사 |
| `-n` | 기존 백업이 있으면 덮어쓰지 않음 |
| `/etc/ssh/sshd_config` | 서버 설정 원본 |
| `/etc/ssh/sshd_config.bak` | 복사해 둘 파일 |
| `nano` | 터미널 편집기로 열기 |

**결과 읽기**

실습 당시 cp에 재실습용 보호 옵션 -n을 더했다. nano의 Ctrl+W로 Port를 찾고 줄 앞의 #을 제거한다.

### ② 설정 파일 안에서 수정할 두 줄

```text
Port 20022
PermitRootLogin no
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `Port` | SSH가 연결을 기다릴 TCP 포트 |
| `20022` | 실습에서 지정한 번호 |
| `PermitRootLogin` | root 계정의 SSH 직접 로그인 정책 |
| `no` | 직접 로그인 금지 |

**결과 읽기**

이 두 줄은 Bash에 입력하지 않는다. nano에서 Ctrl+O → Enter → Ctrl+X 순서로 저장 후 종료한다. [저장 결과](../practice/images/03-config.png)

---

<a id="s4-2"></a>

## STEP 4-2. 설정값과 실제 수신 구분

파일에 원하는 값이 있어도 실행 중인 프로그램이 그 값을 사용하는지는 별도로 확인한다.

> **TCP, UDP, LISTEN** · TCP는 먼저 연결을 맺고 데이터를 순서대로 전달한다. UDP는 연결을 맺는 과정 없이 메시지를 보내며 도착과 순서를 보장하지 않는다. 같은 번호라도 TCP와 UDP는 별개다.
>
> `LISTEN`은 TCP 서버가 새 연결을 기다린다는 뜻이다. `ss`의 `0.0.0.0:20022`는 이 컨테이너의 모든 IPv4 인터페이스에서 20022를 수신한다는 의미다. Windows에서 접속할 때는 앞에서 지정한 `127.0.0.1:20022`를 쓴다.

### ① 문법 검사와 적용될 설정 조회

```bash
mkdir -p /run/sshd
sshd -t
sshd -T | grep -E '^(port|permitrootlogin) '
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `mkdir` | 디렉터리 생성 |
| `-p` | 필요한 상위 디렉터리도 만들고 이미 있으면 유지 |
| `/run/sshd` | sshd 실행에 필요한 경로 |
| `-t` | 구성과 키의 유효성 검사 |
| `-T` | 설정을 해석한 결과 출력 |
| `\|` | 앞 명령의 출력을 뒤 명령의 입력으로 전달 |
| `grep` | 특정 패턴과 맞는 줄만 출력 |
| `-E` | 확장 정규식 사용 |
| `^` | 줄 시작 |
| `(port\|permitrootlogin)` | 둘 중 하나로 시작하는 설정명 선택 |

**결과 읽기**

소문자 -t는 성공하면 보통 조용하다. 대문자 -T 결과는 port 20022와 permitrootlogin no다. 따옴표 안의 세로줄은 선택, 밖의 세로줄은 파이프다.

### ② 실제 수신 소켓과 프로그램 확인

```bash
ss -tulnp
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `ss` | 네트워크 소켓 조회 |
| `-t` | TCP |
| `-u` | UDP |
| `-l` | 수신 대기 소켓만 조회 |
| `-n` | 숫자 포트 표시 |
| `-p` | 연결된 프로세스 표시 |

**결과 읽기**

[실측 화면](../practice/images/04-listen.png)의 0.0.0.0:20022와 [::]:20022는 IPv4와 IPv6다. 처음 설치해 sshd가 없는 상태에서만 문법 검사 성공 후 `/usr/sbin/sshd`로 시작하고 다시 확인한다. 실제 root 원격 로그인 거부 시도는 기록에 없다.

---

<a id="s5-1"></a>

## STEP 5-1. UFW 방화벽

Docker 콘솔에서 사용한 초기 설정이다. 원격 접속 중인 다른 서버에 그대로 적용하지 않는다.

> **“포트가 열렸다”는 말은 어디까지 확인한 걸까?**
>
> | 확인하려는 것 | 확인 방법 |
> |---|---|
> | 앱이 연결을 기다리나? | Ubuntu의 `ss -ltnp`에서 LISTEN 확인 |
> | 방화벽이 통신을 허용하나? | Ubuntu의 `ufw status verbose`에서 ALLOW IN 확인 |
> | Windows의 어느 포트로 연결하나? | PowerShell의 `docker port b4-1`에서 매핑 확인 |
> | 실제로 TCP 연결이 되나? | 앱 실행 후 PowerShell에서 `Test-NetConnection 127.0.0.1 -Port 15034` 실행 |
>
> 실습 초반에는 UFW에 15034가 허용돼도 앱이 아직 실행되지 않아 [수신 목록에 SSH만 보였다](../practice/images/04-listen.png). [앱 실행 후 기록](../practice/session/logs/16-final.txt)에는 두 포트가 모두 보인다. 마지막 명령은 추가 연습용이다. `TcpTestSucceeded : True`는 TCP 연결이 성립했다는 뜻이고 앱의 기능이 정상인지 판단하려면 별도 응답 확인이 필요하다.

### ① 기본 정책과 허용 규칙 정하기

```bash
ufw default deny incoming
ufw default allow outgoing
ufw allow 20022/tcp
ufw allow 15034/tcp
ufw show added
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `ufw` | 방화벽 규칙 관리 |
| `default` | 별도 규칙과 일치하지 않을 때 적용할 정책 |
| `deny` | 수신 차단에 사용 |
| `incoming` | 외부에서 들어오는 방향 |
| `allow` | 허용 |
| `outgoing` | 내부에서 나가는 방향 |
| `20022/tcp` | SSH 예외 |
| `15034/tcp` | 앱 예외 |
| `show added` | 등록된 사용자 규칙 표시 |

**결과 읽기**

활성화 전에 [두 규칙](../practice/images/06-rules.png)을 확인한다. 같은 포트를 두 번 등록할 필요가 없다.

### ② 방화벽 켜고 상태 읽기

```bash
ufw enable
ufw status verbose
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `enable` | 정책 활성화 |
| `status` | 현재 상태 조회 |
| `verbose` | 기본 정책까지 자세히 표시 |

**결과 읽기**

[실측](../practice/images/07-ufw.png)에서 active, deny (incoming), allow (outgoing)을 확인했다. (v6)는 IPv6 규칙이다. 15034는 허용했어도 앱을 띄우기 전까지 수신 목록에 나타나지 않는다.

---

[공부방](README.md) · [1부 요약](hands-on.md) · [다음 →](step-b.md)
