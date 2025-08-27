@echo off
echo MediFlow 서블릿 로그인 체크 비활성화 스크립트
echo ================================================

echo.
echo 1. DashboardServlet 수정 중...
powershell -Command "(Get-Content 'src/main/java/com/mediflow/controller/dashboard/DashboardServlet.java') -replace 'resp\.sendRedirect\(req\.getContextPath\(\) \+ \"/login\?action=form&error=Login required\"\);', '// 로그인 체크 비활성화 (테스트용)' | Set-Content 'src/main/java/com/mediflow/controller/dashboard/DashboardServlet.java'"

echo 2. InventoryServlet 수정 중...
powershell -Command "(Get-Content 'src/main/java/com/mediflow/controller/inventory/InventoryServlet.java') -replace 'resp\.sendRedirect\(req\.getContextPath\(\) \+ \"/login\?action=form&error=Login required\"\);', '// 로그인 체크 비활성화 (테스트용)' | Set-Content 'src/main/java/com/mediflow/controller/inventory/InventoryServlet.java'"

echo 3. OrderServlet 수정 중...
powershell -Command "(Get-Content 'src/main/java/com/mediflow/controller/order/OrderServlet.java') -replace 'resp\.sendRedirect\(req\.getContextPath\(\) \+ \"/login\?action=form&error=Login required\"\);', '// 로그인 체크 비활성화 (테스트용)' | Set-Content 'src/main/java/com/mediflow/controller/order/OrderServlet.java'"

echo 4. EmployeeServlet 수정 중...
powershell -Command "(Get-Content 'src/main/java/com/mediflow/controller/hr/EmployeeServlet.java') -replace 'resp\.sendRedirect\(req\.getContextPath\(\) \+ \"/login\?action=form&error=Login required\"\);', '// 로그인 체크 비활성화 (테스트용)' | Set-Content 'src/main/java/com/mediflow/controller/hr/EmployeeServlet.java'"

echo 5. ReportsServlet 수정 중...
powershell -Command "(Get-Content 'src/main/java/com/mediflow/controller/ReportsServlet.java') -replace 'resp\.sendRedirect\(req\.getContextPath\(\) \+ \"/login\?action=form&error=Login required\"\);', '// 로그인 체크 비활성화 (테스트용)' | Set-Content 'src/main/java/com/mediflow/controller/ReportsServlet.java'"

echo.
echo 모든 서블릿 수정 완료!
echo 이제 Tomcat을 재시작하세요.
pause 