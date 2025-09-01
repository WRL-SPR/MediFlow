-- =====================================================
-- 현재 데이터베이스 구조 확인 및 문제 진단
-- =====================================================

-- 1. USERS 테이블 구조 확인
SELECT column_name, data_type, nullable, data_default
FROM user_tab_columns 
WHERE table_name = 'USERS'
ORDER BY column_id;

-- 2. EMPLOYEES 테이블 구조 확인
SELECT column_name, data_type, nullable, data_default
FROM user_tab_columns 
WHERE table_name = 'EMPLOYEES'
ORDER BY column_id;

-- 3. 실제 데이터 확인
SELECT 'USERS 테이블' as table_name, COUNT(*) as row_count FROM users
UNION ALL
SELECT 'EMPLOYEES 테이블', COUNT(*) FROM employees;

-- 4. admin 사용자 데이터 확인
SELECT u.user_id, u.username, u.role, u.is_active, u.employee_id,
       e.name, e.email, e.phone
FROM users u
LEFT JOIN employees e ON u.employee_id = e.employee_id
WHERE u.username = 'admin';

-- 5. UserDAO에서 사용하는 컬럼들이 실제로 존재하는지 확인
SELECT 'username' as column_name, 
       CASE WHEN COUNT(*) > 0 THEN 'EXISTS' ELSE 'MISSING' END as status
FROM user_tab_columns 
WHERE table_name = 'USERS' AND column_name = 'USERNAME'
UNION ALL
SELECT 'password', 
       CASE WHEN COUNT(*) > 0 THEN 'EXISTS' ELSE 'MISSING' END
FROM user_tab_columns 
WHERE table_name = 'USERS' AND column_name = 'PASSWORD'
UNION ALL
SELECT 'role', 
       CASE WHEN COUNT(*) > 0 THEN 'EXISTS' ELSE 'MISSING' END
FROM user_tab_columns 
WHERE table_name = 'USERS' AND column_name = 'ROLE'
UNION ALL
SELECT 'is_active', 
       CASE WHEN COUNT(*) > 0 THEN 'EXISTS' ELSE 'MISSING' END
FROM user_tab_columns 
WHERE table_name = 'USERS' AND column_name = 'IS_ACTIVE'
UNION ALL
SELECT 'name', 
       CASE WHEN COUNT(*) > 0 THEN 'EXISTS' ELSE 'MISSING' END
FROM user_tab_columns 
WHERE table_name = 'EMPLOYEES' AND column_name = 'NAME'
UNION ALL
SELECT 'email', 
       CASE WHEN COUNT(*) > 0 THEN 'EXISTS' ELSE 'MISSING' END
FROM user_tab_columns 
WHERE table_name = 'EMPLOYEES' AND column_name = 'EMAIL';

-- 6. 테이블 제약조건 확인
SELECT constraint_name, constraint_type, table_name, search_condition
FROM user_constraints
WHERE table_name IN ('USERS', 'EMPLOYEES')
ORDER BY table_name, constraint_type;

-- 7. 외래키 관계 확인
SELECT a.constraint_name, a.table_name, a.column_name, 
       b.table_name as referenced_table, b.column_name as referenced_column
FROM user_cons_columns a
JOIN user_constraints c ON a.constraint_name = c.constraint_name
JOIN user_cons_columns b ON c.r_constraint_name = b.constraint_name
WHERE c.constraint_type = 'R' 
AND a.table_name IN ('USERS', 'EMPLOYEES')
ORDER BY a.table_name, a.column_name;

-- 8. 인덱스 확인
SELECT index_name, table_name, column_name
FROM user_ind_columns
WHERE table_name IN ('USERS', 'EMPLOYEES')
ORDER BY table_name, index_name, column_position;

-- 9. 시퀀스 확인
SELECT sequence_name, min_value, max_value, increment_by, last_number
FROM user_sequences
WHERE sequence_name LIKE '%USER%' OR sequence_name LIKE '%EMP%';

-- 10. 테이블 권한 확인
SELECT * FROM user_tab_privs 
WHERE table_name IN ('USERS', 'EMPLOYEES')
ORDER BY table_name, privilege;
