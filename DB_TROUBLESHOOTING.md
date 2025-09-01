# 🔧 MediFlow 데이터베이스 연결 문제 해결 가이드

## 📋 문제 상황
MediFlow 시스템에서 데이터베이스와의 연동이 되지 않는 문제가 발생하고 있습니다.

## 🔍 문제 원인 분석

### 1. **네트워크 연결성 문제**
- **외부 IP 주소**: `1.220.247.78:1522`
- **가능한 원인**:
  - 방화벽 설정으로 인한 포트 차단
  - 네트워크 정책 제한
  - 데이터베이스 서버 상태 불확실

### 2. **JDBC 드라이버 문제**
- **드라이버**: `ojdbc8-21.9.0.0.jar`
- **가능한 원인**:
  - 클래스패스에 드라이버가 포함되지 않음
  - 드라이버 버전 호환성 문제
  - Tomcat에서 드라이버를 찾을 수 없음

### 3. **Tomcat 설정 문제**
- **JNDI 데이터소스 설정 부족**
- **연결 풀 관리 부재**
- **리소스 참조만 있고 실제 설정 없음**

### 4. **데이터베이스 인증 문제**
- **사용자명**: `project2_2504_team1`
- **비밀번호**: `1234`
- **가능한 원인**:
  - 계정 잠금 상태
  - 권한 부족
  - 서비스명 오류 (ORCL)

## 🚀 해결 방안

### 1단계: 즉시 진단 실행
```bash
# 브라우저에서 다음 URL 접속
http://localhost:8080/MediFlow/db-connection-test.jsp
```

### 2단계: 네트워크 연결성 확인
```bash
# Windows PowerShell에서 실행
Test-NetConnection -ComputerName 1.220.247.78 -Port 1522

# 또는 telnet 사용
telnet 1.220.247.78 1522
```

### 3단계: 데이터베이스 서버 상태 확인
- 데이터베이스 서버가 실행 중인지 확인
- ORCL 서비스가 활성화되어 있는지 확인
- 리스너(Listener) 상태 확인

### 4단계: 방화벽 설정 확인
- Windows 방화벽에서 1522 포트 허용
- 기업 네트워크 정책 확인
- VPN 연결 필요 여부 확인

## 🔧 설정 파일 수정 사항

### 1. Tomcat Context 설정 (`context.xml`)
```xml
<Resource name="jdbc/mediflow" 
          auth="Container" 
          type="jakarta.sql.DataSource"
          maxTotal="20" 
          maxIdle="10" 
          maxWaitMillis="10000"
          username="project2_2504_team1" 
          password="1234" 
          driverClassName="oracle.jdbc.driver.OracleDriver"
          url="jdbc:oracle:thin:@1.220.247.78:1522:ORCL"
          validationQuery="SELECT 1 FROM DUAL"
          testOnBorrow="true"
          testWhileIdle="true" />
```

### 2. DBUtil 클래스 개선
- JNDI 데이터소스 우선 사용
- 실패 시 직접 연결 시도
- 연결 상태 모니터링 추가

## 📊 진단 도구

### 1. 상세 진단 페이지
- **URL**: `/db-connection-test.jsp`
- **기능**:
  - 네트워크 연결성 테스트
  - JDBC 드라이버 상태 확인
  - 데이터베이스 연결 시도
  - 에러 코드별 상세 분석

### 2. 기본 테스트 페이지
- **URL**: `/db-test.jsp`
- **기능**:
  - 드라이버 테스트
  - 연결 테스트
  - 테이블 존재 여부 확인
  - 기본 쿼리 실행

## 🚨 일반적인 에러 코드 및 해결책

### ORA-12541: TNS:no listener
- **원인**: 데이터베이스 리스너가 실행되지 않음
- **해결**: 데이터베이스 서버에서 리스너 시작

### ORA-12505: TNS:listener does not currently know of SID
- **원인**: ORCL SID/서비스명을 찾을 수 없음
- **해결**: 데이터베이스 서비스명 확인 및 수정

### ORA-01017: invalid username/password
- **원인**: 사용자명/비밀번호 오류
- **해결**: 계정 정보 확인, 계정 잠금 해제

### ORA-12514: TNS:listener does not currently know of service
- **원인**: 서비스명이 리스너에 등록되지 않음
- **해결**: 데이터베이스 서비스 등록 확인

## 🔄 대안 연결 방법

### 1. 로컬 데이터베이스 사용
```java
// 로컬 Oracle 설치 시
private static final String JDBC_URL = "jdbc:oracle:thin:@localhost:1521:XE";
private static final String USERNAME = "system";
private static final String PASSWORD = "your_password";
```

### 2. 다른 포트 사용
```java
// 기본 Oracle 포트 사용
private static final String JDBC_URL = "jdbc:oracle:thin:@1.220.247.78:1521:ORCL";
```

### 3. 서비스명 대신 SID 사용
```java
// SID 사용
private static final String JDBC_URL = "jdbc:oracle:thin:@1.220.247.78:1522:ORCL";
```

## 📞 추가 지원

### 1. 로그 확인
- Tomcat 로그: `logs/catalina.out`
- 애플리케이션 로그: 콘솔 출력

### 2. 데이터베이스 관리자 문의
- 네트워크 접근 권한 확인
- 계정 상태 및 권한 확인
- 서비스명 및 포트 확인

### 3. 시스템 관리자 문의
- 방화벽 설정 확인
- 네트워크 정책 확인
- VPN 연결 필요 여부

## ✅ 체크리스트

- [ ] 네트워크 연결성 테스트 실행
- [ ] JDBC 드라이버 상태 확인
- [ ] 데이터베이스 서버 상태 확인
- [ ] 방화벽 설정 확인
- [ ] Tomcat Context 설정 확인
- [ ] 데이터베이스 계정 상태 확인
- [ ] 서비스명/포트 번호 확인

## 🎯 예상 결과

문제 해결 후 다음과 같은 결과를 기대할 수 있습니다:
- ✅ 데이터베이스 연결 성공
- ✅ JNDI 데이터소스 정상 작동
- ✅ 연결 풀을 통한 효율적인 연결 관리
- ✅ 안정적인 데이터베이스 연동

---

**마지막 업데이트**: 2024년 12월
**작성자**: MediFlow 개발팀
**버전**: 1.0
