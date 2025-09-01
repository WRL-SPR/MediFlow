-- ========================================
-- 대시보드 통계 테스트 스크립트
-- ========================================

-- 1. 현재 테이블 상태 확인
SELECT 'ITEMS' as table_name, COUNT(*) as row_count FROM items
UNION ALL
SELECT 'EMPLOYEES', COUNT(*) FROM employees WHERE status = 'ACTIVE'
UNION ALL
SELECT 'ORDERS', COUNT(*) FROM orders WHERE status = 'PENDING'
UNION ALL
SELECT 'INVENTORY_LOW', COUNT(*) FROM inventory i 
JOIN items it ON i.item_id = it.item_id 
WHERE i.current_stock <= 10;

-- 2. 테스트 데이터 추가 (필요한 경우)

-- 품목 추가
INSERT INTO items (item_code, item_name, category_id, item_description, unit_of_measure, unit_cost, min_stock_level, max_stock_level, created_by) 
VALUES ('TEST001', '테스트품목1', 1, '테스트용 품목', 'EA', 1000, 10, 100, 'SYSTEM');

-- 직원 추가 (ACTIVE 상태)
INSERT INTO employees (employee_code, first_name, last_name, email, phone, department_id, position_id, hire_date, status, created_by) 
VALUES ('EMP001', '홍', '길동', 'hong@test.com', '010-1234-5678', 1, 1, SYSDATE, 'ACTIVE', 'SYSTEM');

-- 주문 추가 (PENDING 상태)
INSERT INTO orders (order_code, supplier_id, order_date, total_amount, status, created_by) 
VALUES ('ORD001', 1, SYSDATE, 50000, 'PENDING', 'SYSTEM');

-- 재고 부족 품목 생성 (current_stock <= 10)
UPDATE inventory SET current_stock = 5 WHERE item_id = 1;

-- 3. 커밋
COMMIT;

-- 4. 업데이트된 통계 확인
SELECT 'ITEMS' as table_name, COUNT(*) as row_count FROM items
UNION ALL
SELECT 'EMPLOYEES', COUNT(*) FROM employees WHERE status = 'ACTIVE'
UNION ALL
SELECT 'ORDERS', COUNT(*) FROM orders WHERE status = 'PENDING'
UNION ALL
SELECT 'INVENTORY_LOW', COUNT(*) FROM inventory i 
JOIN items it ON i.item_id = it.item_id 
WHERE i.current_stock <= 10;

-- 5. 상세 데이터 확인
SELECT 'ITEMS' as type, item_name, item_code FROM items ORDER BY item_id DESC
UNION ALL
SELECT 'EMPLOYEES', first_name || ' ' || last_name, employee_code FROM employees WHERE status = 'ACTIVE' ORDER BY employee_id DESC
UNION ALL
SELECT 'ORDERS', order_code, status FROM orders WHERE status = 'PENDING' ORDER BY order_id DESC
UNION ALL
SELECT 'LOW_STOCK', it.item_name, '재고: ' || i.current_stock || '개' FROM inventory i 
JOIN items it ON i.item_id = it.item_id 
WHERE i.current_stock <= 10 ORDER BY i.current_stock ASC;
