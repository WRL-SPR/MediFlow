# Team1 : MediFlow - 병원 ERP 시스템

## 📋 프로젝트 소개

MediFlow은 병원 운영의 효율성을 높이기 위한 Enterprise Resource Planning (ERP) 시스템입니다. 환자 관리, 의료진 스케줄링, 진료 기록 관리, 병원 자원 관리 등 병원 운영에 필요한 핵심 기능들을 통합적으로 제공합니다.

## 🛠 기술 스택

### Backend
- **JSP (JavaServer Pages)**: 동적 웹 페이지 생성
- **Apache Tomcat 10.1**: 웹 애플리케이션 서버
- **Oracle Database**: 관계형 데이터베이스 관리 시스템
- **Lombok**: Java 개발 생산성을 위한 어노테이션 라이브러리

### Frontend
- **HTML/CSS**: 마크업 및 스타일링
- **JavaScript**: 클라이언트 사이드 로직

### 개발 도구
- **Eclipse IDE**: 통합 개발 환경
- **Git**: 버전 관리 시스템

## 🌿 브랜치 전략

우리 프로젝트는 다음과 같은 브랜치 전략을 사용합니다:

- **`main`**: 최종 결과물 배포용 브랜치
  - 안정화된 코드만 병합
  - 최종 풀 리퀘스트를 통한 코드 리뷰 필수
  - 실제 배포 환경에서 사용되는 코드

- **`dev`**: 개발 및 테스트, 팀원들이 함께 작업/접속/통합하는 공용 브랜치
  - 모든 개발 작업의 기준점
  - 기능별 브랜치는 dev에서 분기하고 dev로 병합
  - 팀원들의 공동 작업 공간

### 작업 흐름

1. dev 브랜치에서 기능별 브랜치 생성
2. dev 브랜치에서 기능 개발 및 테스트 진행
3. 개발 완료 후 dev 브랜치로 Pull Request
4. 코드 리뷰 및 테스트 완료 후 병합
5. dev 브랜치에서 main으로 최종 배포

## 🔧 개발 환경 설정

### 필수 요구사항

- Java JDK 11 이상
- Eclipse IDE 2023-12 이상
- Apache Tomcat 10.1
- Oracle Database 19c 이상

### Eclipse 설정

1. Eclipse IDE 설치 및 워크스페이스 생성
2. Dynamic Web Project 생성
3. Tomcat 10.1 서버 추가 및 설정
4. Oracle JDBC 드라이버 라이브러리 추가
5. Lombok 라이브러리 추가가
6. 프로젝트 Build Path 설정

### Tomcat 10.1 설정

```
포트: 8080 (기본값)
HTTP/1.1 Connector 포트: 8080
AJP/1.3 Connector 포트: 8009
```

## 🚀 로컬 실행 방법

### 1. 저장소 클론

```bash
git clone https://github.com/WRL-SPR/Team1.git
cd Team1
```

### 2. Eclipse 프로젝트 가져오기

1. Eclipse IDE 실행
2. File → Import → Existing Projects into Workspace
3. 클론한 프로젝트 폴더 선택
4. Import 완료

### 3. 데이터베이스 연결 설정

1. Oracle DB 접속 정보 설정
2. 필요한 테이블 생성 (DDL 스크립트 실행)
3. 초기 데이터 삽입 (DML 스크립트 실행)

### 4. 서버 실행

1. Eclipse에서 Tomcat 서버 선택
2. 프로젝트를 서버에 추가
3. 서버 시작
4. 브라우저에서 http://localhost:8080/Team1 접속

## 💾 데이터베이스 스키마 개요 (Oracle)

### 주요 테이블 구조

#### 환자 관리
- PATIENTS: 환자 기본 정보
- MEDICAL_RECORDS: 진료 기록
- APPOINTMENTS: 예약 정보

#### 의료진 관리
- DOCTORS: 의사 정보
- NURSES: 간호사 정보
- SCHEDULES: 근무 스케줄

#### 시설 및 자원 관리
- ROOMS: 병실/진료실 정보
- EQUIPMENT: 의료 장비 관리
- INVENTORY: 재고 관리

#### 운영 관리
- BILLING: 청구 및 결제
- INSURANCE: 보험 정보
- DEPARTMENTS: 부서 관리

### ERD (Entity Relationship Diagram)

```
[ERD 다이어그램은 추후 추가 예정]
```

## 📁 폴더 구조 (초안)

