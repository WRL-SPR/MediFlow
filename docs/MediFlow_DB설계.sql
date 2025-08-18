-- ========================================
-- MediFlow 데이터베이스 설계
-- 의료 업무 흐름 관리 시스템
-- ========================================

-- 사용자 생성 (오라클 관리자 계정에서 실행)
-- CREATE USER mediflow IDENTIFIED BY mediflow123;
-- GRANT CONNECT, RESOURCE TO mediflow;

-- ========================================
-- 시퀀스 생성
-- ========================================
CREATE SEQUENCE seq_department_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_position_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_user_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_employee_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_category_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_item_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_inventory_id START WITH 1 INCREMENT BY 1;
CREATE SEQUENCE seq_supplier_id START WITH 1 INCREMENT BY 1;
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
    dept_type VARCHAR2(20) NOT NULL CHECK (dept_type IN ('MEDICAL', 'ADMIN', 'SUPPORT')),
    budget NUMBER(15,2) DEFAULT 0,
    manager_id NUMBER,
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N')),
    created_date DATE DEFAULT SYSDATE
);

-- 직급 테이블
CREATE TABLE positions (
    position_id NUMBER DEFAULT seq_position_id.NEXTVAL PRIMARY KEY,
    position_name VARCHAR2(100) NOT NULL,
    position_level NUMBER NOT NULL,
    base_salary_min NUMBER(10,2),
    base_salary_max NUMBER(10,2),
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N')),
    created_date DATE DEFAULT SYSDATE
);

-- 직원 테이블
CREATE TABLE employees (
    employee_id NUMBER DEFAULT seq_employee_id.NEXTVAL PRIMARY KEY,
    emp_no VARCHAR2(20) UNIQUE NOT NULL,
    name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100),
    phone VARCHAR2(20),
    hire_date DATE NOT NULL,
    department_id NUMBER NOT NULL,
    position_id NUMBER NOT NULL,
    base_salary NUMBER(10,2) NOT NULL,
    employment_type VARCHAR2(20) NOT NULL CHECK (employment_type IN ('FULL_TIME', 'PART_TIME', 'CONTRACT')),
    status VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'LEAVE', 'RESIGN')),
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_emp_department FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CONSTRAINT fk_emp_position FOREIGN KEY (position_id) REFERENCES positions(position_id)
);

-- 부서 매니저 외래키 추가
ALTER TABLE departments ADD CONSTRAINT fk_dept_manager 
FOREIGN KEY (manager_id) REFERENCES employees(employee_id);

-- 사용자 테이블
CREATE TABLE users (
    user_id NUMBER DEFAULT seq_user_id.NEXTVAL PRIMARY KEY,
    username VARCHAR2(50) UNIQUE NOT NULL,
    password VARCHAR2(255) NOT NULL,
    role VARCHAR2(20) NOT NULL CHECK (role IN ('ADMIN', 'MANAGER', 'STAFF')),
    employee_id NUMBER,
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N')),
    last_login DATE,
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_user_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id)
);

-- 물품 카테고리 테이블
CREATE TABLE item_categories (
    category_id NUMBER DEFAULT seq_category_id.NEXTVAL PRIMARY KEY,
    category_code VARCHAR2(20) UNIQUE NOT NULL,
    category_name VARCHAR2(100) NOT NULL,
    description VARCHAR2(500),
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N')),
    created_date DATE DEFAULT SYSDATE
);

-- 공급업체 테이블
CREATE TABLE suppliers (
    supplier_id NUMBER DEFAULT seq_supplier_id.NEXTVAL PRIMARY KEY,
    supplier_code VARCHAR2(20) UNIQUE NOT NULL,
    supplier_name VARCHAR2(200) NOT NULL,
    contact_person VARCHAR2(100),
    phone VARCHAR2(20),
    email VARCHAR2(100),
    address VARCHAR2(500),
    status VARCHAR2(20) DEFAULT 'ACTIVE' CHECK (status IN ('ACTIVE', 'INACTIVE')),
    created_date DATE DEFAULT SYSDATE
);

-- 물품 테이블
CREATE TABLE items (
    item_id NUMBER DEFAULT seq_item_id.NEXTVAL PRIMARY KEY,
    item_code VARCHAR2(30) UNIQUE NOT NULL,
    item_name VARCHAR2(200) NOT NULL,
    category_id NUMBER NOT NULL,
    unit VARCHAR2(20) NOT NULL DEFAULT '개',
    unit_cost NUMBER(10,2),
    min_stock_level NUMBER DEFAULT 0,
    max_stock_level NUMBER,
    item_type VARCHAR2(20) CHECK (item_type IN ('MEDICINE', 'EQUIPMENT', 'SUPPLY', 'CONSUMABLE')),
    is_active CHAR(1) DEFAULT 'Y' CHECK (is_active IN ('Y', 'N')),
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_item_category FOREIGN KEY (category_id) REFERENCES item_categories(category_id)
);

-- 재고 테이블
CREATE TABLE inventory (
    inventory_id NUMBER DEFAULT seq_inventory_id.NEXTVAL PRIMARY KEY,
    item_id NUMBER NOT NULL,
    department_id NUMBER NOT NULL,
    current_stock NUMBER DEFAULT 0 CHECK (current_stock >= 0),
    reserved_stock NUMBER DEFAULT 0 CHECK (reserved_stock >= 0),
    available_stock NUMBER DEFAULT 0,
    location_code VARCHAR2(20),
    unit_cost NUMBER(10,2),
    last_updated DATE DEFAULT SYSDATE,
    CONSTRAINT fk_inventory_item FOREIGN KEY (item_id) REFERENCES items(item_id),
    CONSTRAINT fk_inventory_dept FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CONSTRAINT uk_inventory UNIQUE (item_id, department_id)
);

