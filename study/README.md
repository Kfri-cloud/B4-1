# B4-1 · 함께 공부한 Linux 실습 노트

**처음 공부한다면** · [STEP 0 · TCP가 뭔가요?](basics.md#tcp) → [IP와 포트 읽기](basics.md#address) → [LISTEN과 방화벽 구분](basics.md#listen)

[STUDY 작성법과 완성 예시](method.md) · [새 실습 작성 양식과 점검표](template.md)

[명령어 48개 · 영어 원형과 한국어 뜻, 핵심 동작 찾기](commands.md)

**네트워크 개념 먼저 보기** · [IP와 포트](step-a.md#s1-1) → [SSH](step-a.md#s4-1) → [TCP와 LISTEN](step-a.md#s4-2) → [방화벽과 실제 연결](step-a.md#s5-1)

**명령어를 한 줄씩 배우는 상세 교재**

- [STEP 1~5 · Docker와 SSH, 방화벽](step-a.md)
- [STEP 6~9 · 계정과 권한](step-b.md)
- [STEP 10~13 · 환경 변수와 모니터링](step-c.md)
- [STEP 14~16 · cron과 로그](step-d.md)
- [STEP 9-9 · 실제 사용자별 접근 권한 테스트](step-b.md#s9-9)

처음에는 `root@…:/#`가 무엇인지 확인했다. 마지막에는 앱이 정상인지 매분 검사하고 그 결과를 파일에 쌓았다. 그 사이에 쓴 명령을 **무엇을 확인하려고 썼는지** 중심으로 복습한다.

## 휴대폰으로 읽는 순서

### [1부 · 직접 입력한 명령과 오류 노트](hands-on.md)

PowerShell과 Ubuntu 구분 → nano 저장 → SSH와 방화벽 → 계정과 그룹 → SetGID와 ACL → 실제 오타 7가지

[직접 실습 사진 18장](../practice/README.md)

### [2부 · Codex가 실행한 자동화 실습 해설](automation.md)

환경 변수 5개 → 대체 앱 부팅 → Bash 코드 읽기 → 프로세스와 포트 장애 → 자원 계산 → cron → 통계와 로그 보존

[실제 출력 원문과 Linux 터미널 재생 캡처 8장](../practice/session/README.md)

### [3부 · 정답을 접어 둔 복습 14문제](quiz.md)

먼저 소리 내어 답한 뒤 정답을 펼친다. 마지막에는 장애와 정상 출력을 비교하며 1분 동안 설명해 본다.

## 더 공부할 때

- [기초 개념과 영상 강의](../README.md)
- [미션 환경 구성 명령어](../mission/README.md)
- [발표 대본과 평가 19문항](../mission/발표.md)

공식 앱을 확보하지 못해 후속 실습에서는 대체 앱을 썼다. 용량과 기간 시험은 임시 파일, 임계값 시험은 모의 입력을 사용했다.
