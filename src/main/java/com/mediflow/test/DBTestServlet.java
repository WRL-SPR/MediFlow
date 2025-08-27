package com.mediflow.test;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import com.mediflow.util.DBUtil;
import com.mediflow.util.StringUtil;

// @WebServlet 어노테이션 제거 (web.xml에서 매핑)
public class DBTestServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        response.setContentType("text/html;charset=UTF-8");
        PrintWriter out = response.getWriter();
        
        out.println("<!DOCTYPE html>");
        out.println("<html lang='ko'>");
        out.println("<head>");
        out.println("<meta charset='UTF-8'>");
        out.println("<title>MediFlow DB 테스트</title>");
        out.println("<link href='https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css' rel='stylesheet'>");
        out.println("<link href='https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css' rel='stylesheet'>");
        out.println("<style>");
        out.println("body { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); min-height: 100vh; }");
        out.println(".card { box-shadow: 0 10px 30px rgba(0,0,0,0.1); border: none; border-radius: 15px; }");
        out.println(".table-card { background: #f8f9ff; border-radius: 10px; }");
        out.println("</style>");
        out.println("</head>");
        out.println("<body>");
        out.println("<div class='container mt-4'>");
        out.println("<div class='row justify-content-center'>");
        out.println("<div class='col-md-10'>");
        
        out.println("<div class='card'>");
        out.println("<div class='card-header bg-gradient' style='background: linear-gradient(135deg, #4f46e5 0%, #7c3aed 100%); color: white;'>");
        out.println("<h3><i class='fas fa-database me-2'></i>MediFlow 데이터베이스 상세 테스트</h3>");
        out.println("<small>Oracle Database 연결 및 테이블 상태 점검</small>");
        out.println("</div>");
        out.println("<div class='card-body'>");
        
        // 데이터베이스 연결 정보 테스트
        Connection conn = null;
        try {
            long startTime = System.currentTimeMillis();
            conn = DBUtil.getConnection();
            long connectionTime = System.currentTimeMillis() - startTime;
            
            DatabaseMetaData metaData = conn.getMetaData();
            
            // 연결 성공 메시지
            out.println("<div class='alert alert-success'>");
            out.println("<i class='fas fa-check-circle me-2'></i>");
            out.println("<strong>데이터베이스 연결 성공!</strong> (소요시간: " + connectionTime + "ms)");
            out.println("</div>");
            
            out.println("<h5><i class='fas fa-info-circle me-2'></i>데이터베이스 정보</h5>");
            out.println("<div class='table-responsive'>");
            out.println("<table class='table table-striped mb-4'>");
            out.println("<tr><th width='30%'><i class='fas fa-server me-1'></i>제품명</th><td><strong>" + metaData.getDatabaseProductName() + "</strong></td></tr>");
            out.println("<tr><th><i class='fas fa-tag me-1'></i>제품 버전</th><td>" + metaData.getDatabaseProductVersion() + "</td></tr>");
            out.println("<tr><th><i class='fas fa-plug me-1'></i>드라이버명</th><td>" + metaData.getDriverName() + "</td></tr>");
            out.println("<tr><th><i class='fas fa-code-branch me-1'></i>드라이버 버전</th><td>" + metaData.getDriverVersion() + "</td></tr>");
            out.println("<tr><th><i class='fas fa-link me-1'></i>연결 URL</th><td><code>" + metaData.getURL() + "</code></td></tr>");
            out.println("<tr><th><i class='fas fa-user me-1'></i>DB 사용자명</th><td><strong>" + metaData.getUserName() + "</strong></td></tr>");
            out.println("</table>");
            out.println("</div>");
            
            // 테이블 목록 조회
            out.println("<h5><i class='fas fa-table me-2'></i>MediFlow 테이블 현황</h5>");
            ResultSet tables = metaData.getTables(null, null, "%", new String[]{"TABLE"});
            
            out.println("<div class='row'>");
            int tableCount = 0;
            String[] targetTables = {"USERS", "EMPLOYEES", "DEPARTMENTS", "ITEMS", "ORDERS", "INVENTORY", "SUPPLIERS"};
            
            while (tables.next()) {
                String tableName = tables.getString("TABLE_NAME");
                
                // MediFlow 관련 테이블만 표시
                boolean isMediFlowTable = false;
                for (String targetTable : targetTables) {
                    if (StringUtil.contains(StringUtil.toUpperCase(tableName), targetTable)) {
                        isMediFlowTable = true;
                        break;
                    }
                }
                
                if (isMediFlowTable) {
                    out.println("<div class='col-md-4 mb-3'>");
                    out.println("<div class='card table-card h-100'>");
                    out.println("<div class='card-body text-center'>");
                    out.println("<i class='fas fa-table text-primary mb-2' style='font-size: 2rem;'></i>");
                    out.println("<h6 class='card-title'>" + tableName + "</h6>");
                    
                    // 테이블 레코드 수 조회
                    try {
                        PreparedStatement countStmt = conn.prepareStatement("SELECT COUNT(*) FROM " + tableName);
                        ResultSet countRs = countStmt.executeQuery();
                        if (countRs.next()) {
                            int count = countRs.getInt(1);
                            String badgeClass = count > 0 ? "badge bg-success" : "badge bg-warning";
                            out.println("<span class='" + badgeClass + "'>레코드: " + count + "개</span>");
                        }
                        countRs.close();
                        countStmt.close();
                    } catch (SQLException e) {
                        out.println("<span class='badge bg-danger'>테이블 없음</span>");
                        out.println("<div class='mt-2'>");
                        out.println("<small class='text-muted'>" + e.getMessage() + "</small>");
                        out.println("</div>");
                    }
                    
                    out.println("</div></div></div>");
                    tableCount++;
                }
            }
            tables.close();
            
            if (tableCount == 0) {
                out.println("<div class='col-12'>");
                out.println("<div class='alert alert-warning'>");
                out.println("<i class='fas fa-exclamation-triangle me-2'></i>");
                out.println("<strong>MediFlow 테이블이 생성되지 않았습니다.</strong><br>");
                out.println("DB 설계 스크립트를 실행하여 필요한 테이블들을 생성해주세요.");
                out.println("</div>");
                out.println("</div>");
            }
            
            out.println("</div>");
            
            // SQL 실행 테스트 (여러 테스트)
            out.println("<h5><i class='fas fa-code me-2'></i>SQL 실행 테스트</h5>");
            
            // 현재 시간 테스트
            out.println("<div class='row'>");
            out.println("<div class='col-md-6'>");
            out.println("<div class='alert alert-info'>");
            try {
                PreparedStatement stmt = conn.prepareStatement("SELECT SYSDATE FROM DUAL");
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    out.println("<i class='fas fa-clock text-success me-2'></i>");
                    out.println("<strong>현재 DB 시간:</strong><br>" + rs.getTimestamp(1));
                }
                rs.close();
                stmt.close();
            } catch (SQLException e) {
                out.println("<i class='fas fa-times-circle text-danger me-2'></i>");
                out.println("시간 조회 실패: " + e.getMessage());
            }
            out.println("</div>");
            out.println("</div>");
            
            // 사용자 테이블 테스트
            out.println("<div class='col-md-6'>");
            out.println("<div class='alert alert-info'>");
            try {
                PreparedStatement stmt = conn.prepareStatement("SELECT COUNT(*) FROM users WHERE ROWNUM <= 1");
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    out.println("<i class='fas fa-users text-success me-2'></i>");
                    out.println("<strong>USERS 테이블:</strong><br>접근 가능");
                }
                rs.close();
                stmt.close();
            } catch (SQLException e) {
                out.println("<i class='fas fa-exclamation-triangle text-warning me-2'></i>");
                out.println("<strong>USERS 테이블:</strong><br>생성 필요<br>");
                out.println("<small>" + e.getMessage() + "</small>");
            }
            out.println("</div>");
            out.println("</div>");
            out.println("</div>");
            
        } catch (SQLException e) {
            out.println("<div class='alert alert-danger'>");
            out.println("<i class='fas fa-times-circle me-2'></i>");
            out.println("<strong>데이터베이스 연결 실패</strong><br>");
            out.println("오류 메시지: " + e.getMessage() + "<br>");
            out.println("오류 코드: " + e.getErrorCode());
            out.println("</div>");
            
            // 연결 실패 시 도움말
            out.println("<div class='alert alert-info'>");
            out.println("<h6><i class='fas fa-lightbulb me-2'></i>연결 실패 해결 방법:</h6>");
            out.println("<ul>");
            out.println("<li>Oracle 서버가 실행 중인지 확인하세요</li>");
            out.println("<li>DBUtil.java의 연결 정보가 올바른지 확인하세요</li>");
            out.println("<li>OJDBC 드라이버가 WEB-INF/lib에 있는지 확인하세요</li>");
            out.println("<li>방화벽이나 네트워크 설정을 확인하세요</li>");
            out.println("</ul>");
            out.println("</div>");
        } finally {
            DBUtil.close(conn, null, null);
        }
        
        // 빠른 링크
        out.println("<div class='mt-4 text-center'>");
        out.println("<a href='" + request.getContextPath() + "/test' class='btn btn-primary me-2'>");
        out.println("<i class='fas fa-arrow-left me-1'></i>테스트 메뉴로");
        out.println("</a>");
        out.println("<a href='" + request.getContextPath() + "/' class='btn btn-outline-secondary me-2'>");
        out.println("<i class='fas fa-home me-1'></i>메인 페이지");
        out.println("</a>");
        out.println("<a href='" + request.getContextPath() + "/dashboard' class='btn btn-success'>");
        out.println("<i class='fas fa-tachometer-alt me-1'></i>대시보드");
        out.println("</a>");
        out.println("</div>");
        
        // 시스템 정보
        out.println("<hr>");
        out.println("<small class='text-muted text-center d-block'>");
        out.println("<i class='fas fa-info-circle me-1'></i>");
        out.println("MediFlow DB Test Servlet | Context Path: " + request.getContextPath());
        out.println(" | Server: " + getServletContext().getServerInfo());
        out.println("</small>");
        
        out.println("</div></div>");
        out.println("</div></div></div>");
        out.println("</body>");
        out.println("</html>");
    }
}
