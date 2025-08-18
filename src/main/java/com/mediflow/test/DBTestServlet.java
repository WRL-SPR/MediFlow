package com.mediflow.test;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;
import java.sql.*;
import com.mediflow.util.DBUtil;

@WebServlet("/db-test")
public class DBTestServlet extends HttpServlet {
    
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
        out.println("</head>");
        out.println("<body class='bg-light'>");
        out.println("<div class='container mt-4'>");
        out.println("<div class='row justify-content-center'>");
        out.println("<div class='col-md-10'>");
        
        out.println("<div class='card'>");
        out.println("<div class='card-header bg-info text-white'>");
        out.println("<h3><i class='fas fa-database me-2'></i>MediFlow 데이터베이스 상세 테스트</h3>");
        out.println("</div>");
        out.println("<div class='card-body'>");
        
        // 데이터베이스 연결 정보 테스트
        Connection conn = null;
        try {
            conn = DBUtil.getConnection();
            DatabaseMetaData metaData = conn.getMetaData();
            
            out.println("<h5><i class='fas fa-info-circle me-2'></i>데이터베이스 정보</h5>");
            out.println("<table class='table table-striped mb-4'>");
            out.println("<tr><th width='30%'>제품명</th><td>" + metaData.getDatabaseProductName() + "</td></tr>");
            out.println("<tr><th>제품 버전</th><td>" + metaData.getDatabaseProductVersion() + "</td></tr>");
            out.println("<tr><th>드라이버명</th><td>" + metaData.getDriverName() + "</td></tr>");
            out.println("<tr><th>드라이버 버전</th><td>" + metaData.getDriverVersion() + "</td></tr>");
            out.println("<tr><th>URL</th><td>" + metaData.getURL() + "</td></tr>");
            out.println("<tr><th>사용자명</th><td>" + metaData.getUserName() + "</td></tr>");
            out.println("</table>");
            
            // 테이블 목록 조회
            out.println("<h5><i class='fas fa-table me-2'></i>MediFlow 테이블 목록</h5>");
            ResultSet tables = metaData.getTables(null, null, "%", new String[]{"TABLE"});
            
            out.println("<div class='row'>");
            int tableCount = 0;
            while (tables.next()) {
                String tableName = tables.getString("TABLE_NAME");
                if (tableName.toUpperCase().startsWith("USERS") || 
                    tableName.toUpperCase().startsWith("EMPLOYEES") ||
                    tableName.toUpperCase().startsWith("DEPARTMENTS") ||
                    tableName.toUpperCase().startsWith("ITEMS") ||
                    tableName.toUpperCase().startsWith("ORDERS")) {
                    
                    out.println("<div class='col-md-4 mb-2'>");
                    out.println("<div class='card bg-light'>");
                    out.println("<div class='card-body text-center'>");
                    out.println("<i class='fas fa-table text-primary mb-2' style='font-size: 2rem;'></i>");
                    out.println("<h6>" + tableName + "</h6>");
                    
                    // 테이블 레코드 수 조회
                    try {
                        PreparedStatement countStmt = conn.prepareStatement("SELECT COUNT(*) FROM " + tableName);
                        ResultSet countRs = countStmt.executeQuery();
                        if (countRs.next()) {
                            out.println("<small class='text-muted'>레코드 수: " + countRs.getInt(1) + "</small>");
                        }
                        countRs.close();
                        countStmt.close();
                    } catch (SQLException e) {
                        out.println("<small class='text-danger'>테이블 없음</small>");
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
                out.println("MediFlow 테이블이 생성되지 않았습니다. DB 설계 스크립트를 실행해주세요.");
                out.println("</div>");
                out.println("</div>");
            }
            
            out.println("</div>");
            
            // 간단한 SQL 테스트
            out.println("<h5><i class='fas fa-code me-2'></i>SQL 실행 테스트</h5>");
            out.println("<div class='alert alert-info'>");
            try {
                PreparedStatement stmt = conn.prepareStatement("SELECT SYSDATE FROM DUAL");
                ResultSet rs = stmt.executeQuery();
                if (rs.next()) {
                    out.println("<i class='fas fa-check-circle text-success me-2'></i>");
                    out.println("SQL 실행 성공 - 현재 DB 시간: " + rs.getTimestamp(1));
                }
                rs.close();
                stmt.close();
            } catch (SQLException e) {
                out.println("<i class='fas fa-times-circle text-danger me-2'></i>");
                out.println("SQL 실행 실패: " + e.getMessage());
            }
            out.println("</div>");
            
        } catch (SQLException e) {
            out.println("<div class='alert alert-danger'>");
            out.println("<i class='fas fa-times-circle me-2'></i>");
            out.println("데이터베이스 연결 실패: " + e.getMessage());
            out.println("</div>");
        } finally {
            DBUtil.close(conn, null, null);
        }
        
        // 빠른 링크
        out.println("<div class='mt-4'>");
        out.println("<a href='" + request.getContextPath() + "/test' class='btn btn-primary me-2'>");
        out.println("<i class='fas fa-arrow-left me-1'></i>테스트 메뉴로");
        out.println("</a>");
        out.println("<a href='" + request.getContextPath() + "/' class='btn btn-outline-secondary'>");
        out.println("<i class='fas fa-home me-1'></i>메인 페이지");
        out.println("</a>");
        out.println("</div>");
        
        out.println("</div></div>");
        out.println("</div></div></div>");
        out.println("</body>");
        out.println("</html>");
    }
}
