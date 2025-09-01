# MediFlow 재고 시스템 문제 해결 가이드

## 🚨 현재 발생한 문제

**에러**: `부적절한 열 이름` (java.sql.SQLException)
**위치**: `InventoryDAO.mapResultSetToInventory` 메서드 180번째 라인
**원인**: 데이터베이스에 존재하지 않는 컬럼에 접근 시도

## 🔧 해결 방법

### 1단계: 데이터베이스 구조 확인

```sql
-- check_current_db.sql 실행
@check_current_db.sql
```

### 2단계: 테이블 구조 확인

```sql
-- INVENTORY 테이블 컬럼 확인
DESC inventory;

-- ITEMS 테이블 컬럼 확인  
DESC items;

-- DEPARTMENTS 테이블 컬럼 확인
DESC departments;
```

### 3단계: 테스트 데이터 생성

```sql
-- create_simple_inventory.sql 실행
@create_simple_inventory.sql
```

### 4단계: 간단한 쿼리 테스트

```sql
-- 기본 조인 쿼리 테스트
SELECT i.inventory_id, i.item_id, i.department_id, 
       i.current_stock, i.reserved_stock, i.location_code, 
       i.unit_cost, i.batch_number, 
       it.item_name, d.dept_name 
FROM inventory i 
LEFT JOIN items it ON i.item_id = it.item_id 
LEFT JOIN departments d ON i.department_id = d.department_id 
ORDER BY i.inventory_id DESC;
```

## 📋 수정된 내용

### InventoryDAO.java
- 존재하지 않는 컬럼 제거 (`expiration_date`, `last_updated`, `created_date`, `updated_date`)
- 안전한 컬럼 매핑으로 변경
- 기본값 설정으로 null 포인터 예외 방지

### simple-inventory-list.jsp
- `reservedStock` 필드 문제 해결
- 간단한 테이블 구조로 변경

## 🧪 테스트 방법

1. **데이터베이스 연결 확인**
   ```bash
   # check_current_db.sql 실행
   ```

2. **테스트 데이터 생성**
   ```bash
   # create_simple_inventory.sql 실행
   ```

3. **애플리케이션 테스트**
   - `/inventory?action=list` 접속
   - 간단한 재고 목록 페이지 확인

## ⚠️ 주의사항

- 실제 운영 환경에서는 테스트 데이터 제거 필요
- 데이터베이스 스키마 변경 시 DAO 클래스도 함께 수정
- 존재하지 않는 컬럼 접근 시 null 체크 필수

## 🔍 다음 단계

1. 기본 재고 목록이 정상 작동하는지 확인
2. 점진적으로 추가 기능 구현 (검색, 필터링 등)
3. 복잡한 JavaScript는 별도 파일로 분리
4. 데이터베이스 스키마와 코드 동기화 유지
