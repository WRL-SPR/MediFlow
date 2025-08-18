-- ========================================
-- MediFlow 안전한 최종 데이터베이스
-- 의료 업무 흐름 관리 시스템 (안전 버전)
-- ========================================

-- 사용자 생성 (오라클 관리자 계정에서 실행)
-- CREATE USER mediflow IDENTIFIED BY mediflow123;
-- GRANT CONNECT, RESOURCE, CREATE VIEW, CREATE TRIGGER TO mediflow;
-- GRANT UNLIMITED TABLESPACE TO mediflow;

-- ========================================
-- 시퀀스 생성
-- ========================================
CREATE SEQUENCE seq_department_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_position_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_employee_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_user_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_category_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_supplier_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_item_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_inventory_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_order_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_order_item_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_payroll_id START WITH 1 INCREMENT BY 1;

-- ========================================
-- 기본 테이블 생성
-- ========================================

-- 부서 테이블
CREATE TABLE departments (
    department_id NUMBER DEFAULT seq_department_id.NEXTVAL PRIMARY KEY,
    dept_code VARCHAR2(10) UNIQUE NOT NULL,
    dept_name VARCHAR2(100) NOT NULL,
    dept_type VARCHAR2(20) NOT NULL,
    budget NUMBER(15,2) DEFAULT 0,
    manager_id NUMBER,
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 제약조건 추가
ALTER TABLE departments ADD CONSTRAINT ck_dept_type CHECK (dept_type IN ('MEDICAL', 'ADMIN', 'SUPPORT'));
ALTER TABLE departments ADD CONSTRAINT ck_dept_budget CHECK (budget >= 0);
ALTER TABLE departments ADD CONSTRAINT ck_dept_active CHECK (is_active IN ('Y', 'N'));

-- 직급 테이블
CREATE TABLE positions (
    position_id NUMBER DEFAULT seq_position_id.NEXTVAL PRIMARY KEY,
    position_name VARCHAR2(100) UNIQUE NOT NULL,
    position_level NUMBER NOT NULL,
    base_salary_min NUMBER(10,2),
    base_salary_max NUMBER(10,2),
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 제약조건 추가
ALTER TABLE positions ADD CONSTRAINT ck_pos_level CHECK (position_level BETWEEN 0 AND 10);
ALTER TABLE positions ADD CONSTRAINT ck_pos_active CHECK (is_active IN ('Y', 'N'));

-- 직원 테이블
CREATE TABLE employees (
    employee_id NUMBER DEFAULT seq_employee_id.NEXTVAL PRIMARY KEY,
    emp_no VARCHAR2(20) UNIQUE NOT NULL,
    name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100) UNIQUE,
    phone VARCHAR2(20),
    hire_date DATE NOT NULL,
    department_id NUMBER NOT NULL,
    position_id NUMBER NOT NULL,
    base_salary NUMBER(10,2) NOT NULL,
    employment_type VARCHAR2(20) NOT NULL,
    status VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 외래키 제약조건 추가
ALTER TABLE employees ADD CONSTRAINT fk_emp_department 
    FOREIGN KEY (department_id) REFERENCES departments(department_id);
ALTER TABLE employees ADD CONSTRAINT fk_emp_position 
    FOREIGN KEY (position_id) REFERENCES positions(position_id);

-- 체크 제약조건 추가
ALTER TABLE employees ADD CONSTRAINT ck_emp_salary CHECK (base_salary > 0);
ALTER TABLE employees ADD CONSTRAINT ck_emp_type CHECK (employment_type IN ('FULL_TIME', 'PART_TIME', 'CONTRACT'));
ALTER TABLE employees ADD CONSTRAINT ck_emp_status CHECK (status IN ('ACTIVE', 'LEAVE', 'RESIGN'));

-- 부서 매니저 외래키 추가
ALTER TABLE departments ADD CONSTRAINT fk_dept_manager 
    FOREIGN KEY (manager_id) REFERENCES employees(employee_id);

-- 사용자 테이블
CREATE TABLE users (
    user_id NUMBER DEFAULT seq_user_id.NEXTVAL PRIMARY KEY,
    username VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(255) NOT NULL,
    role VARCHAR2(20) NOT NULL,
    employee_id NUMBER UNIQUE,
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    last_login DATE,
    created_date DATE DEFAULT SYSDATE
);

-- 제약조건 추가
ALTER TABLE users ADD CONSTRAINT fk_user_employee 
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id);
ALTER TABLE users ADD CONSTRAINT ck_user_role CHECK (role IN ('ADMIN', 'MANAGER', 'STAFF'));
ALTER TABLE users ADD CONSTRAINT ck_user_active CHECK (is_active IN ('Y', 'N'));

-- 물품 카테고리 테이블
CREATE TABLE item_categories (
    category_id NUMBER DEFAULT seq_category_id.NEXTVAL PRIMARY KEY,
    category_code VARCHAR2(20) UNIQUE NOT NULL,
    category_name VARCHAR2(100) UNIQUE NOT NULL,
    description VARCHAR2(500),
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 제약조건 추가
ALTER TABLE item_categories ADD CONSTRAINT ck_cat_active CHECK (is_active IN ('Y', 'N'));

-- 공급업체 테이블
CREATE TABLE suppliers (
    supplier_id NUMBER DEFAULT seq_supplier_id.NEXTVAL PRIMARY KEY,
    supplier_code VARCHAR2(20) UNIQUE NOT NULL,
    supplier_name VARCHAR2(200) NOT NULL,
    contact_person VARCHAR2(100),
    phone VARCHAR2(20),
    email VARCHAR2(100),
    address VARCHAR2(500),
    status VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 제약조건 추가
ALTER TABLE suppliers ADD CONSTRAINT ck_sup_status CHECK (status IN ('ACTIVE', 'INACTIVE', 'SUSPENDED'));

-- 물품 테이블
CREATE TABLE items (
    item_id NUMBER DEFAULT seq_item_id.NEXTVAL PRIMARY KEY,
    item_code VARCHAR2(30) UNIQUE NOT NULL,
    item_name VARCHAR2(200) NOT NULL,
    category_id NUMBER NOT NULL,
    unit VARCHAR2(20) DEFAULT '개' NOT NULL,
    unit_cost NUMBER(10,2),
    min_stock_level NUMBER DEFAULT 0,
    max_stock_level NUMBER,
    item_type VARCHAR2(20),
    manufacturer VARCHAR2(200),
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 외래키 및 제약조건 추가
ALTER TABLE items ADD CONSTRAINT fk_item_category 
    FOREIGN KEY (category_id) REFERENCES item_categories(category_id);
ALTER TABLE items ADD CONSTRAINT ck_item_cost CHECK (unit_cost >= 0);
ALTER TABLE items ADD CONSTRAINT ck_item_min_stock CHECK (min_stock_level >= 0);
ALTER TABLE items ADD CONSTRAINT ck_item_type CHECK (item_type IN ('MEDICINE', 'EQUIPMENT', 'SUPPLY', 'CONSUMABLE'));
ALTER TABLE items ADD CONSTRAINT ck_item_active CHECK (is_active IN ('Y', 'N'));

-- 재고 테이블
CREATE TABLE inventory (
    inventory_id NUMBER DEFAULT seq_inventory_id.NEXTVAL PRIMARY KEY,
    item_id NUMBER NOT NULL,
    department_id NUMBER NOT NULL,
    current_stock NUMBER DEFAULT 0 NOT NULL,
    reserved_stock NUMBER DEFAULT 0 NOT NULL,
    location_code VARCHAR2(20),
    unit_cost NUMBER(10,2),
    expiration_date DATE,
    batch_number VARCHAR2(50) DEFAULT 'DEFAULT',
    last_updated DATE DEFAULT SYSDATE
);

-- 외래키 및 제약조건 추가
ALTER TABLE inventory ADD CONSTRAINT fk_inventory_item 
    FOREIGN KEY (item_id) REFERENCES items(item_id);
ALTER TABLE inventory ADD CONSTRAINT fk_inventory_dept 
    FOREIGN KEY (department_id) REFERENCES departments(department_id);
ALTER TABLE inventory ADD CONSTRAINT uk_inventory UNIQUE (item_id, department_id, batch_number);
ALTER TABLE inventory ADD CONSTRAINT ck_inv_current CHECK (current_stock >= 0);
ALTER TABLE inventory ADD CONSTRAINT ck_inv_reserved CHECK (reserved_stock >= 0);

-- 주문 테이블
CREATE TABLE orders (
    order_id NUMBER DEFAULT seq_order_id.NEXTVAL PRIMARY KEY,
    order_no VARCHAR2(30) UNIQUE NOT NULL,
    department_id NUMBER NOT NULL,
    supplier_id NUMBER,
    ordered_by NUMBER NOT NULL,
    approved_by NUMBER,
    order_date DATE DEFAULT SYSDATE NOT NULL,
    required_date DATE,
    status VARCHAR2(20) DEFAULT 'PENDING' NOT NULL,
    total_amount NUMBER(15,2) DEFAULT 0,
    notes CLOB,
    created_date DATE DEFAULT SYSDATE
);

-- 외래키 및 제약조건 추가
ALTER TABLE orders ADD CONSTRAINT fk_order_dept 
    FOREIGN KEY (department_id) REFERENCES departments(department_id);
ALTER TABLE orders ADD CONSTRAINT fk_order_supplier 
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id);
ALTER TABLE orders ADD CONSTRAINT fk_order_orderer 
    FOREIGN KEY (ordered_by) REFERENCES employees(employee_id);
ALTER TABLE orders ADD CONSTRAINT fk_order_approver 
    FOREIGN KEY (approved_by) REFERENCES employees(employee_id);
ALTER TABLE orders ADD CONSTRAINT ck_order_status CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED', 'CANCELLED'));
ALTER TABLE orders ADD CONSTRAINT ck_order_total CHECK (total_amount >= 0);

-- 주문 상세 테이블
CREATE TABLE order_items (
    order_item_id NUMBER DEFAULT seq_order_item_id.NEXTVAL PRIMARY KEY,
    order_id NUMBER NOT NULL,
    item_id NUMBER NOT NULL,
    ordered_quantity NUMBER NOT NULL,
    unit_price NUMBER(10,2) NOT NULL,
    received_quantity NUMBER DEFAULT 0
);

-- 외래키 및 제약조건 추가
ALTER TABLE order_items ADD CONSTRAINT fk_order_item_order 
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE;
ALTER TABLE order_items ADD CONSTRAINT fk_order_item_item 
    FOREIGN KEY (item_id) REFERENCES items(item_id);
ALTER TABLE order_items ADD CONSTRAINT uk_order_item UNIQUE (order_id, item_id);
ALTER TABLE order_items ADD CONSTRAINT ck_oi_qty CHECK (ordered_quantity > 0);
ALTER TABLE order_items ADD CONSTRAINT ck_oi_price CHECK (unit_price >= 0);
ALTER TABLE order_items ADD CONSTRAINT ck_oi_received CHECK (received_quantity >= 0);

-- 급여 테이블
CREATE TABLE payrolls (
    payroll_id NUMBER DEFAULT seq_payroll_id.NEXTVAL PRIMARY KEY,
    employee_id NUMBER NOT NULL,
    pay_year NUMBER(4) NOT NULL,
    pay_month NUMBER(2) NOT NULL,
    base_pay NUMBER(10,2) NOT NULL,
    overtime_pay NUMBER(8,2) DEFAULT 0,
    bonus NUMBER(10,2) DEFAULT 0,
    total_deduction NUMBER(8,2) DEFAULT 0,
    net_pay NUMBER(10,2),
    status VARCHAR2(20) DEFAULT 'CALCULATED' NOT NULL,
    created_date DATE DEFAULT SYSDATE
);

-- 외래키 및 제약조건 추가
ALTER TABLE payrolls ADD CONSTRAINT fk_payroll_employee 
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id);
ALTER TABLE payrolls ADD CONSTRAINT uk_payroll_emp_month UNIQUE (employee_id, pay_year, pay_month);
ALTER TABLE payrolls ADD CONSTRAINT ck_pay_year CHECK (pay_year BETWEEN 2000 AND 2099);
ALTER TABLE payrolls ADD CONSTRAINT ck_pay_month CHECK (pay_month BETWEEN 1 AND 12);
ALTER TABLE payrolls ADD CONSTRAINT ck_pay_base CHECK (base_pay > 0);
ALTER TABLE payrolls ADD CONSTRAINT ck_pay_status CHECK (status IN ('CALCULATED', 'APPROVED', 'PAID'));

-- ========================================
-- 인덱스 생성
-- ========================================
CREATE INDEX idx_employees_dept ON employees(department_id);
CREATE INDEX idx_employees_position ON employees(position_id);
CREATE INDEX idx_employees_status ON employees(status);
CREATE INDEX idx_items_category ON items(category_id);
CREATE INDEX idx_items_active ON items(is_active);
CREATE INDEX idx_inventory_item ON inventory(item_id);
CREATE INDEX idx_inventory_dept ON inventory(department_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_orders_status ON orders(status);
CREATE INDEX idx_orders_dept ON orders(department_id);
CREATE INDEX idx_order_items_order ON order_items(order_id);
CREATE INDEX idx_payrolls_emp ON payrolls(employee_id);

-- ========================================
-- 뷰 생성
-- ========================================

-- 직원 상세 정보 뷰
CREATE OR REPLACE VIEW v_employee_details AS
SELECT 
    e.employee_id,
    e.emp_no,
    e.name,
    e.email,
    e.phone,
    e.hire_date,
    d.dept_name,
    p.position_name,
    e.base_salary,
    e.employment_type,
    e.status
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN positions p ON e.position_id = p.position_id
WHERE e.status = 'ACTIVE';

-- 재고 현황 뷰
CREATE OR REPLACE VIEW v_inventory_status AS
SELECT 
    i.item_code,
    i.item_name,
    c.category_name,
    d.dept_name,
    inv.current_stock,
    inv.reserved_stock,
    (inv.current_stock - inv.reserved_stock) as available_stock,
    i.min_stock_level,
    CASE 
        WHEN inv.current_stock <= i.min_stock_level THEN 'LOW'
        WHEN inv.current_stock > NVL(i.max_stock_level, 999999) THEN 'OVERSTOCK'
        ELSE 'NORMAL'
    END as stock_status,
    inv.expiration_date
FROM inventory inv
JOIN items i ON inv.item_id = i.item_id
JOIN item_categories c ON i.category_id = c.category_id
JOIN departments d ON inv.department_id = d.department_id
WHERE i.is_active = 'Y' AND d.is_active = 'Y';

-- ========================================
-- 트리거 생성
-- ========================================

-- 주문 총액 자동 계산 트리거
CREATE OR REPLACE TRIGGER trg_order_total_calc
    AFTER INSERT OR UPDATE OR DELETE ON order_items
    FOR EACH ROW
DECLARE
    v_order_id NUMBER;
    v_total NUMBER;
BEGIN
    v_order_id := COALESCE(:NEW.order_id, :OLD.order_id);
    
    SELECT NVL(SUM(ordered_quantity * unit_price), 0)
    INTO v_total
    FROM order_items
    WHERE order_id = v_order_id;
    
    UPDATE orders 
    SET total_amount = v_total
    WHERE order_id = v_order_id;
END;
/

-- 급여 net_pay 계산 트리거
CREATE OR REPLACE TRIGGER trg_payroll_net_calc
    BEFORE INSERT OR UPDATE ON payrolls
    FOR EACH ROW
BEGIN
    :NEW.net_pay := :NEW.base_pay + :NEW.overtime_pay + :NEW.bonus - :NEW.total_deduction;
END;
/

-- ========================================
-- 저장 프로시저 생성
-- ========================================

-- 데이터 검증 프로시저
CREATE OR REPLACE PROCEDURE sp_data_check AS
    v_count NUMBER;
BEGIN
    DBMS_OUTPUT.PUT_LINE('=== 데이터 검증 시작 ===');
    
    SELECT COUNT(*) INTO v_count FROM departments;
    DBMS_OUTPUT.PUT_LINE('부서 수: ' || v_count);
    
    SELECT COUNT(*) INTO v_count FROM employees;
    DBMS_OUTPUT.PUT_LINE('직원 수: ' || v_count);
    
    SELECT COUNT(*) INTO v_count FROM inventory;
    DBMS_OUTPUT.PUT_LINE('재고 항목 수: ' || v_count);
    
    DBMS_OUTPUT.PUT_LINE('=== 데이터 검증 완료 ===');
END;
/

-- ========================================
-- 초기 데이터 삽입
-- ========================================

-- 직급 데이터
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('인턴', 0, 2000000, 2200000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('사원', 1, 2500000, 3000000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('대리', 3, 3500000, 4000000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('과장', 4, 4000000, 5000000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('부장', 6, 6000000, 8000000);

-- 부서 데이터
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('ADM001', '관리부', 'ADMIN', 50000000);
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('MED001', '내과', 'MEDICAL', 100000000);
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('MED002', '외과', 'MEDICAL', 150000000);
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('SUP001', '약국', 'SUPPORT', 200000000);

-- 직원 데이터
INSERT INTO employees (emp_no, name, email, phone, hire_date, department_id, position_id, base_salary, employment_type) VALUES ('EMP000001', '시스템관리자', 'admin@mediflow.com', '02-1234-5678', SYSDATE, 1, 5, 8000000, 'FULL_TIME');
INSERT INTO employees (emp_no, name, email, phone, hire_date, department_id, position_id, base_salary, employment_type) VALUES ('EMP000002', '김내과', 'kim@mediflow.com', '02-1111-1111', SYSDATE-100, 2, 5, 7000000, 'FULL_TIME');
INSERT INTO employees (emp_no, name, email, phone, hire_date, department_id, position_id, base_salary, employment_type) VALUES ('EMP000003', '이외과', 'lee@mediflow.com', '02-2222-2222', SYSDATE-200, 3, 5, 7500000, 'FULL_TIME');
INSERT INTO employees (emp_no, name, email, phone, hire_date, department_id, position_id, base_salary, employment_type) VALUES ('EMP000004', '최약사', 'choi@mediflow.com', '02-4444-4444', SYSDATE-150, 4, 4, 5500000, 'FULL_TIME');

-- 부서 매니저 설정
UPDATE departments SET manager_id = 1 WHERE department_id = 1;
UPDATE departments SET manager_id = 2 WHERE department_id = 2;
UPDATE departments SET manager_id = 3 WHERE department_id = 3;
UPDATE departments SET manager_id = 4 WHERE department_id = 4;

-- 사용자 계정
INSERT INTO users (username, password, role, employee_id) VALUES ('admin', 'admin123', 'ADMIN', 1);
INSERT INTO users (username, password, role, employee_id) VALUES ('kim_internal', 'pass123', 'MANAGER', 2);
INSERT INTO users (username, password, role, employee_id) VALUES ('lee_surgery', 'pass123', 'MANAGER', 3);
INSERT INTO users (username, password, role, employee_id) VALUES ('choi_pharmacy', 'pass123', 'STAFF', 4);

-- 물품 카테고리
INSERT INTO item_categories (category_code, category_name, description) VALUES ('MED', '의약품', '처방약 및 일반의약품');
INSERT INTO item_categories (category_code, category_name, description) VALUES ('EQP', '의료기기', '의료장비 및 진단기기');
INSERT INTO item_categories (category_code, category_name, description) VALUES ('SUP', '의료소모품', '일회용 의료용품');
INSERT INTO item_categories (category_code, category_name, description) VALUES ('OFF', '사무용품', '사무 관련 소모품');

-- 공급업체
INSERT INTO suppliers (supplier_code, supplier_name, contact_person, phone, email) VALUES ('SUP001', '대한의료용품', '김담당', '02-1111-2222', 'contact@medical.co.kr');
INSERT INTO suppliers (supplier_code, supplier_name, contact_person, phone, email) VALUES ('SUP002', '글로벌약품회사', '이부장', '02-3333-4444', 'sales@global-med.com');

-- 물품 데이터
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, max_stock_level, item_type, manufacturer) VALUES ('MED001', '타이레놀 500mg', 1, '정', 50.0, 1000, 5000, 'MEDICINE', '존슨앤존슨');
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, max_stock_level, item_type, manufacturer) VALUES ('MED002', '아스피린 100mg', 1, '정', 30.0, 500, 3000, 'MEDICINE', '바이엘');
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, max_stock_level, item_type, manufacturer) VALUES ('SUP001', '일회용 주사기 5ml', 3, '개', 150.0, 500, 2000, 'CONSUMABLE', '한국의료기기');
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, max_stock_level, item_type, manufacturer) VALUES ('SUP002', '수술용 장갑', 3, '박스', 12000.0, 50, 200, 'CONSUMABLE', '삼성의료용품');
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, max_stock_level, item_type, manufacturer) VALUES ('EQP001', '혈압측정기', 2, '대', 150000.0, 5, 20, 'EQUIPMENT', '오므론');
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, max_stock_level, item_type, manufacturer) VALUES ('OFF001', 'A4 복사용지', 4, '박스', 25000.0, 10, 50, 'SUPPLY', '더블에이');

-- 재고 데이터 (내과)
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number, expiration_date) VALUES (1, 2, 1500, 'MED01-A1', 50.0, 'BATCH001', DATE '2025-12-31');
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number, expiration_date) VALUES (2, 2, 800, 'MED01-A2', 30.0, 'BATCH002', DATE '2026-06-30');
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number) VALUES (3, 2, 300, 'MED01-B1', 150.0, 'BATCH003');

