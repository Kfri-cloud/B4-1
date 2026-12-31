# B4-1　/　Linux 실습 공부방

**처음 읽는다면**　[STEP 0-1 · TCP가 왜 필요할까?](basics.md#tcp)

이미 입력해 본 명령이라도 결과를 예상하고 이유를 말할 수 있는지 확인해 보자. STEP 1부터 각 단계의 질문을 먼저 읽고 **정답 확인**을 눌러 비교하면 된다.

> [!TIP]
> **지금 휴대폰이라면** [실제 출력으로 풀어보는 세 가지 상황](trace.md)부터 읽어도 된다. 터미널이나 설치 파일이 필요 없다.

## 필요한 곳으로 바로 가기

| 찾는 내용 | 바로가기 |
|---|---|
| 이름의 영어 뜻 | [명령어 48개](commands.md) |
| `-p`, `$?`, `>>` 같은 표기 | [옵션과 기호 찾아보기](symbols.md) |
| Docker와 VM 중 어떤 절차를 따를까? | [환경 선택](trace.md#where) |
| 직접 해 본 일 | [오류 노트](hands-on.md) · [사진 18장](../practice/README.md) |
| 자동화 실습 | [코드 해설](automation.md) · [실행 원문과 재생 화면 8장](../practice/session/README.md) |
| 시험 전 | [복습 14문제](quiz.md) · [19문항별 근거](review.md) · [발표 대본](../mission/발표.md) |

## 전체 순서

**기초 → 환경 → 권한 → 앱 점검 → 자동 기록**

### 00　첫 실습 전에 알아둘 말

[STEP 0-1 · TCP란 무엇이고 왜 필요할까?](basics.md#tcp)

[STEP 0-2 · 내 PC 한 대에서 누가 누구에게 연결할까?](basics.md#address)

[STEP 0-3 · LISTEN이 보이면 로그인까지 성공한 걸까?](basics.md#listen)

[STEP 0-4 · 터미널에 입력한 글자는 누가 실행할까?](basics.md#shell)

[STEP 0-5 · 왜 내가 만든 파일도 다른 계정에서는 안 보일까?](basics.md#access)

[STEP 0-6 · 앱이 돌아가는지 어떻게 자동으로 확인할까?](basics.md#monitor)

### 01　환경과 네트워크

Windows 명령과 Ubuntu 명령을 구분하고 SSH 연결을 확인한다.

[STEP 1-1 · Docker 상태와 이미지 확인](step-a.md#s1-1)

[STEP 2-1 · Ubuntu 안에서 내 위치 확인](step-a.md#s2-1)

[STEP 3-1 · 실습 도구 준비](step-a.md#s3-1)

[STEP 4-1 · SSH 설정 파일 편집](step-a.md#s4-1)

[STEP 4-2 · 설정값과 실제 수신 구분](step-a.md#s4-2)

[STEP 5-1 · UFW 방화벽](step-a.md#s5-1)

### 02　계정과 권한

같은 파일을 누가 읽고 쓸 수 있는지 예측한다.

[STEP 6-1 · 계정과 그룹 생성](step-b.md#s6-1)

[STEP 7-1 · 보조 그룹 연결](step-b.md#s7-1)

[STEP 8-1 · 환경 변수로 디렉터리 만들기](step-b.md#s8-1)

[STEP 9-1 · 소유자와 그룹 지정](step-b.md#s9-1)

[STEP 9-2 · 숫자로 권한 읽기](step-b.md#s9-2)

[STEP 9-3 · 실행 경로에 SetGID 적용](step-b.md#s9-3)

[STEP 9-4 · 공유 폴더와 민감 경로 설정](step-b.md#s9-4)

[STEP 9-5 · 기본 ACL 적용 전 확인](step-b.md#s9-5)

[STEP 9-6 · 새로 만드는 파일에 기본 ACL 적용](step-b.md#s9-6)

[STEP 9-7 · 상속 규칙 검증](step-b.md#s9-7)

[STEP 9-8 · 권한 문자열의 s와 + 해석](step-b.md#s9-8)

[STEP 9-9 · 실제 사용자별 접근 권한 테스트](step-b.md#s9-9)

### 03　앱 실행과 자동 점검

정상·경고·실패를 구분하고 수치의 의미를 설명한다.

[STEP 10-1 · 환경 변수와 실행 권한](step-c.md#s10-1)

[STEP 11-1 · 대체 앱 부팅 확인](step-c.md#s11-1)

[STEP 12-1 · monitor.sh의 프로세스와 포트 검사](step-c.md#s12-1)

[STEP 12-2 · 방화벽 조회와 자원 경고](step-c.md#s12-2)

[STEP 13-1 · CPU·메모리·디스크 수치 추출](step-c.md#s13-1)

### 04　자동 실행과 로그 관리

기록이 늘어나는지 확인하고 오래된 파일의 행방을 설명한다.

[STEP 14-1 · 매분 실행과 실제 로그 증가](step-d.md#s14-1)

[STEP 15-1 · 통계 보고서 확인](step-d.md#s15-1)

[STEP 16-1 · 로그 기록과 회전](step-d.md#s16-1)

[STEP 16-2 · 기간별 압축과 만료](step-d.md#s16-2)

---

[영상과 시간표](../README.md#videos) · [공식 앱 설치 가이드](../mission/README.md) · [교재 작성법](method.md) · [작성 양식](template.md)

공식 앱 부팅은 미검증 상태다. 실습의 대체 앱과 임시 시험 결과는 [검증 내역](review.md)에서 구분한다.
