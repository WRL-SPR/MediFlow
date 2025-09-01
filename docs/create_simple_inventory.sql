-- ========================================
-- 간단한 재고 테스트 데이터 생성 스크립트
-- ========================================

-- 1. 기본 부서 생성
INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) 
VALUES ('GEN', '일반과', 'MEDICAL', 1000000, '일반 진료과', 'SYSTEM');

-- 2. 기본 카테고리 생성
INSERT INTO item_categories (category_code, category_name, description, created_by) 
VALUES ('MED', '의약품', '일반 의약품', 'SYSTEM');

-- 3. 기본 품목 생성
INSERT INTO items (item_code, item_name, category_id, item_description, unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) 
VALUES ('MED001', '아스피린', 1, '진통제', 'TAB', 50, 10, 100, 'SYSTEM');

INSERT INTO items (item_code, item_name, category_id, item_description, unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) 
VALUES ('MED002', '마스크', 1, '일회용 마스크', 'EA', 100, 20, 200, 'SYSTEM');

-- 4. 기본 재고 생성
INSERT INTO inventory (item_id, department_id, current_stock, reserved_stock, location_code, unit_cost, created_by) 
VALUES (1, 1, 25, 0, 'A-01-01', 50, 'SYSTEM');

INSERT INTO inventory (item_id, department_id, current_stock, reserved_stock, location_code, unit_cost, created_by) 
VALUES (2, 1, 8, 0, 'A-01-02', 100, 'SYSTEM');

-- 5. 커밋
COMMIT;

-- 6. 테스트 쿼리 실행
SELECT i.inventory_id, i.item_id, i.department_id, 
       i.current_stock, i.reserved_stock, i.location_code, 
       i.unit_cost, i.batch_number, 
       it.item_name, d.dept_name 
FROM inventory i 
LEFT JOIN items it ON i.item_id = it.item_id 
LEFT JOIN departments d ON i.department_id = d.department_id 
ORDER BY i.inventory_id DESC;
