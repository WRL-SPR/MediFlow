-- ========================================
-- 재고 등록 기능 테스트 스크립트
-- ========================================

-- 1. 현재 테이블 상태 확인
SELECT 'INVENTORY' as table_name, COUNT(*) as row_count FROM inventory
UNION ALL
SELECT 'ITEMS', COUNT(*) FROM items
UNION ALL
SELECT 'ITEM_CATEGORIES', COUNT(*) FROM item_categories
UNION ALL
SELECT 'DEPARTMENTS', COUNT(*) FROM departments;

-- 2. 테이블 구조 확인
DESC inventory;
DESC items;
DESC item_categories;

-- 3. 수동으로 테스트 데이터 삽입 (DAO 테스트용)
-- 카테고리 생성
INSERT INTO item_categories (category_code, category_name, description, created_by) 
VALUES ('TEST', '테스트카테고리', '테스트용 카테고리', 'SYSTEM');

-- 품목 생성
INSERT INTO items (item_code, item_name, category_id, item_description, unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) 
VALUES ('TEST001', '테스트품목1', 1, '테스트용 품목', 'EA', 1000, 10, 100, 'SYSTEM');

-- 재고 생성
INSERT INTO inventory (item_id, department_id, current_stock, reserved_stock, location_code, unit_cost, created_by) 
VALUES (1, 1, 25, 0, 'A-01-01', 1000, 'SYSTEM');

-- 4. 커밋
COMMIT;

-- 5. 삽입된 데이터 확인
SELECT i.inventory_id, i.item_id, i.department_id, 
       i.current_stock, i.reserved_stock, i.location_code, 
       i.unit_cost, i.batch_number, 
       it.item_name, it.item_code, c.category_name, d.dept_name 
FROM inventory i 
LEFT JOIN items it ON i.item_id = it.item_id 
LEFT JOIN item_categories c ON it.category_id = c.category_id
LEFT JOIN departments d ON i.department_id = d.department_id 
ORDER BY i.inventory_id DESC;

-- 6. 시퀀스 상태 확인
SELECT sequence_name, last_number FROM user_sequences 
WHERE sequence_name LIKE '%INVENTORY%' OR sequence_name LIKE '%ITEM%';
