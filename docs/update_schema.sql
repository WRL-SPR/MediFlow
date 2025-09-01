-- ========================================
-- MediFlow 데이터베이스 스키마 업데이트
-- 누락된 컬럼들을 추가하는 스크립트
-- ========================================

-- 1. orders 테이블에 누락된 컬럼 추가
ALTER TABLE orders ADD (
    supplier_code VARCHAR2(50),
    order_notes VARCHAR2(1000)
);

-- 2. order_items 테이블에 누락된 컬럼 추가
ALTER TABLE order_items ADD (
    quantity VARCHAR2(100)  -- 수량 (문자열로 저장, 다양한 단위 지원)
);

-- 3. suppliers 테이블에 누락된 컬럼 추가
ALTER TABLE suppliers ADD (
    status VARCHAR2(20) DEFAULT 'ACTIVE'  -- 공급업체 상태
);

-- 4. 변경사항 확인
SELECT 'orders 테이블 컬럼 추가 완료' as message FROM dual
UNION ALL
SELECT '  - supplier_code VARCHAR2(50)' FROM dual
UNION ALL
SELECT '  - order_notes VARCHAR2(1000)' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT 'order_items 테이블 컬럼 추가 완료' FROM dual
UNION ALL
SELECT '  - quantity VARCHAR2(100)' FROM dual
UNION ALL
SELECT '' FROM dual
UNION ALL
SELECT 'suppliers 테이블 컬럼 추가 완료' FROM dual
UNION ALL
SELECT '  - status VARCHAR2(20) DEFAULT ACTIVE' FROM dual;

-- 5. 변경사항 커밋
COMMIT;

-- 6. 테이블 구조 확인
DESC orders;
DESC order_items;
DESC suppliers;