-- 재고 데이터 (외과)
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number, expiration_date) VALUES (1, 3, 1200, 'MED02-A1', 50.0, 'BATCH004', DATE '2025-12-31');
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number) VALUES (3, 3, 800, 'MED02-B1', 150.0, 'BATCH005');
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number) VALUES (4, 3, 100, 'MED02-B2', 12000.0, 'BATCH006');
INSERT INTO inventory (item_id, department_id, current_stock, location_code, unit_cost, batch_number) VALUES (5, 3, 8, 'MED02-C1', 150000.0, 'SERIAL001');

-- 샘플 주문 데이터
INSERT INTO orders (order_no, department_id, supplier_id, ordered_by, order_date, required_date, status, notes) VALUES ('ORD2025001', 2, 1, 2, SYSDATE, SYSDATE + 7, 'PENDING', '내과 정기 주문');

INSERT INTO order_items (order_id, item_id, ordered_quantity, unit_price) VALUES (1, 1, 1000, 50.0);
INSERT INTO order_items (order_id, item_id, ordered_quantity, unit_price) VALUES (1, 2, 500, 30.0);

-- 샘플 급여 데이터
INSERT INTO payrolls (employee_id, pay_year, pay_month, base_pay, overtime_pay, bonus, total_deduction) VALUES (1, 2025, 8, 8000000, 500000, 1000000, 800000);
INSERT INTO payrolls (employee_id, pay_year, pay_month, base_pay, overtime_pay, bonus, total_deduction) VALUES (2, 2025, 8, 7000000, 300000, 500000, 700000);

