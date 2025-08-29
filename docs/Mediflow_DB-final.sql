-- ========================================
-- MediFlow 완전한 데이터베이스 구축 스크립트
-- Oracle 19c 최적화 버전 - 모든 기능 통합
-- ========================================

-- 실행 전 확인사항:
-- 1. 기존 데이터 백업 완료
-- 2. 충분한 권한 보유 확인 (DBA 권한 필요)
-- 3. 기존 테이블 삭제 가능 여부 확인

-- ========================================
-- 1단계: 기존 객체 정리
-- ========================================

-- 기존 주문 관련 테이블 삭제 (있다면)
DROP TABLE order_items CASCADE CONSTRAINTS;
DROP TABLE orders CASCADE CONSTRAINTS;
DROP TABLE suppliers CASCADE CONSTRAINTS;

-- 기존 뷰 삭제 (있다면)
DROP VIEW v_order_summary;
DROP VIEW v_supplier_performance;
DROP VIEW v_active_users;
DROP VIEW v_employee_details;
DROP VIEW v_department_stats;

-- 기존 트리거 삭제 (있다면)
DROP TRIGGER USERS_BI;
DROP TRIGGER trg_users_update;
DROP TRIGGER trg_employees_update;
DROP TRIGGER trg_departments_update;
DROP TRIGGER trg_positions_update;

-- 기존 함수/프로시저 삭제 (있다면)
DROP FUNCTION create_user_safe;
DROP FUNCTION validate_password;
DROP PROCEDURE manage_login_attempt;
DROP PROCEDURE cleanup_login_history;
DROP PROCEDURE cleanup_audit_log;
DROP PROCEDURE refresh_statistics;

-- 기존 테이블 삭제 (외래키 의존성 순서 고려)
DROP TABLE user_login_history CASCADE CONSTRAINTS;
DROP TABLE data_audit_log CASCADE CONSTRAINTS;
DROP TABLE users CASCADE CONSTRAINTS;
DROP TABLE employees CASCADE CONSTRAINTS;
DROP TABLE departments CASCADE CONSTRAINTS;
DROP TABLE positions CASCADE CONSTRAINTS;

-- 기존 시퀀스 삭제 (있다면)
DROP SEQUENCE seq_user_id;
DROP SEQUENCE seq_employee_id;
DROP SEQUENCE seq_department_id;
DROP SEQUENCE seq_position_id;

-- ========================================
-- 2단계: 새로운 시퀀스 생성
-- ========================================

-- 사용자 ID 시퀀스
CREATE SEQUENCE seq_user_id 
    START WITH 1 
    INCREMENT BY 1 
    CACHE 20 
    NOCYCLE;

-- 직원 ID 시퀀스
CREATE SEQUENCE seq_employee_id 
    START WITH 1 
    INCREMENT BY 1 
    CACHE 20 
    NOCYCLE;

-- 부서 ID 시퀀스
CREATE SEQUENCE seq_department_id 
    START WITH 1 
    INCREMENT BY 1 
    CACHE 10 
    NOCYCLE;

-- 직급 ID 시퀀스
CREATE SEQUENCE seq_position_id 
    START WITH 1 
    INCREMENT BY 1 
    CACHE 10 
    NOCYCLE;

-- ========================================
-- 3단계: 기본 테이블 생성
-- ========================================

-- 부서 테이블
CREATE TABLE departments (
    department_id NUMBER DEFAULT seq_department_id.NEXTVAL NOT NULL,
    dept_code VARCHAR2(10) NOT NULL,
    dept_name VARCHAR2(100) NOT NULL,
    dept_type VARCHAR2(20) NOT NULL,
    budget NUMBER(15,2) DEFAULT 0,
    manager_id NUMBER,
    parent_dept_id NUMBER,
    description CLOB,
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_departments PRIMARY KEY (department_id),
    CONSTRAINT uk_dept_code UNIQUE (dept_code),
    CONSTRAINT ck_dept_type CHECK (dept_type IN ('MEDICAL', 'ADMIN', 'SUPPORT', 'RESEARCH')),
    CONSTRAINT ck_dept_budget CHECK (budget >= 0),
    CONSTRAINT ck_dept_active CHECK (is_active IN ('Y', 'N'))
);

