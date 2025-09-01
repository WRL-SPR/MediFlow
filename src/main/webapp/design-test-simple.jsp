<%@ page contentType="text/html; charset=UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>MediFlow 디자인 시스템 테스트</title>
    
    <!-- MediFlow 통합 디자인 시스템 -->
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/design-system.css">
    
    <style>
        body {
            background: var(--bg-secondary);
            padding: var(--spacing-6);
            font-family: var(--font-family-sans);
        }
        
        .test-container {
            max-width: 1200px;
            margin: 0 auto;
            background: var(--white);
            border-radius: var(--border-radius-xl);
            box-shadow: var(--shadow-lg);
            overflow: hidden;
        }
        
        .test-header {
            background: var(--bg-gradient-primary);
            color: var(--text-inverse);
            padding: var(--spacing-8);
            text-align: center;
        }
        
        .test-header h1 {
            font-size: var(--font-size-4xl);
            font-weight: var(--font-weight-bold);
            margin: 0;
        }
        
        .test-header p {
            font-size: var(--font-size-lg);
            margin: var(--spacing-4) 0 0 0;
            opacity: 0.9;
        }
        
        .test-content {
            padding: var(--spacing-8);
        }
        
        .test-section {
            margin-bottom: var(--spacing-8);
            padding: var(--spacing-6);
            border: var(--border-width-thin) solid var(--border-color-light);
            border-radius: var(--border-radius-lg);
            background: var(--bg-secondary);
        }
        
        .test-section h2 {
            color: var(--text-primary);
            font-size: var(--font-size-2xl);
            font-weight: var(--font-weight-semibold);
            margin-bottom: var(--spacing-4);
            border-bottom: var(--border-width-thin) solid var(--border-color-light);
            padding-bottom: var(--spacing-3);
        }
        
        .test-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: var(--spacing-4);
            margin-top: var(--spacing-4);
        }
        
        .test-item {
            background: var(--white);
            padding: var(--spacing-4);
            border-radius: var(--border-radius-md);
            border: var(--border-width-thin) solid var(--border-color-light);
            text-align: center;
        }
        
        .test-item .label {
            font-size: var(--font-size-sm);
            color: var(--text-tertiary);
            margin-bottom: var(--spacing-2);
        }
        
        .test-item .value {
            font-size: var(--font-size-lg);
            font-weight: var(--font-weight-semibold);
            color: var(--text-primary);
        }
        
        .color-palette {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(120px, 1fr));
            gap: var(--spacing-3);
        }
        
        .color-item {
            padding: var(--spacing-4);
            border-radius: var(--border-radius-md);
            color: var(--text-inverse);
            text-align: center;
            font-size: var(--font-size-sm);
            font-weight: var(--font-weight-medium);
        }
        
        .btn-demo {
            margin: var(--spacing-2);
        }
        
        .form-demo {
            max-width: 400px;
        }
        
        .form-demo .form-group {
            margin-bottom: var(--spacing-4);
        }
        
        .form-demo label {
            display: block;
            margin-bottom: var(--spacing-2);
            font-weight: var(--font-weight-medium);
            color: var(--text-secondary);
        }
        
        .form-demo input,
        .form-demo select {
            width: 100%;
        }
        
        .status-indicator {
            position: fixed;
            top: var(--spacing-4);
            right: var(--spacing-4);
            padding: var(--spacing-3) var(--spacing-4);
            border-radius: var(--border-radius-md);
            font-weight: var(--font-weight-medium);
            z-index: 1000;
        }
        
        .status-success {
            background: var(--success-500);
            color: var(--text-inverse);
        }
        
        .status-error {
            background: var(--danger-500);
            color: var(--text-inverse);
        }
    </style>