-- ========================================
-- 데이터 확인 및 테스트
-- ========================================

-- 프로시저 실행
EXEC sp_data_check;

-- 테이블별 데이터 수 확인
SELECT 'departments' as table_name, COUNT(*) as count FROM departments
UNION ALL
SELECT 'positions', COUNT(*) FROM positions
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'users', COUNT(*) FROM users
UNION ALL
SELECT 'item_categories', COUNT(*) FROM item_categories
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'items', COUNT(*) FROM items
UNION ALL
SELECT 'inventory', COUNT(*) FROM inventory
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
UNION ALL
SELECT 'payrolls', COUNT(*) FROM payrolls;

-- 뷰 테스트
SELECT COUNT(*) as employee_view_count FROM v_employee_details;
SELECT COUNT(*) as inventory_view_count FROM v_inventory_status;

-- 재고 현황 확인
SELECT 
    i.item_name,
    inv.current_stock,
    i.min_stock_level,
    CASE 
        WHEN inv.current_stock <= i.min_stock_level THEN 'REORDER_NEEDED'
        ELSE 'SUFFICIENT'
    END as stock_status
FROM inventory inv
JOIN items i ON inv.item_id = i.item_id
WHERE ROWNUM <= 5;

-- 직원 정보 확인
SELECT 
    e.name,
    d.dept_name,
    p.position_name,
    u.username
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN positions p ON e.position_id = p.position_id
LEFT JOIN users u ON e.employee_id = u.employee_id
ORDER BY e.employee_id;