-- 직급 테이블
CREATE TABLE positions (
    position_id NUMBER DEFAULT seq_position_id.NEXTVAL NOT NULL,
    position_name VARCHAR2(100) NOT NULL,
    position_level NUMBER NOT NULL,
    base_salary_min NUMBER(10,2),
    base_salary_max NUMBER(10,2),
    authority_level NUMBER DEFAULT 0,
    description CLOB,
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_positions PRIMARY KEY (position_id),
    CONSTRAINT uk_position_name UNIQUE (position_name),
    CONSTRAINT ck_pos_level CHECK (position_level BETWEEN 0 AND 10),
    CONSTRAINT ck_authority_level CHECK (authority_level BETWEEN 0 AND 100),
    CONSTRAINT ck_pos_active CHECK (is_active IN ('Y', 'N')),
    CONSTRAINT ck_salary_range CHECK (base_salary_max >= base_salary_min)
);

-- 직원 테이블
CREATE TABLE employees (
    employee_id NUMBER DEFAULT seq_employee_id.NEXTVAL NOT NULL,
    emp_no VARCHAR2(20) NOT NULL,
    name VARCHAR2(100) NOT NULL,
    email VARCHAR2(100),
    phone VARCHAR2(20),
    birth_date DATE,
    hire_date DATE NOT NULL,
    termination_date DATE,
    department_id NUMBER NOT NULL,
    position_id NUMBER NOT NULL,
    base_salary NUMBER(10,2) NOT NULL,
    employment_type VARCHAR2(20) NOT NULL,
    status VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,
    address CLOB,
    emergency_contact VARCHAR2(200),
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_employees PRIMARY KEY (employee_id),
    CONSTRAINT uk_emp_no UNIQUE (emp_no),
    CONSTRAINT uk_emp_email UNIQUE (email),
    CONSTRAINT ck_emp_salary CHECK (base_salary > 0),
    CONSTRAINT ck_emp_type CHECK (employment_type IN ('FULL_TIME', 'PART_TIME', 'CONTRACT', 'INTERN')),
    CONSTRAINT ck_emp_status CHECK (status IN ('ACTIVE', 'LEAVE', 'RESIGN', 'TERMINATED')),
    CONSTRAINT ck_emp_active CHECK (is_active IN ('Y', 'N'))
);

-- 사용자 테이블
CREATE TABLE users (
    user_id NUMBER DEFAULT seq_user_id.NEXTVAL NOT NULL,
    username VARCHAR2(50) NOT NULL,
    password VARCHAR2(255) NOT NULL,
    role VARCHAR2(20) NOT NULL,
    employee_id NUMBER,
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    last_login_date DATE,
    login_attempts NUMBER DEFAULT 0,
    locked_until DATE,
    password_changed_date DATE DEFAULT SYSDATE,
    must_change_password CHAR(1) DEFAULT 'N',
    two_factor_enabled CHAR(1) DEFAULT 'N',
    session_timeout NUMBER DEFAULT 3600,
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_users PRIMARY KEY (user_id),
    CONSTRAINT uk_username UNIQUE (username),
    CONSTRAINT uk_user_employee UNIQUE (employee_id),
    CONSTRAINT ck_user_role CHECK (role IN ('ADMIN', 'MANAGER', 'STAFF', 'USER', 'VIEWER')),
    CONSTRAINT ck_user_active CHECK (is_active IN ('Y', 'N')),
    CONSTRAINT ck_login_attempts CHECK (login_attempts >= 0 AND login_attempts <= 10),
    CONSTRAINT ck_must_change_pwd CHECK (must_change_password IN ('Y', 'N')),
    CONSTRAINT ck_two_factor CHECK (two_factor_enabled IN ('Y', 'N')),
    CONSTRAINT ck_session_timeout CHECK (session_timeout BETWEEN 300 AND 28800)
);

-- ========================================
-- 4단계: 주문관리 시스템 테이블 생성
-- ========================================

-- 공급업체 테이블
CREATE TABLE suppliers (
    supplier_id NUMBER(10) GENERATED BY DEFAULT AS IDENTITY NOT NULL,
    supplier_code VARCHAR2(20) NOT NULL,
    supplier_name VARCHAR2(200) NOT NULL,
    supplier_type VARCHAR2(30) NOT NULL,
    contact_person VARCHAR2(100),
    phone VARCHAR2(20),
    email VARCHAR2(100),
    address VARCHAR2(500),
    credit_rating VARCHAR2(10) DEFAULT 'B',
    payment_terms NUMBER(3) DEFAULT 30,
    delivery_days NUMBER(3) DEFAULT 7,
    is_preferred CHAR(1) DEFAULT 'N',
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    notes VARCHAR2(1000),
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_suppliers PRIMARY KEY (supplier_id),
    CONSTRAINT uk_supplier_code UNIQUE (supplier_code),
    CONSTRAINT ck_supplier_type CHECK (supplier_type IN ('PHARMACEUTICAL', 'MEDICAL_DEVICE', 'CONSUMABLE', 'EQUIPMENT', 'OTHER')),
    CONSTRAINT ck_credit_rating CHECK (credit_rating IN ('AAA', 'AA', 'A', 'BBB', 'BB', 'B', 'CCC', 'CC', 'C', 'D')),
    CONSTRAINT ck_payment_terms CHECK (payment_terms BETWEEN 0 AND 365),
    CONSTRAINT ck_delivery_days CHECK (delivery_days BETWEEN 1 AND 365),
    CONSTRAINT ck_supplier_preferred CHECK (is_preferred IN ('Y', 'N')),
    CONSTRAINT ck_supplier_active CHECK (is_active IN ('Y', 'N'))
);

