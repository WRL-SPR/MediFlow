-- ========================================
-- 현재 데이터베이스 구조 확인 스크립트
-- ========================================

-- 1. 테이블 존재 여부 확인
SELECT table_name FROM user_tables WHERE table_name IN ('INVENTORY', 'ITEMS', 'DEPARTMENTS', 'ITEM_CATEGORIES');

-- 2. 각 테이블의 컬럼 구조 확인
SELECT column_name, data_type, nullable, data_default 
FROM user_tab_columns 
WHERE table_name = 'INVENTORY' 
ORDER BY column_id;

SELECT column_name, data_type, nullable, data_default 
FROM user_tab_columns 
WHERE table_name = 'ITEMS' 
ORDER BY column_id;

SELECT column_name, data_type, nullable, data_default 
FROM user_tab_columns 
WHERE table_name = 'DEPARTMENTS' 
ORDER BY column_id;

-- 3. 테이블 데이터 확인
SELECT COUNT(*) as inventory_count FROM inventory;
SELECT COUNT(*) as items_count FROM items;
SELECT COUNT(*) as departments_count FROM departments;

-- 4. 간단한 조인 쿼리 테스트
SELECT i.inventory_id, i.item_id, i.department_id, 
       i.current_stock, i.reserved_stock, i.location_code, 
       i.unit_cost, i.expiration_date, i.batch_number, 
       i.last_updated, i.created_date, i.updated_date, 
       it.item_name, d.dept_name 
FROM inventory i 
LEFT JOIN items it ON i.item_id = it.item_id 
LEFT JOIN departments d ON i.department_id = d.department_id 
ORDER BY i.last_updated DESC;

-- 5. 시퀀스 확인
SELECT sequence_name, last_number FROM user_sequences;