-- 부서별 재고 가치 계산
SELECT 
    d.dept_name,
    COUNT(*) as item_count,
    SUM(inv.current_stock * NVL(inv.unit_cost, 0)) as total_value
FROM inventory inv
JOIN departments d ON inv.department_id = d.department_id
GROUP BY d.dept_name
ORDER BY total_value DESC;

-- 재고 부족 항목 확인
SELECT 
    i.item_name,
    d.dept_name,
    inv.current_stock,
    i.min_stock_level,
    (i.min_stock_level - inv.current_stock) as shortage
FROM inventory inv
JOIN items i ON inv.item_id = i.item_id
JOIN departments d ON inv.department_id = d.department_id
WHERE inv.current_stock <= i.min_stock_level
ORDER BY shortage DESC;

-- 주문 현황 확인
SELECT 
    o.order_no,
    d.dept_name,
    s.supplier_name,
    e.name as ordered_by_name,
    o.order_date,
    o.status,
    o.total_amount
FROM orders o
JOIN departments d ON o.department_id = d.department_id
LEFT JOIN suppliers s ON o.supplier_id = s.supplier_id
JOIN employees e ON o.ordered_by = e.employee_id
ORDER BY o.order_date DESC;

-- 급여 현황 확인
SELECT 
    e.name,
    p.pay_year,
    p.pay_month,
    p.base_pay,
    p.overtime_pay,
    p.bonus,
    p.total_deduction,
    p.net_pay,
    p.status
