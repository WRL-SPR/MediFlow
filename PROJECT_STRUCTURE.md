# MediFlow - 의료 업무 흐름 관리 시스템

## 📁 프로젝트 구조

```
MediFlow/
├── src/
│   └── main/
│       ├── java/
│       │   └── com/
│       │       └── mediflow/
│       │           ├── controller/          # 서블릿 컨트롤러
│       │           │   ├── auth/           # 인증 관련
│       │           │   ├── dashboard/      # 대시보드
│       │           │   ├── hr/             # 직원관리
│       │           │   ├── inventory/      # 물품관리
│       │           │   ├── order/          # 주문관리
│       │           │   ├── supplier/       # 공급업체관리
│       │           │   └── ReportsServlet.java
│       │           ├── dao/                # 데이터 액세스 객체
│       │           ├── filter/             # 필터
│       │           ├── model/              # 엔티티 모델
│       │           └── util/               # 유틸리티
│       └── webapp/
│           ├── css/                        # 스타일시트
│           ├── js/                         # 자바스크립트
│           ├── jsp/                        # JSP 페이지
│           │   ├── auth/                   # 인증 페이지
│           │   ├── common/                 # 공통 컴포넌트
│           │   ├── dashboard/              # 대시보드
│           │   ├── hr/                     # 직원관리
│           │   ├── inventory/              # 물품관리
│           │   ├── order/                  # 주문관리
│           │   ├── reports/                # 리포트
│           │   └── supplier/               # 공급업체
│           ├── WEB-INF/
│           │   ├── lib/                    # 라이브러리
│           │   └── web.xml                 # 웹 설정
│           └── index.jsp                   # 메인 페이지
├── docs/                                   # 데이터베이스 스키마
├── build/                                  # 컴파일된 클래스
└── README.md                               # 프로젝트 설명
```

## 🚀 구현된 기능

### 1. **물품관리 (재고관리)**
- **URL**: `/inventory`
- **기능**:
  - 물품 목록 조회 (`/inventory?action=list`)
  - 재고 부족 확인 (`/inventory?action=low`)
  - 새 물품 등록 (`/inventory?action=add`)
  - 재고 통계 및 모니터링

### 2. **주문관리**
- **URL**: `/order`
- **기능**:
  - 주문 목록 조회 (`/order?action=list`)
  - 승인 대기 주문 (`/order?action=pending`)
  - 새 주문 생성 (`/order?action=create`)
  - 주문 승인/거절 처리

### 3. **직원관리 (HR)**
- **URL**: `/hr`
- **기능**:
  - 직원 목록 조회 (`/hr?action=list`)
  - 직원 등록 (`/hr?action=add`)
  - 급여 관리 (`/hr?action=payroll`)
  - 부서 및 직급 관리

### 4. **공급업체 관리**
- **URL**: `/supplier`
- **기능**:
  - 공급업체 목록 (`/supplier?action=list`)
  - 공급업체 등록/편집 (`/supplier?action=form`)
  - 공급업체 상세 정보 (`/supplier?action=view`)
  - 신용등급 및 거래 조건 관리

### 5. **대시보드**
- **URL**: `/dashboard`
- **기능**:
  - 시스템 현황 요약
  - 빠른 액세스 링크
  - 통계 차트 및 그래프
  - 알림 및 공지사항

### 6. **리포트**
- **URL**: `/reports`
- **기능**:
  - 재고 현황 리포트
  - 주문 통계
  - 직원 성과 분석
  - 수익성 분석

## 🔧 기술 스택

- **Backend**: Java 21, Jakarta EE 10, Servlet 6.0
- **Frontend**: JSP, Bootstrap 5, Font Awesome
- **Database**: Oracle Database
- **Server**: Apache Tomcat 10.1
- **Build Tool**: Maven (프로젝트 설정)

## 📋 URL 매핑

### 서블릿 매핑 (`web.xml`)
```xml
<!-- 물품관리 -->
<servlet-mapping>
    <servlet-name>InventoryServlet</servlet-name>
    <url-pattern>/inventory</url-pattern>
    <url-pattern>/inventory/*</url-pattern>
</servlet-mapping>

<!-- 주문관리 -->
<servlet-mapping>
    <servlet-name>OrderServlet</servlet-name>
    <url-pattern>/order</url-pattern>
    <url-pattern>/order/*</url-pattern>
</servlet-mapping>

<!-- 직원관리 -->
<servlet-mapping>
    <servlet-name>EmployeeServlet</servlet-name>
    <url-pattern>/hr</url-pattern>
    <url-pattern>/hr/*</url-pattern>
</servlet-mapping>

<!-- 공급업체 -->
<servlet-mapping>
    <servlet-name>SupplierServlet</servlet-name>
    <url-pattern>/supplier</url-pattern>
    <url-pattern>/supplier/*</url-pattern>
</servlet-mapping>
```

## 🎯 주요 특징

### 1. **반응형 디자인**
- Bootstrap 5 기반 모던 UI
- 1280x1024 모니터 최적화
- 모바일 친화적 레이아웃

### 2. **보안**
- 세션 기반 인증
- 권한별 접근 제어
- SQL 인젝션 방지

### 3. **사용자 경험**
- 직관적인 네비게이션
- 빠른 검색 및 필터링
- 실시간 데이터 업데이트

### 4. **확장성**
- 모듈화된 아키텍처
- DAO 패턴 적용
- 유지보수 용이성

## 🚀 실행 방법

1. **프로젝트 빌드**
   ```bash
   mvn clean compile
   ```

2. **Tomcat 서버 실행**
   - Tomcat 10.1 이상 필요
   - Java 21 이상 필요

3. **데이터베이스 설정**
   - Oracle Database 연결
   - `docs/Mediflow_DB-final.sql` 실행

4. **웹 애플리케이션 접속**
   ```
   http://localhost:8080/MediFlow/
   ```

## 📝 개발 노트

- 모든 "개발중" 메시지 제거 완료
- 실제 작동하는 CRUD 기능 구현
- 1280x1024 모니터 최적화 완료
- 중복/불필요한 파일 정리 완료
- 프로젝트 구조 최적화 완료

## 🔮 향후 계획

- [ ] 사용자 권한 관리 강화
- [ ] API 엔드포인트 추가
- [ ] 실시간 알림 시스템
- [ ] 모바일 앱 연동
- [ ] 클라우드 배포 지원
