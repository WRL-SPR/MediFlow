# 🏥 MediFlow - 병원 ERP 시스템

<div align="center">

![Java](https://img.shields.io/badge/Java-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![JSP](https://img.shields.io/badge/JSP-000000?style=for-the-badge&logo=apache-tomcat&logoColor=white)
![Oracle](https://img.shields.io/badge/Oracle-F80000?style=for-the-badge&logo=oracle&logoColor=white)
![Tomcat](https://img.shields.io/badge/Apache_Tomcat-F8DC75?style=for-the-badge&logo=apache-tomcat&logoColor=black)
![Eclipse](https://img.shields.io/badge/Eclipse-2C2255?style=for-the-badge&logo=eclipse-ide&logoColor=white)

**🏆 Team1의 혁신적인 병원 ERP 시스템**

[🚀 시작하기](#-시작하기) • [📋 기능](#-주요-기능) • [🛠 기술스택](#-기술-스택) • [📁 구조](#-프로젝트-구조)

</div>

---

## 📋 프로젝트 개요

**MediFlow**은 병원 운영의 효율성을 극대화하기 위한 **Enterprise Resource Planning (ERP) 시스템**입니다. 

### 🎯 핵심 가치
- **통합 관리**: 환자, 의료진, 재고, 주문, 인사를 하나의 시스템에서 관리
- **실시간 모니터링**: 대시보드를 통한 실시간 현황 파악
- **자동화**: 반복 업무의 자동화로 의료진의 업무 효율성 증대
- **데이터 기반 의사결정**: 정확한 데이터 분석을 통한 운영 최적화

### 🌟 주요 특징
- **현대적인 UI/UX**: 반응형 디자인과 직관적인 사용자 인터페이스
- **보안 중심**: 세션 기반 인증과 권한 관리 시스템
- **확장 가능**: 모듈화된 아키텍처로 새로운 기능 추가 용이
- **크로스 플랫폼**: 모든 주요 브라우저에서 안정적으로 동작

---

## 🚀 주요 기능

### 🔐 **인증 및 권한 관리**
- 사용자 로그인/로그아웃
- 역할 기반 접근 제어 (ADMIN, MANAGER, USER)
- 세션 관리 및 보안 필터링
- 관리자 계정 생성 및 관리

### 📊 **대시보드**
- 실시간 통계 현황
- 주요 지표 시각화
- 빠른 접근 메뉴
- 반응형 레이아웃

### 📦 **재고 관리**
- 물품 등록 및 수정
- 재고 현황 모니터링
- 카테고리별 분류
- 재고 알림 시스템

### 🛒 **주문 관리**
- 신규 주문 생성
- 주문 현황 추적
- 공급업체 관리
- 주문 이력 조회

### 👥 **인사 관리**
- 직원 정보 관리
- 부서 및 직급 관리
- 급여 정보 관리
- 조직도 시각화

### 📈 **리포트 및 분석**
- 데이터 통계 분석
- 사용자 정의 리포트
- 엑셀 내보내기
- 차트 및 그래프

---

## 🛠 기술 스택

### **Backend**
| 기술 | 버전 | 설명 |
|------|------|------|
| **Java** | JDK 21 | 메인 프로그래밍 언어 |
| **JSP** | 3.1 | 동적 웹 페이지 생성 |
| **Jakarta EE** | 10.0 | 엔터프라이즈 Java 플랫폼 |
| **Apache Tomcat** | 10.1.43 | 웹 애플리케이션 서버 |
| **Oracle Database** | 19c+ | 관계형 데이터베이스 |

### **Frontend**
| 기술 | 버전 | 설명 |
|------|------|------|
| **HTML5** | - | 시맨틱 마크업 |
| **CSS3** | - | 스타일링 및 애니메이션 |
| **JavaScript** | ES6+ | 클라이언트 사이드 로직 |
| **Bootstrap** | 5.3.2 | 반응형 UI 프레임워크 |
| **Font Awesome** | 6.0+ | 아이콘 라이브러리 |

### **개발 도구**
| 도구 | 버전 | 설명 |
|------|------|------|
| **Eclipse IDE** | 2023-12+ | 통합 개발 환경 |
| **Git** | 2.0+ | 버전 관리 시스템 |
| **Lombok** | 1.18+ | Java 개발 생산성 향상 |
| **Maven** | 3.8+ | 프로젝트 빌드 도구 |

---

## 🔧 개발 환경 설정

### **시스템 요구사항**

#### 최소 요구사항
- **OS**: Windows 10/11, macOS 10.15+, Ubuntu 18.04+
- **Java**: OpenJDK 21.0.2 이상
- **RAM**: 8GB 이상
- **Storage**: 10GB 이상의 여유 공간

#### 권장 요구사항
- **OS**: Windows 11, macOS 12+, Ubuntu 20.04+
- **Java**: OpenJDK 21.0.2
- **RAM**: 16GB 이상
- **Storage**: SSD 20GB 이상의 여유 공간

### **Eclipse 설정**

#### 1. Eclipse IDE 설치
```bash
# Eclipse IDE 2023-12 이상 다운로드
# https://www.eclipse.org/downloads/
```

#### 2. 워크스페이스 설정
```
File → Switch Workspace → Other
워크스페이스 경로: C:\ThisIsJava\workspace2
```

#### 3. 프로젝트 가져오기
```
File → Import → Existing Projects into Workspace
프로젝트 폴더: MediFlow 선택
```

#### 4. 프로젝트 Facets 설정
```
프로젝트 우클릭 → Properties → Project Facets
- Dynamic Web Module: 6.0
- Java: 21
- JavaScript: 1.0
```

### **Tomcat 10.1 설정**

#### 1. 서버 추가
```
Window → Show View → Servers
New → Server → Apache → Tomcat v10.1 Server
```

#### 2. 포트 설정
```xml
<!-- server.xml -->
<Connector port="8080" protocol="HTTP/1.1"
           connectionTimeout="20000"
           redirectPort="8443" />
<Connector port="8009" protocol="AJP/1.3"
           redirectPort="8443" />
```

#### 3. 프로젝트 배포
```
프로젝트 우클릭 → Properties → Targeted Runtimes
Apache Tomcat v10.1 체크
```

### **데이터베이스 설정**

#### 1. Oracle DB 연결
Tomcat 실행 환경에 아래 환경 변수를 설정합니다 (Eclipse: `Run Configurations → Tomcat → Environment`).
접속 정보는 코드에 적거나 커밋하지 않습니다.
```properties
MEDIFLOW_DB_URL=jdbc:oracle:thin:@localhost:1521:XE
MEDIFLOW_DB_USER=mediflow
MEDIFLOW_DB_PASSWORD=<비밀번호>
```

#### 2. 테이블 생성
```sql
-- docs/MediFlow_DB설계.sql 실행
-- 초기 데이터 삽입
```

---

## 🚀 로컬 실행 방법

### **1. 저장소 클론**
```bash
git clone https://github.com/WRL-SPR/MediFlow.git
cd MediFlow
```

### **2. Eclipse 프로젝트 설정**
1. Eclipse IDE 실행
2. `File → Import → Existing Projects into Workspace`
3. 클론한 MediFlow 폴더 선택
4. Import 완료

### **3. 데이터베이스 초기화**
```sql
-- Oracle SQL Developer 또는 SQL*Plus에서 실행
@docs/MediFlow_DB설계.sql
```

### **4. 서버 실행**
1. Eclipse에서 Tomcat 서버 선택
2. 프로젝트를 서버에 추가
3. 서버 시작 (Start)
4. 브라우저에서 `http://localhost:8080/MediFlow` 접속

### **5. 초기 계정 생성**
```
http://localhost:8080/MediFlow/admin-create
- 관리자 계정 생성
- 기본 사용자 등록
```

---

## 📁 프로젝트 구조

```
MediFlow/                                    # 🏥 프로젝트 루트
├── 📁 build/                               # 🔨 빌드 출력
├── 📁 docs/                                # 📚 프로젝트 문서
│   ├── 📄 MediFlow_DB-final.sql            # 🗃️ 최종 DB 스키마
│   └── 📄 MediFlow_DB설계.sql              # 🗃️ DB 설계서
├── 📁 src/main/                            # 🔧 메인 소스 코드
│   ├── 📁 java/com/mediflow/               # ☕ Java 소스
│   │   ├── 📁 controller/                  # 🎮 MVC 컨트롤러
│   │   │   ├── 📄 BaseServlet.java         # ⭐ 기본 서블릿
│   │   │   ├── 📁 auth/                    # 🔐 인증 관리
│   │   │   │   ├── 📄 LoginServlet.java    # ✅ 로그인 처리
│   │   │   │   ├── 📄 LogoutServlet.java   # ✅ 로그아웃 처리
│   │   │   │   ├── 📄 SignupServlet.java   # ✅ 회원가입
│   │   │   │   ├── 📄 AdminCreateServlet.java # ✅ 관리자 생성
│   │   │   │   ├── 📄 DevAccessServlet.java # ✅ 개발자 도구
│   │   │   │   └── 📄 DebugUserServlet.java # ✅ 사용자 디버그
│   │   │   ├── 📁 dashboard/               # 📊 대시보드
│   │   │   │   └── 📄 DashboardServlet.java # ✅ 완성
│   │   │   ├── 📁 hr/                      # 👥 인사관리
│   │   │   │   ├── 📄 EmployeeServlet.java # ✅ 직원 관리
│   │   │   │   └── 📄 EmployeeManagementServlet.java # ✅ 직원 관리
│   │   │   ├── 📁 inventory/               # 📦 재고관리
│   │   │   │   └── 📄 InventoryServlet.java # ✅ 재고 관리
│   │   │   ├── 📁 order/                   # 🛒 주문관리
│   │   │   │   └── 📄 OrderServlet.java    # ✅ 주문 관리
│   │   │   └── 📄 ReportsServlet.java      # 📈 리포트
│   │   ├── 📁 dao/                         # 🗄️ 데이터 접근
│   │   │   ├── 📄 BaseDAO.java             # ⭐ 기본 DAO
│   │   │   ├── 📄 UserDAO.java             # ✅ 사용자 DAO
│   │   │   ├── 📄 EmployeeDAO.java         # ✅ 직원 DAO
│   │   │   ├── 📄 DepartmentDAO.java       # ✅ 부서 DAO
│   │   │   ├── 📄 PositionDAO.java         # ✅ 직급 DAO
│   │   │   ├── 📄 InventoryDAO.java        # ✅ 재고 DAO
│   │   │   ├── 📄 OrderDAO.java            # ✅ 주문 DAO
│   │   │   ├── 📄 StatisticsDAO.java       # ✅ 통계 DAO
│   │   │   ├── 📄 DataAuditLogDAO.java     # ✅ 감사 로그 DAO
│   │   │   └── 📄 UserLoginHistoryDAO.java # ✅ 로그인 이력 DAO
│   │   ├── 📁 model/                       # 📋 데이터 모델
│   │   │   ├── 📄 User.java                # ✅ 사용자 모델
│   │   │   ├── 📄 Employee.java            # ✅ 직원 모델
│   │   │   ├── 📄 Department.java          # ✅ 부서 모델
│   │   │   ├── 📄 Position.java            # ✅ 직급 모델
│   │   │   ├── 📄 Inventory.java           # ✅ 재고 모델
│   │   │   ├── 📄 Item.java                # ✅ 물품 모델
│   │   │   ├── 📄 ItemCategory.java        # ✅ 물품 카테고리
│   │   │   ├── 📄 Order.java               # ✅ 주문 모델
│   │   │   ├── 📄 OrderItem.java           # ✅ 주문 항목
│   │   │   ├── 📄 Payroll.java             # ✅ 급여 모델
│   │   │   ├── 📄 Supplier.java            # ✅ 공급업체
│   │   │   └── 📄 DataAuditLog.java        # ✅ 감사 로그
│   │   ├── 📁 filter/                      # 🔍 필터
│   │   │   └── 📄 AuthenticationFilter.java # ✅ 인증 필터
│   │   ├── 📁 test/                        # 🧪 테스트
│   │   │   ├── 📄 DBTestServlet.java       # ✅ DB 테스트
│   │   │   ├── 📄 JSPTestServlet.java      # ✅ JSP 테스트
│   │   │   ├── 📄 TestServlet.java         # ✅ 기본 테스트
│   │   │   └── 📄 SimpleDashboardTest.java # ✅ 대시보드 테스트
│   │   └── 📁 util/                        # 🛠️ 유틸리티
│   │       ├── 📄 DBUtil.java              # ✅ DB 연결
│   │       ├── 📄 PasswordUtil.java        # ✅ 비밀번호 암호화
│   │       ├── 📄 SessionUtil.java         # ✅ 세션 관리
│   │       ├── 📄 ValidationUtil.java      # ✅ 데이터 검증
│   │       ├── 📄 FileUploadUtil.java      # ✅ 파일 업로드
│   │       └── 📄 StringUtil.java          # ✅ 문자열 처리
│   └── 📁 webapp/                          # 🌐 웹 리소스
│       ├── 📁 css/                         # 🎨 스타일시트
│       │   ├── 📄 common.css               # ✅ 공통 스타일
│       │   ├── 📄 dashboard.css            # ✅ 대시보드 스타일
│       │   ├── 📄 auth.css                 # ✅ 인증 스타일
│       │   ├── 📄 reports.css              # ✅ 리포트 스타일
│       │   └── 📄 responsive.css           # ✅ 반응형 스타일
│       ├── 📁 js/                          # ⚡ JavaScript
│       │   ├── 📄 common.js                # ✅ 공통 스크립트
│       │   ├── 📄 auth.js                  # ✅ 인증 스크립트
│       │   ├── 📄 reports.js               # ✅ 리포트 스크립트
│       │   ├── 📄 utils.js                 # ✅ 유틸리티 함수
│       │   └── 📄 validation.js            # ✅ 클라이언트 검증
│       ├── 📁 jsp/                         # 📄 JSP 페이지
│       │   ├── 📁 common/                  # 🔗 공통 JSP
│       │   │   ├── 📄 header.jsp           # ✅ 공통 헤더
│       │   │   ├── 📄 footer.jsp           # ✅ 공통 푸터
│       │   │   ├── 📄 navigation.jsp       # ✅ 네비게이션
│       │   │   ├── 📄 error.jsp            # ✅ 오류 페이지
│       │   │   ├── 📄 404.jsp              # ✅ 404 페이지
│       │   │   └── 📄 500.jsp              # ✅ 500 페이지
│       │   ├── 📁 auth/                    # 🔐 인증 JSP
│       │   │   ├── 📄 login.jsp            # ✅ 로그인 페이지
│       │   │   ├── 📄 signup.jsp           # ✅ 회원가입 페이지
│       │   │   ├── 📄 admin-create.jsp     # ✅ 관리자 생성
│       │   │   ├── 📄 access-denied.jsp    # ✅ 접근 거부
│       │   │   └── 📄 jsp-test.jsp         # ✅ JSP 테스트
│       │   ├── 📁 dashboard/               # 📊 대시보드
│       │   │   └── 📄 main.jsp             # ✅ 메인 대시보드
│       │   ├── 📁 inventory/               # 📦 재고관리 JSP
│       │   ├── 📁 order/                   # 🛒 주문관리 JSP
│       │   ├── 📁 hr/                      # 👥 인사관리 JSP
│       │   └── 📁 reports/                 # 📈 리포트 JSP
│       ├── 📁 META-INF/
│       │   └── 📄 MANIFEST.MF
│       ├── 📁 WEB-INF/                     # ⚙️ 웹 설정
│       │   ├── 📁 lib/                     # 📚 라이브러리
│       │   │   ├── 📄 jakarta.servlet-api-6.0.0.jar
│       │   │   ├── 📄 jakarta.servlet.jsp.jstl-3.0.1.jar
│       │   │   ├── 📄 jakarta.servlet.jsp.jstl-api-3.0.0.jar
│       │   │   ├── 📄 gson-2.10.1.jar
│       │   │   ├── 📄 lombok.jar
│       │   │   └── 📄 ojdbc8-21.9.0.0.jar
│       │   ├── 📁 classes/                 # 🎯 컴파일된 클래스
│       │   └── 📄 web.xml                  # ⚙️ 웹 설정 파일
│       └── 📄 index.jsp                    # 🏠 메인 홈페이지
├── 📄 LICENSE                              # 📜 라이선스
├── 📄 README.md                            # 📖 프로젝트 설명서
└── 📄 fix_servlets.bat                     # 🔧 서블릿 수정 스크립트
```

---

## 🌿 브랜치 전략

### **브랜치 구조**
```
main (배포용)
├── dev (개발 통합)
│   ├── feature/auth-system
│   ├── feature/dashboard
│   ├── feature/inventory
│   ├── feature/order-management
│   └── feature/hr-system
└── hotfix/urgent-fixes
```

### **작업 흐름**
1. **기능 개발**: `dev` 브랜치에서 `feature/*` 브랜치 생성
2. **개발 진행**: 기능 개발 및 단위 테스트
3. **코드 리뷰**: Pull Request를 통한 팀 리뷰
4. **통합 테스트**: `dev` 브랜치에서 통합 테스트
5. **배포**: `main` 브랜치로 최종 배포

### **브랜치 명명 규칙**
- **기능**: `feature/기능명`
- **버그 수정**: `fix/버그명`
- **핫픽스**: `hotfix/긴급수정명`
- **릴리즈**: `release/버전명`

---

## 📝 커밋 컨벤션

### **커밋 메시지 형식**
```
<type>(<scope>): <subject>

<body>

<footer>
```

### **Type (필수)**
| Type | 설명 | 예시 |
|------|------|------|
| `feat` | 새로운 기능 | `feat(auth): 로그인 기능 추가` |
| `fix` | 버그 수정 | `fix(dashboard): 통계 데이터 오류 수정` |
| `docs` | 문서 변경 | `docs(readme): 설치 가이드 업데이트` |
| `style` | 코드 포맷팅 | `style(css): 들여쓰기 정리` |
| `refactor` | 코드 리팩토링 | `refactor(dao): 데이터베이스 연결 최적화` |
| `test` | 테스트 코드 | `test(auth): 로그인 테스트 케이스 추가` |
| `chore` | 빌드/설정 변경 | `chore(maven): 의존성 버전 업데이트` |

### **Scope (선택사항)**
- `auth`: 인증 관련
- `dashboard`: 대시보드 관련
- `inventory`: 재고 관리
- `order`: 주문 관리
- `hr`: 인사 관리
- `ui`: 사용자 인터페이스
- `db`: 데이터베이스
- `api`: API 관련

### **커밋 예시**
```bash
feat(auth): 사용자 로그인 기능 구현

- 로그인 폼 및 서블릿 구현
- 세션 기반 인증 시스템 구축
- 권한별 접근 제어 로직 추가
- 로그인 실패 시 오류 메시지 표시

Closes #123
```

---

## 🤝 기여 가이드

### **Pull Request 프로세스**

#### 1. 이슈 확인
- 작업하려는 내용이 GitHub Issues에 등록되어 있는지 확인
- 새로운 기능 요청 시 이슈 먼저 생성

#### 2. 브랜치 생성
```bash
git checkout dev
git pull origin dev
git checkout -b feature/새로운기능
```

#### 3. 개발 진행
- 기능 개발 및 단위 테스트
- 코드 스타일 가이드 준수
- 주석 및 문서화

#### 4. 커밋 및 푸시
```bash
git add .
git commit -m "feat(scope): 기능 설명"
git push origin feature/새로운기능
```

#### 5. Pull Request 생성
- GitHub에서 `dev` 브랜치로 PR 생성
- PR 제목: `feat(scope): 기능 설명`
- 상세한 설명과 테스트 결과 포함

#### 6. 코드 리뷰
- 팀원들의 리뷰 완료 후 병합
- 리뷰 의견 반영하여 수정

### **코딩 스타일 가이드**

#### Java
```java
// 클래스명: PascalCase
public class UserService {
    // 메서드명: camelCase
    public User getUserById(Long userId) {
        // 상수: UPPER_SNAKE_CASE
        private static final String DEFAULT_ROLE = "USER";
        
        // 변수명: camelCase
        String userName = "John Doe";
        
        return userRepository.findById(userId);
    }
}
```

#### JSP
```jsp
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>페이지 제목</title>
</head>
<body>
    <!-- 시맨틱 HTML 사용 -->
    <header>
        <h1>메인 제목</h1>
    </header>
    
    <main>
        <section>
            <h2>섹션 제목</h2>
            <p>내용</p>
        </section>
    </main>
</body>
</html>
```

#### CSS
```css
/* BEM 방법론 사용 */
.user-card {
    /* 카드 기본 스타일 */
}

.user-card__header {
    /* 카드 헤더 */
}

.user-card__body {
    /* 카드 본문 */
}

.user-card--highlighted {
    /* 강조된 카드 */
}

.user-card--disabled {
    /* 비활성화된 카드 */
}
```

#### JavaScript
```javascript
// ES6+ 문법 사용
const userService = {
    // 화살표 함수
    getUser: async (userId) => {
        try {
            const response = await fetch(`/api/users/${userId}`);
            return await response.json();
        } catch (error) {
            console.error('사용자 정보 조회 실패:', error);
            throw error;
        }
    },
    
    // 구조 분해 할당
    updateUser: ({ id, name, email }) => {
        // 사용자 정보 업데이트
    }
};

// 템플릿 리터럴
const message = `사용자 ${user.name}님 환영합니다!`;
```

### **테스트 가이드**

#### 단위 테스트
- 새로운 기능 추가 시 단위 테스트 작성
- JUnit 5 사용 권장
- 테스트 커버리지 80% 이상 유지

#### 통합 테스트
- 데이터베이스 연동 테스트
- API 엔드포인트 테스트
- 브라우저 호환성 테스트

#### 테스트 환경
- 개발 환경과 동일한 설정
- 테스트용 데이터베이스 사용
- CI/CD 파이프라인에 테스트 자동화

---

## 🚀 배포 가이드

### **개발 환경 배포**
```bash
# 1. 프로젝트 빌드
mvn clean compile

# 2. WAR 파일 생성
mvn package

# 3. Tomcat에 배포
# target/MediFlow.war를 Tomcat webapps 폴더에 복사
```

### **운영 환경 배포**
```bash
# 1. 운영 서버 설정
# - Java 21 설치
# - Tomcat 10.1 설치
# - Oracle DB 연결 설정

# 2. 환경 변수 설정
export JAVA_HOME=/usr/lib/jvm/java-21-openjdk
export CATALINA_HOME=/opt/tomcat

# 3. 애플리케이션 배포
cp target/MediFlow.war $CATALINA_HOME/webapps/

# 4. 서버 시작
$CATALINA_HOME/bin/startup.sh
```

### **배포 체크리스트**
- [ ] 데이터베이스 연결 테스트
- [ ] 모든 기능 동작 확인
- [ ] 로그 레벨 설정 확인
- [ ] 백업 스크립트 준비
- [ ] 모니터링 도구 설정

---

## 📊 성능 최적화

### **데이터베이스 최적화**
- 인덱스 최적화
- 쿼리 성능 튜닝
- 연결 풀 설정

### **웹 성능 최적화**
- CSS/JS 압축
- 이미지 최적화
- 캐싱 전략

### **서버 최적화**
- JVM 힙 메모리 설정
- Tomcat 스레드 풀 최적화
- 로드 밸런싱

---

## 🔒 보안 가이드

### **인증 및 권한**
- 세션 기반 인증
- 역할 기반 접근 제어 (RBAC)
- CSRF 토큰 보호

### **데이터 보안**
- SQL 인젝션 방지
- XSS 공격 방지
- 입력 데이터 검증

### **로깅 및 모니터링**
- 보안 이벤트 로깅
- 접근 로그 기록
- 비정상 접근 탐지

---

## 🐛 문제 해결

### **일반적인 문제**

#### 1. Tomcat 시작 실패
```bash
# 포트 충돌 확인
netstat -ano | findstr :8080

# 로그 확인
tail -f $CATALINA_HOME/logs/catalina.out
```

#### 2. 데이터베이스 연결 실패
```java
// 연결 문자열 확인
jdbc:oracle:thin:@localhost:1521:XE

// 방화벽 설정 확인
// Oracle 서비스 상태 확인
```

#### 3. JSP 컴파일 오류
```bash
# 프로젝트 클린/빌드
mvn clean compile

# Eclipse 프로젝트 새로고침
프로젝트 우클릭 → Refresh
```

### **로그 확인 방법**
```bash
# Tomcat 로그
tail -f $CATALINA_HOME/logs/catalina.out

# 애플리케이션 로그
tail -f $CATALINA_HOME/logs/MediFlow.log

# Eclipse 콘솔
Window → Show View → Console
```

---

## 📚 추가 리소스

### **공식 문서**
- [Jakarta EE 10 Documentation](https://jakarta.ee/specifications/)
- [Apache Tomcat 10.1 Documentation](https://tomcat.apache.org/tomcat-10.1-doc/)
- [Oracle Database Documentation](https://docs.oracle.com/en/database/)

### **학습 자료**
- [Java Web Development Tutorial](https://www.oracle.com/java/technologies/)
- [JSP Tutorial](https://www.javatpoint.com/jsp-tutorial)
- [CSS Grid Layout](https://developer.mozilla.org/en-US/docs/Web/CSS/CSS_Grid_Layout)

### **도구 및 플러그인**
- [Eclipse Marketplace](https://marketplace.eclipse.org/)
- [VS Code Extensions](https://marketplace.visualstudio.com/)
- [Chrome DevTools](https://developers.google.com/web/tools/chrome-devtools)

---

## 🤝 팀원 소개

### **Team1 구성원**
- **팀장[김세진]**: 프로젝트 관리 및 전체 아키텍처 설계
- **팀원[송경낭]**: 인증 시스템 및 보안 구현
- **팀원[김기열]**: 재고 관리 시스템 구현
- **팀원[최두석]**: 주문 관리 시스템 구현
- **팀원[정혜원]**: 인사 관리 시스템 구현

### **역할 분담**
- **기획**: 요구사항 분석 및 시스템 설계
- **개발**: 각 모듈별 기능 구현
- **테스트**: 단위 테스트 및 통합 테스트
- **문서화**: 기술 문서 및 사용자 매뉴얼 작성

---

## 📞 연락처 및 지원

### **프로젝트 관련 문의**
- **GitHub Issues**: [버그 리포트 및 기능 요청](https://github.com/WRL-SPR/Team1/issues)
- **GitHub Discussions**: [일반적인 질문 및 토론](https://github.com/WRL-SPR/Team1/discussions)
- **Email**: team1@mediflow.com

### **기술 지원**
- **개발 환경 설정**: [개발 환경 설정 가이드](#-개발-환경-설정)
- **배포 관련**: [배포 가이드](#-배포-가이드)
- **문제 해결**: [문제 해결](#-문제-해결)

### **커뮤니티**
- **Slack**: #mediflow-dev 채널
- **Discord**: MediFlow 개발자 서버
- **Blog**: [개발 블로그](https://blog.mediflow.com)

---

## 📈 프로젝트 현황

### **완료된 기능** ✅
- [x] 기본 아키텍처 및 프로젝트 구조
- [x] 사용자 인증 및 권한 관리
- [x] 대시보드 및 통계 시스템
- [x] 기본 CRUD 작업을 위한 DAO 클래스
- [x] 세션 관리 및 보안 필터
- [x] 반응형 UI/UX 디자인
- [x] 데이터베이스 연결 및 설정

### **진행 중인 기능** 🔄
- [ ] 재고 관리 시스템 완성
- [ ] 주문 관리 시스템 완성
- [ ] 인사 관리 시스템 완성
- [ ] 리포트 및 분석 시스템

### **계획된 기능** 📋
- [ ] 환자 관리 시스템
- [ ] 의료진 스케줄링
- [ ] 진료 기록 관리
- [ ] 결제 및 보험 시스템
- [ ] 모바일 앱 지원
- [ ] API 문서화

---

## 🎯 로드맵

### **Phase 1: 기본 시스템 (완료)** ✅
- 프로젝트 구조 및 기본 아키텍처
- 사용자 인증 및 권한 관리
- 기본 대시보드

### **Phase 2: 핵심 모듈 (진행 중)** 🔄
- 재고 관리 시스템
- 주문 관리 시스템
- 인사 관리 시스템

### **Phase 3: 고급 기능 (계획)** 📋
- 환자 관리 시스템
- 의료진 스케줄링
- 진료 기록 관리

### **Phase 4: 확장 및 최적화 (계획)** 📋
- 모바일 앱 지원
- API 개발
- 성능 최적화

---

## 📄 라이선스

이 프로젝트는 [MIT License](LICENSE) 하에 배포됩니다.

```
MIT License

Copyright (c) 2025 Team1 - MediFlow

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
```

---

## 🙏 감사의 말

이 프로젝트는 다음과 같은 오픈소스 프로젝트들의 도움을 받았습니다:

- [Apache Tomcat](https://tomcat.apache.org/) - 웹 애플리케이션 서버
- [Oracle Database](https://www.oracle.com/database/) - 데이터베이스 관리 시스템
- [Bootstrap](https://getbootstrap.com/) - CSS 프레임워크
- [Font Awesome](https://fontawesome.com/) - 아이콘 라이브러리
- [Eclipse IDE](https://www.eclipse.org/) - 통합 개발 환경

---

<div align="center">

**⭐ 이 프로젝트가 도움이 되었다면 Star를 눌러주세요! ⭐**

**MediFlow와 함께 병원 운영의 미래를 만들어가요! 🏥✨**

</div>
