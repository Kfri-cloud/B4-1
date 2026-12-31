# B4-1 실습 노트 · 환경 변수부터 자동 점검까지

[실습 지도](../../study/README.md) · [출력 해석](../../study/trace.md) · [코드 읽기](../../study/automation.md)

**2026-12-30 · Ubuntu 22.04.5 LTS · b4-1 · UTC 기준**

[직접 진행한 01~08단계](../README.md)에 이어 사용자의 요청으로 Codex가 같은 컨테이너에서 Docker CLI로 실행했다. 화면은 저장한 원문을 별도 Linux Xterm에서 재생한 캡처다. 창 제목의 REPLAY는 이 구분을 나타낸다. [이전 격리 환경의 수행 내역서](../../mission/수행내역서.md)와 실행 시점이 다르다.

**검증 범위**　공식 agent-app.zip은 확보하지 못했다. [실습용 Python 서비스](../../mission/lab/agent_app.py)는 기동 조건을 검사하고 연결을 받은 후 닫는 대체 프로그램이다. 공식 앱의 정상 동작은 아직 확인하지 못했다. 자동화는 Bash로 실행했다.

## 먼저 읽을 결과

| 확인한 내용 | 관찰값 | 해석 |
|---|---|---|
| 서비스 준비 | 대체 앱 5개 검사 통과, PID 4314, 15034 LISTEN | 프로세스와 포트 소유자가 일치 |
| 장애 처리 | 프로세스 없음 1, 포트 미수신 1, 정상 0 | 두 장애를 각각 감지 |
| 예약 작업 | 11:22:18에 1행 → 11:24:13에 3행 | 115초 동안 11:23:03과 11:24:02에 새 행 추가 |
| 메모리 | 6.9%, 6.7%, 6.5% | 세 값의 평균은 6.7%. 컨테이너에서 보이는 시스템 전체 수치 |
| 순환 | 새 로그 62바이트, 이전 파일 10,000,000바이트 | 잠금 파일을 뺀 활성 1개와 백업 9개 |

**현재 창에서 읽어보기**　기존 root 셸에서 다음 네 줄은 설정을 바꾸지 않고 현재 상태를 보여 준다. 실행 시점이 늦으면 행 수와 평균이 달라진다.

```bash
crontab -u agent-admin -l
tail -n 5 /var/log/agent-app/monitor.log
sudo -u agent-admin /opt/agent-app/bin/report.sh
sudo -u agent-admin ss -ltnp 'sport = :15034'
```

## 실행 순서와 코드

1. [설정 스크립트](scripts/prepare.sh)로 5개 변수와 실습용 키, [monitor.sh](../../mission/monitor.sh), [report.sh](../../mission/report.sh), [retention.sh](../../mission/retention.sh)를 배치했다. 계정은 기존 것을 유지했다. 이 스크립트는 이번에 준비한 /tmp/rec41 경로를 쓰는 **실행 기록용**이며 이미 구성된 환경에서 다시 실행할 필요가 없다.
2. [실패 시험](scripts/failure.sh) 후 아래 명령으로 실습용 서비스를 시작했다. 앱이 이미 실행 중일 때는 다시 시작하지 않는다.
3. cron 데몬을 시작하고 빈 agent-admin 예약 목록에 매분 작업 하나를 등록했다. 관찰 중에는 실운영 경로에 수동으로 쓰지 않았다. [모의 경고 시험](../../mission/test-monitor.sh)과 [보관 시험](scripts/bonus.sh)은 임시 경로만 사용했다.

```bash
# Windows PowerShell에서 실행한 앱 기동 명령
docker exec -d -u agent-admin -w /opt/agent-app b4-1 bash -c 'source env.sh && exec python3 ./agent_app.py > /var/log/agent-app/lab-boot.log 2>&1'
```

```cron
* * * * * /opt/agent-app/bin/monitor.sh
```

## 캡처와 판독법

### 09 · 기존 실습 상태

SSH 20022와 Root 로그인 금지, UFW 허용 두 포트를 확인했다. agent-test에는 agent-core가 없다. 앞서 함께 작성한 파일에서도 Hello Dev와 Hello Test 두 줄을 다시 읽었다.

[출력 원문](logs/09-state.txt)

![기존 실습 상태 재생 화면](images/09-state.png)

### 10 · 환경 변수와 키 파일

env.sh를 source로 불러와야 그 셸에서 실행하는 앱이 다섯 값을 받는다. 키 파일 660은 소유자와 그룹의 읽기·쓰기를 허용한다. monitor.sh의 750은 그룹이 실행하되 수정하지 못하게 한다. agent-admin에는 UFW 상태 조회 한 명령만 비밀번호 없이 허용했다. 키 내용은 기록하지 않았다.

[출력 원문](logs/10-environment.txt)

![환경 변수와 키 파일 재생 화면](images/10-environment.png)