-- 주문 테이블
CREATE TABLE orders (
    order_id NUMBER DEFAULT seq_order_id.NEXTVAL PRIMARY KEY,
    order_no VARCHAR2(30) UNIQUE NOT NULL,
    department_id NUMBER NOT NULL,
    supplier_id NUMBER,
    ordered_by NUMBER NOT NULL,
    approved_by NUMBER,
    order_date DATE DEFAULT SYSDATE,
    required_date DATE,
    approved_date DATE,
    status VARCHAR2(20) DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED', 'COMPLETED')),
    total_amount NUMBER(15,2) DEFAULT 0,
    notes CLOB,
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_order_dept FOREIGN KEY (department_id) REFERENCES departments(department_id),
    CONSTRAINT fk_order_supplier FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    CONSTRAINT fk_order_orderer FOREIGN KEY (ordered_by) REFERENCES employees(employee_id),
    CONSTRAINT fk_order_approver FOREIGN KEY (approved_by) REFERENCES employees(employee_id)
);

-- 주문 상세 테이블
CREATE TABLE order_items (
    order_item_id NUMBER DEFAULT seq_order_item_id.NEXTVAL PRIMARY KEY,
    order_id NUMBER NOT NULL,
    item_id NUMBER NOT NULL,
    ordered_quantity NUMBER NOT NULL CHECK (ordered_quantity > 0),
    unit_price NUMBER(10,2) NOT NULL,
    line_total NUMBER(12,2) NOT NULL,
    CONSTRAINT fk_order_item_order FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE,
    CONSTRAINT fk_order_item_item FOREIGN KEY (item_id) REFERENCES items(item_id)
);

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
    net_pay NUMBER(10,2) NOT NULL,
    pay_date DATE,
    status VARCHAR2(20) DEFAULT 'CALCULATED' CHECK (status IN ('CALCULATED', 'PAID')),
    created_date DATE DEFAULT SYSDATE,
    CONSTRAINT fk_payroll_employee FOREIGN KEY (employee_id) REFERENCES employees(employee_id),
    CONSTRAINT uk_payroll_emp_month UNIQUE (employee_id, pay_year, pay_month)
);

-- ========================================
-- 인덱스 생성
-- ========================================
CREATE INDEX idx_employees_dept ON employees(department_id);
CREATE INDEX idx_items_category ON items(category_id);
CREATE INDEX idx_inventory_item ON inventory(item_id);
CREATE INDEX idx_orders_date ON orders(order_date);
CREATE INDEX idx_payrolls_emp_date ON payrolls(employee_id, pay_year, pay_month);

-- ========================================
-- 초기 데이터 삽입
-- ========================================

-- 직급 데이터
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('사원', 1, 2500000, 3000000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('대리', 3, 3500000, 4000000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('과장', 4, 4000000, 5000000);
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max) VALUES ('부장', 6, 6000000, 8000000);

-- 부서 데이터
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('ADM001', '관리부', 'ADMIN', 50000000);
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('MED001', '내과', 'MEDICAL', 100000000);
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('MED002', '외과', 'MEDICAL', 150000000);
INSERT INTO departments (dept_code, dept_name, dept_type, budget) VALUES ('SUP001', '약국', 'SUPPORT', 200000000);

-- 관리자 직원 등록
INSERT INTO employees (emp_no, name, email, phone, hire_date, department_id, position_id, base_salary, employment_type) 
VALUES ('EMP001', '시스템관리자', 'admin@mediflow.com', '02-1234-5678', SYSDATE, 1, 4, 6000000, 'FULL_TIME');

-- 관리자 계정
INSERT INTO users (username, password, role, employee_id) 
VALUES ('admin', 'admin123', 'ADMIN', 1);

-- 물품 카테고리
INSERT INTO item_categories (category_code, category_name, description) VALUES ('MED', '약품', '의약품 전체');
INSERT INTO item_categories (category_code, category_name, description) VALUES ('EQP', '의료기기', '의료장비 및 기기');
INSERT INTO item_categories (category_code, category_name, description) VALUES ('SUP', '의료소모품', '일회용 의료용품');
INSERT INTO item_categories (category_code, category_name, description) VALUES ('OFF', '사무용품', '사무 관련 소모품');

-- 공급업체
INSERT INTO suppliers (supplier_code, supplier_name, contact_person, phone, email) 
VALUES ('SUP001', '대한의료용품', '김담당', '02-1111-2222', 'contact@medical.co.kr');
INSERT INTO suppliers (supplier_code, supplier_name, contact_person, phone, email) 
VALUES ('SUP002', '글로벌약품회사', '이부장', '02-3333-4444', 'sales@global-med.com');

-- 샘플 물품
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, item_type) 
VALUES ('MED001', '타이레놀 500mg', 1, '정', 50.0, 1000, 'MEDICINE');
INSERT INTO items (item_code, item_name, category_id, unit, unit_cost, min_stock_level, item_type) 
VALUES ('SUP001', '일회용 주사기 5ml', 3, '개', 150.0, 500, 'CONSUMABLE');

COMMIT;

SELECT 'MediFlow 데이터베이스 설치 완료!' as message FROM DUAL;
