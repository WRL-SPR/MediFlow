package com.mediflow.controller.inventory;

import com.mediflow.dao.SupplierDAO;
import com.mediflow.model.Supplier;
import com.mediflow.util.SessionUtil;
import com.mediflow.util.ValidationUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.sql.SQLException;
import java.util.Date;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * 공급업체 관리 서블릿
 * 공급업체의 CRUD 작업과 검색, 필터링 기능을 제공
 */
@WebServlet("/inventory/supplier")
public class SupplierServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    
    private SupplierDAO supplierDAO;
    
    @Override
    public void init() throws ServletException {
        supplierDAO = new SupplierDAO();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 사용자 인증 확인
        if (!SessionUtil.isLoggedIn(request)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            switch (action != null ? action : "list") {
                case "list":
                    listSuppliers(request, response);
                    break;
                case "view":
                    viewSupplier(request, response);
                    break;
                case "edit":
                    editSupplier(request, response);
                    break;
                case "add":
                    showAddForm(request, response);
                    break;
                case "stats":
                    getSupplierStats(request, response);
                    break;
                case "search":
                    searchSuppliers(request, response);
                    break;
                case "export":
                    exportSuppliers(request, response);
                    break;
                default:
                    listSuppliers(request, response);
                    break;
            }
        } catch (SQLException e) {
            log("공급업체 관리 중 SQL 오류 발생", e);
            request.setAttribute("error", "데이터베이스 오류가 발생했습니다: " + e.getMessage());
            request.getRequestDispatcher("/jsp/common/error.jsp").forward(request, response);
        } catch (Exception e) {
            log("공급업체 관리 중 오류 발생", e);
            request.setAttribute("error", "시스템 오류가 발생했습니다: " + e.getMessage());
            request.getRequestDispatcher("/jsp/common/error.jsp").forward(request, response);
        }
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        // 사용자 인증 확인
        if (!SessionUtil.isLoggedIn(request)) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }
        
        String action = request.getParameter("action");
        
        try {
            switch (action != null ? action : "create") {
                case "create":
                    createSupplier(request, response);
                    break;
                case "update":
                    updateSupplier(request, response);
                    break;
                case "delete":
                    deleteSupplier(request, response);
                    break;
                case "activate":
                    bulkActivate(request, response);
                    break;
                case "deactivate":
                    bulkDeactivate(request, response);
                    break;
                case "bulkDelete":
                    bulkDelete(request, response);
                    break;
                default:
                    response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 요청입니다.");
                    break;
            }
        } catch (SQLException e) {
            log("공급업체 관리 중 SQL 오류 발생", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "데이터베이스 오류가 발생했습니다.");
        } catch (Exception e) {
            log("공급업체 관리 중 오류 발생", e);
            response.sendError(HttpServletResponse.SC_INTERNAL_SERVER_ERROR, "시스템 오류가 발생했습니다.");
        }
    }
    
    /**
     * 공급업체 목록 조회
     */
    private void listSuppliers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        // 검색 및 필터링 파라미터
        String searchTerm = request.getParameter("searchTerm");
        String supplierType = request.getParameter("supplierType");
        String creditRating = request.getParameter("creditRating");
        String status = request.getParameter("status");
        String isPreferred = request.getParameter("isPreferred");
        
        // 디버깅 로그 추가
        System.out.println("[SupplierServlet] 검색 파라미터:");
        System.out.println("  - searchTerm: " + searchTerm);
        System.out.println("  - supplierType: " + supplierType);
        System.out.println("  - creditRating: " + creditRating);
        System.out.println("  - status: " + status);
        System.out.println("  - isPreferred: " + isPreferred);
        
        // 페이지네이션 파라미터
        int page = 1;
        int pageSize = 20;
        try {
            page = Integer.parseInt(request.getParameter("page"));
        } catch (NumberFormatException e) {
            // 기본값 사용
        }
        
        int offset = (page - 1) * pageSize;
        
        System.out.println("[SupplierServlet] 페이지네이션:");
        System.out.println("  - page: " + page);
        System.out.println("  - pageSize: " + pageSize);
        System.out.println("  - offset: " + offset);
        
        // 공급업체 목록 조회
        List<Supplier> suppliers = supplierDAO.searchSuppliersWithFilters(
            searchTerm, supplierType, creditRating, isPreferred, status, offset, pageSize);
        
        System.out.println("[SupplierServlet] DAO에서 반환된 공급업체 수: " + (suppliers != null ? suppliers.size() : 0));
        
        // 전체 개수 조회
        int totalCount = supplierDAO.getSupplierCountWithFilters(
            searchTerm, supplierType, creditRating, status, isPreferred);
        
        System.out.println("[SupplierServlet] 전체 공급업체 수: " + totalCount);
        
        // 통계 정보
        int activeCount = supplierDAO.getActiveSupplierCount();
        int preferredCount = supplierDAO.getPreferredSupplierCount();
        int orderCount = supplierDAO.getTotalOrderCount();
        
        System.out.println("[SupplierServlet] 통계 정보:");
        System.out.println("  - activeCount: " + activeCount);
        System.out.println("  - preferredCount: " + preferredCount);
        System.out.println("  - orderCount: " + orderCount);
        
        // 페이지네이션 계산
        int totalPages = (int) Math.ceil((double) totalCount / pageSize);
        
        // 요청 속성 설정
        request.setAttribute("suppliers", suppliers);
        request.setAttribute("totalCount", totalCount);
        request.setAttribute("activeCount", activeCount);
        request.setAttribute("preferredCount", preferredCount);
        request.setAttribute("orderCount", orderCount);
        request.setAttribute("currentPage", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("pageSize", pageSize);
        
        // 검색 파라미터 유지
        request.setAttribute("searchTerm", searchTerm);
        request.setAttribute("supplierType", supplierType);
        request.setAttribute("creditRating", creditRating);
        request.setAttribute("status", status);
        request.setAttribute("isPreferred", isPreferred);
        
        // JSP로 포워딩
        request.getRequestDispatcher("/jsp/inventory/supplier/list.jsp").forward(request, response);
    }
    
    /**
     * 공급업체 상세보기
     */
    private void viewSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "공급업체 ID가 필요합니다.");
            return;
        }
        
        try {
            Long supplierId = Long.parseLong(idParam);
            Supplier supplier = supplierDAO.getSupplierById(supplierId);
            
            if (supplier == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "공급업체를 찾을 수 없습니다.");
                return;
            }
            
            request.setAttribute("supplier", supplier);
            request.getRequestDispatcher("/jsp/inventory/supplier/view.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 공급업체 ID입니다.");
        }
    }
    
    /**
     * 공급업체 수정 폼 표시
     */
    private void editSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "공급업체 ID가 필요합니다.");
            return;
        }
        
        try {
            Long supplierId = Long.parseLong(idParam);
            Supplier supplier = supplierDAO.getSupplierById(supplierId);
            
            if (supplier == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "공급업체를 찾을 수 없습니다.");
                return;
            }
            
            request.setAttribute("supplier", supplier);
            request.getRequestDispatcher("/jsp/inventory/supplier/edit.jsp").forward(request, response);
            
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 공급업체 ID입니다.");
        }
    }
    
    /**
     * 공급업체 등록 폼 표시
     */
    private void showAddForm(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        request.getRequestDispatcher("/jsp/inventory/supplier/add.jsp").forward(request, response);
    }
    
    /**
     * 공급업체 생성
     */
    private void createSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        // 폼 데이터 검증
        Map<String, String> errors = validateSupplierData(request);
        if (!errors.isEmpty()) {
            request.setAttribute("errors", errors);
            request.setAttribute("supplier", createSupplierFromRequest(request));
            request.getRequestDispatcher("/jsp/inventory/supplier/add.jsp").forward(request, response);
            return;
        }
        
        // 공급업체 객체 생성
        Supplier supplier = createSupplierFromRequest(request);
        supplier.setCreatedDate(new Date());
        supplier.setUpdatedDate(new Date());
        supplier.setCreatedBy(SessionUtil.getCurrentUser(request).getUsername());
        supplier.setUpdatedBy(SessionUtil.getCurrentUser(request).getUsername());
        
        // 데이터베이스에 저장
        Long supplierId = supplierDAO.createSupplier(supplier);
        
        if (supplierId != null) {
            // 성공 시 목록 페이지로 리다이렉트
            response.sendRedirect(request.getContextPath() + "/inventory/supplier?success=created");
        } else {
            // 실패 시 오류 메시지와 함께 폼으로 돌아가기
            request.setAttribute("error", "공급업체 등록에 실패했습니다.");
            request.setAttribute("supplier", supplier);
            request.getRequestDispatcher("/jsp/inventory/supplier/add.jsp").forward(request, response);
        }
    }
    
    /**
     * 공급업체 수정
     */
    private void updateSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String idParam = request.getParameter("supplierId");
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "공급업체 ID가 필요합니다.");
            return;
        }
        
        try {
            Long supplierId = Long.parseLong(idParam);
            
            // 기존 공급업체 확인
            Supplier existingSupplier = supplierDAO.getSupplierById(supplierId);
            if (existingSupplier == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "공급업체를 찾을 수 없습니다.");
                return;
            }
            
            // 폼 데이터 검증
            Map<String, String> errors = validateSupplierData(request);
            if (!errors.isEmpty()) {
                request.setAttribute("errors", errors);
                request.setAttribute("supplier", createSupplierFromRequest(request));
                request.getRequestDispatcher("/jsp/inventory/supplier/edit.jsp").forward(request, response);
                return;
            }
            
            // 공급업체 객체 업데이트
            Supplier supplier = createSupplierFromRequest(request);
            supplier.setSupplierId(supplierId);
            supplier.setUpdatedDate(new Date());
            supplier.setUpdatedBy(SessionUtil.getCurrentUser(request).getUsername());
            
            // 데이터베이스 업데이트
            boolean success = supplierDAO.updateSupplier(supplier);
            
            if (success) {
                // 성공 시 상세보기 페이지로 리다이렉트
                response.sendRedirect(request.getContextPath() + "/inventory/supplier?action=view&id=" + supplierId + "&success=updated");
            } else {
                // 실패 시 오류 메시지와 함께 폼으로 돌아가기
                request.setAttribute("error", "공급업체 수정에 실패했습니다.");
                request.setAttribute("supplier", supplier);
                request.getRequestDispatcher("/jsp/inventory/supplier/edit.jsp").forward(request, response);
            }
            
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 공급업체 ID입니다.");
        }
    }
    
    /**
     * 공급업체 삭제
     */
    private void deleteSupplier(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String idParam = request.getParameter("id");
        if (idParam == null || idParam.trim().isEmpty()) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "공급업체 ID가 필요합니다.");
            return;
        }
        
        try {
            Long supplierId = Long.parseLong(idParam);
            
            // 공급업체 존재 확인
            Supplier supplier = supplierDAO.getSupplierById(supplierId);
            if (supplier == null) {
                response.sendError(HttpServletResponse.SC_NOT_FOUND, "공급업체를 찾을 수 없습니다.");
                return;
            }
            
            // 삭제 실행
            boolean success = supplierDAO.deleteSupplier(supplierId);
            
            if (success) {
                response.getWriter().write("success");
            } else {
                response.getWriter().write("error");
            }
            
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST, "잘못된 공급업체 ID입니다.");
        }
    }
    
    /**
     * 공급업체 통계 조회
     */
    private void getSupplierStats(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        Map<String, Object> stats = new HashMap<>();
        stats.put("totalCount", supplierDAO.getSupplierCount());
        stats.put("activeCount", supplierDAO.getActiveSupplierCount());
        stats.put("preferredCount", supplierDAO.getPreferredSupplierCount());
        stats.put("orderCount", supplierDAO.getTotalOrderCount());
        
        // JSON 응답
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder json = new StringBuilder();
        json.append("{");
        json.append("\"totalCount\":").append(stats.get("totalCount")).append(",");
        json.append("\"activeCount\":").append(stats.get("activeCount")).append(",");
        json.append("\"preferredCount\":").append(stats.get("preferredCount")).append(",");
        json.append("\"orderCount\":").append(stats.get("orderCount"));
        json.append("}");
        
        response.getWriter().write(json.toString());
    }
    
    /**
     * 공급업체 검색
     */
    private void searchSuppliers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String searchTerm = request.getParameter("term");
        if (searchTerm == null || searchTerm.trim().isEmpty()) {
            response.getWriter().write("[]");
            return;
        }
        
        List<Supplier> suppliers = supplierDAO.searchSuppliersByName(searchTerm.trim());
        
        // JSON 응답
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        StringBuilder json = new StringBuilder();
        json.append("[");
        
        for (int i = 0; i < suppliers.size(); i++) {
            Supplier supplier = suppliers.get(i);
            json.append("{");
            json.append("\"supplierId\":").append(supplier.getSupplierId()).append(",");
            json.append("\"supplierCode\":\"").append(supplier.getSupplierCode()).append("\",");
            json.append("\"supplierName\":\"").append(supplier.getSupplierName()).append("\",");
            json.append("\"supplierType\":\"").append(supplier.getSupplierType() != null ? supplier.getSupplierType() : "").append("\"");
            json.append("}");
            
            if (i < suppliers.size() - 1) {
                json.append(",");
            }
        }
        
        json.append("]");
        response.getWriter().write(json.toString());
    }
    
    /**
     * 공급업체 내보내기
     */
    private void exportSuppliers(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        // 검색 및 필터링 파라미터
        String searchTerm = request.getParameter("searchTerm");
        String supplierType = request.getParameter("supplierType");
        String creditRating = request.getParameter("creditRating");
        String status = request.getParameter("status");
        String isPreferred = request.getParameter("isPreferred");
        
        // 모든 공급업체 조회 (페이지네이션 없음)
        List<Supplier> suppliers = supplierDAO.searchSuppliersWithFilters(
            searchTerm, supplierType, creditRating, status, isPreferred, 1, Integer.MAX_VALUE);
        
        // CSV 형식으로 내보내기
        response.setContentType("text/csv; charset=UTF-8");
        response.setHeader("Content-Disposition", "attachment; filename=suppliers.csv");
        
        StringBuilder csv = new StringBuilder();
        csv.append("코드,이름,유형,전화번호,이메일,주소,신용등급,결제조건,상태,선호여부,등록일\n");
        
        for (Supplier supplier : suppliers) {
            csv.append(String.format("\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\",\"%s\"\n",
                supplier.getSupplierCode(),
                supplier.getSupplierName(),
                supplier.getSupplierType() != null ? supplier.getSupplierType() : "",
                supplier.getPhone() != null ? supplier.getPhone() : "",
                supplier.getEmail() != null ? supplier.getEmail() : "",
                supplier.getAddress() != null ? supplier.getAddress() : "",
                supplier.getCreditRating() != null ? supplier.getCreditRating() : "",
                supplier.getPaymentTerms() != null ? supplier.getPaymentTerms() : "",
                "Y".equals(supplier.getIsActive()) ? "활성" : "비활성",
                "Y".equals(supplier.getIsPreferred()) ? "선호" : "일반",
                supplier.getCreatedDate() != null ? supplier.getCreatedDate().toString() : ""
            ));
        }
        
        response.getWriter().write(csv.toString());
    }
    
    /**
     * 일괄 활성화
     */
    private void bulkActivate(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String[] ids = request.getParameterValues("ids");
        if (ids == null || ids.length == 0) {
            response.getWriter().write("error: no ids provided");
            return;
        }
        
        int successCount = 0;
        for (String id : ids) {
            try {
                Long supplierId = Long.parseLong(id);
                if (supplierDAO.activateSupplier(supplierId)) {
                    successCount++;
                }
            } catch (NumberFormatException e) {
                // 잘못된 ID는 무시
            }
        }
        
        if (successCount > 0) {
            response.getWriter().write("success: " + successCount + " suppliers activated");
        } else {
            response.getWriter().write("error: no suppliers activated");
        }
    }
    
    /**
     * 일괄 비활성화
     */
    private void bulkDeactivate(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String[] ids = request.getParameterValues("ids");
        if (ids == null || ids.length == 0) {
            response.getWriter().write("error: no ids provided");
            return;
        }
        
        int successCount = 0;
        for (String id : ids) {
            try {
                Long supplierId = Long.parseLong(id);
                if (supplierDAO.deactivateSupplier(supplierId)) {
                    successCount++;
                }
            } catch (NumberFormatException e) {
                // 잘못된 ID는 무시
            }
        }
        
        if (successCount > 0) {
            response.getWriter().write("success: " + successCount + " suppliers deactivated");
        } else {
            response.getWriter().write("error: no suppliers deactivated");
        }
    }
    
    /**
     * 일괄 삭제
     */
    private void bulkDelete(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException, SQLException {
        
        String[] ids = request.getParameterValues("ids");
        if (ids == null || ids.length == 0) {
            response.getWriter().write("error: no ids provided");
            return;
        }
        
        int successCount = 0;
        for (String id : ids) {
            try {
                Long supplierId = Long.parseLong(id);
                if (supplierDAO.deleteSupplier(supplierId)) {
                    successCount++;
                }
            } catch (NumberFormatException e) {
                // 잘못된 ID는 무시
            }
        }
        
        if (successCount > 0) {
            response.getWriter().write("success: " + successCount + " suppliers deleted");
        } else {
            response.getWriter().write("error: no suppliers deleted");
        }
    }
    
    /**
     * 공급업체 데이터 검증
     */
    private Map<String, String> validateSupplierData(HttpServletRequest request) {
        Map<String, String> errors = new HashMap<>();
        
        String supplierCode = request.getParameter("supplierCode");
        String supplierName = request.getParameter("supplierName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        
        // 필수 필드 검증
        if (ValidationUtil.isEmpty(supplierCode)) {
            errors.put("supplierCode", "공급업체 코드는 필수입니다.");
        } else if (supplierCode.length() > 20) {
            errors.put("supplierCode", "공급업체 코드는 20자 이하여야 합니다.");
        }
        
        if (ValidationUtil.isEmpty(supplierName)) {
            errors.put("supplierName", "공급업체명은 필수입니다.");
        } else if (supplierName.length() > 100) {
            errors.put("supplierName", "공급업체명은 100자 이하여야 합니다.");
        }
        
        // 이메일 형식 검증
        if (!ValidationUtil.isEmpty(email) && !ValidationUtil.isValidEmail(email)) {
            errors.put("email", "올바른 이메일 형식이 아닙니다.");
        }
        
        // 전화번호 형식 검증
        if (!ValidationUtil.isEmpty(phone) && !ValidationUtil.isValidPhone(phone)) {
            errors.put("phone", "올바른 전화번호 형식이 아닙니다.");
        }
        
        return errors;
    }
    
    /**
     * 요청에서 공급업체 객체 생성
     */
    private Supplier createSupplierFromRequest(HttpServletRequest request) {
        Supplier supplier = new Supplier();
        
        supplier.setSupplierCode(request.getParameter("supplierCode"));
        supplier.setSupplierName(request.getParameter("supplierName"));
        supplier.setSupplierType(request.getParameter("supplierType"));
        supplier.setBusinessNumber(request.getParameter("businessNumber"));
        supplier.setPhone(request.getParameter("phone"));
        supplier.setEmail(request.getParameter("email"));
        supplier.setFax(request.getParameter("fax"));
        supplier.setWebsite(request.getParameter("website"));
        supplier.setAddress(request.getParameter("address"));
        supplier.setCreditRating(request.getParameter("creditRating"));
        supplier.setPaymentTerms(parseInteger(request.getParameter("paymentTerms")));
        supplier.setMinimumOrderAmount(parseDouble(request.getParameter("minimumOrderAmount")));
        supplier.setDiscountRate(parseDouble(request.getParameter("discountRate")));
        supplier.setBankAccount(request.getParameter("bankAccount"));
        supplier.setTaxNumber(request.getParameter("taxNumber"));
        supplier.setIsPreferred("Y".equals(request.getParameter("isPreferred")) ? "Y" : "N");
        supplier.setIsActive("Y".equals(request.getParameter("isActive")) ? "Y" : "N");
        supplier.setNotes(request.getParameter("notes"));
        
        return supplier;
    }
    
    /**
     * 문자열을 Integer로 변환
     */
    private Integer parseInteger(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            return Integer.parseInt(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
    
    /**
     * 문자열을 Double로 변환
     */
    private Double parseDouble(String value) {
        if (value == null || value.trim().isEmpty()) {
            return null;
        }
        try {
            return Double.parseDouble(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
} 