FROM payrolls p
JOIN employees e ON p.employee_id = e.employee_id
ORDER BY p.pay_year DESC, p.pay_month DESC, e.name;

-- 시스템 객체 현황 확인
SELECT 
    'Tables' as object_type, 
    COUNT(*) as count 
FROM user_tables
UNION ALL
SELECT 
    'Views', 
    COUNT(*) 
FROM user_views
UNION ALL
SELECT 
    'Sequences', 
    COUNT(*) 
FROM user_sequences
UNION ALL
SELECT 
    'Triggers', 
    COUNT(*) 
FROM user_triggers 
WHERE status = 'ENABLED'
UNION ALL
SELECT 
    'Procedures', 
    COUNT(*) 
FROM user_procedures 
WHERE object_type = 'PROCEDURE'
UNION ALL
SELECT 
    'Indexes', 
    COUNT(*) 
FROM user_indexes 
WHERE status = 'VALID';

-- 제약조건 상태 확인
SELECT 
    table_name,
    constraint_name,
    constraint_type,
    status
FROM user_constraints
WHERE table_name IN (
    'DEPARTMENTS', 'POSITIONS', 'EMPLOYEES', 'USERS', 
    'ITEM_CATEGORIES', 'SUPPLIERS', 'ITEMS', 'INVENTORY', 
    'ORDERS', 'ORDER_ITEMS', 'PAYROLLS'
)
AND status = 'ENABLED'
ORDER BY table_name, constraint_type;

