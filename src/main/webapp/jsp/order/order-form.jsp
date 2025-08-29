<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.mediflow.model.Order, com.mediflow.model.OrderItem, com.mediflow.model.Supplier, com.mediflow.model.Item, com.mediflow.model.Department, com.mediflow.model.Employee" %>

<%@ page import="java.util.List" %>
<%@ page import="java.text.SimpleDateFormat" %>
<!DOCTYPE html>
<html>
<head>
    <meta   charset="UTF-8">
    <title>Order Form</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>
	<jsp:include page="../common/header.jsp" />
    <div class="container">
        <%
            Order order = (Order) request.getAttribute("order");
            List<OrderItem> orderItems = (List<OrderItem>) request.getAttribute("orderItems");
            List<Supplier> suppliers = (List<Supplier>) request.getAttribute("suppliers");
            List<Department> departments = (List<Department>) request.getAttribute("departments");
            List<Employee> employees = (List<Employee>) request.getAttribute("employees");
            List<Item> items = (List<Item>) request.getAttribute("allItems");
            
            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
        %>
        <h2>Order Form</h2>
                 <form action="<%= request.getContextPath() %>/order?action=save" method="post" id="orderForm">
            <% if (order != null) { %>
                <input type="hidden" name="orderId" value="<%= order.getOrderId() %>">
            <% } %>
          <%--  
            <label for="orderNo">Order No:</label><br>
            <input type="text" id="orderNo" name="orderNo" value="<%= 
            (order != null) ? order.getOrderNumber() : "" %>" required placeholder="필수"><br><br>
			--%> 
			 <%-- <<-- 수정 시작: Department ID 입력 필드를 드롭다운으로 변경 --%> 
            <label for="departmentId">Department:</label><br>
            <select id="departmentId" name="departmentId" required>
                <option value="">-- 부서 선택 --</option>
                <%
                    if (departments != null) {
                        for (Department dept : departments) {
                %>
                <option value="<%= dept.getDepartmentId() %>" <%= 
                (order != null && order.getDepartmentId() != null && 
                order.getDepartmentId().equals(dept.getDepartmentId())) ? "selected" : "" %>>
                    <%= dept.getDeptName() %>
                </option>
                <%
                        }
                    }
                %>
            </select><br><br>
        
			
				
            <label for="supplierId">Supplier:</label><br>
            <select id="supplierId" name="supplierId" required>
                <option value="">Select a supplier</option>
                <% if (suppliers != null) {
                    for (Supplier supplier : suppliers) {
                %>
                    <option value="<%= supplier.getSupplierId() %>" <%= (order != null && order.getSupplierId() == supplier.getSupplierId()) ? "selected" : "" %>><%= supplier.getSupplierName() %></option>
                <%
                    }
                } %>
            </select><br><br>

            <label for="orderDate">Order Date:</label><br>
            <%
                String orderDate = "";
                if (order != null && order.getOrderDate() != null) {
                    orderDate = new SimpleDateFormat("yyyy-MM-dd").format(order.getOrderDate());
                }
            %>
            
            <input type="date" id="orderDate" name="orderDate" value="<%= orderDate %>" required><br><br>
			
			<%-- <<-- 수정 시작: Ordered By 입력 필드를 드롭다운으로 변경 --%> 
            <label for="orderedBy">Ordered By:</label><br>
            <select id="orderedBy" name="orderedBy" required>
                <option value="">-- 주문자 선택 --</option>
                <%
                    if (employees != null) {
                        for (Employee employee : employees) {
                %>
                <option value="<%= employee.getEmployeeId() %>" <%= (order != null && order.getEmployeeId() != null && order.getEmployeeId().equals(employee.getEmployeeId())) ? "selected" : "" %>>
                    <%= employee.getName() %>
                </option>
                <%
                        }
                    }
                %>
            </select><br><br>
            
			
			
            <h3>Order Items</h3>
            <table id="orderItemsTable">
                <thead>
                    <tr>
                    	<th>Item Code</th>
                        <th>Item Name</th>
     	                <th>Quantity</th>
                        <th>Unit Price</th>
                        <th>Actions</th>
                    </tr>
                </thead>
                <tbody>
                    <% if (orderItems == null || orderItems.isEmpty()) { %>
                        <tr>
                     
                            
                            <td>
                            	 <select name="itemCodeDropdown" onchange="setItemDetails(this)" required>
                                     <option value="">-- 품목 선택 --</option>
                                     <% if (items != null) {
                                         for (Item itemOption : items) { %>
                                            <option value="<%= itemOption.getItemId() %>" data-item-id="<%= itemOption.getItemId() %>" data-item-code="<%= itemOption.getItemCode() %>" data-item-name="<%= itemOption.getItemName() %>" data-unit-price="<%= itemOption.getUnitPrice() %>">
							            <%= itemOption.getItemCode() %> - <%= itemOption.getItemName() %>
							        </option>
                                     <%   }
                                        } %>
                                 </select>
                             </td>
                             <td>
                                 
                                 <input type="hidden" name="itemId">
                                 <input type="hidden" name="itemCode">
                                 <input type="text" name="itemName" required placeholder="필수">
                             </td>
                             <td><input type="number" name="quantity" required placeholder="필수"></td>
                             <td><input type="text" name="unitPrice" required placeholder="필수"></td>
                             <td><button type="button" onclick="removeOrderItem(this)">-</button></td>
                         </tr>
                     <% } else {
                         for (OrderItem item : orderItems) {
                     %>
                  
                         <tr>
                             
                             <input type="hidden" name="orderItemId" value="<%= (item != null && item.getOrderItemId() != null) ? item.getOrderItemId() : "" %>">
                             <td><select name="itemCodeDropdown" onchange="setItemDetails(this)" required>
                                 <option value="">-- 품목 선택 --</option>
                                 <% 
                                    if (items != null) {
                                      for (Item itemOption : items) { %>
                                        <option value="<%= itemOption.getItemId() %>" data-item-code="<%= itemOption.getItemCode() %>" data-item-name="<%= itemOption.getItemName() %>" data-unit-price="<%= itemOption.getUnitPrice()%>" <%= (itemOption.getItemId() != null && itemOption.getItemId().equals(item.getItemId())) ? "selected" : "" %>>
                                            <%= itemOption.getItemCode() %> - <%= itemOption.getItemName() %>
                                        </option>
                                 <%   }
                                    } %>
                             </select></td>
                             
                             <td>
                                 
                                 <input type="hidden" name="itemId" value="<%= item.getItemId() %>">
                                 <input type="hidden" name="itemCode" value="<%= item.getItemCode() %>">
                                 <input type="text" name="itemName" value="<%= item.getItemName() %>" required placeholder="필수">
                             </td>
                             <td><input type="number" name="quantity" value="<%= item.getOrderedQuantity() %>" required placeholder="필수"></td>
                             <td><input type="text" name="unitPrice" value="<%= item.getUnitPrice() %>" required placeholder="필수"></td>
                             <td><button type="button" onclick="removeOrderItem(this)">-</button></td>
                         </tr>
                         
                     <%
                         }
                     } %>
                 </tbody>
             </table>
             <button type="button" onclick="addOrderItem()" class="btn">+ Add Item</button><br><br>
             
                           <input type="submit" value="Save Order" class="btn">
              <button type="button" onclick="testJavaScript()" class="btn" style="margin-left: 10px;">테스트</button>
         </form>
         <p>
             <a href="<%= request.getContextPath() %>/order?action=list">Cancel</a>
         </p>
     </div>
     <jsp:include page="../common/footer.jsp" />
     
     <script>
     <%-- JSP에서 request 객체를 한 번만 가져와서 변수에 할당 --%>
     
     <%-- 모든 품목 목록을 JSON 형식으로 저장 (자바스크립트에서 사용) --%>
     var allItems = <%= new com.google.gson.Gson().toJson(items) %>;
     
     function addOrderItem() {
         var table = document.getElementById("orderItemsTable").getElementsByTagName('tbody')[0];
         var row = table.insertRow();
         row.innerHTML = `
             
             <td>
                 <select name="itemCodeDropdown" onchange="setItemDetails(this)" required>
                     <option value="">-- 품목 선택 --</option>
                     <% if (items != null) {
                         for (Item itemOption : items) { %>
                        <option value="<%= itemOption.getItemId() %>" data-item-id="<%= itemOption.getItemId() %>" data-item-code="<%= itemOption.getItemCode() %>" data-item-name="<%= itemOption.getItemName() %>" data-unit-price="<%= itemOption.getUnitPrice() %>">
                            <%= itemOption.getItemCode() %> - <%= itemOption.getItemName() %>
                        </option>
                     <%   }
                     } %>
                 </select>
             </td>
             <td>
                 <input type="hidden" name="itemId">
                 <input type="hidden" name="itemCode">
                 <input type="text" name="itemName" required placeholder="필수">
             </td>
             <td><input type="number" name="quantity" required placeholder="필수"></td>
                             <td><input type="text" name="unitPrice" required placeholder="필수"></td>
             <td><button type="button" onclick="removeOrderItem(this)">-</button></td>
         `;
     }

     // <<-- 수정 시작: 드롭다운 선택 시 필드 자동 완성 -->>
     function setItemDetails(selectElement) {
         // 안전한 접근을 위한 검증
         if (!selectElement || !selectElement.options) {
             console.error('selectElement 또는 options가 undefined입니다.');
             return;
         }
         
         var row = selectElement.closest('tr');
         var selectedIndex = selectElement.selectedIndex;
         var selectedOption = selectElement.options[selectedIndex];
         
         // selectedOption이 유효한지 확인
         if (!selectedOption) {
             console.error('selectedOption이 undefined입니다.');
             return;
         }
         
         var itemIdInput = row.querySelector('input[name="itemId"]');
         var itemCodeInput = row.querySelector('input[name="itemCode"]');
         var itemNameInput = row.querySelector('input[name="itemName"]');
         var unitPriceInput = row.querySelector('input[name="unitPrice"]');

         if (selectedOption.value) {  // 수정: selectedOption.value가 비어있지 않을 때만 설정 (itemId 업데이트 추가)
             itemIdInput.value = selectedOption.value;  // 수정: itemId를 selectedOption.value (itemId)로 설정
             itemCodeInput.value = selectedOption.getAttribute('data-item-code') || '';
             itemNameInput.value = selectedOption.getAttribute('data-item-name') || '';
             unitPriceInput.value = selectedOption.getAttribute('data-unit-price') || '';
         } else {
             itemIdInput.value = "";
             itemCodeInput.value = "";
             itemNameInput.value = "";
             unitPriceInput.value = "";
         }
     }
     // <<-- 수정 끝 -->>
     
     
     function removeOrderItem(button) {
         var row = button.parentNode.parentNode;
         row.parentNode.removeChild(row);
     }
     
     function validateForm() {
         console.log('=== validateForm() 함수 실행됨 ===');
         
         try {
             // 필수 필드 검증
             var departmentId = document.getElementById('departmentId').value;
             var supplierId = document.getElementById('supplierId').value;
             var orderDate = document.getElementById('orderDate').value;
             var orderedBy = document.getElementById('orderedBy').value;
             
             console.log('=== 필수 필드 값 확인 ===');
             console.log('부서:', departmentId, '타입:', typeof departmentId, '길이:', departmentId ? departmentId.length : 0);
             console.log('공급업체:', supplierId, '타입:', typeof supplierId, '길이:', supplierId ? supplierId.length : 0);
             console.log('주문일:', orderDate, '타입:', typeof orderDate, '길이:', orderDate ? orderDate.length : 0);
             console.log('주문자:', orderedBy, '타입:', typeof orderedBy, '길이:', orderedBy ? orderedBy.length : 0);
             
             // 각 필드별 상세 검증
             if (!departmentId) {
                 console.log('❌ 부서가 선택되지 않음');
                 alert('부서를 선택해주세요.');
                 return false;
             }
             if (!supplierId) {
                 console.log('❌ 공급업체가 선택되지 않음');
                 alert('공급업체를 선택해주세요.');
                 return false;
             }
             if (!orderDate) {
                 console.log('❌ 주문일이 입력되지 않음');
                 alert('주문일을 입력해주세요.');
                 return false;
             }
             if (!orderedBy) {
                 console.log('❌ 주문자가 선택되지 않음');
                 alert('주문자를 선택해주세요.');
                 return false;
             }
             
                          console.log('✅ 모든 필수 필드가 입력됨');
              
              // 품목 검증 (임시로 주석 처리하여 테스트)
              console.log('=== 품목 검증 시작 ===');
              var itemRows = document.querySelectorAll('#orderItemsTable tbody tr');
              var hasValidItems = false;
              
              console.log('품목 행 수:', itemRows.length);
              
              for (var i = 0; i < itemRows.length; i++) {
                  var row = itemRows[i];
                  var itemSelect = row.querySelector('select[name="itemCodeDropdown"]');
                  var quantity = row.querySelector('input[name="quantity"]');
                  var unitPrice = row.querySelector('input[name="unitPrice"]');
                  
                  console.log('행 ' + i + ':', {
                      itemSelect: itemSelect ? itemSelect.value : 'null',
                      quantity: quantity ? quantity.value : 'null',
                      unitPrice: unitPrice ? unitPrice.value : 'null'
                  });
                  
                  if (itemSelect && quantity && unitPrice) {
                      if (itemSelect.value && quantity.value && unitPrice.value) {
                          hasValidItems = true;
                          console.log('유효한 품목 발견:', itemSelect.value);
                          break;
                      }
                  }
              }
              
              if (!hasValidItems) {
                  console.log('❌ 품목 정보 누락 - 검증 실패');
                  console.log('품목 행 수:', itemRows.length);
                  console.log('hasValidItems:', hasValidItems);
                  alert('최소 하나의 품목을 입력해주세요.');
                  return false;
              }
              
              console.log('✅ 품목 검증 완료');
              console.log('폼 검증 완료 - 제출 진행');
              return true;
             
         } catch (error) {
             console.error('validateForm 함수 오류:', error);
             alert('폼 검증 중 오류가 발생했습니다: ' + error.message);
             return false;
         }
     }
      
      // 페이지 로드 시 이벤트 리스너 추가
      document.addEventListener('DOMContentLoaded', function() {
          console.log('=== DOM 로드 완료 ===');
          
          var form = document.getElementById('orderForm');
          if (form) {
              console.log('폼 요소 찾음:', form);
              
                            // 폼 제출 이벤트 리스너 추가
               form.addEventListener('submit', function(e) {
                   console.log('=== 폼 제출 이벤트 발생 ===');
                   
                   console.log('validateForm 함수 호출 전...');
                   var validationResult = validateForm();
                   console.log('validateForm 함수 결과:', validationResult);
                   
                   if (!validationResult) {
                       console.log('폼 검증 실패 - 제출 중단');
                       e.preventDefault();
                       return false;
                   }
                   
                   console.log('폼 검증 성공 - 제출 진행');
                   return true;
               });
          } else {
              console.error('폼 요소를 찾을 수 없습니다!');
          }
          
          // Save Order 버튼 클릭 이벤트도 추가
          var saveButton = document.querySelector('input[type="submit"][value="Save Order"]');
          if (saveButton) {
              console.log('Save Order 버튼 찾음:', saveButton);
              saveButton.addEventListener('click', function(e) {
                  console.log('=== Save Order 버튼 클릭됨 ===');
              });
          } else {
              console.error('Save Order 버튼을 찾을 수 없습니다!');
          }
      });
      
                 // 테스트용 함수
      function testJavaScript() {
          console.log('=== 테스트 버튼 클릭됨 ===');
          alert('JavaScript가 작동합니다!');
          
          // 폼 요소들 확인
          var form = document.getElementById('orderForm');
          var departmentId = document.getElementById('departmentId');
          var supplierId = document.getElementById('supplierId');
          var orderDate = document.getElementById('orderDate');
          var orderedBy = document.getElementById('orderedBy');
          
          console.log('폼:', form);
          console.log('부서 ID:', departmentId);
          console.log('공급업체 ID:', supplierId);
          console.log('주문일:', orderDate);
          console.log('주문자:', orderedBy);
          
          // 각 필드의 실제 값 확인
          console.log('=== 각 필드의 실제 값 ===');
          console.log('부서 값:', departmentId.value, '선택된 인덱스:', departmentId.selectedIndex);
          console.log('공급업체 값:', supplierId.value, '선택된 인덱스:', supplierId.selectedIndex);
          console.log('주문일 값:', orderDate.value);
          console.log('주문자 값:', orderedBy.value, '선택된 인덱스:', orderedBy.selectedIndex);
          
          // validateForm 함수 존재 여부 확인
          console.log('validateForm 함수 타입:', typeof validateForm);
          
          if (typeof validateForm === 'function') {
              console.log('validateForm 함수 직접 호출:');
              try {
                  var result = validateForm();
                  console.log('validateForm 실행 결과:', result);
              } catch (error) {
                  console.error('validateForm 실행 오류:', error);
              }
          } else {
              console.error('validateForm 함수가 정의되지 않았습니다!');
              console.log('사용 가능한 함수들:', Object.keys(window).filter(key => typeof window[key] === 'function'));
          }
      }
     </script>
</body>
</html>