# 1부 · 직접 입력한 명령으로 배우는 Linux

[처음 보는 기호 해설](symbols.md) · [로그와 오류를 구별하는 법](trace.md)

**처음 공부한다면** · [STEP 0 · TCP가 뭔가요?](basics.md#tcp) → [IP와 포트 읽기](basics.md#address) → [LISTEN과 방화벽 구분](basics.md#listen)

**명령어를 한 줄씩 배우는 상세 교재**

- [STEP 1~5 · Docker와 SSH, 방화벽](step-a.md)
- [STEP 6~9 · 계정과 권한](step-b.md)
- [STEP 9-9 · 실제 사용자별 접근 권한 테스트](step-b.md#s9-9)

[공부방](README.md) · [실습 사진 18장](../practice/README.md)

## 1. 지금 명령을 어디에 입력하고 있지?

`PS C:\Users\lollo>`는 Windows PowerShell이다. 여기서 Docker에 컨테이너를 실행하라고 요청했다. `root@852145e93b41:/#`로 바뀐 뒤부터는 Ubuntu 컨테이너 안이다. `root`는 사용자, `852145e93b41`은 이 실습의 호스트 이름, `/`는 현재 위치다.

- **이미지**는 컨테이너를 만들 때 쓴 원본이다. `docker images`에서 `ubuntu:22.04`를 확인했다.
- **컨테이너**는 이 이미지로 만든 실습 환경이다. `docker ps -a`로 중지된 것까지 볼 수 있다.
- **셸**은 명령을 해석한다. `docker run` 마지막의 `ubuntu:22.04 /bin/bash`는 어느 이미지에서 무엇을 실행할지 정한다.

이미 만든 환경에 다시 들어갈 때는 PowerShell에서 상태부터 본다.

```powershell
docker ps -a --filter name=b4-1
```

실행 중이면 `docker exec -it b4-1 /bin/bash`를 쓴다. 중지됐다면 `docker start b4-1`부터 실행한다. 컨테이너가 다시 켜져도 이전에 직접 띄운 서비스가 모두 살아난다고 가정하지 않는다. [재시작 순서](../practice/session/README.md)

**직접 확인** · Ubuntu 안에서 다음을 한 줄씩 실행해 보자.

```bash
whoami
pwd
ls -al /
cat /etc/os-release
uname -m
```

순서대로 사용자, 위치, 숨김 항목까지 포함한 목록, 배포판, CPU 아키텍처를 보여 준다. [실습 화면](../practice/images/01-ubuntu.png)에서는 Ubuntu 22.04.5 LTS와 x86_64 환경을 사용했다. `apt update`는 설치 가능한 패키지 목록을 갱신하고 `apt install`은 도구를 설치한다. `which sshd cron ss`는 실행 파일 위치를 찾는다. 설치와 실행은 따로 확인한다.

## 2. SSH 설정을 저장한 뒤 왜 세 번 확인했을까?

SSH는 원격으로 명령을 실행할 때 쓰는 통신 방식이다. `sshd`가 서버에서 연결을 기다린다. 먼저 `cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak`로 원본을 보관했다. 이미 백업이 있다면 덮어쓰지 않는다.

nano에서 줄 앞의 `#`을 제거하고 `Port 20022`, `PermitRootLogin no`를 각각 입력했다. 위쪽 별표는 아직 저장하지 않은 변경이 있다는 뜻이다. **Ctrl+O → Enter → Ctrl+X** 순으로 저장하고 나왔다.

```bash
sshd -t
sshd -T | grep -E '^(port|permitrootlogin) '
ss -tulnp
```

1. 소문자 `-t`는 문법과 키를 검사한다. 성공하면 보통 출력이 없다.
2. 대문자 `-T`는 설정을 읽어 계산한 값을 출력한다. `^`는 줄 시작, `|`는 정규식 안에서 두 이름 중 하나를 뜻한다. 따옴표 바깥의 `|`는 왼쪽 출력을 오른쪽 명령에 전달한다.
3. `ss`는 실제 소켓을 본다. `t/u`는 TCP와 UDP, `l`은 수신 대기, `n`은 숫자 표시, `p`는 프로세스다. [sshd가 20022를 수신한 화면](../practice/images/04-listen.png)을 확인하자.

설정 파일을 바꿔도 이미 실행 중인 데몬에 자동 반영된다고 볼 수 없다. 실습에서는 `/run/sshd`를 준비하고 `/usr/sbin/sshd`로 시작했다. root 직접 로그인을 금지해도 Docker 콘솔에서 `whoami`가 root인 것은 정상이다. SSH 인증을 거치지 않았기 때문이다.

## 3. 방화벽이 허용했는데 왜 15034가 안 보였을까?

[UFW 결과](../practice/images/07-ufw.png)에서 `active`는 활성 상태, `deny (incoming)`은 들어오는 연결을 기본 차단한다는 뜻이다. 20022와 15034는 TCP 예외다. `(v6)`는 같은 규칙의 IPv6 버전이다.

- `ufw status verbose`로 **허용했는지** 확인한다.
- `ss -ltnp`로 **받을 프로그램이 있는지** 확인한다.
- PowerShell에서 `docker port b4-1`로 **Windows의 어느 주소와 연결했는지** 확인한다.

이때는 SSH만 실행 중이었다. 15034는 나중에 앱을 시작해야 나타났다. 컨테이너 안의 `0.0.0.0`과 Windows 쪽의 `127.0.0.1`도 서로 다른 환경의 주소다. 이 실습에서는 Windows 자신의 루프백 주소에만 포트를 공개했다.

## 4. 계정을 만들었는데 왜 그룹에 또 넣었을까?

`useradd -m -s /bin/bash agent-dev`에서 `-m`은 홈 생성, `-s`는 로그인 셸 지정이다. 사용자 이름이 같아도 사람별 기본 그룹과 업무별 공유 그룹은 구분된다.

```bash
id agent-admin
id agent-dev
id agent-test
getent group agent-core
```

`uid`는 사용자 번호, `gid`는 기본 그룹 번호, `groups`는 전체 그룹 목록이다. `usermod -aG agent-common,agent-core agent-dev`에서 `-G`는 보조 그룹 목록, `-a`는 기존 목록에 추가한다는 뜻이다. 기존 로그인 세션에는 변경 전 그룹이 남을 수 있다.

[실제 id 출력](../practice/images/09-id.png)에서 세 명 모두 common, 관리자와 개발자만 core에 속한다. 숫자 대신 그룹 이름으로 설명해 보자.

## 5. 750과 2770을 눈으로 읽기

`chown`은 소유자와 그룹을, `chmod`는 권한을 정한다. 오른쪽 세 숫자는 소유자·그룹·기타 순서다. 읽기 4, 쓰기 2, 실행 1을 더한다. 디렉터리에서 실행 권한은 안으로 들어가 경로를 따라가는 권한이다.

- `/opt/agent-app` · 750. root가 관리하고 common은 목록을 보고 통과한다.
- `bin` · 2750. dev가 관리하고 core는 읽고 통과한다.
- `upload_files` · 2770. common이 함께 쓴다.
- `api_keys`와 `/var/log/agent-app` · 2770. core가 함께 쓴다.

**앞의 2와 기본 ACL은 각각 무엇을 물려줄까?** 디렉터리의 SetGID는 새 항목이 부모 그룹을 이어받게 한다. 기본 ACL은 자식의 초기 권한을 정할 때 쓰인다. 프로그램이 요청한 생성 권한이 상한이라서 `touch`로 만든 일반 파일에 실행 권한이 저절로 붙지는 않는다.

[ACL 화면](../practice/images/13-acl.png) → [생성된 파일](../practice/images/15-file.png) → [두 줄이 남은 결과](../practice/images/17-content.png)

admin이 만든 파일이 `agent-common` 그룹에 `660`으로 생성됐다. 그래서 dev와 test가 각각 한 줄씩 추가할 수 있었다. 반대로 [test의 접근 거부](../practice/images/18-denied.png)는 키와 로그 폴더의 목록 조회가 제한됐다는 증거다.

## 6. 그날 막혔던 오류 다시 보기

- `doker ps` → `docker ps`. 명령을 찾지 못하면 첫 단어를 먼저 읽는다.
- `ubuntu::22.04` → `ubuntu:22.04`. 이미지와 태그 사이 콜론은 하나다.
- `docker run requires at least 1 argument` → 옵션 뒤에 이미지 이름이 빠졌다.
- `/ect/passwd` → `/etc/passwd`. 자동 완성은 Tab이다.
- `sshd-T` → `sshd -T`. 명령과 옵션 사이에는 공백을 둔다.
- `groupadd agent -common` → `groupadd agent-common`. 그룹 이름 안에는 공백이 없다.
- `>`만 계속 뜨면 따옴표가 짝을 이루는지 본다. Ctrl+C로 미완성 입력을 취소하고 다시 입력한다. 여기서 `>`는 셸이 다음 입력을 기다리는 표시다.

[다음 · 환경 변수에서 자동 점검까지 →](automation.md)
