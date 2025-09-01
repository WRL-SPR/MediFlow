package com.mediflow.controller.supplier;

import com.mediflow.controller.BaseServlet;
import com.mediflow.dao.SupplierDAO;
import com.mediflow.model.Supplier;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.sql.SQLException;
import java.util.Date;
import java.util.List;

public class SupplierServlet extends BaseServlet {
    private SupplierDAO supplierDAO;

    @Override
    public void init() throws ServletException {
        super.init();
        this.supplierDAO = new SupplierDAO();
    }

    @Override
    protected void handleGet(HttpServletRequest req, HttpServletResponse resp, String action) throws Exception {
        switch (action) {
            case "list":
                handleSupplierList(req, resp);
                break;
            case "form":
                handleSupplierForm(req, resp);
                break;
            case "view":
                handleSupplierView(req, resp);
                break;
            case "delete":
                handleSupplierDelete(req, resp);
                break;
            default:
                setErrorMessage(req, "잘못된 요청입니다.");
                redirectTo(resp, req.getContextPath() + "/supplier?action=list");
                break;
        }
    }

    @Override
    protected void handlePost(HttpServletRequest req, HttpServletResponse resp, String action) throws Exception {
        switch (action) {
            case "save":
                handleSupplierSave(req, resp);
                break;
            default:
                setErrorMessage(req, "잘못된 요청입니다.");
                redirectTo(resp, req.getContextPath() + "/supplier?action=list");
                break;
        }
    }

    /**
     * 공급업체 목록 조회
     */
    private void handleSupplierList(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        List<Supplier> suppliers = supplierDAO.getAllActiveSuppliers();
        
        // 통계 정보 추가
        int totalCount = suppliers.size();
        int activeCount = (int) suppliers.stream().filter(s -> s.isActive()).count();
        int preferredCount = (int) suppliers.stream().filter(s -> s.isPreferred()).count();
        
        // 주문 수는 별도로 계산 (간단하게 0으로 설정)
        int orderCount = 0;
        
        req.setAttribute("supplierList", suppliers);  // JSP에서 사용하는 키로 변경
        req.setAttribute("totalCount", totalCount);
        req.setAttribute("activeCount", activeCount);
        req.setAttribute("preferredCount", preferredCount);
        req.setAttribute("orderCount", orderCount);
        
        forwardToJSP(req, resp, "/jsp/inventory/supplier/list.jsp");
    }

    /**
     * 공급업체 등록/수정 폼
     */
    private void handleSupplierForm(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String supplierIdParam = req.getParameter("id");
        if (supplierIdParam != null && !supplierIdParam.isEmpty()) {
            Long supplierId = Long.parseLong(supplierIdParam);
            Supplier supplier = supplierDAO.getSupplierById(supplierId);
            req.setAttribute("supplier", supplier);
        }
        forwardToJSP(req, resp, "/jsp/inventory/supplier/form.jsp");
    }

    /**
     * 공급업체 상세 조회
     */
    private void handleSupplierView(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String supplierIdParam = req.getParameter("id");
        if (supplierIdParam != null && !supplierIdParam.isEmpty()) {
            Long supplierId = Long.parseLong(supplierIdParam);
            Supplier supplier = supplierDAO.getSupplierById(supplierId);
            req.setAttribute("supplier", supplier);
            forwardToJSP(req, resp, "/jsp/inventory/supplier/view.jsp");
        } else {
            setErrorMessage(req, "공급업체 ID가 필요합니다.");
            redirectTo(resp, req.getContextPath() + "/supplier?action=list");
        }
    }

