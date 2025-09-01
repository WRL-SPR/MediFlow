<%@ page contentType="text/html; charset=UTF-8" %>
<%@ page import="java.sql.*" %>
<%@ page import="java.util.*" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow DB 연결 상세 테스트</title>
    <style>
        body { font-family: 'Segoe UI', sans-serif; margin: 20px; background: #f5f5f5; }
        .container { max-width: 1000px; margin: 0 auto; background: white; padding: 20px; border-radius: 8px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); }
        .test-section { margin: 20px 0; padding: 15px; border: 1px solid #ddd; border-radius: 5px; }
        .success { border-color: #28a745; background: #d4edda; }
        .error { border-color: #dc3545; background: #f8d7da; }
        .warning { border-color: #ffc107; background: #fff3cd; }
        .info { border-color: #17a2b8; background: #d1ecf1; }
        .code { background: #f8f9fa; padding: 10px; border-radius: 3px; font-family: monospace; margin: 10px 0; }
        .result { margin: 10px 0; padding: 10px; border-radius: 3px; }
        .network-test { background: #e9ecef; padding: 15px; border-radius: 5px; margin: 10px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>🔧 MediFlow DB 연결 상세 진단</h1>
        
        <div class="test-section info">
            <h3>📋 진단 항목</h3>
            <ul>
                <li>네트워크 연결성 테스트</li>
                <li>JDBC 드라이버 상태</li>
                <li>데이터베이스 연결 시도</li>
                <li>클래스패스 확인</li>
                <li>에러 상세 분석</li>
            </ul>
        </div>

        <%
        // 1. 네트워크 연결성 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>🌐 네트워크 연결성 테스트</h3>");
        
        String dbHost = "1.220.247.78";
        int dbPort = 1522;
        
        try {
            java.net.Socket socket = new java.net.Socket();
            socket.connect(new java.net.InetSocketAddress(dbHost, dbPort), 5000);
            socket.close();
            out.println("<div class='result success'>✅ 네트워크 연결 성공: " + dbHost + ":" + dbPort + "</div>");
        } catch (Exception e) {
            out.println("<div class='result error'>❌ 네트워크 연결 실패: " + dbHost + ":" + dbPort + "</div>");
            out.println("<div class='result warning'>에러: " + e.getMessage() + "</div>");
        }
        out.println("</div>");

        // 2. JDBC 드라이버 테스트
        out.println("<div class='test-section'>");
        out.println("<h3>🔌 JDBC 드라이버 테스트</h3>");
        
        try {
            Class.forName("oracle.jdbc.driver.OracleDriver");
            out.println("<div class='result success'>✅ Oracle JDBC 드라이버 로드 성공</div>");
            
            // 드라이버 정보 출력
            try {
                java.sql.Driver driver = new oracle.jdbc.driver.OracleDriver();
                out.println("<div class='result info'>드라이버 버전: " + driver.getMajorVersion() + "." + driver.getMinorVersion() + "</div>");
            } catch (Exception e) {
                out.println("<div class='result warning'>⚠️ 드라이버 인스턴스 생성 실패: " + e.getMessage() + "</div>");
            }
        } catch (ClassNotFoundException e) {
            out.println("<div class='result error'>❌ Oracle JDBC 드라이버 로드 실패</div>");
            out.println("<div class='result warning'>에러: " + e.getMessage() + "</div>");
            out.println("<div class='result info'>💡 해결방법: ojdbc8.jar이 WEB-INF/lib 폴더에 있는지 확인하세요.</div>");
        }
        out.println("</div>");

        // 3. 클래스패스 확인
        out.println("<div class='test-section'>");
        out.println("<h3>📁 클래스패스 확인</h3>");
        
        String classPath = System.getProperty("java.class.path");
        if (classPath.contains("ojdbc")) {
            out.println("<div class='result success'>✅ ojdbc 드라이버가 클래스패스에 포함됨</div>");
        } else {
            out.println("<div class='result warning'>⚠️ ojdbc 드라이버가 클래스패스에 포함되지 않음</div>");
        }
        
        // WEB-INF/lib 폴더 확인
        String webInfPath = application.getRealPath("/WEB-INF/lib");
        java.io.File libDir = new java.io.File(webInfPath);
        if (libDir.exists() && libDir.isDirectory()) {
            String[] files = libDir.list();
            boolean hasOjdbc = false;
            if (files != null) {
                for (String file : files) {
                    if (file.toLowerCase().contains("ojdbc")) {
                        hasOjdbc = true;
                        out.println("<div class='result success'>✅ 발견된 드라이버: " + file + "</div>");
                        break;
                    }
                }
            }
            if (!hasOjdbc) {
                out.println("<div class='result error'>❌ ojdbc 드라이버 파일을 찾을 수 없음</div>");
            }
        } else {
            out.println("<div class='result error'>❌ WEB-INF/lib 폴더를 찾을 수 없음</div>");
        }
        out.println("</div>");

        // 4. 데이터베이스 연결 시도
        out.println("<div class='test-section'>");
        out.println("<h3>🔗 데이터베이스 연결 시도</h3>");
        
        String jdbcUrl = "jdbc:oracle:thin:@1.220.247.78:1522:ORCL";
        String username = "project2_2504_team1";
        String password = "1234";
        
        out.println("<div class='result info'>연결 시도 중...</div>");
        out.println("<div class='code'>URL: " + jdbcUrl + "<br>사용자: " + username + "</div>");
        
        try (Connection conn = DriverManager.getConnection(jdbcUrl, username, password)) {
            out.println("<div class='result success'>✅ 데이터베이스 연결 성공!</div>");
            
            // 연결 정보 출력
            DatabaseMetaData metaData = conn.getMetaData();
            out.println("<div class='result info'>");
            out.println("<strong>연결 정보:</strong><br>");
            out.println("제품명: " + metaData.getDatabaseProductName() + "<br>");
            out.println("제품버전: " + metaData.getDatabaseProductVersion() + "<br>");
            out.println("드라이버명: " + metaData.getDriverName() + "<br>");
            out.println("사용자: " + metaData.getUserName());
            out.println("</div>");
            
        } catch (SQLException e) {
            out.println("<div class='result error'>❌ 데이터베이스 연결 실패</div>");
            out.println("<div class='result warning'>SQL 상태: " + e.getSQLState() + "</div>");
            out.println("<div class='result warning'>에러 코드: " + e.getErrorCode() + "</div>");
            out.println("<div class='result warning'>에러 메시지: " + e.getMessage() + "</div>");
            
            // 에러 코드별 상세 분석
            switch (e.getErrorCode()) {
                case 12541:
                    out.println("<div class='result error'>💡 TNS: 리스너가 연결을 받지 못함 - 데이터베이스 서버가 실행 중인지 확인</div>");
                    break;
                case 12505:
                    out.println("<div class='result error'>💡 TNS: 리스너가 서비스명을 찾을 수 없음 - SID/서비스명 확인</div>");
                    break;
                case 1017:
                    out.println("<div class='result error'>💡 ORA-01017: 사용자명/비밀번호가 잘못됨</div>");
                    break;
                case 12514:
                    out.println("<div class='result error'>💡 TNS: 서비스명을 찾을 수 없음 - ORCL 서비스가 실행 중인지 확인</div>");
                    break;
                default:
                    out.println("<div class='result info'>💡 일반적인 연결 문제 - 네트워크, 방화벽, 데이터베이스 상태 확인</div>");
            }
        }
        out.println("</div>");

        // 5. 환경 정보
        out.println("<div class='test-section'>");
        out.println("<h3>⚙️ 환경 정보</h3>");
        out.println("<div class='result info'>");
        out.println("<strong>Java 버전:</strong> " + System.getProperty("java.version") + "<br>");
        out.println("<strong>Java 홈:</strong> " + System.getProperty("java.home") + "<br>");
        out.println("<strong>OS:</strong> " + System.getProperty("os.name") + " " + System.getProperty("os.version") + "<br>");
        out.println("<strong>사용자 홈:</strong> " + System.getProperty("user.home") + "<br>");
        out.println("<strong>현재 작업 디렉토리:</strong> " + System.getProperty("user.dir"));
        out.println("</div>");
        out.println("</div>");
        %>

        <div class="test-section warning">
            <h3>🔧 문제 해결 가이드</h3>
            <ol>
                <li><strong>네트워크 연결 실패:</strong> 방화벽 설정, 네트워크 정책 확인</li>
                <li><strong>드라이버 로드 실패:</strong> ojdbc8.jar 파일이 WEB-INF/lib에 있는지 확인</li>
                <li><strong>인증 실패:</strong> 사용자명/비밀번호 확인, 계정 잠금 상태 확인</li>
                <li><strong>서비스명 오류:</strong> 데이터베이스 서비스가 실행 중인지 확인</li>
                <li><strong>포트 차단:</strong> 1522 포트가 열려있는지 확인</li>
            </ol>
        </div>
    </div>
</body>
</html>
