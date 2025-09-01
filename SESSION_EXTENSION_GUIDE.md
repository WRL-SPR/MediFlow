# MediFlow 세션 연장 기능 가이드

## 🎯 개요

MediFlow 시스템에 자동 세션 연장 기능을 구현했습니다. 사용자가 2분 동안 아무 활동이 없으면 경고 모달을 표시하고, 세션 연장 여부를 묻습니다.

## ✨ 주요 기능

### 1. 자동 활동 감지
- **마우스 활동**: 클릭, 이동, 드래그
- **키보드 활동**: 키 입력, 단축키
- **터치 활동**: 모바일/태블릿 터치
- **스크롤 활동**: 페이지 스크롤
- **폼 입력**: 텍스트 입력, 선택 변경
- **페이지 가시성**: 탭 전환 감지

### 2. 세션 관리
- **기본 타임아웃**: 2분 (120초)
- **경고 시간**: 30초 전 알림
- **자동 연장**: 30분으로 세션 연장
- **수동 연장**: 사용자가 선택적으로 연장

### 3. 사용자 경험
- **경고 모달**: 세션 만료 30초 전 표시
- **카운트다운**: 남은 시간 실시간 표시
- **토스트 메시지**: 연장 성공/실패 알림
- **자동 리다이렉트**: 만료 시 로그인 페이지로 이동

## 🏗️ 아키텍처

### Frontend (JavaScript)
```
session-manager.js
├── SessionManager 클래스
├── 활동 이벤트 리스너
├── 타이머 관리
├── 모달 제어
└── AJAX 통신
```

### Backend (Java)
```
SessionExtendServlet
├── 세션 유효성 검증
├── 세션 타임아웃 연장
├── JSON 응답 처리
└── 로그 기록
```

### UI Components
```
session-extend-modal.jsp
├── 경고 모달
├── 세션 만료 모달
└── 반응형 디자인
```

## 📁 파일 구조

```
MediFlow/
├── src/main/webapp/
│   ├── js/
│   │   └── session-manager.js          # 세션 관리 JavaScript
│   ├── jsp/
│   │   ├── common/
│   │   │   └── session-extend-modal.jsp # 세션 연장 모달
│   │   └── dashboard/
│   │       └── main.jsp                # 대시보드 (모달 포함)
│   └── session-test.jsp                # 테스트 페이지
├── src/main/java/
│   └── com/mediflow/controller/auth/
│       └── SessionExtendServlet.java   # 세션 연장 서블릿
└── SESSION_EXTENSION_GUIDE.md          # 이 가이드
```

## 🚀 사용 방법

### 1. 기본 사용
- 페이지 로드 시 자동으로 세션 매니저가 시작됩니다
- 2분 동안 활동이 없으면 경고 모달이 표시됩니다
- 30초 내에 세션 연장 또는 로그아웃을 선택할 수 있습니다

### 2. 세션 연장
```javascript
// 자동으로 처리되지만, 수동으로도 가능
if (window.sessionManager) {
    window.sessionManager.extendSession();
}
```

### 3. 설정 변경
```javascript
// 세션 타임아웃 변경 (분 단위)
window.sessionManager.sessionTimeout = 5 * 60 * 1000; // 5분

// 경고 시간 변경 (초 단위)
window.sessionManager.warningTime = 60 * 1000; // 1분
```

## ⚙️ 설정 옵션

### 세션 매니저 설정
| 설정 | 기본값 | 설명 |
|------|--------|------|
| `sessionTimeout` | 2분 | 세션 만료 시간 |
| `warningTime` | 30초 | 경고 표시 시간 |
| `checkInterval` | 10초 | 세션 상태 확인 주기 |

### 이벤트 감지 설정
```javascript
// 감지되는 이벤트들
const events = [
    'mousedown', 'mousemove', 'keypress', 
    'scroll', 'touchstart', 'click',
    'input', 'change', 'visibilitychange'
];
```

## 🧪 테스트 방법

### 1. 테스트 페이지 접속
```
http://localhost:8080/MediFlow/session-test.jsp
```

### 2. 기능 테스트
- **활동 시뮬레이션**: 버튼 클릭으로 가상 활동 생성
- **세션 정보**: 현재 세션 상태 확인
- **강제 만료**: 세션을 즉시 만료시킴
- **설정 변경**: 타임아웃 및 경고 시간 조정

### 3. 개발자 도구
```javascript
// 콘솔에서 세션 정보 확인
getSessionInfo()

// 세션 매니저 직접 접근
window.sessionManager.getSessionInfo()
```

## 🔧 커스터마이징

### 1. 타임아웃 시간 변경
```javascript
// session-manager.js 수정
constructor() {
    this.sessionTimeout = 5 * 60 * 1000; // 5분으로 변경
    this.warningTime = 60 * 1000;        // 1분 전 경고
}
```

### 2. 새로운 이벤트 추가
```javascript
bindActivityEvents() {
    // 기존 이벤트에 추가
    document.addEventListener('wheel', () => this.resetActivity(), { passive: true });
    document.addEventListener('contextmenu', () => this.resetActivity(), { passive: true });
}
```

### 3. 모달 스타일 변경
```css
/* session-extend-modal.jsp의 style 섹션 수정 */
#sessionExtendModal .modal-header {
    background: linear-gradient(135deg, #ff6b6b, #ee5a24);
    color: white;
}
```

## 🚨 주의사항

### 1. 보안 고려사항
- 세션 연장은 인증된 사용자만 가능합니다
- CSRF 토큰을 사용하여 요청을 보호합니다
- 서버 측에서 세션 유효성을 검증합니다

### 2. 성능 고려사항
- 이벤트 리스너는 passive 모드로 설정되어 있습니다
- 타이머는 적절한 간격으로 정리됩니다
- 메모리 누수를 방지하기 위한 정리 로직이 포함되어 있습니다

### 3. 브라우저 호환성
- ES6+ 클래스 문법을 사용합니다
- Bootstrap 5.3.0 이상이 필요합니다
- 모던 브라우저에서 최적화되어 있습니다

## 🐛 문제 해결

### 1. 세션 매니저가 초기화되지 않는 경우
```javascript
// 콘솔에서 확인
console.log('Session Manager:', window.sessionManager);

// 수동 초기화
if (!window.sessionManager) {
    window.sessionManager = new SessionManager();
}
```

### 2. 모달이 표시되지 않는 경우
- Bootstrap CSS/JS가 제대로 로드되었는지 확인
- 모달 HTML이 페이지에 포함되었는지 확인
- z-index 충돌이 없는지 확인

### 3. 세션 연장이 실패하는 경우
- 네트워크 연결 상태 확인
- 서버 로그에서 오류 메시지 확인
- CSRF 토큰이 유효한지 확인

## 📈 향후 개선 계획

### 1. 추가 기능
- [ ] 다중 탭 세션 동기화
- [ ] 사용자별 세션 설정
- [ ] 세션 활동 로그 기록
- [ ] 푸시 알림 지원

### 2. 성능 최적화
- [ ] 이벤트 디바운싱 적용
- [ ] 웹 워커를 사용한 백그라운드 처리
- [ ] 로컬 스토리지 캐싱

### 3. 사용자 경험
- [ ] 다국어 지원
- [ ] 테마별 스타일링
- [ ] 접근성 개선 (ARIA 라벨 등)

## 📞 지원 및 문의

세션 연장 기능과 관련된 문제나 개선 제안이 있으시면 개발팀에 문의해주세요.

---

**버전**: 1.0.0  
**최종 업데이트**: 2024년 12월  
**개발자**: MediFlow 개발팀