</head>
<body>
    <!-- 상태 표시기 -->
    <div id="statusIndicator" class="status-indicator status-success" style="display: none;">
        디자인 시스템 로드됨
    </div>
    
    <div class="test-container">
        <div class="test-header">
            <h1>🎨 MediFlow 디자인 시스템 테스트</h1>
            <p>통합된 ERP 디자인이 제대로 적용되었는지 확인하세요</p>
        </div>
        
        <div class="test-content">
            <!-- 색상 팔레트 테스트 -->
            <div class="test-section">
                <h2>🌈 색상 팔레트</h2>
                <div class="color-palette">
                    <div class="color-item" style="background: var(--primary-500);">Primary 500</div>
                    <div class="color-item" style="background: var(--secondary-500);">Secondary 500</div>
                    <div class="color-item" style="background: var(--success-500);">Success 500</div>
                    <div class="color-item" style="background: var(--warning-500);">Warning 500</div>
                    <div class="color-item" style="background: var(--danger-500);">Danger 500</div>
                    <div class="color-item" style="background: var(--info-500);">Info 500</div>
                </div>
            </div>
            
            <!-- 타이포그래피 테스트 -->
            <div class="test-section">
                <h2>🔤 타이포그래피</h2>
                <div class="test-grid">
                    <div class="test-item">
                        <div class="label">제목 (H1)</div>
                        <div class="value" style="font-size: var(--font-size-4xl); font-weight: var(--font-weight-bold);">Aa</div>
                    </div>
                    <div class="test-item">
                        <div class="label">부제목 (H2)</div>
                        <div class="value" style="font-size: var(--font-size-2xl); font-weight: var(--font-weight-semibold);">Aa</div>
                    </div>
                    <div class="test-item">
                        <div class="label">본문</div>
                        <div class="value" style="font-size: var(--font-size-base); font-weight: var(--font-weight-normal);">Aa</div>
                    </div>
                    <div class="test-item">
                        <div class="label">작은 텍스트</div>
                        <div class="value" style="font-size: var(--font-size-sm); font-weight: var(--font-weight-normal);">Aa</div>
                    </div>
                </div>
            </div>
            
            <!-- 간격 시스템 테스트 -->
            <div class="test-section">
                <h2>📏 간격 시스템</h2>
                <div class="test-grid">
                    <div class="test-item">
                        <div class="label">Spacing 2 (8px)</div>
                        <div class="value" style="width: var(--spacing-2); height: var(--spacing-2); background: var(--primary-500); margin: 0 auto;"></div>
                    </div>
                    <div class="test-item">
                        <div class="label">Spacing 4 (16px)</div>
                        <div class="value" style="width: var(--spacing-4); height: var(--spacing-4); background: var(--secondary-500); margin: 0 auto;"></div>
                    </div>
                    <div class="test-item">
                        <div class="label">Spacing 6 (24px)</div>
                        <div class="value" style="width: var(--spacing-6); height: var(--spacing-6); background: var(--success-500); margin: 0 auto;"></div>
                    </div>
                    <div class="test-item">
                        <div class="label">Spacing 8 (32px)</div>
                        <div class="value" style="width: var(--spacing-8); height: var(--spacing-8); background: var(--warning-500); margin: 0 auto;"></div>
                    </div>
                </div>
            </div>
            
            <!-- 버튼 시스템 테스트 -->
            <div class="test-section">
                <h2>🎯 버튼 시스템</h2>
                <div style="text-align: center;">
                    <button class="btn btn-primary btn-demo">Primary Button</button>
                    <button class="btn btn-secondary btn-demo">Secondary Button</button>
                    <button class="btn btn-success btn-demo">Success Button</button>
                    <button class="btn btn-danger btn-demo">Danger Button</button>
                </div>
            </div>
            
            <!-- 폼 시스템 테스트 -->
            <div class="test-section">
                <h2>📝 폼 시스템</h2>
                <div class="form-demo">
                    <div class="form-group">
                        <label for="testInput">테스트 입력</label>
                        <input type="text" id="testInput" class="form-control" placeholder="디자인 시스템이 적용된 입력 필드">
                    </div>
                    <div class="form-group">
                        <label for="testSelect">테스트 선택</label>
                        <select id="testSelect" class="form-control">
                            <option>옵션 1</option>
                            <option>옵션 2</option>
                            <option>옵션 3</option>
                        </select>
                    </div>
                </div>
            </div>
            
            <!-- 그림자 시스템 테스트 -->
            <div class="test-section">
                <h2>🌟 그림자 시스템</h2>
                <div class="test-grid">
                    <div class="test-item" style="box-shadow: var(--shadow-sm);">
                        <div class="label">Shadow Small</div>
                        <div class="value">Soft</div>
                    </div>
                    <div class="test-item" style="box-shadow: var(--shadow-md);">
                        <div class="label">Shadow Medium</div>
                        <div class="value">Normal</div>
                    </div>
                    <div class="test-item" style="box-shadow: var(--shadow-lg);">
                        <div class="label">Shadow Large</div>
                        <div class="value">Strong</div>
                    </div>
                    <div class="test-item" style="box-shadow: var(--shadow-xl);">
                        <div class="label">Shadow XL</div>
                        <div class="value">Heavy</div>
                    </div>
                </div>
            </div>
            
            <!-- 테두리 반경 테스트 -->
            <div class="test-section">
                <h2>🔲 테두리 반경</h2>
                <div class="test-grid">
                    <div class="test-item" style="border-radius: var(--border-radius-sm);">
                        <div class="label">Small (4px)</div>
                        <div class="value">입력 필드</div>
                    </div>
                    <div class="test-item" style="border-radius: var(--border-radius-md);">
                        <div class="label">Medium (6px)</div>
                        <div class="value">버튼</div>
                    </div>
                    <div class="test-item" style="border-radius: var(--border-radius-lg);">
                        <div class="label">Large (8px)</div>
                        <div class="value">카드</div>
                    </div>
                    <div class="test-item" style="border-radius: var(--border-radius-xl);">
                        <div class="label">XL (12px)</div>
                        <div class="value">모달</div>
                    </div>
                </div>
            </div>
            
            <!-- 전환 효과 테스트 -->
            <div class="test-section">
                <h2>⚡ 전환 효과</h2>
                <div style="text-align: center;">
                    <button class="btn btn-primary btn-demo" style="transition: var(--transition-all);" onmouseover="this.style.transform='scale(1.05)'" onmouseout="this.style.transform='scale(1)'">
                        Hover Me (Scale)
                    </button>
                    <button class="btn btn-secondary btn-demo" style="transition: var(--transition-colors);" onmouseover="this.style.backgroundColor='var(--primary-600)'" onmouseout="this.style.backgroundColor=''">
                        Hover Me (Color)
                    </button>
                </div>
            </div>
        </div>
    </div>
    
    <script>
        // 디자인 시스템 로드 상태 확인
        window.addEventListener('load', function() {
            const statusIndicator = document.getElementById('statusIndicator');
            
            // CSS 변수가 제대로 로드되었는지 확인
            const testVariable = getComputedStyle(document.documentElement).getPropertyValue('--primary-500');
            
            if (testVariable && testVariable.trim() !== '') {
                statusIndicator.textContent = '✅ 디자인 시스템 정상 로드됨';
                statusIndicator.className = 'status-indicator status-success';
                statusIndicator.style.display = 'block';
                
                // 3초 후 숨기기
                setTimeout(() => {
                    statusIndicator.style.display = 'none';
                }, 3000);
            } else {
                statusIndicator.textContent = '❌ 디자인 시스템 로드 실패';
                statusIndicator.className = 'status-indicator status-error';
                statusIndicator.style.display = 'block';
            }
        });
        
        // 디자인 시스템 변수 값 표시 (개발자용)
        function showDesignSystemValues() {
            const variables = [
                '--primary-500', '--secondary-500', '--success-500', 
                '--warning-500', '--danger-500', '--info-500',
                '--spacing-4', '--font-size-base', '--border-radius-md'
            ];
            
            console.log('=== MediFlow 디자인 시스템 변수 ===');
            variables.forEach(varName => {
                const value = getComputedStyle(document.documentElement).getPropertyValue(varName);
                console.log(`${varName}: ${value}`);
            });
        }
        
        // 페이지 로드 후 콘솔에 값 출력
        window.addEventListener('load', showDesignSystemValues);
    </script>
</body>
</html>
