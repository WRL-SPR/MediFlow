package com.mediflow.controller.hr;

import com.mediflow.dao.PositionDAO;
import com.mediflow.model.Position;
import com.mediflow.util.SessionUtil;

import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import com.google.gson.Gson;
import java.util.ArrayList;

public class PositionServlet extends HttpServlet {

    private PositionDAO positionDAO;

    @Override
    public void init() {
        System.out.println("=== PositionServlet 초기화 시작 ===");
        
        try {
            this.positionDAO = new PositionDAO();
            System.out.println("PositionDAO 객체 생성 완료");
            System.out.println("=== PositionServlet 초기화 완료 ===");
            
        } catch (Exception e) {
            System.err.println("PositionServlet 초기화 중 오류 발생: " + e.getMessage());
            e.printStackTrace();
        }
    }

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        System.out.println("=== PositionServlet doGet 호출 ===");
        System.out.println("요청 URL: " + req.getRequestURL());
        System.out.println("쿼리 문자열: " + req.getQueryString());
        
        // DAO 객체 null 체크
        if (this.positionDAO == null) {
            System.err.println("DAO 객체가 초기화되지 않았습니다!");
            resp.setContentType("text/html; charset=UTF-8");
            resp.getWriter().write("<h1>서버 오류</h1><p>데이터베이스 연결이 초기화되지 않았습니다.</p>");
            return;
        }

        String action = req.getParameter("action");
        if (action != null) action = action.trim().toLowerCase();

        System.out.println("처리할 action: [" + action + "]");

        try {
            switch (action == null ? "" : action) {
                case "list" -> showPositionList(req, resp);
                case "add" -> showPositionForm(req, resp);
                case "edit" -> showPositionEdit(req, resp);
                case "view" -> showPositionDetail(req, resp);
                case "save" -> savePosition(req, resp);
                case "update" -> updatePosition(req, resp);
                case "delete" -> deletePosition(req, resp);
                case "stats" -> getPositionStats(req, resp);
                default -> {
                    System.out.println("기본 직급 목록 페이지로 이동");
                    showPositionList(req, resp);
                }
            }
        } catch (Exception e) {
            System.err.println("PositionServlet doGet 처리 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 응답이 이미 커밋되었는지 확인
            if (!resp.isCommitted()) {
                req.setAttribute("errorMessage", "페이지 처리 중 오류가 발생했습니다: " + e.getMessage());
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
            } else {
                resp.setContentType("text/html; charset=UTF-8");
                resp.getWriter().write("<h1>오류 발생</h1><p>" + e.getMessage() + "</p>");
            }
        }
    }

    @Override
    protected void doPost(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        doGet(req, resp);
    }