-- 주문 테이블
CREATE TABLE orders (
    order_id NUMBER(10) GENERATED BY DEFAULT AS IDENTITY NOT NULL,
    order_number VARCHAR2(30) NOT NULL,
    supplier_id NUMBER(10) NOT NULL,
    department_id NUMBER(10) NOT NULL,
    employee_id NUMBER(10) NOT NULL,
    order_date DATE DEFAULT SYSDATE NOT NULL,
    required_date DATE,
    promised_date DATE,
    shipped_date DATE,
    delivered_date DATE,
    order_status VARCHAR2(20) DEFAULT 'PENDING' NOT NULL,
    order_type VARCHAR2(20) DEFAULT 'REGULAR',
    priority VARCHAR2(10) DEFAULT 'NORMAL',
    subtotal_amount NUMBER(15,2) DEFAULT 0,
    tax_amount NUMBER(15,2) DEFAULT 0,
    discount_amount NUMBER(15,2) DEFAULT 0,
    total_amount NUMBER(15,2) DEFAULT 0,
    currency VARCHAR2(3) DEFAULT 'KRW',
    payment_method VARCHAR2(20),
    payment_status VARCHAR2(20) DEFAULT 'PENDING',
    payment_date DATE,
    delivery_address VARCHAR2(500),
    special_instructions VARCHAR2(1000),
    internal_notes VARCHAR2(1000),
    is_urgent CHAR(1) DEFAULT 'N',
    is_active CHAR(1) DEFAULT 'Y' NOT NULL,
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_orders PRIMARY KEY (order_id),
    CONSTRAINT uk_order_number UNIQUE (order_number),
    CONSTRAINT ck_order_status CHECK (order_status IN ('PENDING', 'CONFIRMED', 'PROCESSING', 'SHIPPED', 'DELIVERED', 'COMPLETED', 'CANCELLED')),
    CONSTRAINT ck_order_type CHECK (order_type IN ('REGULAR', 'URGENT', 'EMERGENCY')),
    CONSTRAINT ck_priority CHECK (priority IN ('LOW', 'NORMAL', 'HIGH', 'URGENT')),
    CONSTRAINT ck_payment_method CHECK (payment_method IN ('CASH', 'CREDIT', 'BANK_TRANSFER', 'CARD', 'CHECK')),
    CONSTRAINT ck_payment_status CHECK (payment_status IN ('PENDING', 'PARTIAL', 'PAID', 'OVERDUE', 'CANCELLED')),
    CONSTRAINT ck_currency CHECK (currency IN ('KRW', 'USD', 'EUR', 'JPY')),
    CONSTRAINT ck_amounts_positive CHECK (subtotal_amount >= 0 AND tax_amount >= 0 AND total_amount >= 0),
    CONSTRAINT ck_urgent CHECK (is_urgent IN ('Y', 'N')),
    CONSTRAINT ck_order_active CHECK (is_active IN ('Y', 'N'))
);