    /**
     * 공급업체 삭제
     */
    private void handleSupplierDelete(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String message;
        try {
            Long supplierId = Long.parseLong(req.getParameter("id"));
            boolean isDeleted = supplierDAO.deleteSupplier(supplierId);
            
            if (isDeleted) {
                message = "successMessage=" + URLEncoder.encode("공급업체가 성공적으로 삭제되었습니다.", "UTF-8");
            } else {
                message = "errorMessage=" + URLEncoder.encode("삭제하려는 공급업체에 연결된 주문 데이터가 있어 삭제할 수 없습니다. 관련 주문 데이터를 먼저 삭제해주세요.", "UTF-8");
            }
        } catch (SQLException e) {
            message = "errorMessage=" + URLEncoder.encode("공급업체 삭제 중 데이터베이스 오류가 발생했습니다.", "UTF-8");
            e.printStackTrace();
        } catch (Exception e) {
            message = "errorMessage=" + URLEncoder.encode("공급업체 삭제 중 오류가 발생했습니다.", "UTF-8");
            e.printStackTrace();
        }
        
        redirectTo(resp, req.getContextPath() + "/supplier?action=list&" + message);
    }

    /**
     * 공급업체 저장 (등록/수정)
     */
    private void handleSupplierSave(HttpServletRequest req, HttpServletResponse resp) throws Exception {
        String message;
        try {
            String supplierIdParam = req.getParameter("supplierId");
            Long supplierId = null;
            
            if (supplierIdParam != null && !supplierIdParam.isEmpty()) {
                supplierId = Long.parseLong(supplierIdParam);
            }

            Supplier supplier = createSupplierFromRequest(req);
            
            if (supplierId != null) {
                // 수정
                supplier.setSupplierId(supplierId);
                supplier.setUpdatedDate(new Date());
                supplierDAO.updateSupplier(supplier);
                message = "successMessage=" + URLEncoder.encode("공급업체가 성공적으로 수정되었습니다.", "UTF-8");
            } else {
                // 등록
                supplier.setCreatedDate(new Date());
                supplier.setUpdatedDate(new Date());
                supplierId = supplierDAO.createSupplier(supplier);
                message = "successMessage=" + URLEncoder.encode("공급업체가 성공적으로 등록되었습니다.", "UTF-8");
            }
        } catch (Exception e) {
            message = "errorMessage=" + URLEncoder.encode("공급업체 저장 중 오류가 발생했습니다: " + e.getMessage(), "UTF-8");
            e.printStackTrace();
        }

        redirectTo(resp, req.getContextPath() + "/supplier?action=list&" + message);
    }

    /**
     * 요청 파라미터로부터 Supplier 객체 생성
     */
    private Supplier createSupplierFromRequest(HttpServletRequest req) {
        Supplier supplier = new Supplier();
        
        supplier.setSupplierCode(req.getParameter("supplierCode"));
        supplier.setSupplierName(req.getParameter("supplierName"));
        supplier.setSupplierType(req.getParameter("supplierType"));
        supplier.setContactPerson(req.getParameter("contactPerson"));
        supplier.setPhone(req.getParameter("phone"));
        supplier.setEmail(req.getParameter("email"));
        supplier.setAddress(req.getParameter("address"));
        
        // 기본값 설정으로 null 방지
        supplier.setCreditRating(req.getParameter("creditRating") != null ? req.getParameter("creditRating") : "B");
        supplier.setPaymentTerms(parseInteger(req.getParameter("paymentTerms"), 30));
        supplier.setDeliveryDays(parseInteger(req.getParameter("deliveryDays"), 7));
        supplier.setIsPreferred(req.getParameter("isPreferred") != null ? req.getParameter("isPreferred") : "N");
        supplier.setIsActive(req.getParameter("isActive") != null ? req.getParameter("isActive") : "Y");
        supplier.setNotes(req.getParameter("notes") != null ? req.getParameter("notes") : "");
        
        supplier.setCreatedBy("SYSTEM");
        supplier.setUpdatedBy("SYSTEM");
        
        return supplier;
    }

    /**
     * 문자열을 Integer로 변환하는 유틸리티 메서드
     */
    private Integer parseInteger(String value, Integer defaultValue) {
        try {
            return value != null && !value.trim().isEmpty() ? Integer.parseInt(value.trim()) : defaultValue;
        } catch (NumberFormatException e) {
            return defaultValue;
        }
    }
}