# 계정 · 그룹 · 사용자별 권한 테스트

[공부방](README.md) · [← 이전](step-a.md) · [다음 →](step-c.md)

> PowerShell 표시가 없는 실행 명령은 실습용 Ubuntu의 root 셸 기준이다. 초기 설정을 이미 마쳤다면 조회 단계로 이동한다. 코드 발췌와 설정 내용은 읽기용이다.

[STEP 6-1 계정과 그룹 생성](#s6-1)

[STEP 7-1 보조 그룹 연결](#s7-1)

[STEP 8-1 환경 변수로 디렉터리 만들기](#s8-1)

[STEP 9-1 소유자와 그룹 지정](#s9-1)

[STEP 9-2 숫자로 권한 읽기](#s9-2)

[STEP 9-3 실행 경로에 SetGID 적용](#s9-3)

[STEP 9-4 공유 폴더와 민감 경로 설정](#s9-4)

[STEP 9-5 기본 ACL 적용 전 확인](#s9-5)

[STEP 9-6 새로 만드는 파일에 기본 ACL 적용](#s9-6)

[STEP 9-7 상속 규칙 검증](#s9-7)

[STEP 9-8 권한 문자열의 s와 + 해석](#s9-8)

[STEP 9-9 실제 사용자별 접근 권한 테스트](#s9-9)

<a id="s6-1"></a>

## STEP 6-1. 계정과 그룹 생성

새 컨테이너에서 최초 한 번만 수행한다. 이미 생성한 경우 7-1의 ②로 이동한다.

> **계정과 그룹** · 계정은 누가 작업하는지 구별하고 그룹은 여러 계정에 같은 권한을 주는 데 쓰인다. 예를 들어 세 사람이 공유 파일을 쓰더라도 각자 자기 계정으로 작업하면 파일 소유자를 구별할 수 있다.

### ① 같이 일할 그룹 만들기

```bash
groupadd agent-common
groupadd agent-core
grep '^agent-' /etc/group
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `groupadd` | 새 그룹 생성 |
| `agent-common` | 세 계정의 공유 작업 그룹 |
| `agent-core` | 관리자와 개발자에게만 허용할 그룹 |
| `grep` | 이름이 일치하는 줄 조회 |
| `^agent-` | agent-로 시작하는 줄 |
| `/etc/group` | 시스템의 로컬 그룹 목록 |

**결과 읽기**

agent -common처럼 띄우면 -common을 옵션으로 인식한다. already exists면 해당 이름을 조회해 보고 다시 추가하지 않는다. 실제 생성 순서에 따라 그룹 번호는 달라진다.

### ② 세 사용자에게 홈과 Bash 지정

```bash
useradd -m -s /bin/bash agent-admin
useradd -m -s /bin/bash agent-dev
useradd -m -s /bin/bash agent-test
grep '^agent-' /etc/passwd
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `useradd` | 사용자 추가 |
| `-m` | 홈 디렉터리 생성 |
| `-s` | 로그인 셸 지정 |
| `/bin/bash` | 사용할 셸 경로 |
| `agent-admin` | 앱과 예약 작업 실행자 |
| `agent-dev` | 스크립트 소유자 |
| `agent-test` | 공유 기능을 시험하는 사용자 |
| `/etc/passwd` | 계정명, UID, GID, 홈, 셸 등 계정 정보 |

**결과 읽기**

[계정 화면](../practice/images/08-passwd.png)의 agent-dev:x:1001:1003::/home/agent-dev:/bin/bash에서 1001은 사용자 번호, 1003은 기본 그룹 번호다.

---

<a id="s7-1"></a>

## STEP 7-1. 보조 그룹 연결

사용자에게 필요한 업무별 권한을 추가한다.

### ① 기존 그룹을 유지하며 추가

```bash
usermod -aG agent-common,agent-core agent-admin
usermod -aG agent-common,agent-core agent-dev
usermod -aG agent-common agent-test
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `usermod` | 기존 계정 수정 |
| `-a` | 기존 보조 그룹 목록에 추가 |
| `-G` | 보조 그룹 목록 지정 |
| `agent-common,agent-core` | 두 그룹을 공백 없이 쉼표로 구분 |
| `agent-test` | 마지막 인자는 변경할 사용자 이름 |

**결과 읽기**

-a를 빼면 기존 보조 그룹 목록이 바뀔 수 있다. test는 common에만 추가한다. 기존 로그인 셸에는 새 그룹이 바로 반영되지 않을 수 있다.

### ② 그룹 소속을 사용자 기준으로 확인

```bash
id agent-admin
id agent-dev
id agent-test
getent group agent-core
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `id` | 계정의 사용자와 그룹 식별 정보 |
| `uid` | 사용자 번호 |
| `gid` | 기본 그룹 번호 |
| `groups` | 전체 소속 그룹 |
| `getent` | 시스템에 등록된 정보 조회 |
| `group` | 그룹 데이터베이스 선택 |
| `agent-core` | 조회할 그룹 이름 |

**결과 읽기**

[id 출력](../practice/images/09-id.png)과 [그룹 목록](../practice/images/10-group.png)을 비교한다. 세 명 모두 common이고 admin과 dev만 core다.

---

<a id="s8-1"></a>

## STEP 8-1. 환경 변수로 디렉터리 만들기

경로를 변수에 한 번 저장해 반복 입력과 오타를 줄인다.

### ① 변수를 지정하고 값 확인

```bash
export AGENT_HOME=/opt/agent-app
echo "$AGENT_HOME"
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `export` | 자식 프로세스에도 변수를 전달하도록 설정 |
| `AGENT_HOME` | 변수 이름 |
| `=` | 앞뒤 공백 없이 값 대입 |
| `/opt/agent-app` | 앱 기준 디렉터리 |
| `echo` | 값을 출력 |
| `$AGENT_HOME` | 변수 값을 꺼내 사용 |
| `"` | 큰따옴표는 확장한 경로를 한 인자로 유지 |

**결과 읽기**

/opt/agent-app이 출력되면 다음으로 간다. 변수를 설정한 것만으로 디렉터리가 생성되지는 않는다. 새 셸을 열었으면 다시 확인한다.

### ② 하위 경로와 로그 경로 준비

```bash
mkdir -p "$AGENT_HOME/bin"
mkdir -p "$AGENT_HOME/upload_files"
mkdir -p "$AGENT_HOME/api_keys"
mkdir -p /var/log/agent-app
ls -al "$AGENT_HOME"
ls -ld /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `mkdir` | 디렉터리 생성 |
| `-p` | 필요한 부모 디렉터리까지 생성 |
| `bin` | 실행 스크립트 보관 |
| `upload_files` | 세 계정의 공유 파일 |
| `api_keys` | 인증에 쓰는 키 파일 보관 |
| `/var/log/agent-app` | 앱 로그 경로 |
| `-ld` | 내용 대신 디렉터리 자체의 상세 정보 조회 |

**결과 읽기**

처음 root로 만들면 소유자와 그룹이 root로 보인다. 다음 단계에서 역할에 맞게 바꾼다.

---

<a id="s9-1"></a>

## STEP 9-1. 소유자와 그룹 지정

파일 관리 담당자와 함께 사용할 그룹을 지정한다.

### ① 경로별로 chown 적용

```bash
chown root:agent-common /opt/agent-app
chown agent-dev:agent-core /opt/agent-app/bin
chown agent-admin:agent-common /opt/agent-app/upload_files
chown agent-admin:agent-core /opt/agent-app/api_keys
chown agent-admin:agent-core /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `chown` | 소유자와 그룹 변경 |
| `:` | 왼쪽은 사용자, 오른쪽은 그룹 |
| `root:agent-common` | 상위 경로는 root가 관리 |
| `agent-dev:agent-core` | 스크립트 경로는 개발자가 관리 |
| `agent-admin:agent-common` | 업로드는 관리자가 관리하고 셋이 공유 |
| `agent-admin:agent-core` | 키와 로그는 관리자와 개발자가 공유 |

**결과 읽기**

이 명령에는 -R이 없다. 지정한 디렉터리 자체에 적용되며 기존 내부 파일의 소유자는 그대로다.

---

<a id="s9-2"></a>

## STEP 9-2. 숫자로 권한 읽기

왼쪽부터 소유자, 그룹, 그 외 사용자 순으로 권한을 더한다.

### ① 상위 경로에 750 적용

```bash
chmod 750 /opt/agent-app
ls -ld /opt/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `chmod` | 접근 권한 변경 |
| `7` | 읽기 4 + 쓰기 2 + 실행 1 |
| `5` | 읽기 4 + 실행 1 |
| `0` | 권한 없음 |
| `/opt/agent-app` | 적용 대상 |

**결과 읽기**

drwxr-x---에서 d는 디렉터리다. r은 이름 목록 읽기, w는 항목 추가·삭제에 필요한 쓰기, x는 경로를 통과하는 권한이다. 파일을 만들려면 대상 디렉터리에서 w와 x가 필요하다.

---

<a id="s9-3"></a>

## STEP 9-3. 실행 경로에 SetGID 적용

관리자는 스크립트를 실행하고 개발자가 내용을 관리한다.

### ① bin에 2750 적용

```bash
chmod 2750 /opt/agent-app/bin
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `2` | 디렉터리에 SetGID 설정 |
| `7` | 소유자 dev가 목록 조회, 생성, 통과 가능 |
| `5` | 그룹 core는 조회와 통과 가능 |
| `0` | 그 외 사용자 접근 차단 |

**결과 읽기**

새로 생성하는 파일은 bin의 그룹인 agent-core를 물려받는다. 스크립트 파일 자체의 실행 권한은 별도로 설정한다.

---

<a id="s9-4"></a>

## STEP 9-4. 공유 폴더와 민감 경로 설정

권한 숫자가 같아도 소속 그룹에 따라 접근 대상이 달라진다.

### ① 세 폴더에 2770 적용

```bash
chmod 2770 /opt/agent-app/upload_files
chmod 2770 /opt/agent-app/api_keys
chmod 2770 /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `2770` | SetGID와 소유자·그룹의 rwx, 기타 권한 없음 |
| `upload_files` | agent-common이므로 test도 사용 |
| `api_keys` | agent-core이므로 test 제외 |
| `/var/log/agent-app` | agent-core이므로 test 제외 |

**결과 읽기**

같은 숫자만 보고 세 계정이 모든 경로에 접근한다고 해석하지 않는다. [권한 화면](../practice/images/12-permissions.png)에서 그룹 열도 함께 본다.

---

<a id="s9-5"></a>

## STEP 9-5. 기본 ACL 적용 전 확인

공유 디렉터리 자체의 권한과 새 파일의 권한을 구분한다.

> **ACL이란?** · 접근 제어 목록(Access Control List)은 누가 어떤 작업을 할 수 있는지 적어 둔 규칙이다. 디렉터리의 접근 ACL은 지금 그 폴더에 접근할 권한을, 기본 ACL은 앞으로 그 안에 만들 항목의 초기 권한을 정한다.

### ① 접근 제어 목록 읽기

```bash
getfacl -p /opt/agent-app/upload_files
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `getfacl` | 파일이나 디렉터리의 ACL 조회 |
| `-p` | 절대 경로 앞의 /를 유지 |
| `user::` | 소유자 권한 |
| `group::` | 소유 그룹 권한 |
| `other::` | 그 외 사용자 권한 |

**결과 읽기**

default로 시작하는 줄이 있으면 이미 기본 ACL이 지정된 상태다. SetGID는 그룹을 정하지만 그룹 쓰기 권한까지 보장하지 않는다.

---

<a id="s9-6"></a>

## STEP 9-6. 새로 만드는 파일에 기본 ACL 적용

여러 사용자가 만든 파일에 다른 그룹원이 이어 쓸 수 있게 한다.

### ① 세 디렉터리에 상속 규칙 지정

```bash
setfacl -m d:u::rwx,d:g::rwx,d:o::--- /opt/agent-app/upload_files
setfacl -m d:u::rwx,d:g::rwx,d:o::--- /opt/agent-app/api_keys
setfacl -m d:u::rwx,d:g::rwx,d:o::--- /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `setfacl` | ACL 설정 |
| `-m` | 지정한 항목을 추가하거나 수정 |
| `d:` | 새 항목에 적용할 기본 ACL |
| `u::rwx` | 소유자에게 허용하는 최대 권한 |
| `g::rwx` | 소유 그룹에 허용하는 최대 권한 |
| `o::---` | 그 외 사용자 권한 없음 |
| `,` | 여러 설정을 하나의 인자에 연결 |

**결과 읽기**

기존 파일의 권한은 그대로다. 새 파일도 프로그램이 생성할 때 요청한 범위 안에서만 권한을 받는다.

---

<a id="s9-7"></a>

## STEP 9-7. 상속 규칙 검증

세 경로 모두 기본 ACL이 저장됐는지 확인한다.

### ① default 행 찾기

```bash
getfacl -p /opt/agent-app/upload_files
getfacl -p /opt/agent-app/api_keys
getfacl -p /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `default:user::rwx` | 새 항목의 소유자 기본 권한 |
| `default:group::rwx` | 새 항목의 소유 그룹 기본 권한 |
| `default:other::---` | 그 외 사용자는 기본적으로 접근 불가 |

**결과 읽기**

[ACL 출력](../practice/images/13-acl.png)에서 owner와 group도 확인한다. upload_files만 agent-common이다.

---

<a id="s9-8"></a>

## STEP 9-8. 권한 문자열의 s와 + 해석

권한이 문자로 어떻게 표시되는지 직접 비교한다.

### ① 디렉터리 상세 정보 읽기

```bash
ls -al /opt/agent-app
ls -ld /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `-a` | 숨김 항목까지 표시 |
| `-l` | 권한·소유자·그룹 표시 |
| `-d` | 디렉터리 자체만 조회 |
| `s` | 그룹 실행 자리에 있으면 그룹 실행과 SetGID가 함께 설정됨 |
| `+` | 추가 ACL 정보가 있어 getfacl로 확인할 수 있음 |

**결과 읽기**

[실측 화면](../practice/images/14-flags.png)의 drwxrws---+에서 소유자와 그룹은 모두 rwx다. 마지막 ---는 기타 사용자의 접근 차단이다.

---

<a id="s9-9"></a>

## STEP 9-9. 실제 사용자별 접근 권한 테스트

이제 우리가 설정한 권한이 의도대로 동작하는지 확인해 보자. 아래는 처음 실습한 순서다. 기존 test.txt가 있다면 ④부터 읽거나 ①`④의 이름을 모두 test2.txt로 바꾼다.

### ① agent-admin으로 공유 파일 생성

```bash
sudo -u agent-admin touch /opt/agent-app/upload_files/test.txt
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `sudo` | 다른 사용자 권한으로 명령 실행 |
| `-u` | 실행할 사용자 지정 |
| `agent-admin` | 명령을 실행할 계정 |
| `touch` | 파일이 없으면 빈 파일 생성, 있으면 시간 정보 갱신 |
| `/opt/agent-app/upload_files/` | 세 계정이 공유하는 디렉터리 |
| `test.txt` | 생성할 파일 이름 |

**결과 읽기**

아무 메시지 없이 프롬프트가 돌아올 수 있다. ②에서 생성 여부를 확인한다. touch는 기존 파일 내용을 지우지 않는다.

### ② 소유자와 그룹 확인

```bash
ls -l /opt/agent-app/upload_files/test.txt
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `ls` | 파일 정보 조회 |
| `-l` | 긴 형식으로 표시 |
| `-rw-rw----` | 일반 파일이며 소유자와 그룹에 읽기·쓰기 허용 |
| `agent-admin` | 파일을 만든 사용자 |
| `agent-common` | SetGID로 상속받은 그룹 |

**결과 읽기**

[생성 직후 화면](../practice/images/15-file.png)에서 크기는 0바이트다. 기본 ACL이 rwx여도 touch는 일반 파일에 실행 권한을 요청하지 않아 660이 됐다.

### ③ 개발자와 테스트 계정으로 한 줄씩 추가

```bash
sudo -u agent-dev bash -c 'echo "Hello Dev" >> /opt/agent-app/upload_files/test.txt'
sudo -u agent-test bash -c 'echo "Hello Test" >> /opt/agent-app/upload_files/test.txt'
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `sudo` | 지정 계정으로 실행 |
| `-u` | 실행 계정을 뒤에서 지정 |
| `agent-dev` | 첫 줄을 추가할 개발자 |
| `agent-test` | 둘째 줄을 추가할 테스터 |
| `bash` | 셸 실행 |
| `-c` | 뒤의 문자열을 명령으로 해석 |
| `'` | 작은따옴표 안의 명령을 대상 사용자의 Bash에 통째로 전달 |
| `echo` | 문자열 한 줄 출력 |
| `>>` | 기존 파일 끝에 추가 |

**결과 읽기**

[입력 화면](../practice/images/16-write.png)처럼 리다이렉션까지 따옴표 안에 둔다. 밖에 두면 현재 root 셸이 파일을 열어 실제 사용자의 쓰기 권한을 검증할 수 없다.

### ④ 두 줄이 모두 남았는지 확인

```bash
cat /opt/agent-app/upload_files/test.txt
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `cat` | 텍스트 파일 내용 출력 |
| `test.txt` | 앞 단계에서 두 계정이 공유한 파일 |

**결과 읽기**

[결과 화면](../practice/images/17-content.png)과 비교한다. 아래처럼 두 줄이 남아야 한다. 두 번째 명령에서 >를 썼다면 첫 줄이 사라진다.

```text
Hello Dev
Hello Test
```

### ⑤ agent-test의 키와 로그 경로 접근 차단 확인

```bash
sudo -u agent-test ls /opt/agent-app/api_keys
sudo -u agent-test ls /var/log/agent-app
```

**명령어 설명**

| 구성 | 의미 |
|---|---|
| `sudo` | 다른 계정으로 명령 실행 |
| `-u` | 실행할 사용자 지정 |
| `agent-test` | core에 포함되지 않은 계정 |
| `ls` | 디렉터리의 항목 목록 조회 |
| `api_keys` | 키 파일 보관 디렉터리 |
| `/var/log/agent-app` | 로그 보관 디렉터리 |

**결과 읽기**

두 경로에서 모두 **Permission denied**가 나오면 목록 조회 차단에 성공했다. [실제 거부 화면](../practice/images/18-denied.png)과 비교한다. No such file or directory라면 경로 오타나 디렉터리 존재 여부부터 확인한다.

---

[공부방](README.md) · [← 이전](step-a.md) · [다음 →](step-c.md)