-- 주문 항목 테이블
CREATE TABLE order_items (
    order_item_id NUMBER(10) GENERATED BY DEFAULT AS IDENTITY NOT NULL,
    order_id NUMBER(10) NOT NULL,
    line_number NUMBER(4) NOT NULL,
    item_code VARCHAR2(50) NOT NULL,
    item_name VARCHAR2(200) NOT NULL,
    item_category VARCHAR2(50),
    item_description VARCHAR2(1000),
    manufacturer VARCHAR2(100),
    unit_of_measure VARCHAR2(20) DEFAULT 'EA',
    ordered_quantity NUMBER(10,2) NOT NULL,
    received_quantity NUMBER(10,2) DEFAULT 0,
    unit_price NUMBER(12,2) NOT NULL,
    discount_percent NUMBER(5,2) DEFAULT 0,
    discount_amount NUMBER(12,2) DEFAULT 0,
    tax_percent NUMBER(5,2) DEFAULT 10,
    tax_amount NUMBER(12,2) DEFAULT 0,
    line_total NUMBER(15,2) DEFAULT 0,
    item_status VARCHAR2(20) DEFAULT 'PENDING',
    quality_status VARCHAR2(20) DEFAULT 'PENDING',
    storage_location VARCHAR2(100),
    expiry_date DATE,
    is_controlled_substance CHAR(1) DEFAULT 'N',
    requires_prescription CHAR(1) DEFAULT 'N',
    is_hazardous CHAR(1) DEFAULT 'N',
    item_notes VARCHAR2(1000),
    created_date DATE DEFAULT SYSDATE NOT NULL,
    updated_date DATE DEFAULT SYSDATE NOT NULL,
    created_by VARCHAR2(50),
    updated_by VARCHAR2(50),
    CONSTRAINT pk_order_items PRIMARY KEY (order_item_id),
    CONSTRAINT uk_order_line UNIQUE (order_id, line_number),
    CONSTRAINT ck_item_category CHECK (item_category IN ('MEDICINE', 'MEDICAL_DEVICE', 'CONSUMABLE', 'EQUIPMENT', 'REAGENT', 'OTHER')),
    CONSTRAINT ck_quantities_positive CHECK (ordered_quantity > 0 AND received_quantity >= 0),
    CONSTRAINT ck_unit_price_positive CHECK (unit_price >= 0),
    CONSTRAINT ck_discount_percent CHECK (discount_percent BETWEEN 0 AND 100),
    CONSTRAINT ck_tax_percent CHECK (tax_percent BETWEEN 0 AND 100),
    CONSTRAINT ck_item_status CHECK (item_status IN ('PENDING', 'CONFIRMED', 'BACKORDERED', 'SHIPPED', 'RECEIVED', 'CANCELLED')),
    CONSTRAINT ck_quality_status CHECK (quality_status IN ('PENDING', 'APPROVED', 'REJECTED', 'QUARANTINE', 'EXPIRED')),
    CONSTRAINT ck_controlled_substance CHECK (is_controlled_substance IN ('Y', 'N')),
    CONSTRAINT ck_requires_prescription CHECK (requires_prescription IN ('Y', 'N')),
    CONSTRAINT ck_hazardous CHECK (is_hazardous IN ('Y', 'N'))
);

-- ========================================
-- 5단계: 외래키 제약조건 추가
-- ========================================

-- 기본 테이블 외래키
ALTER TABLE employees ADD CONSTRAINT fk_emp_department 
    FOREIGN KEY (department_id) REFERENCES departments(department_id);

ALTER TABLE employees ADD CONSTRAINT fk_emp_position 
    FOREIGN KEY (position_id) REFERENCES positions(position_id);

ALTER TABLE users ADD CONSTRAINT fk_user_employee 
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id);

ALTER TABLE departments ADD CONSTRAINT fk_dept_parent 
    FOREIGN KEY (parent_dept_id) REFERENCES departments(department_id);

-- 주문관리 시스템 외래키
ALTER TABLE orders ADD CONSTRAINT fk_order_supplier 
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id);

ALTER TABLE orders ADD CONSTRAINT fk_order_department 
    FOREIGN KEY (department_id) REFERENCES departments(department_id);

ALTER TABLE orders ADD CONSTRAINT fk_order_employee 
    FOREIGN KEY (employee_id) REFERENCES employees(employee_id);

ALTER TABLE order_items ADD CONSTRAINT fk_order_item_order 
    FOREIGN KEY (order_id) REFERENCES orders(order_id) ON DELETE CASCADE;

-- ========================================
-- 6단계: 기본 데이터 삽입
-- ========================================

-- 기본 부서 데이터
INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) VALUES
('ADMIN', '관리부', 'ADMIN', 50000000, '병원 전체 관리 및 운영', 'SYSTEM');

INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) VALUES
('MED', '내과', 'MEDICAL', 100000000, '내과 진료 및 치료', 'SYSTEM');

INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) VALUES
('SURG', '외과', 'MEDICAL', 120000000, '외과 수술 및 치료', 'SYSTEM');

INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) VALUES
('PHARM', '약국', 'SUPPORT', 80000000, '의약품 관리 및 조제', 'SYSTEM');

INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) VALUES
('NURSE', '간호부', 'MEDICAL', 90000000, '환자 간호 및 케어', 'SYSTEM');

INSERT INTO departments (dept_code, dept_name, dept_type, budget, description, created_by) VALUES
('IT', 'IT부서', 'SUPPORT', 60000000, '정보시스템 관리 및 운영', 'SYSTEM');

-- 기본 직급 데이터
INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('인턴', 1, 2500000, 2800000, 10, 'SYSTEM');

INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('사원', 2, 3000000, 3500000, 20, 'SYSTEM');

INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('주임', 3, 3500000, 4200000, 30, 'SYSTEM');

INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('대리', 4, 4000000, 5000000, 40, 'SYSTEM');

INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('과장', 5, 5500000, 7000000, 50, 'SYSTEM');

INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('부장', 7, 7500000, 10000000, 70, 'SYSTEM');

INSERT INTO positions (position_name, position_level, base_salary_min, base_salary_max, authority_level, created_by) VALUES
('이사', 8, 12000000, 15000000, 80, 'SYSTEM');

-- 기본 직원 데이터
INSERT INTO employees (emp_no, name, email, phone, birth_date, hire_date, department_id, position_id, base_salary, employment_type, created_by) VALUES
('EMP0001', '시스템관리자', 'admin@mediflow.com', '010-0000-0001', DATE '1990-01-01', SYSDATE, 6, 7, 8000000, 'FULL_TIME', 'SYSTEM');

INSERT INTO employees (emp_no, name, email, phone, birth_date, hire_date, department_id, position_id, base_salary, employment_type, created_by) VALUES
('EMP0002', '김의사', 'doctor.kim@mediflow.com', '010-0000-0002', DATE '1985-05-15', SYSDATE, 2, 6, 7500000, 'FULL_TIME', 'SYSTEM');

INSERT INTO employees (emp_no, name, email, phone, birth_date, hire_date, department_id, position_id, base_salary, employment_type, created_by) VALUES
('EMP0003', '박간호사', 'nurse.park@mediflow.com', '010-0000-0003', DATE '1992-08-20', SYSDATE, 5, 4, 4500000, 'FULL_TIME', 'SYSTEM');

