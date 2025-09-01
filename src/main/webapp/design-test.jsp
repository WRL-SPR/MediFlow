<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>디자인 시스템 테스트 - MediFlow</title>
    
    <!-- 디자인 시스템 CSS -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    
    <style>
        .test-section {
            margin: var(--spacing-8) 0;
            padding: var(--spacing-6);
            border: var(--border-width-thin) solid var(--border-color-light);
            border-radius: var(--border-radius-lg);
            background: var(--bg-primary);
        }
        
        .color-palette {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: var(--spacing-4);
            margin: var(--spacing-4) 0;
        }
        
        .color-swatch {
            padding: var(--spacing-4);
            border-radius: var(--border-radius-md);
            text-align: center;
            color: var(--text-inverse);
            font-size: var(--font-size-xs);
            font-weight: var(--font-weight-medium);
        }
        
        .spacing-demo {
            display: flex;
            align-items: center;
            gap: var(--spacing-2);
            margin: var(--spacing-2) 0;
        }
        
        .spacing-box {
            background: var(--primary-500);
            border-radius: var(--border-radius-sm);
        }
    </style>
</head>
<body>
    <div class="container" style="max-width: 1200px; margin: 0 auto; padding: var(--spacing-6);">
        <h1 class="text-center" style="color: var(--primary-600); margin-bottom: var(--spacing-8);">
            🎨 MediFlow 디자인 시스템 테스트
        </h1>
        
        <!-- 색상 팔레트 테스트 -->
        <div class="test-section">
            <h2>🎨 색상 팔레트</h2>
            <div class="color-palette">
                <div class="color-swatch" style="background: var(--primary-50); color: var(--text-primary);">Primary 50</div>
                <div class="color-swatch" style="background: var(--primary-100); color: var(--text-primary);">Primary 100</div>
                <div class="color-swatch" style="background: var(--primary-200); color: var(--text-primary);">Primary 200</div>
                <div class="color-swatch" style="background: var(--primary-300); color: var(--text-primary);">Primary 300</div>
                <div class="color-swatch" style="background: var(--primary-400); color: var(--text-primary);">Primary 400</div>
                <div class="color-swatch" style="background: var(--primary-500);">Primary 500</div>
                <div class="color-swatch" style="background: var(--primary-600);">Primary 600</div>
                <div class="color-swatch" style="background: var(--primary-700);">Primary 700</div>
                <div class="color-swatch" style="background: var(--primary-800);">Primary 800</div>
                <div class="color-swatch" style="background: var(--primary-900);">Primary 900</div>
            </div>
            
            <div class="color-palette" style="margin-top: var(--spacing-6);">
                <div class="color-swatch" style="background: var(--success-600);">Success</div>
                <div class="color-swatch" style="background: var(--warning-600);">Warning</div>
                <div class="color-swatch" style="background: var(--danger-600);">Danger</div>
                <div class="color-swatch" style="background: var(--info-600);">Info</div>
            </div>
        </div>
        
        <!-- 간격 시스템 테스트 -->
        <div class="test-section">
            <h2>📏 간격 시스템</h2>
            <div class="spacing-demo">
                <span>XS:</span>
                <div class="spacing-box" style="width: var(--spacing-1); height: var(--spacing-1);"></div>
            </div>
            <div class="spacing-demo">
                <span>SM:</span>
                <div class="spacing-box" style="width: var(--spacing-2); height: var(--spacing-2);"></div>
            </div>
            <div class="spacing-demo">
                <span>MD:</span>
                <div class="spacing-box" style="width: var(--spacing-4); height: var(--spacing-4);"></div>
            </div>
            <div class="spacing-demo">
                <span>LG:</span>
                <div class="spacing-box" style="width: var(--spacing-6); height: var(--spacing-6);"></div>
            </div>
            <div class="spacing-demo">
                <span>XL:</span>
                <div class="spacing-box" style="width: var(--spacing-8); height: var(--spacing-8);"></div>
            </div>
        </div>
        
        <!-- 타이포그래피 테스트 -->
        <div class="test-section">
            <h2>🔤 타이포그래피</h2>
            <p style="font-size: var(--font-size-xs);">XS 텍스트 (0.75rem)</p>
            <p style="font-size: var(--font-size-sm);">SM 텍스트 (0.875rem)</p>
            <p style="font-size: var(--font-size-base);">Base 텍스트 (1rem)</p>
            <p style="font-size: var(--font-size-lg);">LG 텍스트 (1.125rem)</p>
            <p style="font-size: var(--font-size-xl);">XL 텍스트 (1.25rem)</p>
            <p style="font-size: var(--font-size-2xl);">2XL 텍스트 (1.5rem)</p>
            <p style="font-size: var(--font-size-3xl);">3XL 텍스트 (1.875rem)</p>
        </div>
        
        <!-- 컴포넌트 테스트 -->
        <div class="test-section">
            <h2>🎯 컴포넌트</h2>
            
            <h3>버튼</h3>
            <button class="btn btn-primary">Primary Button</button>
            <button class="btn btn-secondary">Secondary Button</button>
            <button class="btn btn-success">Success Button</button>
            <button class="btn btn-danger">Danger Button</button>
            
            <h3 style="margin-top: var(--spacing-6);">입력 필드</h3>
            <input type="text" class="form-control" placeholder="입력 필드" style="max-width: 300px;">
            
            <h3 style="margin-top: var(--spacing-6);">카드</h3>
            <div class="card" style="max-width: 400px;">
                <div class="card-header">
                    <h4 style="margin: 0;">카드 제목</h4>
                </div>
                <div class="card-body">
                    <p>카드 내용입니다. 디자인 시스템이 제대로 적용되었는지 확인할 수 있습니다.</p>
                </div>
                <div class="card-footer">
                    <button class="btn btn-primary">확인</button>
                </div>
            </div>
            
            <h3 style="margin-top: var(--spacing-6);">테이블</h3>
            <table class="table" style="max-width: 600px;">
                <thead>
                    <tr>
                        <th>이름</th>
                        <th>역할</th>
                        <th>상태</th>
                    </tr>
                </thead>
                <tbody>
                    <tr>
                        <td>홍길동</td>
                        <td>관리자</td>
                        <td>활성</td>
                    </tr>
                    <tr>
                        <td>김철수</td>
                        <td>사용자</td>
                        <td>활성</td>
                    </tr>
                </tbody>
            </table>
        </div>
        
        <!-- 그림자 테스트 -->
        <div class="test-section">
            <h2>🌟 그림자</h2>
            <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: var(--spacing-6);">
                <div style="padding: var(--spacing-6); background: var(--white); border-radius: var(--border-radius-lg); box-shadow: var(--shadow-sm);">
                    <h4>Shadow SM</h4>
                    <p>가장 작은 그림자</p>
                </div>
                <div style="padding: var(--spacing-6); background: var(--white); border-radius: var(--border-radius-lg); box-shadow: var(--shadow-md);">
                    <h4>Shadow MD</h4>
                    <p>중간 그림자</p>
                </div>
                <div style="padding: var(--spacing-6); background: var(--white); border-radius: var(--border-radius-lg); box-shadow: var(--shadow-lg);">
                    <h4>Shadow LG</h4>
                    <p>큰 그림자</p>
                </div>
                <div style="padding: var(--spacing-6); background: var(--white); border-radius: var(--border-radius-lg); box-shadow: var(--shadow-xl);">
                    <h4>Shadow XL</h4>
                    <p>매우 큰 그림자</p>
                </div>
            </div>
        </div>
        
        <!-- 테두리 반경 테스트 -->
        <div class="test-section">
            <h2>🔲 테두리 반경</h2>
            <div style="display: flex; gap: var(--spacing-4); flex-wrap: wrap; align-items: center;">
                <div style="width: 100px; height: 100px; background: var(--primary-500); border-radius: var(--border-radius-sm); display: flex; align-items: center; justify-content: center; color: var(--text-inverse);">
                    SM
                </div>
                <div style="width: 100px; height: 100px; background: var(--primary-500); border-radius: var(--border-radius-md); display: flex; align-items: center; justify-content: center; color: var(--text-inverse);">
                    MD
                </div>
                <div style="width: 100px; height: 100px; background: var(--primary-500); border-radius: var(--border-radius-lg); display: flex; align-items: center; justify-content: center; color: var(--text-inverse);">
                    LG
                </div>
                <div style="width: 100px; height: 100px; background: var(--primary-500); border-radius: var(--border-radius-xl); display: flex; align-items: center; justify-content: center; color: var(--text-inverse);">
                    XL
                </div>
                <div style="width: 100px; height: 100px; background: var(--primary-500); border-radius: var(--border-radius-2xl); display: flex; align-items: center; justify-content: center; color: var(--text-inverse);">
                    2XL
                </div>
                <div style="width: 100px; height: 100px; background: var(--primary-500); border-radius: var(--border-radius-full); display: flex; align-items: center; justify-content: center; color: var(--text-inverse);">
                    Full
                </div>
            </div>
        </div>
        
        <div class="text-center" style="margin-top: var(--spacing-16); padding: var(--spacing-6); color: var(--text-tertiary);">
            <p>🎉 디자인 시스템 테스트 완료!</p>
            <p>모든 컴포넌트가 통일된 디자인으로 표시됩니다.</p>
        </div>
    </div>
</body>
</html>
