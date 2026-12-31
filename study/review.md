# 평가 전 마지막 점검　/　19문항

[공부방](README.md) · [발표 대본](../mission/발표.md) · [전체 평가표](../mission/평가표.md)

**이용법**　먼저 번호와 주제만 보고 한 문장으로 답한다. 기억이 안 나면 기초 설명을 읽고, 답을 펼쳐 관찰한 값과 비교한다.

> [!IMPORTANT]
> 1~8은 구축과 시험, 9~16은 설명 연습, 17~19는 응용 상황이다. 연결한 원문은 설명에 사용한 자료다. 공식 앱 기동과 실제 운영 장애 대응의 완료를 뜻하지 않는다.

## 01　구축과 동작

**01　SSH 적용**　[기초 설명](step-a.md#s4-2) · [문항 전체](../mission/평가표.md#q1)

<details>
<summary>답과 근거 확인</summary>

설정에서 root 로그인이 금지됐고 수신 화면에서 20022를 확인했다. 실제 로그인 시도와 설정 확인을 구분한다.

[출력 원문](../practice/session/logs/09-state.txt) · [수신 화면](../practice/images/04-listen.png)

</details>

**02　방화벽**　[기초 설명](step-a.md#s5-1) · [문항 전체](../mission/평가표.md#q2)

<details>
<summary>답과 근거 확인</summary>

기본 수신 차단과 두 TCP 허용 규칙을 읽는다. IPv6 행을 별도 포트로 세지 않는다.

[출력 원문](../practice/session/logs/09-state.txt)

</details>

**03　계정과 그룹**　[기초 설명](step-b.md#s7-1) · [문항 전체](../mission/평가표.md#q3)

<details>
<summary>답과 근거 확인</summary>

세 계정의 groups를 비교한다. test만 core가 없다.

[출력 원문](../practice/session/logs/09-state.txt)

</details>

**04　공식 앱 부팅**　[기초 설명](step-c.md#s11-1) · [문항 전체](../mission/평가표.md#q4)

<details>
<summary>답과 근거 확인</summary>

공식 앱은 미검증이다. 대체 앱에서만 다섯 OK와 준비 문구, 수신 상태를 확인했다.

[출력 원문](../practice/session/logs/12-boot.txt)

</details>

**05　오류 종료**　[기초 설명](step-c.md#s12-1) · [문항 전체](../mission/평가표.md#q5)

<details>
<summary>답과 근거 확인</summary>

프로세스 부재와 포트 미수신이 각각 1로 종료됐다. 정상 행을 남기지 않았다.

[출력 원문](../practice/session/logs/11-failures.txt)

</details>

**06　로그 형식**　[기초 설명](trace.md#numbers) · [문항 전체](../mission/평가표.md#q6)

<details>
<summary>답과 근거 확인</summary>

시각, PID, CPU, MEM, DISK_USED의 순서와 이전 행 보존을 확인한다.

[출력 원문](../practice/session/logs/13-cron.txt)

</details>

**07　cron 자동 증가**　[기초 설명](step-d.md#s14-1) · [문항 전체](../mission/평가표.md#q7)

<details>
<summary>답과 근거 확인</summary>

첫 수동 행은 제외한다. 관찰한 115초에 2행이 추가됐다.

[출력 원문](../practice/session/logs/13-cron.txt)

</details>

**08　용량 경계**　[기초 설명](step-d.md#s16-1) · [문항 전체](../mission/평가표.md#q8)

<details>
<summary>답과 근거 확인</summary>

임시 파일로 검사했다. 현재 파일과 백업 9개를 합산하며 잠금 파일은 세지 않는다.

[출력 원문](../practice/session/logs/15-retention.txt)

</details>

## 02　구현 원리

**09　명령 선택**　[기초 설명](symbols.md#option) · [문항 전체](../mission/평가표.md#q9)

<details>
<summary>답과 근거 확인</summary>

pgrep은 실행자와 실행 명령을 좁히고 ss는 수신 포트를 고른다. 포트 소유자 대조는 추가 확인이다.

[출력 원문](../practice/session/logs/16-final.txt)

</details>

**10　수치와 형식**　[기초 설명](symbols.md#awk) · [문항 전체](../mission/평가표.md#q10)

<details>
<summary>답과 근거 확인</summary>

측정 대상이 시스템이라는 점과 CPU의 1초 관찰 간격을 설명한다.

[출력 원문](../practice/session/logs/13-cron.txt)

</details>

**11　소유자와 실행자**　[기초 설명](step-b.md#s9-2) · [문항 전체](../mission/평가표.md#q11)

<details>
<summary>답과 근거 확인</summary>

750에서 dev는 수정할 수 있고 core에 속한 admin은 읽고 실행할 수 있다.

[출력 원문](../practice/session/logs/10-environment.txt)

</details>

**12　회전 방식**　[기초 설명](step-d.md#s16-1) · [문항 전체](../mission/평가표.md#q12)

<details>
<summary>답과 근거 확인</summary>

추가할 줄과 줄바꿈까지 더하고 한도를 넘을 때만 먼저 파일을 옮긴다.

[출력 원문](../practice/session/logs/15-retention.txt)

</details>

## 03　보안과 운영

**13　SSH 위협**　[기초 설명](step-a.md#s4-1) · [문항 전체](../mission/평가표.md#q13)

<details>
<summary>답과 근거 확인</summary>

기본 포트를 향한 자동 시도는 줄일 수 있어도 포트 변경만으로 인증이 강화되지는 않는다.

[출력 원문](../practice/session/logs/09-state.txt)

</details>

**14　최소 권한**　[기초 설명](trace.md#access) · [문항 전체](../mission/평가표.md#q14)

<details>
<summary>답과 근거 확인</summary>

업로드에 필요한 권한만 test에 준다. 키 노출과 로그 변조 위험을 줄인다.

[출력 원문](../practice/session/logs/10-environment.txt)

</details>

**15　경고와 실패**　[기초 설명](step-c.md#s12-2) · [문항 전체](../mission/평가표.md#q15)

<details>
<summary>답과 근거 확인</summary>

임계값은 모의 입력으로 확인했다. 수치가 높아도 원인 분석에 필요한 로그를 계속 남긴다.

[출력 원문](../practice/session/logs/14-thresholds.txt)

</details>

**16　출력 방향**　[기초 설명](symbols.md#bash) · [문항 전체](../mission/평가표.md#q16)

<details>
<summary>답과 근거 확인</summary>

기존 내용을 유지하기 위해 >>로 덧붙인다. >는 기존 파일을 비운다.

[출력 원문](../practice/session/logs/13-cron.txt)

</details>

## 04　장애 대응

**17　웹 서버로 변경**　[기초 설명](symbols.md#ops) · [문항 전체](../mission/평가표.md#q17)

<details>
<summary>답과 근거 확인</summary>

Nginx의 계정, 실제 포트, 상태 코드, 지연 시간, 로그 경로를 바꿔 점검한다.

설계 연습

</details>

**18　포트 장애**　[기초 설명](trace.md#socket) · [문항 전체](../mission/평가표.md#q18)

<details>
<summary>답과 근거 확인</summary>

수신 소켓이 없으면 앱 시작 로그와 주소·포트 충돌부터 본다. 외부에서만 실패하면 매핑과 방화벽을 확인한다.

[출력 원문](../practice/session/logs/11-failures.txt)

</details>

**19　디스크 고갈**　[기초 설명](symbols.md#ops) · [문항 전체](../mission/평가표.md#q19)

<details>
<summary>답과 근거 확인</summary>

남은 용량과 파일 수를 확인하고 폭증 원인을 줄인 뒤 보존 정책과 증가 속도 알림을 조정한다. 실제 고갈 시험은 하지 않았다.

[출력 원문](../practice/session/logs/15-retention.txt)

</details>

[발표 연습 시작 →](../mission/발표.md)