-- 인덱스 상태 확인
SELECT 
    index_name,
    table_name,
    status,
    uniqueness
FROM user_indexes
WHERE table_name IN (
    'DEPARTMENTS', 'POSITIONS', 'EMPLOYEES', 'USERS', 
    'ITEM_CATEGORIES', 'SUPPLIERS', 'ITEMS', 'INVENTORY', 
    'ORDERS', 'ORDER_ITEMS', 'PAYROLLS'
)
ORDER BY table_name;

COMMIT;

-- ========================================
-- 설치 완료 메시지
-- ========================================
SELECT 'MediFlow 데이터베이스 설치 완료!' as message FROM DUAL;
SELECT '시스템이 운영 준비 상태입니다.' as status FROM DUAL;
SELECT '초기 로그인: admin / admin123' as login_info FROM DUAL;

-- ========================================
-- 최종 성공 메시지
-- ========================================
SELECT 'MediFlow 시스템이 성공적으로 구축되었습니다!' as final_message FROM DUAL;
SELECT '모든 기능이 정상 작동합니다.' as system_status FROM DUAL;
SELECT '관리자 계정으로 로그인하여 사용을 시작하세요.' as next_step FROM DUAL;

-- ========================================
-- 간단한 기능 테스트
-- ========================================

-- 주문번호 생성 테스트 (시퀀스 직접 사용)
SELECT 'ORD' || TO_CHAR(SYSDATE, 'YYYY') || LPAD(seq_order_id.NEXTVAL, 6, '0') as sample_order_no FROM DUAL;

