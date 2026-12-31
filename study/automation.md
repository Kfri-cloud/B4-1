# 2부 · Codex가 실행한 자동 점검을 직접 읽기

[스크립트 기호 읽기](symbols.md#bash) · [실제 로그 읽기](trace.md#numbers) · [공부방](README.md)

**명령어를 한 줄씩 배우는 상세 교재**

- [STEP 10~13 · 환경 변수와 모니터링](step-c.md)
- [STEP 14~16 · cron과 로그](step-d.md)

[공부방](README.md) · [실행 원문과 재생 화면](../practice/session/README.md)

이 장의 질문은 하나다. **아래 한 줄이 생기려면 어떤 조건을 통과해야 할까?**

```text
[2026-12-30 11:22:09] PID:4314 CPU:0.2% MEM:6.9% DISK_USED:2%
```

[실측 원문](../practice/session/logs/12-boot.txt)에서 가져온 첫 수동 점검 결과다. 다음 명령은 기존 실습 컨테이너의 root 셸에서 조회하는 예다. 당시 PID와 시각은 다시 실행하면 달라진다.

## 1. 처음 직접 쓴 export에서 env.sh까지

`export AGENT_HOME=/opt/agent-app`은 현재 셸에서 시작하는 자식 프로세스에 경로를 전달한다. 디렉터리 생성은 `mkdir`가 담당한다. 새 터미널에서 값이 사라진 것처럼 보이는 이유는 이전 셸의 자식이 아닐 수 있기 때문이다.

[준비 코드](../practice/session/scripts/prepare.sh)는 아래 다섯 값을 `env.sh`에 저장했다. 이 파일은 설정을 다시 불러오기 위한 것이다. 준비 코드는 당시 임시 경로를 사용하므로 재실행할 필요가 없다.

- `AGENT_HOME` · 앱 기준 경로 `/opt/agent-app`
- `AGENT_PORT` · 앱이 연결을 받을 `15034`
- `AGENT_UPLOAD_DIR` · 기준 경로 아래 `upload_files`
- `AGENT_KEY_PATH` · 키 파일까지의 경로 `api_keys/t_secret.key`
- `AGENT_LOG_DIR` · 로그 경로 `/var/log/agent-app`

```bash
sudo -u agent-admin bash -c '
  source /opt/agent-app/env.sh
  env | grep "^AGENT_" | sort
'
```

`sudo -u`는 실행자를 바꾸고 `bash -c`는 따옴표 안의 명령을 그 사용자로 실행한다. `source`는 현재 셸에서 파일을 읽는다. 바깥쪽 작은따옴표는 바깥 셸이 먼저 내용을 해석하는 일을 막는다. [예상할 출력](../practice/session/logs/10-environment.txt)에는 키의 경로만 있다.

## 2. 앱이 준비됐다는 말의 의미

[대체 앱 소스](../mission/lab/agent_app.py)에서 `check`는 조건이 거짓이면 그 단계에서 종료한다. 아래 순서로 읽으면 실패 위치를 좁힐 수 있다.

1. **계정** · root가 아닌 agent-admin인가?
2. **환경** · 다섯 값이 예상 경로와 포트에 맞는가?
3. **파일** · 실습 키가 맞고 업로드 경로에 쓸 수 있는가?
4. **포트** · `bind`로 15034 주소를 확보할 수 있는가?
5. **로그** · 임시 파일을 만들어 실제로 쓸 수 있는가?

그 뒤 `listen`으로 연결을 기다리며 `Agent READY (lab substitute)`를 출력했다. 이 대체 앱은 연결을 받아 닫는 연습용 서버다. 공식 앱은 확보하지 못해 PDF의 `Agent READY`를 공식 실행으로 확인하는 일은 남았다.

## 3. monitor.sh를 위에서 아래로 따라가기

[monitor.sh 열기](../mission/monitor.sh) · 파일에서 아래 단어를 순서대로 찾아보자.

### 첫 번째 관문 · pgrep

```bash
pid=$(pgrep -u "$(id -u)" -o -f "$pattern") || fail 'Agent process missing'
```

`$(...)`는 명령의 출력을 가져온다. 안쪽 `id -u`로 실행자 번호를 얻고 `-u`로 그 사용자의 프로세스만 찾는다. `-f`는 전체 실행 명령을, `-o`는 일치한 것 중 가장 오래된 프로세스를 선택한다. `||` 오른쪽은 왼쪽이 실패했을 때 실행한다. `fail`은 오류를 표준 오류로 보내고 1로 종료한다.

**왜 root로 직접 실행하면 잘못 판단할까?** 앱이 agent-admin 소유이기 때문이다. root로 실행하면 이 코드의 검색 대상도 root가 된다.

### 두 번째 관문 · ss

```bash
ss -H -ltn 'sport = :15034'
```

`-H`는 제목 줄을 뺀다. 결과가 비었는데 제목만 보고 성공으로 판단하는 일을 피한다. 명령 실행 성공과 결과가 존재하는지는 별개라서 `[[ -n "$ports" ]]`로 내용도 검사한다.

[장애 원문](../practice/session/logs/11-failures.txt)에서 앱이 없을 때와 PID 4304만 있고 수신 포트가 없을 때 모두 종료 코드가 1이었다. [정상 원문](../practice/session/logs/12-boot.txt)에서는 PID 4314와 수신 포트가 확인돼 0이었다.

**한계** · 현재 코드는 두 조건을 따로 검사한다. 다른 프로그램이 15034를 쓰면 잘못 통과할 수 있다. `ss -ltnp`의 소유 PID와 비교해 보자. 웹 서비스라면 상태 확인 URL의 응답까지 살펴야 한다.

### 세 번째 관문 · 경고와 측정

`sudo -n`은 비밀번호 입력을 기다리지 않는다. 관리자 계정에 `/usr/sbin/ufw status` 조회 한 명령만 비밀번호 없이 허용했다. 방화벽이 꺼진 경우와 상태 조회가 실패한 경우는 서로 다른 경고로 출력한다.

- **CPU** · `/proc/stat` 첫 줄 2`9열의 합을 1초 간격으로 읽는다. 전체 증가량 500 중 idle과 iowait 증가량이 450이면 사용률은 (500−450)÷500×100 = 10%다. 이 숫자는 계산 예시다.
- **MEM** · `/proc/meminfo`에서 MemTotal과 MemAvailable을 찾는다. 전체에서 사용 가능한 양을 빼고 전체로 나눈다.
- **DISK** · `df -P /`의 둘째 줄 다섯째 열에서 `%`를 뺀다. 예를 들어 `2%`가 숫자 `2`가 된다.

PID는 앱 식별용이고 세 수치는 실행 환경에서 관측한 시스템 값이다. 앱 하나의 CPU·메모리 사용량으로 발표하면 안 된다.

[모의 입력 시험](../practice/session/logs/14-thresholds.txt)에서 비교는 `>`다. CPU 20%, MEM 10%, DISK 80%와 **같으면** 경고하지 않고 **넘으면** 경고한다. 경고는 화면 출력이며 정상 수치 기록은 계속된다. `monitor.log`에는 수치 행만 쓴다.

## 4. 한 줄이 매분 늘어나는 과정

```bash
crontab -u agent-admin -l
pgrep -ax cron
tail -n 3 /var/log/agent-app/monitor.log
```

`* * * * * /opt/agent-app/bin/monitor.sh`의 다섯 칸은 분·시·일·월·요일이다. 모두 별표라 매분 실행한다. 로그인 셸과 환경이 다르므로 절대 경로를 쓰고 스크립트 안에서 PATH를 지정했다. `monitor.sh`는 포트와 로그 경로를 코드에 지정하므로 앱의 `env.sh`를 직접 불러오지 않는다.

`agent-dev:agent-core 750`에서 dev는 수정할 수 있고 admin은 core 권한으로 읽고 실행한다. `>>`는 끝에 추가한다. `>`를 쓰면 앞선 행이 사라진다.

[115초 관찰 기록](../practice/session/logs/13-cron.txt)에서 첫 행은 11:22:09 수동 실행이다. 11:22:18에 1행이었고 11:23:03과 11:24:02에 자동 기록이 생겨 11:24:13에 총 3행이 됐다. 등록 여부, 데몬 실행, 실제 증가를 각각 확인했다.

## 5. 늘어난 로그에서 평균 구하기

[report.sh](../mission/report.sh)는 공백을 기준으로 나눈다. 날짜와 시각이 1·2열, PID가 3열이므로 CPU는 4열이다. `split`으로 `MEM:6.9%`를 콜론에서 나누고 숫자 부분을 더한다.

[세 행 원문](../practice/session/logs/13-cron.txt)의 메모리는 6.9, 6.7, 6.5%다. 합계 20.1을 3으로 나누면 출력의 평균 6.70%와 일치한다.

```bash
sudo -u agent-admin /opt/agent-app/bin/report.sh
```

이 명령은 현재 파일 전체를 계산한다. 표본이 늘면 평균이 달라진다. [구간 조회 결과](../practice/session/logs/16-final.txt)는 시간 조건을 좁혀 한 행만 남겼기 때문에 평균·최솟값·최댓값이 같다.

## 6. 크기와 기간은 따로 관리한다

**용량** · `flock`으로 동시에 파일을 옮기지 않게 한다. 현재 크기 + 새 행 길이 + 줄바꿈 1바이트가 10,000,000을 넘으면 번호가 큰 것부터 옮긴다. 기존 .8이 .9가 되고 현재 파일이 .1이 된다. 새 행은 새 현재 파일에 들어간다.

[임시 폴더 시험](../practice/session/logs/15-retention.txt)에서 새 파일은 62바이트, .1은 10,000,000바이트였다. 현재 1개와 과거 9개를 합쳐 10개다. 잠금 파일은 세지 않는다.

**기간** · [retention.sh](../mission/retention.sh)는 수정 후 7일 이상 지난 `*.log`를 압축 대상으로 찾는다. 압축본의 수정 시각을 기준으로 30일 이상 지난 `*.gz`는 만료 대상이다. `monitor.log.1`은 `*.log`와 일치하지 않는다.

```bash
sudo -u agent-admin /opt/agent-app/bin/retention.sh --dry-run
```

위 명령은 계획만 출력한다. 실제 압축과 만료는 [임시 파일로 시험](../practice/session/scripts/bonus.sh)했다. 매분 등록된 작업은 모니터링 하나이며 기간별 삭제를 자동 등록하지 않았다.

[다음 · 답을 가리고 복습하기 →](quiz.md)