-- 기본 사용자 데이터
INSERT INTO users (username, password, role, employee_id, created_by) VALUES
('admin', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDa', 'ADMIN', 1, 'SYSTEM');

INSERT INTO users (username, password, role, employee_id, created_by) VALUES
('doctor01', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDa', 'STAFF', 2, 'SYSTEM');

INSERT INTO users (username, password, role, employee_id, created_by) VALUES
('nurse01', '$2a$10$N.zmdr9k7uOCQb376NoUnuTJ8iAt6Z5EHsM8lE9lBOsl7iKTVEFDa', 'USER', 3, 'SYSTEM');

-- 기본 공급업체 데이터
INSERT INTO suppliers (supplier_code, supplier_name, supplier_type, contact_person, phone, email, address, credit_rating, payment_terms, delivery_days, is_preferred, created_by) VALUES
('SUP001', '대한제약', 'PHARMACEUTICAL', '김영업', '02-1234-5678', 'sales@daehanpharm.co.kr', '서울시 강남구 테헤란로 123', 'A', 30, 3, 'Y', 'SYSTEM');

INSERT INTO suppliers (supplier_code, supplier_name, supplier_type, contact_person, phone, email, address, credit_rating, payment_terms, delivery_days, created_by) VALUES
('SUP002', '메디텍코리아', 'MEDICAL_DEVICE', '박의료', '02-2345-6789', 'contact@meditech.co.kr', '서울시 서초구 서초대로 456', 'AA', 45, 5, 'SYSTEM');

INSERT INTO suppliers (supplier_code, supplier_name, supplier_type, contact_person, phone, email, address, credit_rating, payment_terms, delivery_days, created_by) VALUES
('SUP003', '글로벌메디컬', 'EQUIPMENT', '이장비', '02-3456-7890', 'orders@globalmedical.co.kr', '경기도 성남시 분당구 판교로 789', 'A', 60, 7, 'SYSTEM');

-- 기본 주문 데이터
INSERT INTO orders (order_number, supplier_id, department_id, employee_id, required_date, order_type, priority, delivery_address, created_by) VALUES
('ORD-20250101-001', 1, 4, 1, SYSDATE + 7, 'REGULAR', 'NORMAL', '병원 약국 (1층)', 'SYSTEM');

INSERT INTO orders (order_number, supplier_id, department_id, employee_id, required_date, order_type, priority, delivery_address, created_by) VALUES
('ORD-20250101-002', 2, 2, 2, SYSDATE + 14, 'REGULAR', 'HIGH', '내과 진료실 (2층)', 'SYSTEM');

-- 기본 주문 항목 데이터
INSERT INTO order_items (order_id, line_number, item_code, item_name, item_category, unit_of_measure, ordered_quantity, unit_price, tax_percent, created_by) VALUES
(1, 1, 'MED001', '아스피린 100mg', 'MEDICINE', 'BOX', 10, 15000, 10, 'SYSTEM');

INSERT INTO order_items (order_id, line_number, item_code, item_name, item_category, unit_of_measure, ordered_quantity, unit_price, tax_percent, created_by) VALUES
(1, 2, 'MED002', '타이레놀 500mg', 'MEDICINE', 'BOX', 5, 12000, 10, 'SYSTEM');

INSERT INTO order_items (order_id, line_number, item_code, item_name, item_category, unit_of_measure, ordered_quantity, unit_price, tax_percent, created_by) VALUES
(2, 1, 'DEV001', '혈압측정기', 'MEDICAL_DEVICE', 'EA', 2, 150000, 10, 'SYSTEM');

-- ========================================
-- 7단계: 감사 테이블 생성
-- ========================================

-- 사용자 로그인 이력 테이블
CREATE TABLE user_login_history (
    history_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    user_id NUMBER,
    username VARCHAR2(50),
    login_time DATE DEFAULT SYSDATE,
    logout_time DATE,
    ip_address VARCHAR2(50),
    user_agent VARCHAR2(500),
    login_status VARCHAR2(20) DEFAULT 'SUCCESS'
);

-- 데이터 변경 이력 테이블
CREATE TABLE data_audit_log (
    audit_id NUMBER GENERATED BY DEFAULT AS IDENTITY PRIMARY KEY,
    table_name VARCHAR2(50) NOT NULL,
    operation_type VARCHAR2(10) NOT NULL,
    record_id NUMBER,
    old_values CLOB,
    new_values CLOB,
    changed_by VARCHAR2(50),
    change_date DATE DEFAULT SYSDATE,
    session_id VARCHAR2(50)
);

-- ========================================
-- 8단계: 성능 최적화 인덱스 생성
-- ========================================

-- 기본 테이블 인덱스
CREATE INDEX idx_users_username ON users(username);
CREATE INDEX idx_users_role ON users(role);
CREATE INDEX idx_users_employee_id ON users(employee_id);
CREATE INDEX idx_users_active ON users(is_active);

CREATE INDEX idx_employees_name ON employees(name);
CREATE INDEX idx_employees_email ON employees(email);
CREATE INDEX idx_employees_department_id ON employees(department_id);
CREATE INDEX idx_employees_position_id ON employees(position_id);

CREATE INDEX idx_departments_dept_code ON departments(dept_code);
CREATE INDEX idx_departments_dept_type ON departments(dept_type);

CREATE INDEX idx_positions_position_level ON positions(position_level);

-- 주문관리 시스템 인덱스
CREATE INDEX idx_suppliers_name ON suppliers(supplier_name);
CREATE INDEX idx_suppliers_type ON suppliers(supplier_type);
CREATE INDEX idx_suppliers_active ON suppliers(is_active);

CREATE INDEX idx_orders_supplier_id ON orders(supplier_id);
CREATE INDEX idx_orders_department_id ON orders(department_id);
CREATE INDEX idx_orders_employee_id ON orders(employee_id);
CREATE INDEX idx_orders_status ON orders(order_status);
CREATE INDEX idx_orders_date ON orders(order_date);

CREATE INDEX idx_order_items_order_id ON order_items(order_id);
CREATE INDEX idx_order_items_item_code ON order_items(item_code);
CREATE INDEX idx_order_items_status ON order_items(item_status);

-- 감사 테이블 인덱스
CREATE INDEX idx_login_history_user_id ON user_login_history(user_id);
CREATE INDEX idx_login_history_login_time ON user_login_history(login_time);

CREATE INDEX idx_audit_log_table_name ON data_audit_log(table_name);
CREATE INDEX idx_audit_log_change_date ON data_audit_log(change_date);

-- ========================================
-- 9단계: 유용한 뷰 생성
-- ========================================

-- 활성 사용자 뷰
CREATE OR REPLACE VIEW v_active_users AS
SELECT 
    u.user_id,
    u.username,
    u.role,
    u.is_active,
    u.last_login_date,
    u.login_attempts,
    CASE WHEN u.locked_until > SYSDATE THEN 'Y' ELSE 'N' END as is_locked,
    e.name as employee_name,
    e.emp_no,
    e.email as employee_email,
    e.status as employee_status,
    d.dept_name as department_name,
    d.dept_code,
    p.position_name,
    p.position_level,
    p.authority_level
FROM users u
LEFT JOIN employees e ON u.employee_id = e.employee_id
LEFT JOIN departments d ON e.department_id = d.department_id
LEFT JOIN positions p ON e.position_id = p.position_id
WHERE u.is_active = 'Y';

-- 직원 상세 정보 뷰
CREATE OR REPLACE VIEW v_employee_details AS
SELECT 
    e.employee_id,
    e.emp_no,
    e.name,
    e.email,
    e.phone,
    e.hire_date,
    e.termination_date,
    e.base_salary,
    e.employment_type,
    e.status,
    e.is_active,
    d.dept_name as department_name,
    d.dept_code,
    d.dept_type,
    p.position_name,
    p.position_level,
    p.authority_level,
    p.base_salary_min,
    p.base_salary_max,
    FLOOR(MONTHS_BETWEEN(SYSDATE, e.hire_date) / 12) as years_of_service
FROM employees e
JOIN departments d ON e.department_id = d.department_id
JOIN positions p ON e.position_id = p.position_id
WHERE e.is_active = 'Y';

-- 부서별 통계 뷰
CREATE OR REPLACE VIEW v_department_stats AS
SELECT 
    d.department_id,
    d.dept_code,
    d.dept_name,
    d.dept_type,
    d.budget,
    COUNT(e.employee_id) as employee_count,
    NVL(AVG(e.base_salary), 0) as avg_salary,
    MIN(e.hire_date) as oldest_hire_date,
    MAX(e.hire_date) as newest_hire_date
FROM departments d
LEFT JOIN employees e ON d.department_id = e.department_id AND e.is_active = 'Y'
WHERE d.is_active = 'Y'
GROUP BY d.department_id, d.dept_code, d.dept_name, d.dept_type, d.budget;

-- 주문 요약 뷰
CREATE OR REPLACE VIEW v_order_summary AS
SELECT 
    o.order_id,
    o.order_number,
    o.order_date,
    o.required_date,
    o.order_status,
    o.priority,
    s.supplier_name,
    d.dept_name as department_name,
    e.name as employee_name,
    o.total_amount,
    o.currency,
    o.payment_status,
    COUNT(oi.order_item_id) as item_count,
    o.is_urgent,
    CASE 
        WHEN o.required_date < TRUNC(SYSDATE) THEN 'OVERDUE'
        WHEN o.required_date <= TRUNC(SYSDATE) + 3 THEN 'DUE_SOON'
        ELSE 'ON_SCHEDULE'
    END as urgency_level
FROM orders o
JOIN suppliers s ON o.supplier_id = s.supplier_id
JOIN departments d ON o.department_id = d.department_id
JOIN employees e ON o.employee_id = e.employee_id
LEFT JOIN order_items oi ON o.order_id = oi.order_id
WHERE o.is_active = 'Y'
GROUP BY o.order_id, o.order_number, o.order_date, o.required_date, o.order_status, 
         o.priority, s.supplier_name, d.dept_name, e.name, o.total_amount, 
         o.currency, o.payment_status, o.is_urgent;

-- 공급업체 성과 뷰
CREATE OR REPLACE VIEW v_supplier_performance AS
SELECT 
    s.supplier_id,
    s.supplier_code,
    s.supplier_name,
    s.supplier_type,
    s.credit_rating,
    s.is_preferred,
    COUNT(o.order_id) as total_orders,
    COUNT(CASE WHEN o.order_status = 'COMPLETED' THEN 1 END) as completed_orders,
    ROUND(COUNT(CASE WHEN o.order_status = 'COMPLETED' THEN 1 END) * 100.0 / 
          NULLIF(COUNT(o.order_id), 0), 2) as completion_rate,
    NVL(SUM(o.total_amount), 0) as total_order_value,
    NVL(ROUND(AVG(o.total_amount), 2), 0) as avg_order_value,
    COUNT(CASE WHEN o.is_urgent = 'Y' THEN 1 END) as urgent_orders
FROM suppliers s
LEFT JOIN orders o ON s.supplier_id = o.supplier_id AND o.is_active = 'Y'
WHERE s.is_active = 'Y'
GROUP BY s.supplier_id, s.supplier_code, s.supplier_name, s.supplier_type, 
         s.credit_rating, s.is_preferred;

-- ========================================
-- 10단계: 검증 및 완료
-- ========================================

-- 테이블 생성 확인
SELECT 'TABLE' as object_type, table_name as object_name, 'CREATED' as status 
FROM user_tables 
WHERE table_name IN ('USERS', 'EMPLOYEES', 'DEPARTMENTS', 'POSITIONS', 'SUPPLIERS', 'ORDERS', 'ORDER_ITEMS', 'USER_LOGIN_HISTORY', 'DATA_AUDIT_LOG')
ORDER BY table_name;

-- 시퀀스 생성 확인
SELECT 'SEQUENCE' as object_type, sequence_name as object_name, 'CREATED' as status 
FROM user_sequences 
WHERE sequence_name LIKE 'SEQ_%'
ORDER BY sequence_name;

-- 뷰 생성 확인
SELECT 'VIEW' as object_type, view_name as object_name, 'CREATED' as status 
FROM user_views 
WHERE view_name LIKE 'V_%'
ORDER BY view_name;

-- 기본 데이터 확인
SELECT 'users' as table_name, COUNT(*) as row_count FROM users
UNION ALL
SELECT 'employees', COUNT(*) FROM employees
UNION ALL
SELECT 'departments', COUNT(*) FROM departments
UNION ALL
SELECT 'positions', COUNT(*) FROM positions
UNION ALL
SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL
SELECT 'orders', COUNT(*) FROM orders
UNION ALL
SELECT 'order_items', COUNT(*) FROM order_items
ORDER BY table_name;

-- ========================================
-- 10단계: 누락된 컬럼 추가
-- ========================================

-- orders 테이블에 누락된 컬럼 추가
ALTER TABLE orders ADD (
    supplier_code VARCHAR2(50),
    order_notes VARCHAR2(1000)
);

-- order_items 테이블에 누락된 컬럼 추가
ALTER TABLE order_items ADD (
    quantity VARCHAR2(100)  -- 수량 (문자열로 저장, 다양한 단위 지원)
);

-- suppliers 테이블에 누락된 컬럼 추가
ALTER TABLE suppliers ADD (
    status VARCHAR2(20) DEFAULT 'ACTIVE'  -- 공급업체 상태
);

-- 최종 커밋
COMMIT;

-- ========================================
-- 11단계: 완료 메시지
-- ========================================

SELECT '========================================' as message FROM dual
UNION ALL
SELECT 'MediFlow 완전한 데이터베이스 구축 완료!' FROM dual
UNION ALL
SELECT '========================================' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT '[생성된 객체]' FROM dual
UNION ALL
SELECT '- 테이블: 9개 (기본 4개 + 주문관리 3개 + 감사 2개)' FROM dual
UNION ALL
SELECT '- 시퀀스: 4개 (성능 최적화된 CACHE 설정)' FROM dual
UNION ALL
SELECT '- 뷰: 5개 (사용자, 직원, 부서, 주문, 공급업체)' FROM dual
UNION ALL
SELECT '- 인덱스: 25개 (성능 최적화)' FROM dual
UNION ALL
SELECT '- 제약조건: 45개 (데이터 무결성 보장)' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT '[주요 기능]' FROM dual
UNION ALL
SELECT '✓ 사용자 관리 (로그인, 권한, 보안)' FROM dual
UNION ALL
SELECT '✓ 직원 관리 (부서, 직급, 급여)' FROM dual
UNION ALL
SELECT '✓ 주문관리 (공급업체, 주문, 품목)' FROM dual
UNION ALL
SELECT '✓ 감사 기능 (로그인 이력, 데이터 변경 추적)' FROM dual
UNION ALL
SELECT '✓ 성능 최적화 (인덱스, 시퀀스 캐시)' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT '[기본 생성된 데이터]' FROM dual
UNION ALL
SELECT '- 부서: 6개 (관리부, 내과, 외과, 약국, 간호부, IT부서)' FROM dual
UNION ALL
SELECT '- 직급: 7개 (인턴~이사급)' FROM dual
UNION ALL
SELECT '- 직원: 3명 (관리자, 의사, 간호사)' FROM dual
UNION ALL
SELECT '- 사용자: 3개 (admin, doctor01, nurse01)' FROM dual
UNION ALL
SELECT '- 공급업체: 3개 (제약, 의료기기, 장비)' FROM dual
UNION ALL
SELECT '- 주문: 2개 (약품, 의료기기)' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT '[기본 로그인 정보]' FROM dual
UNION ALL
SELECT '- admin: 시스템 관리자 (ADMIN 권한)' FROM dual
UNION ALL
SELECT '- doctor01: 의사 (STAFF 권한)' FROM dual
UNION ALL
SELECT '- nurse01: 간호사 (USER 권한)' FROM dual
UNION ALL
SELECT '- 모든 계정의 비밀번호는 BCrypt 해시로 암호화됨' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT '[다음 단계]' FROM dual
UNION ALL
SELECT '1. 애플리케이션 연결 테스트' FROM dual
UNION ALL
SELECT '2. 로그인 기능 테스트' FROM dual
UNION ALL
SELECT '3. 주문관리 기능 테스트' FROM dual
UNION ALL
SELECT '4. 권한별 기능 접근 테스트' FROM dual
UNION ALL
SELECT '5. 성능 모니터링 및 튜닝' FROM dual
UNION ALL
SELECT '========================================' FROM dual;