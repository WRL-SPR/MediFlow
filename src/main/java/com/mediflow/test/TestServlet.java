package com.mediflow.test;

import com.mediflow.util.DBUtil;
import com.mediflow.util.PasswordUtil;
import com.mediflow.util.SessionUtil;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.io.PrintWriter;
import java.sql.Connection;
import java.sql.DatabaseMetaData;

@WebServlet("/test")
public class TestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws IOException {

        request.setCharacterEncoding("UTF-8");
        response.setCharacterEncoding("UTF-8");
        response.setContentType("text/html;charset=UTF-8");

        // 쿼리 파라미터
        final String testPw = n(request.getParameter("pw"));
        final boolean rotate = "1".equals(n(request.getParameter("rotate")));

        // 세션 회전 시뮬레이션(선택)
        if (rotate) {
            SessionUtil.rotateSession(request);
        }

        try (PrintWriter out = response.getWriter()) {
            out.println("""
                <!DOCTYPE html>
                <html lang="ko">
                <head>
                  <meta charset="UTF-8">
                  <meta name="viewport" content="width=device-width, initial-scale=1">
                  <title>MediFlow 시스템 테스트(진단 강화)</title>
                  <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/css/bootstrap.min.css" rel="stylesheet">
                  <link href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css" rel="stylesheet">
                  <style>
                     .test-success{color:#28a745}.test-fail{color:#dc3545}.test-info{color:#17a2b8}
                     .mono{font-family:ui-monospace,SFMono-Regular,Menlo,Consolas,"Liberation Mono",monospace}
                     .small{font-size:.9rem} .break{word-break:break-all}
                  </style>
                </head>
                <body class="bg-light">
                <div class="container mt-4">
                  <div class="row justify-content-center">
                    <div class="col-lg-10">
                      <div class="card">
                        <div class="card-header bg-primary text-white">
                          <h3 class="m-0"><i class="fas fa-heartbeat me-2"></i>MediFlow 시스템 테스트 (진단 강화)</h3>
                        </div>
                        <div class="card-body">
            """);

            // ─────────────────────────────────────────────────────────────
            // 0) 빠른 액션/링크
            out.println("<div class='d-flex flex-wrap gap-2 mb-3'>");
            out.println(btnLink(request, "/", "primary", "fa-home", "메인"));
            out.println(btnLink(request, "/login?action=form", "success", "fa-sign-in-alt", "로그인"));
            out.println(btnLink(request, "/dashboard", "info", "fa-tachometer-alt", "대시보드"));
            out.println(btnLink(request, "/db-test", "warning", "fa-database", "DB 상세 테스트"));
            out.println(btnLink(request, "/test?rotate=1", "secondary", "fa-sync", "세션 회전(rotate)"));
            out.println("</div>");

            // ─────────────────────────────────────────────────────────────
            // 1) 환경 정보
            out.println("<h5 class='mt-3'><i class='fas fa-server me-2'></i>시스템 환경</h5>");
            out.println("<div class='row mb-3'>");
            out.println("<div class='col-md-6'><table class='table table-sm'>");
            out.println(row("Java 버전", sys("java.version"), true));
            out.println(row("Java 벤더", sys("java.vendor")));
            out.println(row("OS", sys("os.name") + " " + sys("os.version")));
            out.println(row("서버", escape(getServletContext().getServerInfo())));
            out.println("</table></div>");
            out.println("<div class='col-md-6'><table class='table table-sm'>");
            out.println(row("컨텍스트", escape(request.getContextPath())));
            out.println(row("포트", String.valueOf(request.getServerPort())));
            out.println(row("인코딩", escape(request.getCharacterEncoding())));
            out.println(row("현재시간", new java.util.Date().toString()));
            out.println("</table></div>");
            out.println("</div>");

            // ─────────────────────────────────────────────────────────────
            // 2) DB 연결(시간/메타데이터)
            out.println("<h5 class='mt-3'><i class='fas fa-database me-2'></i>DB 연결</h5>");
            out.println("<div class='alert alert-light border'>");
            try {
                long t0 = System.nanoTime();
                boolean dbOk = DBUtil.testConnection();
                long elapsed1 = (System.nanoTime() - t0) / 1_000_000;

                out.println(icon(dbOk) + " DB 연결 : " + (dbOk ? "성공" : "실패") +
                        " <span class='text-muted'>(약 " + elapsed1 + " ms)</span><br>");

                // 메타데이터
                try (Connection con = DBUtil.getConnection()) {
                    DatabaseMetaData md = con.getMetaData();
                    out.println("<div class='mt-2 small mono break'>");
                    out.println("Driver : " + escape(md.getDriverName()) + " " + escape(md.getDriverVersion()) + "<br>");
                    out.println("DB     : " + escape(md.getDatabaseProductName()) + " " + escape(md.getDatabaseProductVersion()) + "<br>");
                    out.println("URL    : " + escape(nullSafe(md.getURL())) + "<br>");
                    out.println("</div>");
                } catch (Exception metaE) {
                    out.println("<div class='text-muted small'>메타데이터 조회 실패: " + escape(metaE.getMessage()) + "</div>");
                }
            } catch (Exception e) {
                out.println(fail("DB 오류: " + escape(e.getMessage())));
            }
            out.println("</div>");

            // ─────────────────────────────────────────────────────────────
            // 3) 비밀번호 유틸 (입력 기반 검사)
            out.println("<h5 class='mt-3'><i class='fas fa-key me-2'></i>비밀번호 유틸</h5>");
            out.println("<div class='alert alert-light border'>");

            // 입력 폼
            out.println("<form method='get' class='row g-2 mb-3'>");
            out.println("<div class='col-sm-8'><input name='pw' type='text' class='form-control' placeholder='테스트 비밀번호 입력' value='" + escape(testPw) + "'/></div>");
            out.println("<div class='col-sm-4 d-grid'><button class='btn btn-outline-primary' type='submit'><i class='fas fa-play me-1'></i>검사</button></div>");
            out.println("</form>");

            final String inputPw = testPw.isEmpty() ? "admin123" : testPw;
            out.println("<div class='small text-muted mb-2'>입력값: <span class='mono'>" + escape(inputPw) + "</span></div>");

            try {
                // 신규(Salt+SHA-256 → Base64)
                String salted = PasswordUtil.encode(inputPw);
                boolean saltedMatch = PasswordUtil.matches(inputPw, salted);

                out.println(sectionTitle("신규(Salt+SHA-256 → Base64)"));
                out.println(kv("해시(Base64)", salted));
                out.println(kv("검증", flag(saltedMatch)));

                // 레거시(MD5 hex)
                String md5 = PasswordUtil.simpleHash(inputPw);
                boolean md5Match = PasswordUtil.matches(inputPw, md5);

                out.println(sectionTitle("레거시(MD5 hex)"));
                out.println(kv("MD5(hex)", md5 + " (len=" + md5.length() + ")"));
                out.println(kv("검증", flag(md5Match)));

                // 평문
                boolean plainMatch = PasswordUtil.matches(inputPw, inputPw);
                out.println(sectionTitle("평문(초기 seed 대비)"));
                out.println(kv("원문", inputPw));
                out.println(kv("검증", flag(plainMatch)));

            } catch (Exception e) {
                out.println(fail("비밀번호 테스트 오류: " + escape(e.getMessage())));
            }
            out.println("</div>");

            // ─────────────────────────────────────────────────────────────
            // 4) 세션/쿠키 진단
            out.println("<h5 class='mt-3'><i class='fas fa-user-lock me-2'></i>세션/쿠키</h5>");
            out.println("<div class='alert alert-light border'>");
            try {
                HttpSession s = request.getSession();
                int ttl = s.getMaxInactiveInterval();
                out.println(kv("세션 ID", s.getId()));
                out.println(kv("생성 시각", new java.util.Date(s.getCreationTime()).toString()));
                out.println(kv("최근 접근", new java.util.Date(s.getLastAccessedTime()).toString()));
                out.println(kv("세션 만료(초)", String.valueOf(ttl)));

                // 로그인 플래그
                boolean loggedIn = SessionUtil.isLoggedIn(request);
                out.println(kv("로그인 상태", flag(loggedIn)));

                // cookie 요약
                Cookie[] cookies = request.getCookies();
                out.println("<div class='mt-2 small'><strong>쿠키</strong></div>");
                if (cookies != null) {
                    out.println("<ul class='small mono'>");
                    for (Cookie c : cookies) {
                        out.println("<li>" + escape(c.getName()) + "=" + escape(c.getValue()) + "</li>");
                    }
                    out.println("</ul>");
                } else {
                    out.println("<div class='small text-muted'>쿠키 없음</div>");
                }
            } catch (Exception e) {
                out.println(fail("세션 테스트 오류: " + escape(e.getMessage())));
            }
            out.println("</div>");

            // ─────────────────────────────────────────────────────────────
            // 5) 요청 헤더 요약(권한 문제 디버깅 시 편리)
            out.println("<h5 class='mt-3'><i class='fas fa-list me-2'></i>요청 헤더</h5>");
            out.println("<div class='alert alert-light border small'>");
            out.println("<div class='mono break'>");
            var names = request.getHeaderNames();
            while (names.hasMoreElements()) {
                String name = names.nextElement();
                out.println(escape(name) + ": " + escape(request.getHeader(name)) + "<br>");
            }
            out.println("</div>");
            out.println("</div>");

            // ─────────────────────────────────────────────────────────────
            out.println("""
                        </div>
                      </div>
                    </div>
                  </div>
                </div>
                <script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.2/dist/js/bootstrap.bundle.min.js"></script>
                </body>
                </html>
            """);
        }
    }

    // ────────────────────────────── 헬퍼들 ──────────────────────────────
    private static String n(String s) { return s == null ? "" : s.trim(); }
    private static String sys(String k) { return System.getProperty(k, ""); }
    private static String nullSafe(String s) { return s == null ? "" : s; }

    private static String escape(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;");
    }

    private static String icon(boolean ok) {
        return ok
                ? "<i class='fas fa-check-circle test-success'></i>"
                : "<i class='fas fa-times-circle test-fail'></i>";
    }
    private static String flag(boolean ok) { return ok ? "<span class='test-success'>성공</span>" : "<span class='test-fail'>실패</span>"; }

    private static String row(String key, String val) { return row(key, val, false); }
    private static String row(String key, String val, boolean highlight) {
        String v = highlight ? "<span class='test-info mono'>" + escape(val) + "</span>" : escape(val);
        return "<tr><th>" + escape(key) + "</th><td>" + v + "</td></tr>";
    }
    private static String kv(String key, String val) {
        return "<div class='small'><strong>" + escape(key) + ":</strong> <span class='mono break'>" + escape(val) + "</span></div>";
    }
    private static String fail(String msg) { return "<div class='small text-danger'><i class='fas fa-exclamation-triangle me-1'></i>" + msg + "</div>"; }
    private static String sectionTitle(String t) { return "<div class='mt-3 mb-1'><strong>" + escape(t) + "</strong></div>"; }

    private static String btnLink(HttpServletRequest req, String path, String color, String icon, String label) {
        String href = req.getContextPath() + path;
        return "<a href='" + escape(href) + "' class='btn btn-" + color + " btn-sm'>"
                + "<i class='fas " + escape(icon) + " me-1'></i>" + escape(label) + "</a>";
    }
}