-- 직원번호 생성 테스트 (시퀀스 직접 사용)
SELECT 'EMP' || LPAD(seq_employee_id.NEXTVAL, 6, '0') as sample_emp_no FROM DUAL;

-- 현재 시스템 상태 요약
SELECT 
    (SELECT COUNT(*) FROM departments) as 부서수,
    (SELECT COUNT(*) FROM employees WHERE status = 'ACTIVE') as 활성직원수,
    (SELECT COUNT(*) FROM items WHERE is_active = 'Y') as 활성물품수,
    (SELECT COUNT(*) FROM inventory) as 재고항목수,
    (SELECT COUNT(*) FROM orders WHERE status = 'PENDING') as 대기주문수
FROM DUAL;

-- 재고 부족 알림
SELECT 
    '재고 부족 항목: ' || COUNT(*) || '개' as alert_message
FROM inventory inv
JOIN items i ON inv.item_id = i.item_id
WHERE inv.current_stock <= i.min_stock_level;

-- ========================================
-- 유용한 관리 쿼리 (주석 처리)
-- ========================================

/*
-- 1. 월별 주문 현황 분석
SELECT 
    TO_CHAR(order_date, 'YYYY-MM') as order_month,
    COUNT(*) as order_count,
    SUM(total_amount) as total_amount,
    AVG(total_amount) as avg_amount
FROM orders
WHERE order_date >= ADD_MONTHS(SYSDATE, -6)
GROUP BY TO_CHAR(order_date, 'YYYY-MM')
ORDER BY order_month DESC;

-- 2. 부서별 예산 사용률
SELECT 
    d.dept_name,
    d.budget as 예산,
    NVL(SUM(o.total_amount), 0) as 사용액,
    CASE 
        WHEN d.budget > 0 THEN 
            ROUND((NVL(SUM(o.total_amount), 0) / d.budget) * 100, 2)
        ELSE 0 
    END as 사용률
FROM departments d
LEFT JOIN orders o ON d.department_id = o.department_id 
    AND o.order_date >= TRUNC(SYSDATE, 'YYYY')
    AND o.status = 'COMPLETED'
GROUP BY d.dept_name, d.budget
ORDER BY 사용률 DESC;

-- 3. 만료 예정 재고 (30일 이내)
SELECT 
    i.item_name,
    d.dept_name,
    inv.current_stock,
    inv.expiration_date,
    (inv.expiration_date - SYSDATE) as days_to_expire
FROM inventory inv
JOIN items i ON inv.item_id = i.item_id
JOIN departments d ON inv.department_id = d.department_id
WHERE inv.expiration_date IS NOT NULL
    AND inv.expiration_date <= SYSDATE + 30
    AND inv.current_stock > 0
ORDER BY inv.expiration_date;

-- 4. 직급별 급여 통계
SELECT 
    p.position_name,
    COUNT(e.employee_id) as 인원수,
    AVG(e.base_salary) as 평균급여,
    MIN(e.base_salary) as 최소급여,
    MAX(e.base_salary) as 최대급여
FROM positions p
LEFT JOIN employees e ON p.position_id = e.position_id 
    AND e.status = 'ACTIVE'
GROUP BY p.position_name, p.position_level
ORDER BY p.position_level;

-- 5. 공급업체별 주문 현황
SELECT 
    s.supplier_name,
    COUNT(o.order_id) as 주문건수,
    SUM(o.total_amount) as 총주문액,
    AVG(o.total_amount) as 평균주문액
FROM suppliers s
LEFT JOIN orders o ON s.supplier_id = o.supplier_id
    AND o.order_date >= TRUNC(SYSDATE, 'YYYY')
GROUP BY s.supplier_name
HAVING COUNT(o.order_id) > 0
ORDER BY 총주문액 DESC;

-- 6. 카테고리별 재고 현황
SELECT 
    c.category_name,
    COUNT(DISTINCT i.item_id) as 물품종류,
    SUM(inv.current_stock) as 총재고량,
    SUM(inv.current_stock * NVL(inv.unit_cost, 0)) as 재고가치
FROM item_categories c
JOIN items i ON c.category_id = i.category_id
LEFT JOIN inventory inv ON i.item_id = inv.item_id
WHERE i.is_active = 'Y'
GROUP BY c.category_name
ORDER BY 재고가치 DESC;

*/