### 11 · 앱 없음과 포트 미수신

첫 시험에서는 프로세스가 전혀 없었다. 두 번째는 이름이 같은 대기 프로세스가 살아 있어도 수신 소켓이 없었다. 두 경우 모두 종료 코드 1이며 정상 로그를 쓰지 않았다. 이 시험은 앱을 시작하기 전에 수행했다.

[출력 원문](logs/11-failures.txt)

![앱 없음과 포트 미수신 재생 화면](images/11-failures.png)

### 12 · 대체 앱 부팅과 정상 판정

계정, 환경 변수, 실습 키와 업로드 경로, 포트, 로그 쓰기를 차례로 검사했다. ss에 보이는 포트 소유 PID와 모니터가 찾은 PID가 4314로 같았다. 정상 종료 코드는 0이다. Windows에는 127.0.0.1로 포트를 연결했으므로 호스트 외부에서의 접속은 시험하지 않았다.

[출력 원문](logs/12-boot.txt)

![대체 앱 부팅과 정상 판정 재생 화면](images/12-boot.png)

### 13 · cron과 로그 증가

별표 다섯 개는 매분을 뜻한다. agent-admin의 crontab에 절대경로로 등록하고 115초 동안 실제 로그에 수동으로 기록하지 않았다. wc -l의 행 수와 마지막 시각을 비교하면 자동 증가 여부를 알 수 있다. 마지막 통계는 관찰 종료 시점의 표본이다.

[출력 원문](logs/13-cron.txt)

![cron과 로그 증가 재생 화면](images/13-cron.png)

### 14 · 임계값과 경고 · 모의 입력

실제 UFW는 활성 상태로 두고 시험 사본에만 비활성 응답과 가상 수치를 넣었다. PID 123은 시험 입력이다. 20%, 10%, 80%와 같으면 방화벽 경고만 발생한다. 세 값이 모두 초과하면 총 4건이 발생한다. 두 경우 모두 0으로 종료하고 추세 기록을 유지한다.

[출력 원문](logs/14-thresholds.txt)

![임계값과 경고 · 모의 입력 재생 화면](images/14-thresholds.png)

### 15 · 용량과 기간별 보관 · 임시 파일

활성 파일이 10,000,000바이트일 때 새 행을 쓰자 기존 파일은 .1이 됐다. 백업 .9에는 이전 .8이 들어갔다. 별도 시험 경로에서 8일 된 로그를 압축하고 내용까지 대조했다. 31일 된 시험용 압축 파일만 삭제하고 새 로그는 보존했다. 실제 로그에 기간별 삭제를 예약하지 않았다.

[출력 원문](logs/15-retention.txt)

![용량과 기간별 보관 · 임시 파일 재생 화면](images/15-retention.png)

### 16 · 구간 통계와 최종 상태

시작과 종료 시각을 첫 표본의 시각으로 지정해 한 행만 집계했다. report.sh는 공백으로 나눈 로그의 4~6번째 값을 읽는다. 전체 로그가 늘어도 같은 기간의 결과는 해당 행이 보존되는 동안 동일하다.

[출력 원문](logs/16-final.txt)

![구간 통계와 최종 상태 재생 화면](images/16-final.png)

## 다음에 다시 열 때

- Windows에서 `docker ps -a`로 상태를 확인한다. 이미 Up이면 `docker exec -it b4-1 bash`로 추가 셸에 들어갈 수 있다. 기존 컨테이너가 Exited면 `docker start b4-1` 후 들어간다.
- 최초에 만든 대화형 Bash가 컨테이너의 주 프로세스다. 그 셸을 종료하면 컨테이너가 정지할 수 있다. 화면만 분리하려면 Ctrl+P를 누른 다음 Ctrl+Q를 누른다.
- 재시작 시 파일과 crontab은 남아도 실행 중이던 프로세스는 다시 확인해야 한다. 컨테이너 안에서 `pgrep -ax cron`, `ss -ltnp`, `ufw status verbose`를 본다. cron이 없으면 `service cron start`, sshd가 없으면 `mkdir -p /run/sshd && sshd -t && /usr/sbin/sshd`를 실행한다. UFW가 꺼졌다면 기존 두 규칙을 확인한 뒤 활성화한다. 앱이 없을 때만 위 기동 명령을 PowerShell에서 실행한다.
- 이 기록을 만든 Docker 명령은 이미 열려 있던 root 터미널에 환경 변수를 주입하지 않는다. 그 셸에서도 변수 값을 보려면 `source /opt/agent-app/env.sh` 다음에 `env | grep '^AGENT_'`를 사용한다.
- 대체 서비스에는 전용 시험 키를 사용했다. 공식 앱을 받으면 실습용 서비스와 포트가 겹치지 않도록 먼저 구분하고 [공식 앱 실행 절차](../../mission/README.md)에 따라 실제 부팅과 로그를 별도로 기록한다.