```
MediFlow/
├── src/main/java/com/mediflow/
│   ├── controller/
│   │   ├── BaseServlet.java          ⭐ 팀장 작성
│   │   ├── auth/
│   │   │   └── LoginServlet.java     👤 팀원A (송경낭)
│   │   ├── inventory/
│   │   │   ├── ItemServlet.java      👤 팀원B (L)
│   │   │   └── InventoryServlet.java 👤 팀원B (L)
│   │   ├── order/
│   │   │   └── OrderServlet.java     👤 팀원C (dooseok)
│   │   ├── hr/
│   │   │   ├── EmployeeServlet.java  👤 팀원D (hwon)
│   │   │   └── PayrollServlet.java   👤 팀원D (hwon)
│   │   └── dashboard/
│   │       └── DashboardServlet.java 👤 팀원E (SEGA - 팀장)
│   ├── model/                        ⭐ 팀장 작성 (모든 모델)
│   │   ├── User.java
│   │   ├── Employee.java
│   │   ├── Item.java
│   │   ├── Inventory.java            ⭐ 추가 필요
│   │   ├── Order.java
│   │   ├── OrderItem.java            ⭐ 추가 필요
│   │   ├── Department.java
│   │   ├── Position.java             ⭐ 추가 필요
│   │   ├── Supplier.java             ⭐ 추가 필요
│   │   ├── ItemCategory.java         ⭐ 추가 필요
│   │   └── Payroll.java              ⭐ 추가 필요
│   ├── dao/
│   │   ├── BaseDAO.java              ⭐ 팀장 작성
│   │   ├── UserDAO.java              👤 팀원A
│   │   ├── ItemDAO.java              👤 팀원B
│   │   ├── InventoryDAO.java         👤 팀원B
│   │   ├── OrderDAO.java             👤 팀원C
│   │   ├── EmployeeDAO.java          👤 팀원D
│   │   └── PayrollDAO.java           👤 팀원D
│   └── util/                         ⭐ 팀장 작성 (모든 유틸)
│       ├── DBUtil.java
│       ├── SessionUtil.java
│       ├── PasswordUtil.java
│       └── ValidationUtil.java
├── src/main/webapp/
│   ├── WEB-INF/
│   │   ├── web.xml                   ⭐ 팀장 작성
│   │   └── lib/
│   │       ├── lombok.jar            ⭐ 팀장 준비
│   │       ├── ojdbc8.jar            ⭐ 팀장 준비
│   │       ├── jstl-1.2.jar          ⭐ 추가 필요
│   │       └── standard-1.1.2.jar    ⭐ 추가 필요
│   ├── css/
│   │   ├── common.css                ⭐ 팀장 작성
│   │   └── bootstrap.min.css         ⭐ 추가 권장 (CDN 대신)
│   ├── js/
│   │   ├── common.js                 ⭐ 팀장 작성
│   │   └── bootstrap.bundle.min.js   ⭐ 추가 권장 (CDN 대신)
│   ├── jsp/
│   │   ├── common/
│   │   │   ├── header.jsp            ⭐ 팀장 작성
│   │   │   └── footer.jsp            ⭐ 팀장 작성
│   │   ├── auth/                     👤 팀원A (송경낭)
│   │   │   ├── login.jsp
│   │   │   └── access-denied.jsp
│   │   ├── inventory/                👤 팀원B (L)
│   │   │   ├── item-list.jsp
│   │   │   ├── item-form.jsp
│   │   │   └── inventory-list.jsp
│   │   ├── order/                    👤 팀원C (dooseok)
│   │   │   ├── order-list.jsp
│   │   │   └── order-form.jsp
│   │   ├── hr/                       👤 팀원D (hwon)
│   │   │   ├── employee-list.jsp
│   │   │   ├── employee-form.jsp
│   │   │   └── payroll-list.jsp
│   │   └── dashboard/                👤 팀원E (SEGA)
│   │       └── main.jsp
│   ├── images/                       ⭐ 추가 권장
│   │   └── logo.png
│   └── index.jsp                     ⭐ 팀장 작성
├── docs/                             ⭐ 팀장 작성
│   ├── MediFlow_DB설계서.sql
│   ├── MediFlow_개발가이드.pdf
│   └── README.md
├── .gitignore                        ⭐ 추가 필요
├── pom.xml                           ⭐ Maven 사용시 필요
└── build.gradle                      ⭐ Gradle 사용시 필요
```

## 📝 커밋 컨벤션

다음 형식을 따라 커밋 메시지를 작성해주세요:

```
<type>(<scope>): <subject>

<body>

<footer>
```

### Type
- feat: 새로운 기능 추가
- fix: 버그 수정
- docs: 문서 변경
- style: 코드 포맷팅, 세미콜론 누락, 코드 변경이 없는 경우
- refactor: 코드 리팩토링
- test: 테스트 코드, 리팩토링 테스트 코드 추가
- chore: 빌드 업무 수정, 패키지 매니저 수정

### Scope (선택사항)
- patient: 환자 관리 관련
- doctor: 의료진 관리 관련
- admin: 관리자 기능 관련
- database: 데이터베이스 관련
- ui: 사용자 인터페이스 관련

### 예시

```
feat(patient): 환자 등록 기능 추가

- 환자 기본 정보 입력 폼 구현
- 환자 데이터 유효성 검증 로직 추가
- Oracle DB 연동을 위한 DAO 클래스 생성

Closes #123
```

## 🤝 기여 가이드

### Pull Request 프로세스

1. Issue 확인: 작업하려는 내용이 Issue로 등록되어 있는지 확인
2. 브랜치 생성: dev 브랜치에서 기능별 브랜치 생성
   ```bash
   git checkout dev
   git checkout -b feat/patient-registration
   ```
3. 개발 진행: 기능 개발 및 테스트
4. 커밋: 위의 커밋 컨벤션을 따라 커밋
5. Push: 원격 저장소에 브랜치 푸시
6. Pull Request: GitHub에서 dev 브랜치로 PR 생성
7. 코드 리뷰: 팀원들의 리뷰 완료 후 병합

### 코딩 스타일

- **Java**: Oracle Java Code Conventions 준수
- **JSP**: HTML 표준 및 JSP 모범 사례 준수
- **CSS**: BEM 방법론 권장
- **JavaScript**: ES6+ 문법 사용 권장

### 테스트

- 새로운 기능 추가 시 단위 테스트 작성 권장
- 브라우저 호환성 테스트 (Chrome, Firefox, Safari, Edge)
- 데이터베이스 연결 및 쿼리 테스트

## 📞 연락처

프로젝트 관련 문의나 제안사항이 있으시면 다음을 통해 연락해 주세요:

- GitHub Issues: 버그 리포트 및 기능 요청
- GitHub Discussions: 일반적인 질문 및 토론

⭐ Star를 눌러주시면 프로젝트 개발에 큰 도움이 됩니다!

---

**License**: MIT License - 자세한 내용은 [LICENSE](LICENSE) 파일을 참고하세요.