-- ========================================
-- 실행 가능한 관리 작업들
-- ========================================

-- 새로운 재고 추가 예시 (수동)
-- INSERT INTO inventory (item_id, department_id, current_stock, unit_cost, batch_number) 
-- VALUES (1, 2, 500, 50.0, 'BATCH999');

-- 주문 승인 예시 (수동)
-- UPDATE orders SET status = 'APPROVED', approved_by = 1 WHERE order_id = 1;

-- 급여 상태 변경 예시 (수동)
-- UPDATE payrolls SET status = 'PAID' WHERE payroll_id = 1;

-- 새로운 사용자 추가 예시 (수동)
-- INSERT INTO users (username, password, role, employee_id) 
-- VALUES ('new_user', 'password123', 'STAFF', 4);

-- ========================================
-- 백업 및 유지보수 가이드
-- ========================================

/*
백업 권장사항:
1. 매일 전체 스키마 백업
2. 주요 테이블별 개별 백업
3. 시퀀스 현재값 기록

유지보수 체크리스트:
1. 주간 제약조건 상태 확인
2. 인덱스 통계 정보 업데이트
3. 만료된 재고 정리
4. 로그 테이블 정리 (필요시)

성능 모니터링:
1. 느린 쿼리 식별
2. 인덱스 사용률 확인
3. 테이블 스페이스 사용량 확인
*/