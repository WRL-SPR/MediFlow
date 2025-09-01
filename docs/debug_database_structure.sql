-- =====================================================
-- MediFlow 데이터베이스 구조 디버깅 스크립트
-- =====================================================

-- 1. 사용자 테이블 구조 확인
SELECT column_name, data_type, nullable, data_default
FROM user_tab_columns 
WHERE table_name = 'USERS'
ORDER BY column_id;

-- 2. 직원 테이블 구조 확인
SELECT column_name, data_type, nullable, data_default
FROM user_tab_columns 
WHERE table_name = 'EMPLOYEES'
ORDER BY column_id;

-- 3. 부서 테이블 구조 확인
SELECT column_name, data_type, nullable, data_default
FROM user_tab_columns 
WHERE table_name = 'DEPARTMENTS'
ORDER BY column_id;

-- 4. 직책 테이블 구조 확인
SELECT column_name, data_type, nullable, data_default
FROM user_tab_columns 
WHERE table_name = 'POSITIONS'
ORDER BY column_id;

-- 5. 사용자 테이블 샘플 데이터 확인
SELECT * FROM users WHERE ROWNUM <= 5;

-- 6. 직원 테이블 샘플 데이터 확인
SELECT * FROM employees WHERE ROWNUM <= 5;

-- 7. 사용자-직원 JOIN 테스트
SELECT u.user_id, u.username, u.role, u.is_active,
       e.name, e.email, e.phone
FROM users u
LEFT JOIN employees e ON u.employee_id = e.employee_id
WHERE u.username = 'admin';

-- 8. 테이블 인덱스 확인
SELECT index_name, table_name, column_name
FROM user_ind_columns
WHERE table_name IN ('USERS', 'EMPLOYEES', 'DEPARTMENTS', 'POSITIONS')
ORDER BY table_name, index_name, column_position;

-- 9. 테이블 제약조건 확인
SELECT constraint_name, constraint_type, table_name, search_condition
FROM user_constraints
WHERE table_name IN ('USERS', 'EMPLOYEES', 'DEPARTMENTS', 'POSITIONS')
ORDER BY table_name, constraint_type;

-- 10. 시퀀스 확인
SELECT sequence_name, min_value, max_value, increment_by, last_number
FROM user_sequences
WHERE sequence_name LIKE '%USER%' OR sequence_name LIKE '%EMP%';

-- 11. 사용자 권한 확인
SELECT * FROM user_tab_privs WHERE table_name IN ('USERS', 'EMPLOYEES', 'DEPARTMENTS', 'POSITIONS');

-- 12. 세션 정보 확인
SELECT sid, serial#, username, machine, program, status
FROM v$session
WHERE username = USER;

-- 13. 테이블 통계 정보 확인
SELECT table_name, num_rows, blocks, avg_row_len, last_analyzed
FROM user_tables
WHERE table_name IN ('USERS', 'EMPLOYEES', 'DEPARTMENTS', 'POSITIONS');

-- 14. 컬럼별 NULL 값 개수 확인
SELECT 'USERS' as table_name, 'USERNAME' as column_name, COUNT(*) as total_rows, 
       COUNT(username) as non_null_count, COUNT(*) - COUNT(username) as null_count
FROM users
UNION ALL
SELECT 'USERS', 'PASSWORD', COUNT(*), COUNT(password), COUNT(*) - COUNT(password)
FROM users
UNION ALL
SELECT 'USERS', 'ROLE', COUNT(*), COUNT(role), COUNT(*) - COUNT(role)
FROM users
UNION ALL
SELECT 'USERS', 'IS_ACTIVE', COUNT(*), COUNT(is_active), COUNT(*) - COUNT(is_active)
FROM users;

-- 15. 로그인 테스트용 사용자 정보
SELECT u.username, u.role, u.is_active, e.name, e.email
FROM users u
LEFT JOIN employees e ON u.employee_id = e.employee_id
WHERE u.username IN ('admin', 'user', 'test')
ORDER BY u.username;
