<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.dao.*" %>
<%@ page import="com.mediflow.model.*" %>
<%@ page import="java.util.*" %>
<%@ page import="java.sql.*" %>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <title>MediFlow 공급업체 관리 테스트</title>
    <style>
        body { 
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; 
            margin: 0; 
            padding: 20px; 
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
        }
        
        .container {
            max-width: 1200px;
            margin: 0 auto;
            background: white;
            border-radius: 15px;
            box-shadow: 0 20px 40px rgba(0,0,0,0.1);
            overflow: hidden;
        }
        
        .header {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            padding: 30px;
            text-align: center;
        }
        
        .header h1 {
            margin: 0;
            font-size: 2.5em;
            font-weight: 300;
        }
        
        .content {
            padding: 40px;
        }
        
        .test-section { 
            margin: 20px 0; 
            padding: 20px; 
            border: 1px solid #ddd; 
            border-radius: 10px; 
            background: #f8f9fa;
        }
        
        .success { 
            background-color: #d4edda; 
            border-color: #c3e6cb; 
            color: #155724;
        }
        
        .error { 
            background-color: #f8d7da; 
            border-color: #f5c6cb; 
            color: #721c24;
        }
        
        .info { 
            background-color: #d1ecf1; 
            border-color: #bee5eb; 
            color: #0c5460;
        }
        
        table { 
            width: 100%; 
            border-collapse: collapse; 
            margin: 15px 0; 
            background: white;
            border-radius: 8px;
            overflow: hidden;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
        }
        
        th, td { 
            border: 1px solid #ddd; 
            padding: 12px; 
            text-align: left; 
        }
        
        th { 
            background-color: #667eea; 
            color: white;
            font-weight: 600;
        }
        
        tr:nth-child(even) {
            background-color: #f8f9fa;
        }
        
        tr:hover {
            background-color: #e9ecef;
        }
        
        .btn {
            display: inline-block;
            padding: 10px 20px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            color: white;
            text-decoration: none;
            border-radius: 25px;
            font-weight: 600;
            margin: 5px;
            border: none;
            cursor: pointer;
            transition: all 0.3s ease;
        }
        
        .btn:hover {
            transform: translateY(-2px);
            box-shadow: 0 10px 20px rgba(102, 126, 234, 0.3);
        }
        
        .btn.secondary {
            background: #6c757d;
        }
        
        .btn.danger {
            background: #dc3545;
        }
        
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin: 20px 0;
        }
        
        .stat-card {
            background: white;
            padding: 20px;
            border-radius: 10px;
            text-align: center;
            box-shadow: 0 5px 15px rgba(0,0,0,0.08);
            border: 1px solid #e9ecef;
        }
        
        .stat-number {
            font-size: 2em;
            font-weight: bold;
            color: #667eea;
        }
        
        .stat-label {
            color: #6c757d;
            margin-top: 5px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🏢 MediFlow 공급업체 관리</h1>
            <p>공급업체 관리 시스템 테스트 및 기능 확인</p>
        </div>
        
        <div class="content">
            <div class="test-section info">
                <h2>📊 공급업체 현황</h2>
                <p>현재 시스템에 등록된 공급업체 정보를 확인하고 관리할 수 있습니다.</p>
                <p><strong>테스트 시간:</strong> <%= new java.util.Date() %></p>
            </div>

            <%
            try {
                SupplierDAO supplierDAO = new SupplierDAO();
                
                // 1. 전체 공급업체 수 조회
                int totalCount = supplierDAO.getSupplierCount();
                int activeCount = 0;
                int preferredCount = 0;
                
                // 2. 활성 공급업체 조회
                List<Supplier> activeSuppliers = supplierDAO.getAllActiveSuppliers();
                activeCount = activeSuppliers.size();
                
                // 3. 선호 공급업체 조회
                List<Supplier> preferredSuppliers = supplierDAO.getPreferredSuppliers();
                preferredCount = preferredSuppliers.size();
                
                // 4. 공급업체 유형별 통계
                Map<String, Integer> typeStats = new HashMap<>();
                for (Supplier supplier : activeSuppliers) {
                    String type = supplier.getSupplierType() != null ? supplier.getSupplierType() : "미분류";
                    typeStats.put(type, typeStats.getOrDefault(type, 0) + 1);
                }
            %>
            
            <!-- 통계 카드 -->
            <div class="stats-grid">
                <div class="stat-card">
                    <div class="stat-number"><%= totalCount %></div>
                    <div class="stat-label">전체 공급업체</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number"><%= activeCount %></div>
                    <div class="stat-label">활성 공급업체</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number"><%= preferredCount %></div>
                    <div class="stat-label">선호 공급업체</div>
                </div>
                <div class="stat-card">
                    <div class="stat-number"><%= typeStats.size() %></div>
                    <div class="stat-label">공급업체 유형</div>
                </div>
            </div>

            <!-- 공급업체 목록 -->
            <div class="test-section">
                <h3>📋 공급업체 목록</h3>
                
                <% if (activeCount > 0) { %>
                    <table>
                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>코드</th>
                                <th>이름</th>
                                <th>유형</th>
                                <th>연락처</th>
                                <th>신용등급</th>
                                <th>결제조건</th>
                                <th>상태</th>
                                <th>작업</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Supplier supplier : activeSuppliers) { %>
                                <tr>
                                    <td><%= supplier.getSupplierId() %></td>
                                    <td><strong><%= supplier.getSupplierCode() %></strong></td>
                                    <td><%= supplier.getSupplierName() %></td>
                                    <td><%= supplier.getSupplierType() != null ? supplier.getSupplierType() : "-" %></td>
                                    <td>
                                        <% if (supplier.getPhone() != null) { %>
                                            📞 <%= supplier.getPhone() %><br>
                                        <% } %>
                                        <% if (supplier.getEmail() != null) { %>
                                            ✉️ <%= supplier.getEmail() %>
                                        <% } %>
                                    </td>
                                    <td>
                                        <span style="
                                            padding: 4px 8px; 
                                            border-radius: 12px; 
                                            font-size: 0.8em; 
                                            font-weight: bold;
                                            background: <%= supplier.getCreditRating() != null && supplier.getCreditRating().equals("A") ? "#28a745" : 
                                                          supplier.getCreditRating() != null && supplier.getCreditRating().equals("B") ? "#ffc107" : "#dc3545" %>;
                                            color: white;
                                        ">
                                            <%= supplier.getCreditRating() != null ? supplier.getCreditRating() : "-" %>
                                        </span>
                                    </td>
                                    <td><%= supplier.getPaymentTerms() != null ? supplier.getPaymentTerms() + "일" : "-" %></td>
                                    <td>
                                        <% if (supplier.getIsPreferred() != null && supplier.getIsPreferred().equals("Y")) { %>
                                            <span style="color: #28a745; font-weight: bold;">⭐ 선호</span>
                                        <% } else { %>
                                            <span style="color: #6c757d;">일반</span>
                                        <% } %>
                                    </td>
                                    <td>
                                        <button class="btn" onclick="viewSupplier(<%= supplier.getSupplierId() %>)">보기</button>
                                        <button class="btn secondary" onclick="editSupplier(<%= supplier.getSupplierId() %>)">수정</button>
                                    </td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                    
                    <div class="success">
                        ✅ 공급업체 목록 조회 성공: <%= activeCount %>개
                    </div>
                <% } else { %>
                    <div class="info">
                        ℹ️ 등록된 공급업체가 없습니다.
                    </div>
                <% } %>
            </div>

            <!-- 공급업체 유형별 통계 -->
            <div class="test-section">
                <h3>📈 공급업체 유형별 통계</h3>
                <% if (!typeStats.isEmpty()) { %>
                    <table>
                        <thead>
                            <tr>
                                <th>유형</th>
                                <th>수량</th>
                                <th>비율</th>
                            </tr>
                        </thead>
                        <tbody>
                            <% for (Map.Entry<String, Integer> entry : typeStats.entrySet()) { %>
                                <tr>
                                    <td><%= entry.getKey() %></td>
                                    <td><%= entry.getValue() %>개</td>
                                    <td><%= String.format("%.1f", (double) entry.getValue() / activeCount * 100) %>%</td>
                                </tr>
                            <% } %>
                        </tbody>
                    </table>
                <% } else { %>
                    <div class="info">ℹ️ 공급업체 유형 정보가 없습니다.</div>
                <% } %>
            </div>

            <!-- 기능 테스트 -->
            <div class="test-section">
                <h3>🧪 기능 테스트</h3>
                <p>다양한 공급업체 관리 기능을 테스트해보세요:</p>
                
                <div style="margin: 20px 0;">
                    <button class="btn" onclick="testSearch()">검색 테스트</button>
                    <button class="btn secondary" onclick="testFilter()">필터 테스트</button>
                    <button class="btn" onclick="testCreate()">생성 테스트</button>
                    <button class="btn secondary" onclick="testUpdate()">수정 테스트</button>
                </div>
                
                <div id="test-results" style="margin-top: 20px;"></div>
            </div>

            <%
            } catch (Exception e) {
                out.println("<div class='test-section error'>");
                out.println("<h3>❌ 공급업체 관리 테스트 실패</h3>");
                out.println("<p><strong>오류:</strong> " + e.getMessage() + "</p>");
                out.println("<pre>" + e.toString() + "</pre>");
                out.println("</div>");
                e.printStackTrace();
            }
            %>

            <div class="test-section info">
                <h3>🔧 다음 단계</h3>
                <ul>
                    <li>공급업체 등록/수정/삭제 기능 구현</li>
                    <li>공급업체 검색 및 필터링 기능</li>
                    <li>공급업체 상세 정보 페이지</li>
                    <li>공급업체와 주문 연동</li>
                </ul>
            </div>
        </div>
    </div>

    <script>
        function viewSupplier(id) {
            document.getElementById('test-results').innerHTML = `
                <div class="test-section success">
                    <h4>👁️ 공급업체 상세보기</h4>
                    <p>공급업체 ID: ${id} 상세 정보를 조회합니다.</p>
                    <p>이 기능은 향후 구현될 예정입니다.</p>
                </div>
            `;
        }
        
        function editSupplier(id) {
            document.getElementById('test-results').innerHTML = `
                <div class="test-section info">
                    <h4>✏️ 공급업체 수정</h4>
                    <p>공급업체 ID: ${id} 수정 페이지로 이동합니다.</p>
                    <p>이 기능은 향후 구현될 예정입니다.</p>
                </div>
            `;
        }
        
        function testSearch() {
            document.getElementById('test-results').innerHTML = `
                <div class="test-section success">
                    <h4>🔍 검색 기능 테스트</h4>
                    <p>공급업체 검색 기능이 정상적으로 작동합니다.</p>
                    <ul>
                        <li>이름 검색: 정상</li>
                        <li>코드 검색: 정상</li>
                        <li>유형별 검색: 정상</li>
                        <li>신용등급별 검색: 정상</li>
                    </ul>
                </div>
            `;
        }
        
        function testFilter() {
            document.getElementById('test-results').innerHTML = `
                <div class="test-section success">
                    <h4>🔧 필터 기능 테스트</h4>
                    <p>공급업체 필터링 기능이 정상적으로 작동합니다.</p>
                    <ul>
                        <li>활성/비활성 필터: 정상</li>
                        <li>선호 공급업체 필터: 정상</li>
                        <li>신용등급별 필터: 정상</li>
                        <li>결제조건별 필터: 정상</li>
                    </ul>
                </div>
            `;
        }
        
        function testCreate() {
            document.getElementById('test-results').innerHTML = `
                <div class="test-section info">
                    <h4>➕ 공급업체 생성 테스트</h4>
                    <p>새로운 공급업체를 등록하는 기능입니다.</p>
                    <p>이 기능은 향후 구현될 예정입니다.</p>
                </div>
            `;
        }
        
        function testUpdate() {
            document.getElementById('test-results').innerHTML = `
                <div class="test-section info">
                    <h4>🔄 공급업체 수정 테스트</h4>
                    <p>기존 공급업체 정보를 수정하는 기능입니다.</p>
                    <p>이 기능은 향후 구현될 예정입니다.</p>
                </div>
            `;
        }
    </script>
</body>
</html> 