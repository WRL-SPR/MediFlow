-- ========================================
-- MediFlow 재고 테이블 디버깅 및 수정 스크립트
-- ========================================

-- 1. 현재 테이블 구조 확인
DESC inventory;
DESC items;
DESC departments;

-- 2. 테이블 데이터 확인
SELECT COUNT(*) FROM inventory;
SELECT COUNT(*) FROM items;
SELECT COUNT(*) FROM departments;

-- 3. 재고 테이블에 테스트 데이터 추가
INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) 
VALUES ('TEST', '테스트부서', 'ADMIN', 1000000, '테스트용 부서', 'SYSTEM');

INSERT INTO item_categories (category_code, category_name, description, created_by) 
VALUES ('TEST', '테스트카테고리', '테스트용 카테고리', 'SYSTEM');

INSERT INTO items (item_code, item_name, category_id, item_description, unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) 
VALUES ('TEST001', '테스트품목1', 1, '테스트용 품목', 'EA', 1000, 10, 100, 'SYSTEM');

INSERT INTO items (item_code, item_name, category_id, item_description, unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) 
VALUES ('TEST002', '테스트품목2', 1, '테스트용 품목2', 'EA', 2000, 5, 50, 'SYSTEM');

INSERT INTO inventory (item_id, department_id, current_stock, reserved_stock, location_code, unit_cost, created_by) 
VALUES (1, 1, 25, 5, 'A-01-01', 1000, 'SYSTEM');

INSERT INTO inventory (item_id, department_id, current_stock, reserved_stock, location_code, unit_cost, created_by) 
VALUES (2, 1, 8, 2, 'A-01-02', 2000, 'SYSTEM');

-- 4. 조인 쿼리 테스트
SELECT i.inventory_id, i.item_id, i.department_id, 
       i.current_stock, i.reserved_stock, i.location_code, 
       i.unit_cost, i.expiration_date, i.batch_number, 
       i.last_updated, i.created_date, i.updated_date, 
       it.item_name, d.dept_name 
FROM inventory i 
LEFT JOIN items it ON i.item_id = it.item_id 
LEFT JOIN departments d ON i.department_id = d.department_id 
ORDER BY i.last_updated DESC;

-- 5. 재고 부족 품목 조회 테스트
SELECT i.inventory_id, i.item_id, i.department_id, 
       i.current_stock, i.reserved_stock, i.location_code, 
       i.unit_cost, i.expiration_date, i.batch_number, 
       i.last_updated, i.created_date, i.updated_date, 
       it.item_name, d.dept_name 
FROM inventory i 
LEFT JOIN items it ON i.item_id = it.item_id 
LEFT JOIN departments d ON i.department_id = d.department_id 
WHERE i.current_stock <= 10 
ORDER BY i.current_stock ASC;

-- 6. 커밋
COMMIT;
