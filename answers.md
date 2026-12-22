### ① DB 서브넷 번호 · model.tf

db = 2

### ② 웹에서 DB로 허용할 포트 · model.tf

["22", "3306"]

### ③ PDO 드라이버 패키지 · cloud/web.yml

php-mysql

### ④ 평균 계산 · app/schema.sql

ROUND((kor + eng + math) / 3, 2)

### ⑤ PDO 서버 인증서 검증 · app/connect.php

PDO::MYSQL_ATTR_SSL_VERIFY_SERVER_CERT => true

### ⑥ 학번 한 건 삭제 · app/index.php

DELETE FROM score WHERE student_no=?

## 1차시　제어 노드와 구독 준비
Enforcing · Terraform 1.7 이상 2.0 미만 · MATCH · Registered 2개

기존 기초 과정의 폴더에서 실행하면 어떤 문제가 생길까?

기존 상태와 새 코드가 비교되어 기존 자원의 교체 또는 삭제가 계획될 수 있다. 별도 폴더에서 빈 상태로 시작한다.

같은 주소 대역과 같은 Azure 리소스의 차이를 짚는다. 계정 화면 공유 전에 식별자를 가린다.

## 2차시　주소 설계와 NSG 정책
학습용 최초 2개 실패 → 수정 후 3 passed · 웹 10.42.1.10 · DB 10.42.2.10

NAT의 공인 IP로 DB에 SSH 접속할 수 있을까?

NAT는 DB 서브넷의 아웃바운드 연결을 제공한다. 관리 연결은 웹을 경유하며 DB NIC에는 공인 주소가 없다.

실습실 NAT 출구와 RHEL 사설 주소를 구별시킨다. ssh -J에서 웹이 DB로 여는 연결의 출발지를 그린다.

## 3차시　초기화 코드와 앱 완성
TODO 없음 · PASS source checks · 구성 검증 성공 · 최초 그룹 존재 여부 false

왜 custom_data에 DB 비밀번호를 넣지 않는가?

Base64 인코딩으로 비밀이 보호되지 않으며 상태와 배포 자료에 남을 수 있다. 이 과정에서는 VM에서 생성하고 SSH로 전달한다.

평균 계산과 WHERE 조건을 동료가 검토하도록 한다. check.sh는 정적 점검이라 동작 시험이 추가로 필요하다.

## 4차시　Ubuntu VM 두 대 생성
PASS create 17 · VM 2대 running · DB의 pip는 null · 지문은 VM별로 기록

VM이 running이면 패키지 설치도 끝났을까?

전원 상태와 cloud-init 완료 시점은 다르다. deploy.sh가 cloud-init status --wait의 성공을 확인한 뒤 진행한다.

비용 발생 시점을 알리고 실제 과금 정책을 확인한다. Resource SKU 제한과 일시적인 용량 부족을 구별한다.

## 5차시　MySQL 스키마와 TLS
server.pem: OK · mysql active · 10.42.2.10 · require_secure_transport=1 · scoreapp / 10.42.1.10 / ANY

ERROR 1130을 만나면 어느 값을 대조할까?

실제 웹 사설 IP와 MySQL 계정의 host를 대조한다. 이 실습은 원격 root와 모든 호스트를 허용하는 계정을 사용하지 않는다.

DB 호스트의 주소와 접속을 시도하는 클라이언트 주소를 칠판에 따로 적는다. 재실행은 기존 테이블을 보존하며 스키마 마이그레이션을 하지 않는다.

## 6차시　Apache와 PHP 연동
Apache Syntax OK · pdo_mysql · 127.0.0.1:80 · Ssl_cipher와 Ssl_version에 실제 값 표시

브라우저 주소가 HTTP인데 어떤 구간이 보호될까?

RHEL과 웹 사이는 SSH 포워딩, PHP와 MySQL 사이는 TLS다. 로컬 브라우저와 루프백 구간은 HTTP다.

각 터널의 localhost가 어느 장비인지 묻는다. 암호 파일 내용을 화면에 출력하거나 제출하지 않도록 한다.

## 7차시　CRUD와 데이터 검증
A01 240 / 80.00 → 270 / 90.00 · A02 150 / 50.00 유지 · 403, 422, 409 및 CRUD 검사 PASS · 일반 재계획 0

성적 변경이 왜 Terraform 계획에는 보이지 않을까?

성적 행은 MySQL이 관리한다. Terraform은 선언한 Azure 인프라를 관리하며 이 앱의 행을 상태에 넣지 않는다.

자동 테스트는 별도 학번을 사용하므로 브라우저 입력 A01·A02가 그대로 남는지 확인한다.

## 8차시　장애 진단과 자원 회수
PASS delete 17 · 17 destroyed · false · 빈 상태 목록과 종료 코드 0

그룹 존재 여부만으로 정리를 끝낼 수 없는 이유는?

조회한 구독이 다를 수 있고 Terraform 상태에 잔여 객체가 있을 수 있다. 동일 구독의 그룹 부재, 빈 상태와 정상 종료를 함께 확인한다.

수업 종료 전 삭제 시간이 부족하면 담당자가 추적 확인한다. 확인되지 않은 항목은 미확인으로 기록한다.