    /**
     * 직급 목록 조회
     */
    private void showPositionList(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        System.out.println("=== 직급 목록 조회 ===");
        
        try {
            // 검색 파라미터
            String searchKeyword = req.getParameter("searchKeyword");
            String searchType = req.getParameter("searchType");

            System.out.println("직급 목록 조회 파라미터:");
            System.out.println("- searchKeyword: " + searchKeyword);
            System.out.println("- searchType: " + searchType);

            // 모든 직급 정보 조회
            System.out.println("직급 정보 조회 시작...");
            List<Position> positionList = positionDAO.findAll();
            System.out.println("직급 정보 조회 완료 - 조회된 직급 수: " + (positionList != null ? positionList.size() : "null"));

            // 직급별 직원 수 통계 조회
            System.out.println("직급별 통계 조회 시작...");
            
            // 디버깅 정보 출력
            positionDAO.debugPositionTable();
            
            List<Map<String, Object>> positionStats = positionDAO.getEmployeeCountByPosition();
            System.out.println("직급별 통계 조회 완료 - 조회된 통계 수: " + (positionStats != null ? positionStats.size() : "null"));

            // 요청 속성 설정
            req.setAttribute("positionList", positionList != null ? positionList : new ArrayList<>());
            req.setAttribute("positionStats", positionStats != null ? positionStats : new ArrayList<>());
            req.setAttribute("searchKeyword", searchKeyword);
            req.setAttribute("searchType", searchType);

            System.out.println("JSP 포워딩 시작...");
            // 페이지 포워딩
            req.getRequestDispatcher("/jsp/hr/position-list.jsp").forward(req, resp);
            System.out.println("JSP 포워딩 완료");

        } catch (Exception e) {
            System.err.println("직급 목록 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            // 오류 발생 시에도 기본 데이터로 페이지 표시
            try {
                req.setAttribute("positionList", new ArrayList<>());
                req.setAttribute("positionStats", new ArrayList<>());
                req.setAttribute("searchKeyword", "");
                req.setAttribute("searchType", "");
                req.setAttribute("errorMessage", "직급 목록 조회 중 오류가 발생했습니다: " + e.getMessage());
                
                req.getRequestDispatcher("/jsp/hr/position-list.jsp").forward(req, resp);
            } catch (Exception forwardError) {
                System.err.println("오류 페이지 포워딩 중 추가 오류: " + forwardError.getMessage());
                resp.setContentType("text/html; charset=UTF-8");
                resp.getWriter().write("<h1>직급 관리 시스템 오류</h1><p>직급 목록을 불러오는데 실패했습니다: " + e.getMessage() + "</p>");
            }
        }
    }

    /**
     * 직급 등록 폼
     */
    private void showPositionForm(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.setAttribute("errorMessage", "직급 등록은 관리자 또는 매니저만 가능합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }
            
            req.setAttribute("isEdit", false);
            req.getRequestDispatcher("/jsp/hr/position-form.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("직급 등록 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "직급 등록 폼 로드 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 직급 수정 폼
     */
    private void showPositionEdit(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                req.setAttribute("errorMessage", "직급 수정은 관리자 또는 매니저만 가능합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }
            
            Long positionId = parseLongParameter(req, "id");
            
            if (positionId == null) {
                req.setAttribute("errorMessage", "직급 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            Position position = positionDAO.findById(positionId);
            if (position == null) {
                req.setAttribute("errorMessage", "직급 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            req.setAttribute("position", position);
            req.setAttribute("isEdit", true);
            req.getRequestDispatcher("/jsp/hr/position-form.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("직급 수정 폼 로드 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "직급 수정 폼 로드 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 직급 상세 조회
     */
    private void showPositionDetail(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            Long positionId = parseLongParameter(req, "id");
            
            if (positionId == null) {
                req.setAttribute("errorMessage", "직급 ID가 필요합니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            Position position = positionDAO.findById(positionId);
            if (position == null) {
                req.setAttribute("errorMessage", "직급 정보를 찾을 수 없습니다.");
                req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
                return;
            }

            // 직급별 직원 수 조회
            boolean isInUse = positionDAO.isPositionInUse(positionId);

            req.setAttribute("position", position);
            req.setAttribute("isInUse", isInUse);
            req.getRequestDispatcher("/jsp/hr/position-detail.jsp").forward(req, resp);

        } catch (Exception e) {
            System.err.println("직급 상세 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            req.setAttribute("errorMessage", "직급 상세 조회 중 오류가 발생했습니다: " + e.getMessage());
            req.getRequestDispatcher("/jsp/common/error.jsp").forward(req, resp);
        }
    }

    /**
     * 직급 저장
     */
    private void savePosition(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "직급 등록은 관리자 또는 매니저만 가능합니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            // 파라미터 파싱
            String positionName = req.getParameter("positionName");
            Integer positionLevel = parseIntParameter(req, "positionLevel");
            BigDecimal baseSalaryMin = parseBigDecimalParameter(req, "baseSalaryMin");
            BigDecimal baseSalaryMax = parseBigDecimalParameter(req, "baseSalaryMax");
            Integer authorityLevel = parseIntParameter(req, "authorityLevel");
            String description = req.getParameter("description");

            // 필수 필드 검증
            if (positionName == null || positionName.trim().isEmpty()) {
                throw new RuntimeException("직급명은 필수입니다.");
            }
            if (positionLevel == null) {
                throw new RuntimeException("직급 레벨은 필수입니다.");
            }

            // Position 객체 생성
            Position position = new Position();
            position.setPositionName(positionName.trim());
            position.setPositionLevel(positionLevel);
            position.setBaseSalaryMin(baseSalaryMin);
            position.setBaseSalaryMax(baseSalaryMax);
            position.setAuthorityLevel(authorityLevel != null ? authorityLevel : 1);
            position.setDescription(description != null ? description.trim() : "");
            position.setIsActive("Y");
            position.setCreatedBy(getCurrentUsername(req));
            position.setUpdatedBy(getCurrentUsername(req));

            // 저장
            boolean success = positionDAO.insert(position);

            Map<String, Object> result = new HashMap<>();
            if (success) {
                result.put("success", true);
                result.put("message", "직급이 성공적으로 등록되었습니다.");
                result.put("positionId", position.getPositionId());
            } else {
                result.put("success", false);
                result.put("message", "직급 등록에 실패했습니다.");
            }

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("직급 저장 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 직급 수정
     */
    private void updatePosition(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자/매니저 권한 체크
            if (!SessionUtil.isAdmin(req) && !SessionUtil.isManager(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "직급 수정은 관리자 또는 매니저만 가능합니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            // 파라미터 파싱
            Long positionId = parseLongParameter(req, "positionId");
            String positionName = req.getParameter("positionName");
            Integer positionLevel = parseIntParameter(req, "positionLevel");
            BigDecimal baseSalaryMin = parseBigDecimalParameter(req, "baseSalaryMin");
            BigDecimal baseSalaryMax = parseBigDecimalParameter(req, "baseSalaryMax");
            Integer authorityLevel = parseIntParameter(req, "authorityLevel");
            String description = req.getParameter("description");

            if (positionId == null) {
                throw new RuntimeException("직급 ID가 필요합니다.");
            }

            // 기존 직급 정보 조회
            Position existingPosition = positionDAO.findById(positionId);
            if (existingPosition == null) {
                throw new RuntimeException("직급 정보를 찾을 수 없습니다.");
            }

            // 필수 필드 검증
            if (positionName == null || positionName.trim().isEmpty()) {
                throw new RuntimeException("직급명은 필수입니다.");
            }
            if (positionLevel == null) {
                throw new RuntimeException("직급 레벨은 필수입니다.");
            }

            // Position 객체 업데이트
            existingPosition.setPositionName(positionName.trim());
            existingPosition.setPositionLevel(positionLevel);
            existingPosition.setBaseSalaryMin(baseSalaryMin);
            existingPosition.setBaseSalaryMax(baseSalaryMax);
            existingPosition.setAuthorityLevel(authorityLevel != null ? authorityLevel : 1);
            existingPosition.setDescription(description != null ? description.trim() : "");
            existingPosition.setUpdatedBy(getCurrentUsername(req));

            // 수정
            boolean success = positionDAO.update(existingPosition);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "직급이 성공적으로 수정되었습니다." : "직급 수정에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("직급 수정 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 직급 삭제
     */
    private void deletePosition(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            // 관리자 권한 체크
            if (!SessionUtil.isAdmin(req)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "직급 삭제는 관리자만 가능합니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }
            
            Long positionId = parseLongParameter(req, "id");
            
            if (positionId == null) {
                throw new RuntimeException("직급 ID가 필요합니다.");
            }

            // 직급이 사용 중인지 확인
            if (positionDAO.isPositionInUse(positionId)) {
                Map<String, Object> errorResult = new HashMap<>();
                errorResult.put("success", false);
                errorResult.put("message", "해당 직급에 소속된 직원이 있어 삭제할 수 없습니다.");
                resp.setContentType("application/json; charset=UTF-8");
                resp.getWriter().write(new Gson().toJson(errorResult));
                return;
            }

            boolean success = positionDAO.delete(positionId);

            Map<String, Object> result = new HashMap<>();
            result.put("success", success);
            result.put("message", success ? "직급이 성공적으로 삭제되었습니다." : "직급 삭제에 실패했습니다.");

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("직급 삭제 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    /**
     * 직급 통계 조회
     */
    private void getPositionStats(HttpServletRequest req, HttpServletResponse resp) 
            throws ServletException, IOException {
        
        try {
            List<Map<String, Object>> stats = positionDAO.getEmployeeCountByPosition();
            
            Map<String, Object> result = new HashMap<>();
            result.put("success", true);
            result.put("stats", stats);

            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(result));

        } catch (Exception e) {
            System.err.println("직급 통계 조회 중 오류: " + e.getMessage());
            e.printStackTrace();
            
            Map<String, Object> errorResult = new HashMap<>();
            errorResult.put("success", false);
            errorResult.put("message", e.getMessage());
            
            resp.setContentType("application/json; charset=UTF-8");
            resp.getWriter().write(new Gson().toJson(errorResult));
        }
    }

    // 유틸리티 메서드들
    private Long parseLongParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            return value != null && !value.trim().isEmpty() ? Long.valueOf(value.trim()) : null;
        } catch (NumberFormatException e) {
            System.err.println("parseLongParameter 오류 - " + paramName + ": " + e.getMessage());
            return null;
        }
    }

    private Integer parseIntParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            return value != null && !value.trim().isEmpty() ? Integer.valueOf(value.trim()) : null;
        } catch (NumberFormatException e) {
            System.err.println("parseIntParameter 오류 - " + paramName + ": " + e.getMessage());
            return null;
        }
    }

    private BigDecimal parseBigDecimalParameter(HttpServletRequest req, String paramName) {
        try {
            String value = req.getParameter(paramName);
            return value != null && !value.trim().isEmpty() ? new BigDecimal(value.trim()) : BigDecimal.ZERO;
        } catch (NumberFormatException e) {
            System.err.println("parseBigDecimalParameter 오류 - " + paramName + ": " + e.getMessage());
            return BigDecimal.ZERO;
        }
    }

    private String getCurrentUsername(HttpServletRequest req) {
        String username = SessionUtil.getCurrentUsername(req);
        return username != null ? username : "SYSTEM";
    }
}
