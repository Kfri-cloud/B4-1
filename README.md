# B4-1　·　Linux 서버가 제대로 동작하는지 확인하기

**처음이라면 [STEP 0 · TCP부터 배우기](study/basics.md#tcp)**　／　[전체 교재](study/README.md)　／　[발표 준비](mission/발표.md)

앱이 실행 중인데도 접속되지 않을 수 있다. 이 미션에서는 **누가 접근할 수 있는지**, **앱이 연결을 받는지**, **점검 결과가 매분 남는지**를 직접 확인한다.

| 지금 하고 싶은 일 | 시작할 곳 |
|---|---|
| 📖 개념부터 공부하기 | [기초 → 실습 → 복습](study/README.md) |
| 💻 내 PC에서 이어 하기 | [기존 Docker로 돌아가기](study/step-a.md#s1-1) |
| 🔍 실행 결과 읽기 | [직접 실습 18장](practice/README.md) · [후속 검증 8장](practice/session/README.md) |
| 🧩 코드가 낯설 때 | [기호 사전](study/symbols.md) · [한 줄이 기록되기까지](study/trace.md) |
| 🎤 평가 준비하기 | [19문항별 복습](study/review.md) · [모범 답변](mission/평가표.md) |

> [!IMPORTANT]
> 부팅과 자동 점검은 **연습용 대체 앱**으로 확인했다. 공식 앱 부팅은 아직 검증하지 않았다. 처음 공부할 때는 설치 없이도 출력 원문으로 따라갈 수 있다.

[강의 계획](#videos) · [미션 체크리스트](#mission) · [제출 자료](#submit) · [보너스](#bonus)

<details>
<summary>공식 파일이 있거나 별도 실습 환경을 준비할 때</summary>

[새 Ubuntu 가상 머신용 가이드](mission/README.md) · [격리 시험용 컨테이너](mission/lab/README.md) · [수행 내역서](mission/수행내역서.md)

GitHub의 **Code → Download ZIP**으로 저장소를 내려받는다. 공식 `agent-app.zip`은 별도로 제공받아 압축을 푼 저장소의 mission 폴더에 넣는다. 기존 b4-1 컨테이너를 복습한다면 이 설치 과정을 건너뛴다.

[모니터링 코드](mission/monitor.sh) · [통계 코드](mission/report.sh) · [보존 코드](mission/retention.sh) · [모의 시험](mission/시험기록.md)

</details>

<a id="videos"></a>

## 학습 목차

**40시간은 실습을 포함한 권장 학습 시간**이다. 영상 길이의 합과는 다르다.

| 학습 범위 | 권장 시간 |
|---|---:|
| [01 · 운영체제와 Linux](#ch01) | 2시간 |
| [02 · 터미널과 파일 관리](#ch02) | 3시간 |
| [03 · 사용자와 그룹](#ch03) | 3시간 |
| [04 · 파일 권한과 ACL](#ch04) | 4시간 |
| [05 · 네트워크와 SSH, 방화벽](#ch05) | 4시간 |
| [06 · 환경 변수와 앱 실행](#ch06) | 3시간 |
| [07 · 프로세스와 시스템 자원](#ch07) | 4시간 |
| [08 · Bash 스크립트](#ch08) | 6시간 |
| [09 · 문자열 처리와 데이터 추출](#ch09) | 3시간 |
| [10 · 로그 기록과 용량 관리](#ch10) | 3시간 |
| [11 · Cron 자동 실행](#ch11) | 2시간 |
| [12 · 통합 테스트와 제출](#ch12) | 3시간 |
| **합계** | **40시간** |

**5일 계획** · 1일차 01~03 → 2일차 04~05 → 3일차 06~07과 Bash 입문 1시간 → 4일차 08의 나머지와 09 → 5일차 10~12

영상 31개의 공개 제목과 설명을 바탕으로 범위를 요약했습니다. 각 장의 체크박스는 영상 시청 후 직접 수행할 학습 목표입니다. 일부 강의는 이전 버전의 Linux를 사용하므로 실습 환경과 설정 위치가 다를 수 있습니다.

<a id="ch01"></a>

## 01. 운영체제와 Linux

커널은 하드웨어 자원을 관리하고 셸은 사용자가 입력한 명령을 해석한다.

- [ ] Linux와 Ubuntu의 관계, GUI와 CLI의 차이를 설명한다.
- [ ] 터미널에서 `uname -a`와 `cat /etc/os-release`를 실행해 커널과 배포판 정보를 구분한다.

01. [리눅스란? 커널이다](https://www.youtube.com/watch?v=bIioaO-Umj0) — Linux의 탄생, 커널과 GNU
02. [생활코딩 · Shell script 입문](https://www.youtube.com/watch?v=cXnVygkAg4I) — 셸의 역할과 반복 작업 자동화

<a id="ch02"></a>

## 02. 터미널과 파일 관리

절대경로는 /에서, 상대경로는 현재 작업 디렉터리에서 출발한다.

- [ ] 홈, /etc, /var/log의 용도를 구분하고 pwd, ls, cd로 이동한다.
- [ ] 연습 폴더에서 mkdir, touch, cp, mv를 사용하고 nano로 쓴 파일을 cat과 tail로 확인한다.

03. [한빛미디어 · 리눅스 기본 명령어](https://www.youtube.com/watch?v=DkpmcTRGmt4) — 파일과 디렉터리 조작
04. [스무디 TV · 터미널 기본 명령어 1](https://www.youtube.com/watch?v=3WdpHN3T_LE) — 터미널 명령 실행 연습
05. [관리자와 일반 사용자](https://www.youtube.com/watch?v=m1g6Tr1uqW4) — root와 일반 사용자의 권한 차이
06. [Nano Text Editor (영어)](https://www.youtube.com/watch?v=A9qtL8yQv8I) — 터미널에서 파일 작성과 수정

<a id="ch03"></a>

## 03. 사용자와 그룹

UID는 사용자, GID는 그룹을 식별한다. 한 사용자는 여러 그룹에 속할 수 있다.

- [ ] whoami, id, groups로 현재 계정과 기본·보조 그룹을 확인한다.
- [ ] adduser, groupadd, usermod로 아래의 계정 구성을 만들고 다시 로그인해 소속을 검증한다.

07. [한빛미디어 · 사용자 및 그룹 관리](https://www.youtube.com/watch?v=GjblZ5931XU) — Ubuntu 사용자와 그룹 생성 및 관리
08. [Users & Groups Management (영어)](https://www.youtube.com/watch?v=uf_xTVwGsUc) — 계정 관리 명령어 복습

<a id="ch04"></a>

## 04. 파일 권한과 ACL

권한은 소유자·그룹·기타 사용자 순으로 읽는다. 디렉터리의 x는 경로를 통과하는 권한이다.

- [ ] r=4, w=2, x=1을 더해 750이 rwxr-x---가 되는 이유를 설명한다.
- [ ] chmod, chown, getfacl, setfacl로 권한을 설정하고 상위 경로와 새 파일의 권한도 각 계정으로 확인한다.

09. [한빛미디어 · 파일의 소유권과 허가권, 링크](https://www.youtube.com/watch?v=FabhPziS2vg) — 소유자와 그룹, 접근 권한
10. [생활코딩 · chmod](https://www.youtube.com/watch?v=xf9qBM26rK8) — 권한 변경 실습
11. [DexTutor · Access Control List (영어)](https://www.youtube.com/watch?v=aF-nhD_g-bs) — getfacl과 setfacl로 세부 권한 관리

<a id="ch05"></a>

## 05. 네트워크와 SSH, 방화벽

포트가 LISTEN 상태라는 것은 프로그램이 연결을 기다린다는 뜻이다. 방화벽은 들어오는 연결을 허용할지 결정한다.

- [ ] IP, TCP와 UDP, 포트, localhost, 0.0.0.0, 인바운드의 뜻을 정리한다.
- [ ] ss -tulnp로 수신 포트를 찾고 방화벽 규칙과 대조한다. 원격 작업 중에는 새 포트 접속을 확인할 때까지 기존 세션을 유지한다.

12. [생활코딩 · SSH란 무엇인가](https://www.youtube.com/watch?v=jUyrwaCct44) — 원격 접속의 원리
13. [SSH 포트 변경하기](https://www.youtube.com/watch?v=YFF_e9FYYhs) — SSH 서버의 포트 설정 실습
14. [Red Hat · Listening Ports (영어)](https://www.youtube.com/watch?v=Qoragb-8Ufs) — ss로 수신 포트 조회
15. [한빛미디어 · 방화벽 컴퓨터 구축 실습](https://www.youtube.com/watch?v=Fhdj09r8dng) — 방화벽의 구조와 동작
16. [UFW Guide (영어)](https://www.youtube.com/watch?v=J6SFrdHOuFM) — Ubuntu 방화벽 규칙 관리

<a id="ch06"></a>

## 06. 환경 변수와 앱 실행

export로 지정한 환경 변수는 해당 셸에서 새로 실행하는 자식 프로세스에 전달된다.

- [ ] 셸 변수와 환경 변수, PATH, .bashrc와 .profile의 차이를 정리한다.
- [ ] 아래 환경 변수와 실습용 키를 준비한다. 일반 계정으로 앱을 실행해 부팅 검사 결과를 확인한다.

17. [KISTI 국가슈퍼컴퓨팅센터 · 리눅스 환경 변수 및 alias 설정](https://www.youtube.com/watch?v=UdUMhmcTuYA) (3분 32초) — PATH의 역할과 실행 파일을 찾는 순서

미션 연습으로 아래 두 줄을 실행한다. 새 Bash에서도 `15034`가 출력되면 환경 변수가 자식 프로세스에 전달된 것이다.

```bash
export AGENT_PORT=15034
bash -c 'echo "$AGENT_PORT"'
```

<a id="ch07"></a>

## 07. 프로세스와 시스템 자원

프로그램을 실행하면 프로세스가 생긴다. PID는 실행 중인 프로세스를 식별하는 번호다.

- [ ] ps와 pgrep으로 앱의 PID를 찾고 ss로 앱이 사용하는 포트를 확인한다.
- [ ] top, free, df로 시스템 전체 CPU·메모리와 루트 파티션 사용률을 확인한다. 개별 프로세스의 사용률과 구별한다.

18. [생활코딩 · 리눅스 프로세스 1](https://www.youtube.com/watch?v=sHNWxIxdT7g) — ps로 프로세스 조회
19. [스무디 TV · 컴퓨터 상태를 보는 명령어들](https://www.youtube.com/watch?v=OcJmtRqizPs) — top, free, df 실습
20. [top 명령어 파악하기 2편](https://www.youtube.com/watch?v=l4SIyw91LUs) — CPU와 메모리 수치 해석

<a id="ch08"></a>

## 08. Bash 스크립트

명령의 종료 코드는 성공 여부를 나타낸다. 이 미션에서는 필수 점검 실패와 경고를 구분한다.

- [ ] #!/bin/bash, 변수, 따옴표, 명령어 치환, if·elif·else, 함수, 반복문, 종료 코드와 $?를 연습한다.
- [ ] 프로세스 확인과 포트 확인을 각각 작은 스크립트로 만든 뒤 monitor.sh에 합친다.

21. [토크ON세미나 · 쉘 스크립트 기본](https://www.youtube.com/watch?v=Vbl9SihwK3E) — 셸 스크립트의 기본 구성
22. [한빛미디어 · 셸 스크립트 프로그래밍 1](https://www.youtube.com/watch?v=R9X68_iYNRU) — 스크립트 작성 입문
23. [한빛미디어 · 셸 스크립트 프로그래밍 2](https://www.youtube.com/watch?v=9PdskuTjAtA) — 프로그래밍 후속 실습
24. [쉘스크립트 if문 1](https://www.youtube.com/watch?v=SSSbpKdGKb8) — 조건 검사와 분기 처리

<a id="ch09"></a>

## 09. 문자열 처리와 데이터 추출

파이프는 한 명령의 출력을 다음 명령의 입력으로 전달한다.

- [ ] 표준 입력·출력·오류를 구분하고 grep으로 행을, awk로 열을 선택한다.
- [ ] df -P / 출력에서 사용률의 %를 제거한다. awk로 소수점 사용률을 비교하고 임계값과 정확히 같을 때는 경고가 없는지 확인한다.

25. [생활코딩 · IO Redirection 1](https://www.youtube.com/watch?v=kpcEoSiMgnU) — 표준 출력의 방향 변경
26. [생활코딩 · IO Redirection 2](https://www.youtube.com/watch?v=pagAkhHpzQk) — 표준 입력과 리다이렉션
27. [리눅스 업스킬 도전 · grep](https://www.youtube.com/watch?v=yGpIzHDdq8A) — 원하는 문자열이 있는 행 찾기
28. [awk 명령 사용 방법](https://www.youtube.com/watch?v=mZbe7Lhajec) — 열 단위 데이터 추출

<a id="ch10"></a>

## 10. 로그 기록과 용량 관리

>는 파일을 덮어쓰고 >>는 기존 내용 뒤에 덧붙인다.

- [ ] date로 시각을 기록하고 tail -f와 wc -l로 누적 결과를 확인한다.
- [ ] logrotate 또는 Bash로 로그를 순환시키고 실습용 파일로 용량과 보관 개수를 검증한다.

29. [Redirect command output (영어)](https://www.youtube.com/watch?v=Fq9Jc8w89uk) — 터미널 출력을 파일에 저장
30. [Tech Tuxedo · Logrotate (영어)](https://www.youtube.com/watch?v=SI3rHpVXrdc) — 로그 순환과 압축

<a id="ch11"></a>

## 11. Cron 자동 실행

crontab의 다섯 시간 필드는 분·시·일·월·요일 순서다. 별표 다섯 개는 매분 실행을 뜻한다.

- [ ] crontab -e로 등록하고 crontab -l로 확인한다. 터미널과 cron의 환경 변수 차이를 점검한다.
- [ ] agent-admin 계정에서 절대경로로 등록한다. 수동 실행을 멈추고 1~2분 뒤 새 로그를 확인한다.

31. [생활코딩 · 리눅스 스케줄 작업](https://www.youtube.com/watch?v=wXSxJwjPA6s) — cron 작업 예약과 자동 실행

<a id="ch12"></a>

## 12. 통합 테스트와 제출

앱을 실행한 상태와 중지한 상태를 비교하면 정상 동작과 실패 처리를 모두 검증할 수 있다.

- [ ] 앱 실행 → 프로세스·포트 확인 → 방화벽 확인 → 자원 수집 → 경고 판정 → 로그 누적 순서로 검증한다.
- [ ] 아래 체크리스트를 따라 명령어와 실제 출력 결과를 수행 내역서에 정리한다.


<a id="mission"></a>

## 필수 실습 체크리스트

### 1. 서버와 네트워크

- [ ] Ubuntu 22.04 LTS 또는 동등한 Linux 환경에서 제공된 agent-app.zip의 x86 또는 ARM64 실행 파일을 선택한다.
- [ ] SSH 포트를 20022로 변경하고 Root 원격 로그인을 차단한다.
- [ ] UFW 또는 firewalld를 활성화하고 인바운드 포트는 TCP 20022와 TCP 15034만 허용한다.

### 2. 사용자와 디렉터리

| 계정 | 역할 | agent-common | agent-core |
|---|---|:---:|:---:|
| agent-admin | 운영 및 cron 실행 | O | O |
| agent-dev | monitor.sh 작성 | O | O |
| agent-test | 접근 권한 테스트 | O | X |

- [ ] `$AGENT_HOME/upload_files`에서 agent-common 그룹이 읽고 쓸 수 있다.
- [ ] `$AGENT_HOME/api_keys`와 `/var/log/agent-app`에서 agent-core 그룹만 읽고 쓸 수 있다.
- [ ] agent-test가 공유 폴더에는 쓸 수 있고 키와 로그 폴더에는 접근할 수 없는지 확인한다.

### 3. 앱 실행

아래는 환경 변수 설정 예시다. 실제 설치 위치에 맞춰 첫 줄을 조정한다.

```bash
export AGENT_HOME=/opt/agent-app
export AGENT_PORT=15034
export AGENT_UPLOAD_DIR="$AGENT_HOME/upload_files"
export AGENT_KEY_PATH="$AGENT_HOME/api_keys/t_secret.key"
export AGENT_LOG_DIR=/var/log/agent-app
```

- [ ] 키 파일에 미션에서 지정한 실습용 값을 한 줄로 저장한다. 키 파일은 공개 저장소에 올리지 않는다.
- [ ] 일반 계정으로 실행해 사용자·환경 변수·필수 파일·포트·로그 권한 검사에서 모두 [OK]가 나오고 마지막에 Agent READY가 표시된다.
- [ ] 앱이 `0.0.0.0:15034`에서 LISTEN 상태다.

### 4. monitor.sh 구현

- [ ] 자동화 코드는 Bash로 작성하고 sudo는 필요한 경우에만 사용한다.
- [ ] `$AGENT_HOME/bin/monitor.sh`의 소유자는 agent-dev, 그룹은 agent-core, 권한은 750이다.
- [ ] agent-admin으로 실행해 아래 조건별 동작을 확인한다.

| 조건 | 기대 동작 |
|---|---|
| 제공된 앱 프로세스 없음 | 즉시 `exit 1` |
| TCP 15034가 LISTEN 상태가 아님 | 즉시 `exit 1` |
| 방화벽 비활성 | [WARNING] 출력 후 계속 실행 |
| CPU > 20%, MEM > 10%, 루트 디스크 > 80% | 초과한 항목마다 [WARNING] 출력 후 계속 실행 |

- [ ] `/var/log/agent-app/monitor.log`에 아래 형식으로 한 줄씩 추가한다.

```text
[2026-02-25 14:00:01] PID:48291 CPU:25.3% MEM:9.8% DISK_USED:23%
```

- [ ] 로그 용량은 최대 10MB, 파일 수는 최대 10개로 관리한다.
- [ ] agent-admin의 crontab에 매분 실행을 등록하고 1~2분 뒤 자동 기록을 확인한다.

```cron
* * * * * /opt/agent-app/bin/monitor.sh
```

<a id="submit"></a>

## 제출 자료

**제출물 2개** · 설정과 명령어를 기록한 수행 내역서 1개와 `monitor.sh` 소스코드. 이 문서는 학습용이며 아래 항목은 실습 후 직접 확인한다.

- [ ] SSH 포트와 Root 원격 로그인 차단 설정
- [ ] 방화벽 활성 상태와 허용 포트 목록
- [ ] 계정 3개 및 그룹 2개 구성
- [ ] 디렉터리 구조와 소유권, 권한 및 ACL
- [ ] 부팅 검사 5단계와 Agent READY 출력
- [ ] monitor.sh의 프로세스·포트·자원·경고 출력
- [ ] monitor.log의 최근 누적 기록
- [ ] crontab 등록 내역과 1분 간격의 로그 증가 증거

<a id="bonus"></a>

## 보너스 과제

- [ ] `report.sh`로 CPU·메모리·디스크의 평균, 최대, 최소, 샘플 수를 출력한다. 선택 사항으로 시작·종료 시간 필터를 추가한다.
- [ ] `/var/log/agent-app/*.log` 중 7일 이상 지난 파일을 압축해 `/var/log/monitor/agent-app/archive/`로 이동한다.
- [ ] 아카이브의 30일 이상 지난 .gz 파일을 삭제한다. 경로 누락, 권한 부족, 대상 파일이 없는 경우도 처리한다.
