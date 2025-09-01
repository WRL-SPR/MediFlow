-- =====================================================
-- MediFlow 로그인 성능 최적화 SQL 스크립트
-- =====================================================

-- 1. 사용자 테이블 인덱스 최적화
CREATE INDEX IDX_USERS_USERNAME ON users(username);
CREATE INDEX IDX_USERS_ACTIVE ON users(is_active);
CREATE INDEX IDX_USERS_ROLE ON users(role);

-- 2. 직원 테이블 인덱스 최적화
CREATE INDEX IDX_EMPLOYEES_USER_ID ON employees(employee_id);
CREATE INDEX IDX_EMPLOYEES_DEPT_ID ON employees(department_id);
CREATE INDEX IDX_EMPLOYEES_POSITION_ID ON employees(position_id);

-- 3. 부서 테이블 인덱스 최적화
CREATE INDEX IDX_DEPARTMENTS_ID ON departments(department_id);

-- 4. 직책 테이블 인덱스 최적화
CREATE INDEX IDX_POSITIONS_ID ON positions(position_id);

-- 5. 복합 인덱스 (로그인 성능 향상)
CREATE INDEX IDX_USERS_LOGIN ON users(username, is_active, role);

-- 6. 테이블 통계 정보 갱신 (Oracle)
BEGIN
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname => 'PROJECT2_2504_TEAM1',
    tabname => 'USERS',
    estimate_percent => 100,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO',
    cascade => TRUE
  );
  
  DBMS_STATS.GATHER_TABLE_STATS(
    ownname => 'PROJECT2_2504_TEAM1',
    tabname => 'EMPLOYEES',
    estimate_percent => 100,
    method_opt => 'FOR ALL COLUMNS SIZE AUTO',
    cascade => TRUE
  );
END;
/

-- 7. 세션 설정 최적화
ALTER SESSION SET optimizer_index_cost_adj = 10;
ALTER SESSION SET optimizer_index_caching = 90;

-- 8. 성능 모니터링 뷰 생성
CREATE OR REPLACE VIEW V_LOGIN_PERFORMANCE AS
SELECT 
    u.username,
    u.last_login_date,
    e.name,
    d.dept_name as department,
    p.position_name as position,
    CASE 
        WHEN u.is_active = 1 THEN '활성'
        ELSE '비활성'
    END as status
FROM users u
LEFT JOIN employees e ON u.employee_id = e.employee_id
LEFT JOIN departments d ON e.department_id = d.department_id
LEFT JOIN positions p ON e.position_id = p.position_id
WHERE u.is_active = 1
ORDER BY u.last_login_date DESC;

-- 9. 로그인 성능 통계 쿼리
SELECT 
    COUNT(*) as total_users,
    COUNT(CASE WHEN u.is_active = 1 THEN 1 END) as active_users,
    COUNT(CASE WHEN u.last_login_date >= SYSDATE - 30 THEN 1 END) as recent_logins,
    AVG(CASE WHEN u.last_login_date IS NOT NULL 
        THEN EXTRACT(DAY FROM (SYSDATE - u.last_login_date)) END) as avg_days_since_login
FROM users u;

-- 10. 느린 쿼리 모니터링 (Oracle 12c+)
-- V$SQL_MONITOR 뷰를 통해 실시간 쿼리 성능 모니터링 가능

COMMIT;

-- 성능 최적화 완료 메시지
SELECT '로그인 성능 최적화가 완료되었습니다.' as message FROM dual;
