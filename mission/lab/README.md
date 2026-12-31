# 격리 실습 재현

[환경 선택으로 돌아가기](../../study/trace.md#where) · [실습 용어](../../study/symbols.md#vm)

> [!WARNING]
> 이 절차는 별도 시험용 컨테이너를 만든다. 이미 진행한 b4-1에서 결과를 확인하려면 [기존 로그](../../practice/session/README.md)를 사용한다.

이 디렉터리의 Python 파일은 **직접 작성한 테스트 서비스**다. 공식 앱을 대체한 시험이라는 표시를 출력한다. 사용자 데이터와 파일을 제공하지 않고 연결을 받은 뒤 닫는다. 자동화는 Bash로 작성했다.

실제 계정과 방화벽을 생성하므로 아래 절차는 Linux 컨테이너 전용이다. 호스트에 setup.sh나 network.sh를 직접 실행하지 않는다. 외부 포트, 호스트 디렉터리, Docker 소켓을 연결하지 않는다. 이름이 겹치면 기존 컨테이너를 건드리지 않고 다른 이름을 선택한다.

## 1. mission 폴더에서 새 환경 준비

```bash
docker run -d --name b41-build ubuntu:22.04 sleep 1800
docker exec b41-build bash -ec 'apt-get update -qq && DEBIAN_FRONTEND=noninteractive apt-get install -y openssh-server sudo ufw cron acl iproute2 procps python3 rsyslog'
docker commit b41-build b41-local:practice
docker run -d --name b41-test --network none --cap-add NET_ADMIN b41-local:practice sleep 2700
docker cp lab b41-test:/lab
docker cp monitor.sh b41-test:/lab/
docker cp report.sh b41-test:/lab/
docker cp retention.sh b41-test:/lab/
docker exec b41-test bash -c 'echo 127.0.1.1 $(hostname) >> /etc/hosts'
docker exec b41-test bash /lab/setup.sh
docker exec b41-test bash /lab/network.sh
```

SSH 호스트 키가 포함되는 임시 이미지는 공개하지 않는다. 컨테이너 네트워크 안에서만 방화벽을 관리한다. 실습 서비스의 테스트 키는 공식 앱에 사용할 수 없다.

## 2. 자동 실행 확인 및 실패 시험

```bash
docker exec b41-test bash -c 'crontab -u agent-admin -l; for t in 0 75; do sleep "$t"; date -Is; wc -l /var/log/agent-app/monitor.log; tail -4 /var/log/agent-app/monitor.log; done; grep monitor.sh /var/log/cron.log | tail -4'
docker exec b41-test bash -ec 'crontab -u agent-admin -r; sudo -u agent-admin bash /lab/verify.sh'
```

마지막 명령은 방금 만든 시험 컨테이너에서만 실행한다. 시험용 예약을 제거하고 대체 서비스를 중지·재시작한다. verify.sh는 로그 경로만 임시 폴더로 바꾼 사본으로 회전을 시험한다.

## 3. 선택 보너스

```bash
docker exec b41-test bash -ec 'install -d -o agent-admin -g agent-core -m 2770 /var/log/monitor/agent-app/archive; install -o agent-dev -g agent-core -m 750 /lab/retention.sh /opt/agent-app/bin/'
docker exec -u agent-admin b41-test bash -ec 'cd /var/log/agent-app; echo sample > old.log; touch -d "8 days ago" old.log; a=/var/log/monitor/agent-app/archive; echo expired | gzip > "$a/expired.gz"; touch -d "31 days ago" "$a/expired.gz"; b=/opt/agent-app/bin; "$b/retention.sh"; test -f old.log; "$b/retention.sh" --apply; test ! -f old.log; test ! -f "$a/expired.gz"; gzip -dc "$a"/old.log.*.gz; test -s monitor.log; "$b/report.sh"'
```

## 4. 종료

기록을 별도로 보존한 후 위에서 직접 만든 두 컨테이너와 임시 이미지만 정리한다.

```bash
docker stop b41-test b41-build
docker rm b41-test b41-build
docker image rm b41-local:practice
```
