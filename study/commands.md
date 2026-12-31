# 명령어 한 줄 사전

[명령어 뒤에 오는 옵션과 기호는 여기서 찾기 →](symbols.md)

**처음 공부한다면** · [STEP 0 · TCP가 뭔가요?](basics.md#tcp) → [IP와 포트 읽기](basics.md#address) → [LISTEN과 방화벽 구분](basics.md#listen)

[공부방으로 돌아가기](README.md)

이름을 누르면 실제로 사용한 단계로 이동한다. 예를 들어 현재 위치가 /home/agent-dev라면 pwd는 /home/agent-dev를 출력하고 ls는 그 안의 항목을 보여 준다.

**읽는 법** · 영어 원형과 단어 뜻을 먼저 보고, 굵은 글씨로 실제 동작을 기억한다. 일반 단어와 제품명은 그대로 적었다. 일부 영어 풀이는 기능을 기억하는 표현이다. 명령어는 왼쪽의 철자 그대로 입력한다.

**예시** · `pwd`에서 **p**는 print(출력하다), **w**는 working(작업 중인), **d**는 directory(디렉터리)다. 여기서 print는 터미널에 글자를 보여 준다는 뜻이다.

## 위치와 파일

| 이름 | 영어 풀이 · 한국어 뜻과 핵심 동작 |
|---|---|
| [`whoami`](step-a.md#s2-1) | who am I? · 나는 누구인가?<br>**현재 사용자 이름** — 현재 명령을 실행하는 사용자의 이름을 출력하는 명령어다. |
| [`pwd`](step-a.md#s2-1) | print working directory · 현재 작업 디렉터리 출력<br>**절대 경로** — 현재 작업 중인 디렉터리의 절대 경로를 화면에 출력하는 명령어다. |
| [`ls`](step-a.md#s2-1) | list · 목록을 나열하다<br>**파일과 하위 디렉터리 목록** — 지정한 디렉터리의 파일과 하위 디렉터리 목록을 출력하는 명령어다. |
| [`cat`](step-a.md#s2-1) | concatenate · 순서대로 이어 붙이다<br>**파일 내용 출력** — 파일 내용을 순서대로 읽어 표준 출력으로 보내는 명령어다. |
| [`mkdir`](step-a.md#s4-2) | make directory · 디렉터리 만들기<br>**새 디렉터리 생성** — 지정한 경로에 새 디렉터리를 만드는 명령어다. |
| [`touch`](step-b.md#s9-9) | touch · 손을 대다<br>**시각 갱신 또는 빈 파일 생성** — 파일이 없으면 빈 파일을 만들고 이미 있으면 내용을 지우지 않고 접근·수정 시각을 갱신하는 명령어다. |
| [`cp`](step-a.md#s4-1) | copy · 복사하다<br>**원본을 다른 위치로 복사** — 앞에 지정한 원본 파일을 뒤에 지정한 위치로 복사하는 명령어다. |
| [`nano`](step-a.md#s4-1) | GNU nano · 텍스트 편집기 이름<br>**파일 편집** — 터미널 안에서 텍스트 파일을 열고 편집하는 명령어다. |
| [`stat`](step-c.md#s10-1) | status · 상태<br>**파일 속성 조회** — 파일과 디렉터리의 속성 정보를 출력하는 명령어다. |

## 설치와 환경

| 이름 | 영어 풀이 · 한국어 뜻과 핵심 동작 |
|---|---|
| [`docker`](step-a.md#s1-1) | Docker · 컨테이너 관리 도구 이름<br>**컨테이너 관리** — Docker에 작업을 요청하는 명령어다. |
| [`apt`](step-a.md#s3-1) | Advanced Package Tool · 고급 패키지 도구<br>**패키지 설치와 관리** — Ubuntu에서 소프트웨어 패키지를 조회하고 설치하거나 관리하는 명령어다. |
| [`which`](step-a.md#s3-1) | which · 어느 것인가?<br>**실행 파일 경로** — PATH에 등록된 디렉터리에서 실행 파일을 찾아 경로를 출력하는 명령어다. |
| [`uname`](step-a.md#s2-1) | Unix name · 유닉스 이름으로 기억하는 표현<br>**시스템 정보 조회** — 커널 이름과 하드웨어 종류 등 시스템 정보를 출력하는 명령어다. |
| [`bash`](step-b.md#s9-9) | Bourne-Again SHell · Bourne 셸의 이름을 활용한 말장난<br>**셸 명령 해석과 실행** — 셸 명령을 읽어 해석하고 실행하는 프로그램이다. |
| [`export`](step-b.md#s8-1) | export · 밖으로 내보내다<br>**자식 프로세스에 변수 전달** — 셸 변수를 이후에 실행할 자식 프로그램에도 전달하도록 지정하는 Bash 내장 명령어다. |
| [`echo`](step-b.md#s8-1) | echo · 메아리처럼 되돌려 주다<br>**문자열 출력** — 뒤에 전달된 문자열을 화면에 출력하는 명령어다. |
| [`source`](step-c.md#s10-1) | source · 원본 파일을 읽어 들이다<br>**현재 셸에 설정 적용** — 파일의 명령을 현재 셸에서 실행해 변수 설정을 그대로 적용하는 Bash 내장 명령어다. |
| [`env`](step-c.md#s10-1) | environment · 실행 환경<br>**환경 변수 조회** — 여기서는 현재 프로세스에 전달된 환경 변수 목록을 출력하는 명령어다. |
| [`sort`](step-c.md#s10-1) | sort · 순서대로 정렬하다<br>**입력 줄 정렬** — 입력받은 줄을 정렬해 출력하는 명령어다. |

## 계정과 권한

| 이름 | 영어 풀이 · 한국어 뜻과 핵심 동작 |
|---|---|
| [`id`](step-b.md#s7-1) | identity · 신원 또는 식별 정보<br>**UID와 그룹 조회** — 지정한 사용자의 UID, 기본 GID, 그룹 목록을 출력하는 명령어다. |
| [`getent`](step-b.md#s7-1) | get entries · 등록된 항목 가져오기<br>**시스템 정보 조회** — 시스템의 사용자나 그룹 정보 등을 이름 또는 번호로 조회하는 명령어다. |
| [`groupadd`](step-b.md#s6-1) | group + add · 그룹 추가<br>**그룹 생성** — 시스템에 새 그룹을 만드는 명령어다. |
| [`useradd`](step-b.md#s6-1) | user + add · 사용자 추가<br>**계정 생성** — 시스템에 새 사용자 계정을 등록하는 명령어다. |
| [`usermod`](step-b.md#s7-1) | user + modify · 사용자 정보 변경<br>**기존 계정 수정** — 이미 만들어진 사용자 계정의 설정을 변경하는 명령어다. |
| [`sudo`](step-b.md#s9-9) | superuser do · 관리자 권한으로 실행<br>**다른 사용자로 실행** — 허용된 범위에서 다른 사용자의 권한으로 명령을 실행하는 명령어다. |
| [`chown`](step-b.md#s9-1) | change owner · 소유자 변경<br>**소유자와 소유 그룹 변경** — 파일이나 디렉터리의 소유자와 소유 그룹을 변경하는 명령어다. |
| [`chmod`](step-b.md#s9-2) | change mode · 접근 모드 변경<br>**권한 변경** — 파일이나 디렉터리의 접근 권한을 바꾸는 명령어다. |
| [`getfacl`](step-b.md#s9-5) | get file access control list · 파일 접근 제어 목록 가져오기<br>**ACL 조회** — 파일이나 디렉터리에 설정된 접근 제어 목록을 출력하는 명령어다. |
| [`setfacl`](step-b.md#s9-6) | set file access control list · 파일 접근 제어 목록 설정하기<br>**ACL 수정** — 파일이나 디렉터리의 접근 제어 목록을 설정하는 명령어다. |

## 네트워크와 실행 상태

| 이름 | 영어 풀이 · 한국어 뜻과 핵심 동작 |
|---|---|
| [`ssh`](step-a.md#s4-1) | Secure Shell · 보안 셸<br>**원격 접속** — 원격 컴퓨터에 접속하는 클라이언트다. |
| [`ps`](step-a.md#s3-1) | process status · 프로세스 상태<br>**실행 중인 프로세스 조회** — Linux에서 프로세스 정보를 표시한다. PowerShell의 `docker ps`는 컨테이너 목록을 표시한다. |
| [`sshd`](step-a.md#s4-2) | Secure Shell daemon · 보안 셸 연결을 기다리는 백그라운드 프로그램<br>**SSH 접속 처리** — SSH 연결을 받는 서버 프로그램이다. 옵션을 붙여 서버 설정도 검사할 수 있다. |
| [`ss`](step-a.md#s4-2) | socket statistics · 소켓 통계<br>**포트와 소켓 상태** — 네트워크 소켓 상태와 포트를 사용하는 프로세스를 조회하는 명령어다. |
| [`ufw`](step-a.md#s5-1) | Uncomplicated Firewall · 사용하기 간편한 방화벽<br>**방화벽 규칙 관리** — 방화벽의 규칙을 변경하거나 현재 적용 상태를 조회하는 명령어다. |
| [`pgrep`](step-c.md#s12-1) | process + grep · 프로세스에서 패턴 찾기<br>**조건에 맞는 PID 검색** — 실행 중인 프로세스에서 조건에 맞는 PID를 찾아 출력하는 명령어다. |

## 텍스트와 자원

| 이름 | 영어 풀이 · 한국어 뜻과 핵심 동작 |
|---|---|
| [`grep`](step-a.md#s4-2) | g/re/p · global / regular expression / print · 전체에서 정규식과 맞는 줄 출력<br>**일치하는 줄 찾기** — 입력에서 지정한 검색 패턴과 일치하는 줄을 골라 출력하는 명령어다. |
| [`awk`](step-c.md#s13-1) | Aho · Weinberger · Kernighan · 세 설계자의 성에서 딴 첫 글자<br>**행과 열 단위로 가공** — 입력 텍스트를 행과 열로 나누고 조건에 맞춰 계산하거나 출력하는 명령어다. |
| [`df`](step-c.md#s13-1) | disk free · 디스크의 남은 공간<br>**파일시스템 사용률** — 파일시스템별 전체 용량, 사용량, 여유 공간, 사용률을 출력하는 명령어다. |
| [`printf`](step-c.md#s13-1) | print formatted · 형식을 지정해 출력<br>**출력 형식 지정** — 지정한 형식에 맞춰 문자열이나 숫자를 출력한다. |
| [`wc`](step-d.md#s14-1) | word count · 단어 수 세기<br>**줄·단어·바이트 집계** — 파일에 들어 있는 줄바꿈, 단어, 바이트 수를 세는 명령어다. |
| [`tail`](step-d.md#s14-1) | tail · 꼬리 또는 끝부분<br>**마지막 몇 줄 조회** — 파일 끝부분의 내용을 출력하는 명령어다. |

## 예약과 기록

| 이름 | 영어 풀이 · 한국어 뜻과 핵심 동작 |
|---|---|
| [`cron`](step-d.md#s14-1) | cron · 예약 실행 서비스 이름<br>**정해진 시각에 실행** — 예약된 시각에 작업을 실행하는 서비스다. 일정은 crontab으로 확인한다. |
| [`crontab`](step-d.md#s14-1) | cron table · 예약 작업 시간표<br>**예약 목록 관리** — 사용자별 예약 작업 목록을 조회하거나 편집하는 명령어다. |
| [`sleep`](step-d.md#s14-1) | sleep · 잠들다<br>**지정 시간만큼 대기** — 지정한 시간만큼 기다렸다가 다음 명령으로 넘어가게 하는 명령어다. |
| [`flock`](step-d.md#s16-1) | file lock · 파일 잠금<br>**동시 작업 조율** — 여러 작업이 같은 파일을 동시에 수정하지 않도록 잠금을 요청하는 명령어다. |
| [`monitor.sh`](step-c.md#s12-1) | monitor + shell script · 상태 점검용 셸 스크립트<br>**상태 검사와 로그 기록** — 앱 프로세스와 포트를 검사한 뒤 자원 사용률을 기록하는 실습 스크립트다. |
| [`report.sh`](step-d.md#s15-1) | report + shell script · 보고서 작성용 셸 스크립트<br>**지표별 통계 계산** — 모니터링 로그에서 지표별 통계를 계산해 출력하는 실습용 스크립트다. |
| [`retention.sh`](step-d.md#s16-2) | retention + shell script · 보존 기간 관리용 셸 스크립트<br>**압축·만료 대상 선정** — 파일 수정 시각에 따라 압축과 만료 대상을 선정하는 실습용 스크립트다. |

## 이름만 보고 헷갈릴 때

- **pwd와 ls** · pwd는 내가 **어디에** 있는지, ls는 그곳에 **무엇이** 있는지 보여 준다.
- **chmod와 chown** · mode는 **무엇을 허용할지**, owner는 **누가 소유할지**를 가리킨다.
- **ssh와 sshd** · 마지막 d는 daemon이다. 접속을 요청하는 쪽은 ssh, 접속을 기다리는 쪽은 sshd다.
- **wc와 wc -l** · 이름에는 word가 들어가지만 `-l`은 lines를 뜻하므로 줄바꿈 수를 센다.
- **.sh** · 이 실습에서 셸 스크립트임을 나타내는 파일 이름의 끝부분이다. 앞의 monitor, report, retention은 각 파일의 역할을 표현한 이름이다.

[GNU Bash 이름 설명](https://www.gnu.org/software/bash/manual/html_node/What-is-Bash_003f.html) · [GNU awk 이름 유래](https://www.gnu.org/software/gawk/manual/gawk.html) · [Ubuntu 터미널 기초](https://ubuntu.com/server/docs/tutorial/welcome-to-the-terminal/) · [GNU 기본 명령어 설명서](https://www.gnu.org/software/coreutils/manual/coreutils.html)
