# 환경 변수 · 앱 부팅 · 모니터링

[공부방](README.md) · [← 이전](step-b.md) · [다음 →](step-d.md)

> PowerShell 표시가 없는 실행 명령은 실습용 Ubuntu의 root 셸 기준이다. 초기 설정을 이미 마쳤다면 조회 단계로 이동한다. 코드 발췌와 설정 내용은 읽기용이다.

[STEP 10-1 환경 변수와 실행 권한](#s10-1)

[STEP 11-1 대체 앱 부팅 확인](#s11-1)

[STEP 12-1 monitor.sh의 프로세스와 포트 검사](#s12-1)

[STEP 12-2 방화벽 조회와 자원 경고](#s12-2)

[STEP 13-1 CPU·메모리·디스크 수치 추출](#s13-1)

<a id="s10-1"></a>

## STEP 10-1. 환경 변수와 실행 권한

이후는 Codex가 같은 컨테이너에서 진행한 작업이다. 이미 배치한 대체 앱 환경에서 조회하는 순서다.

### ① agent-admin으로 환경 설정 불러오기

```bash
sudo -u agent-admin bash -c 'source /opt/agent-app/env.sh && env | grep "^AGENT_" | sort'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `sudo` | 다른 계정으로 실행 |
| `-u` | 대상 계정 지정 |
| `agent-admin` | 실제 앱 실행 계정 |
| `bash` | 명령을 해석할 셸 |
| `-c` | 뒤 문자열을 명령으로 실행 |
| `source` | 현재 Bash에 설정 파일을 읽어 들임 |
| `&&` | 앞 명령이 성공한 경우 다음 명령 실행 |
| `env` | 환경 변수 출력 |
| `\|` | 앞 출력을 다음 명령에 전달 |
| `grep` | 접두사가 일치하는 줄 추출 |
| `^AGENT_` | AGENT_로 시작하는 줄 |
| `sort` | 이름순으로 정렬 |

**결과 읽기**

[실측 원문](../practice/session/logs/10-environment.txt)에서 AGENT_HOME, AGENT_KEY_PATH, AGENT_LOG_DIR, AGENT_PORT, AGENT_UPLOAD_DIR 다섯 줄을 찾는다. 이 Bash가 끝나면 바깥 root 셸에 값이 추가되지는 않는다. [설정 생성 코드](../practice/session/scripts/prepare.sh)

### ② 숫자로 소유권 확인

```bash
stat -c '%a %U %G %n' /opt/agent-app/env.sh /opt/agent-app/bin/monitor.sh
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `stat` | 파일 속성 조회 |
| `-c` | 표시할 형식을 지정 |
| `%a` | 8진수 권한 |
| `%U` | 소유자 |
| `%G` | 그룹 |
| `%n` | 파일명 |

**결과 읽기**

env.sh는 640 root agent-core, monitor.sh는 750 agent-dev agent-core다. admin은 그룹 권한으로 설정을 읽고 스크립트를 실행한다.

---

<a id="s11-1"></a>

## STEP 11-1. 대체 앱 부팅 확인

공식 앱을 확보하지 못해 [실습용 Python 앱](../mission/lab/agent_app.py)으로 검증했다. 공식 앱의 부팅 통과 여부는 남아 있다.

### ① 앱이 멈춰 있을 때만 시작 · PowerShell

```powershell
docker exec -d -u agent-admin -w /opt/agent-app b4-1 bash -c 'source env.sh && exec python3 ./agent_app.py > /var/log/agent-app/lab-boot.log 2>&1'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `docker` | Windows에서 Docker 호출 |
| `exec` | 실행 중인 컨테이너에서 명령 시작 |
| `-d` | 백그라운드 실행 |
| `-u` | agent-admin 계정으로 실행 |
| `-w` | 작업 위치를 /opt/agent-app으로 지정 |
| `b4-1` | 대상 컨테이너 |
| `bash` | 셸 실행 |
| `-c` | 명령 문자열 해석 |
| `source` | env.sh 설정 불러오기 |
| `&&` | 성공한 경우에만 앱 실행 |
| `python3` | Python으로 대체 앱 실행 |
| `>` | 이번 부팅 출력으로 파일을 새로 씀 |
| `2>&1` | 표준 오류도 표준 출력과 같은 곳에 저장 |

**결과 읽기**

기존 부팅 로그를 덮어쓰므로 복습할 때는 아래 조회부터 한다. 안쪽 exec는 Bash 프로세스를 앱으로 교체한다. -d 명령이 끝났다는 것만으로 기동 성공은 알 수 없다.

### ② 부팅 로그와 포트 함께 확인 · Ubuntu

```bash
cat /var/log/agent-app/lab-boot.log
ss -ltnp 'sport = :15034'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `cat` | 저장된 부팅 출력 읽기 |
| `-l` | 수신 대기 상태 |
| `-t` | TCP |
| `-n` | 번호로 표시 |
| `-p` | 소유 프로세스 표시 |
| `sport` | 로컬 포트 필터 |
| `:15034` | 앱 포트 지정 |

**결과 읽기**

[부팅 원문](../practice/session/logs/12-boot.txt)에서 계정 → 환경 변수 → 실습 키와 업로드 경로 → 포트 확보 → 로그 쓰기가 모두 [OK]였다. 이후 Agent READY (lab substitute)와 0.0.0.0:15034, PID 4314를 확인했다.

---

<a id="s12-1"></a>

## STEP 12-1. monitor.sh의 프로세스와 포트 검사

[monitor.sh 소스](../mission/monitor.sh)의 처리 순서다. 코드 발췌는 파일 안에서 읽는 예시이며 셸에 단독으로 붙여 넣지 않는다.

### ① 실행 계정과 일치하는 PID 찾기 · 코드 발췌

```bash
pid=$(pgrep -u "$(id -u)" -o -f "$pattern") || fail 'Agent process missing'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `pid=` | 찾은 번호를 변수에 저장 |
| `$(...)` | 실행 결과를 문자열로 사용 |
| `pgrep` | 조건에 맞는 프로세스의 번호 검색 |
| `-u` | 프로세스 소유 사용자 제한 |
| `id` | 현재 실행자 정보 조회 |
| `-u` | 안쪽 id에서 -u는 사용자 번호만 출력 |
| `-o` | 가장 오래된 일치 프로세스 하나 선택 |
| `-f` | 전체 실행 명령을 대상으로 검색 |
| `$pattern` | 소스 위쪽에 정의된 공식 앱 이름과 대체 앱 실행 패턴 |
| `\|\|` | 왼쪽이 실패하면 오른쪽 실행 |
| `fail` | 오류를 표준 오류에 쓰고 1로 종료하는 함수 |

**결과 읽기**

root로 모니터를 실행하면 root 소유 프로세스를 찾는다. 실제 앱이 agent-admin으로 실행됐으므로 모니터도 같은 계정으로 실행한다.

### ② 포트 결과가 비어 있는지 검사 · 코드 발췌

```bash
ports=$(ss -H -ltn 'sport = :15034') || fail 'ss failed'
[[ -n "$ports" ]] || fail 'TCP 15034 not listening'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `ports=` | 수신 목록 저장 |
| `-H` | 제목 행 생략 |
| `-ltn` | TCP 수신 소켓을 숫자로 조회 |
| `sport` | 로컬 포트 지정 |
| `[[` | Bash 조건식 시작 |
| `-n` | 문자열 길이가 0보다 큰지 확인 |
| `$ports` | 앞에서 저장한 결과 |
| `]]` | 조건식 종료 |
| `\|\|` | 조건이 거짓이면 실패 처리 |

**결과 읽기**

[장애 원문](../practice/session/logs/11-failures.txt)에서 프로세스 없음과 PID 4304가 있지만 포트가 닫힌 경우 모두 exit 1이다. 두 검사만으로는 같은 PID가 포트를 소유하는지 보장할 수 없어 11-1의 ss 결과와 대조한다.

### ③ 실제로 한 번 실행하고 종료 코드 확인 · 정상 시 로그 한 행 추가

```bash
sudo -u agent-admin /opt/agent-app/bin/monitor.sh
echo "$?"
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `sudo` | 다른 사용자 권한으로 실행 |
| `-u` | 사용할 계정 지정 |
| `agent-admin` | cron과 같은 실행자 |
| `/opt/agent-app/bin/monitor.sh` | 설치된 스크립트 절대 경로 |
| `echo` | 값 출력 |
| `$?` | 직전 명령의 종료 코드 |

**결과 읽기**

두 명령 사이에 다른 명령을 입력하지 않는다. [정상 기록](../practice/session/logs/12-boot.txt)의 normal exit=0과 비교한다. 자동 증가 시험 중에는 수동 실행을 섞지 않는다.

---

<a id="s12-2"></a>

## STEP 12-2. 방화벽 조회와 자원 경고

앱이 동작하는 동안 위험 신호도 함께 기록할 수 있도록 상태를 분류한다.

### ① cron처럼 비밀번호 입력 없이 UFW 상태 조회

```bash
sudo -u agent-admin sudo -n /usr/sbin/ufw status
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `sudo` | 바깥 명령은 root에서 admin으로 전환 |
| `-u` | 사용자 지정 |
| `agent-admin` | 상태를 확인할 일반 사용자 |
| `sudo` | 안쪽 명령은 허용된 조회만 관리자 권한으로 실행 |
| `-n` | 비밀번호를 묻지 않고 필요한 경우 실패 |
| `/usr/sbin/ufw` | 허용된 프로그램 경로 |
| `status` | 허용된 조회 인자 |

**결과 읽기**

active가 정상이다. inactive와 조회 권한 오류는 서로 다른 경고다. [준비 코드](../practice/session/scripts/prepare.sh)는 이 조회 명령만 비밀번호 없이 허용하고 visudo로 검사했다.

### ② 경고 조건 읽기 · 코드 발췌

```bash
check CPU "$cpu" 20
check MEM "$mem" 10
check DISK_USED "$disk" 80
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `check` | 측정값과 기준을 비교하는 사용자 정의 함수 |
| `CPU` | 프로세서 사용률 |
| `$cpu` | 계산한 CPU 값 |
| `20` | CPU 경고 기준 |
| `MEM` | 메모리 사용률 |
| `10` | 메모리 경고 기준 |
| `DISK_USED` | 루트 파일시스템 사용률 |
| `80` | 디스크 경고 기준 |

**결과 읽기**

[모의 시험](../practice/session/logs/14-thresholds.txt)에서 20.0%는 CPU 경고가 없고 20.1%는 경고한다. 초과 시 경고를 출력해도 수치 기록은 계속한다. 경고 문구 자체는 monitor.log 수치 행에 포함되지 않는다.

---

<a id="s13-1"></a>

## STEP 13-1. CPU·메모리·디스크 수치 추출

PID는 앱을 식별하는 값이고 아래 세 수치는 환경 전체에서 관측한 값이다.

### ① CPU 누적 시간 한 번 읽기

```bash
awk 'NR==1 {for(i=2;i<=9;i++) t+=$i; printf "%.0f %.0f\n",t,$5+$6}' /proc/stat
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `awk` | 행과 열을 기준으로 텍스트 처리 |
| `NR==1` | 첫째 행만 처리 |
| `for` | 열 번호를 2에서 9까지 증가 |
| `t+=$i` | 현재 열을 전체 시간에 더함 |
| `printf` | 지정 형식으로 값 출력 |
| `%.0f` | 소수점 아래 자릿수 없이 출력 |
| `$5+$6` | idle과 iowait 합계 |
| `/proc/stat` | 커널의 누적 CPU 시간 정보 |

**결과 읽기**

출력된 두 숫자는 퍼센트가 아니다. 스크립트는 1초 뒤 다시 읽는다. 전체 증가량 500, 유휴 증가량 450이라면 (500−450)÷500×100 = 10%다.

### ② 메모리 비율 계산 · 같은 공식을 짧게 연습

```bash
awk '/^MemTotal:/{t=$2} /^MemAvailable:/{a=$2} END{if(t>0 && a!="") print 100*(t-a)/t}' /proc/meminfo
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `^MemTotal:` | 전체 메모리 행 찾기 |
| `^MemAvailable:` | 이용 가능한 메모리 행 찾기 |
| `$2` | 해당 행의 두 번째 열에 있는 숫자 |
| `END` | 파일을 다 읽은 뒤 계산 |
| `t` | 전체 용량 |
| `a` | 이용 가능한 용량 |
| `100*(t-a)/t` | 사용할 수 있는 양을 전체에서 뺀 비율 |

**결과 읽기**

전체가 1000이고 이용 가능량이 930이면 7%다. 실제 monitor.sh는 소수점 첫째 자리로 표시한다.

### ③ 디스크에서 퍼센트 숫자만 남기기

```bash
df -P /
df -P / | awk 'NR==2{sub(/%$/,"",$5);print $5}'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `df` | 파일시스템 용량 확인 |
| `-P` | 일정한 형식으로 출력 |
| `/` | 루트 파일시스템 |
| `\|` | 출력을 awk에 전달 |
| `NR==2` | 제목 다음의 두 번째 행 |
| `$5` | 사용률 열 |
| `%$` | 문자열 끝의 퍼센트 기호 |
| `sub` | 일치한 부분을 빈 문자열로 교체 |
| `print` | 가공한 열 출력 |

**결과 읽기**

첫 명령이 2%를 표시했다면 둘째 출력은 2다. 숫자로 임계값을 비교한 뒤 로그에 %를 붙인다.

---

[공부방](README.md) · [← 이전](step-b.md) · [다음 →](step-d.md)
