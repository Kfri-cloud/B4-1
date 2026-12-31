# 3부 · 화면을 보지 않고 설명하는 14문제

[먼저 풀어볼 세 상황](trace.md) · [답변에서 근거까지 찾기](review.md)

[공부방](README.md) · 먼저 한 문장으로 답하고 **정답 보기**를 눌러 비교하자.

## 직접 한 실습

### 1. PowerShell에서 기존 실습 환경으로 돌아가려면?

<details>
<summary>정답 보기</summary>

docker ps -a로 상태를 확인하고 실행 중이면 docker exec -it b4-1 /bin/bash를 쓴다. 중지 상태라면 docker start b4-1부터 한다.

</details>

### 2. grep을 입력하고 다음 줄에 >만 뜬다. 파일이 지워졌을까?

<details>
<summary>정답 보기</summary>

이 상황은 따옴표를 닫지 않아 입력을 기다리는 경우다. Ctrl+C로 취소하고 따옴표 짝을 맞춘다. 명령 중간의 출력 리다이렉션과 구분한다.

</details>

### 3. 설정 파일에 Port 20022가 있다. 지금 연결을 받고 있다는 증거일까?

<details>
<summary>정답 보기</summary>

sshd -T로 적용될 값을 보고 ss -ltnp에서 실제 sshd의 LISTEN 주소와 포트를 확인한다.

</details>

### 4. UFW에 15034가 허용됐는데 ss에 없다. 어디부터 볼까?

<details>
<summary>정답 보기</summary>

앱의 실행 여부와 부팅 로그를 확인한다. 허용 규칙이 수신 소켓을 만들지는 않는다.

</details>

### 5. agent-test가 업로드 파일에는 쓸 수 있지만 키 폴더는 열 수 없는 이유는?

<details>
<summary>정답 보기</summary>

test는 common 소속이고 core에는 없다. 업로드는 common, 키와 로그는 core로 제한했다.

</details>

### 6. 2770 디렉터리에서 touch로 만든 파일은 왜 660일까?

<details>
<summary>정답 보기</summary>

앞의 2는 부모 그룹을 상속하게 한다. 기본 ACL로 그룹 쓰기가 허용되며 일반 파일 생성 요청에 실행 권한이 없어 실행 비트가 붙지 않았다.

</details>

## 자동화와 장애 판단

### 7. 새 셸에서 AGENT_HOME이 비었다. 디렉터리도 사라졌을까?

<details>
<summary>정답 보기</summary>

변수와 실제 디렉터리는 별개다. agent-admin 셸에서 source /opt/agent-app/env.sh로 설정을 읽고 경로가 있는지 확인한다.

</details>

### 8. 왜 agent-admin으로 모니터를 실행할까?

<details>
<summary>정답 보기</summary>

pgrep의 사용자 조건이 현재 실행자다. 앱 소유자와 일치해야 한다. admin은 core 권한으로 스크립트를 읽고 실행하며 로그에도 쓸 수 있다.

</details>

### 9. PID와 포트가 모두 확인되면 같은 프로세스의 포트일까?

<details>
<summary>정답 보기</summary>

각각 따로 확인하므로 단정할 수 없다. ss -ltnp에 표시된 포트 소유 PID를 비교한다.

</details>

### 10. CPU 20.0%와 20.1% 중 어느 쪽이 경고일까?

<details>
<summary>정답 보기</summary>

20.1%만 경고한다. 초과 조건이며 두 경우 모두 다른 점검이 정상이면 수치 행을 추가한다.

</details>

### 11. cron 등록 뒤 총 3행이 보였다. 자동 실행은 몇 번일까?

<details>
<summary>정답 보기</summary>

이 실습에서는 두 번이다. 첫 행은 수동이었고 115초 관찰 중 두 행이 추가됐다.

</details>

### 12. 로그가 9,999,938바이트이고 줄바꿈 포함 새 행이 62바이트라면?

<details>
<summary>정답 보기</summary>

정확히 10,000,000이므로 이번에는 회전하지 않는다. 다음 행을 넣기 직전에 회전한다.

</details>

### 13. 기간별 보존 작업이 monitor.log.1도 압축할까?

<details>
<summary>정답 보기</summary>

현재 패턴은 *.log라서 .1로 끝나는 파일은 제외된다. 번호가 붙은 파일은 용량 회전 정책으로 관리한다.

</details>

### 14. 공식 앱도 통과했다고 발표해도 될까?

<details>
<summary>정답 보기</summary>

대체 앱으로 5단계와 15034 수신을 확인했다고 답한다. 공식 앱의 Agent READY는 별도 검증이 필요하다.

</details>

## 마지막 연습 · 1분 발표

[장애 출력](../practice/session/logs/11-failures.txt)을 열고 PID 4304가 있는데도 왜 실패했는지 설명한다. [정상 출력](../practice/session/logs/12-boot.txt)과 비교해 달라진 줄을 두 개 찾는다. 마지막으로 [cron 기록](../practice/session/logs/13-cron.txt)에서 자동 실행된 시각을 짚는다.

[발표 대본과 평가 19문항으로 이어가기](../mission/발표.md)
