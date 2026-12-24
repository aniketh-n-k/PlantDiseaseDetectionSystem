<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="com.plantdisease.model.User" %>
<%
    User currentUser = (User) session.getAttribute("currentUser");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Scan or Upload Leaf - Plant Disease Detection</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">
            <div style="text-align: center; margin-bottom: 30px;">
                <h1 style="font-size: 2rem; font-weight: 800; color: var(--text-primary); margin-bottom: 8px;">
                    🍃 Plant Leaf Scanner &amp; Disease Diagnosis
                </h1>
                <p style="color: var(--text-secondary); max-width: 680px; margin: 0 auto;">
                    Scan a leaf live using your mobile/device camera or upload a photo. Our Convolutional Neural Network (CNN)
                    detects diseases across Rice, Arecanut, Coffee, Black Pepper, Tomato, Potato, Pepper &amp; Corn.
                </p>
            </div>

            <div class="upload-card" style="max-width: 700px;">
                <% String error = (String) request.getAttribute("error"); %>
                <% if (error != null) { %>
                    <div class="alert alert-danger" style="text-align: left;">
                        <span>⚠️</span>
                        <span><%= error %></span>
                    </div>
                <% } %>

                <!-- Mode Switcher Tabs -->
                <div class="scan-tabs" role="tablist">
                    <button type="button" class="scan-tab-btn active" id="tabUploadBtn" data-mode="upload">
                        📁 Upload Photo
                    </button>
                    <button type="button" class="scan-tab-btn" id="tabScannerBtn" data-mode="scanner">
                        📱 Mobile / Camera Scanner
                    </button>
                </div>

                <form id="uploadForm" action="<%= request.getContextPath() %>/detect" method="post" enctype="multipart/form-data">
                    <input type="file" id="imageInput" name="image" accept="image/jpeg,image/png,image/jpg,image/webp" style="display: none;" required>
                    <input type="file" id="mobileCameraInput" accept="image/*" capture="environment" style="display: none;">
                    <input type="hidden" id="scanSource" name="scanSource" value="FILE_UPLOAD">

                    <div style="text-align: left; margin-bottom: 16px;">
                        <label class="form-label" for="cropHint" style="font-size: 0.9rem; font-weight: 700; margin-bottom: 6px; display: block;">
                            🌾 Select Plant / Crop Type (Recommended for Accurate Diagnosis)
                        </label>
                        <select id="cropHint" name="cropHint" class="form-control" style="font-weight: 600;">
                            <option value="auto">🤖 Auto-Detect Crop from Leaf Image</option>
                            <option value="Rice">🌾 Rice / Paddy (ಭತ್ತ)</option>
                            <option value="Arecanut">🌴 Arecanut (ಅಡಿಕೆ)</option>
                            <option value="Coffee">☕ Coffee (ಕಾಫಿ)</option>
                            <option value="Black Pepper">🌿 Black Pepper (ಕಾಳುಮೆಣಸು)</option>
                            <option value="Tomato">🍅 Tomato (ಟೊಮೆಟೊ)</option>
                            <option value="Potato">🥔 Potato (ಆಲೂಗಡ್ಡೆ)</option>
                            <option value="Pepper Bell">🫑 Pepper Bell (ದೊಣ್ಣೆ ಮೆಣಸಿನಕಾಯಿ)</option>
                            <option value="Corn (Maize)">🌽 Corn / Maize (ಮೆಕ್ಕೆಜೋಳ)</option>
                        </select>
                    </div>

                    <% if (currentUser == null) { %>
                        <div class="guest-info-banner">
                            <div>
                                <label class="form-label" for="visitorName" style="text-align: left; margin-bottom: 4px; font-size: 0.88rem;">
                                    👤 Your Name (Optional — scan will be saved to database)
                                </label>
                                <input type="text" id="visitorName" name="visitorName" class="form-control"
                                       placeholder="e.g. Guest Farmer or Phone Number (optional)">
                            </div>
                        </div>
                    <% } %>

                    <!-- Panel 1: File Upload Dropzone -->
                    <div id="uploadModePanel">
                        <div class="dropzone" id="dropzone">
                            <div class="dropzone-icon">📷</div>
                            <div class="dropzone-text">Click or Drag &amp; Drop Leaf Image Here</div>
                            <div class="dropzone-hint">Supports JPG, PNG, WEBP (Max 10MB)</div>
                        </div>
                    </div>

                    <!-- Panel 2: Mobile / Live Camera Scanner -->
                    <div id="scannerModePanel" style="display: none;">
                        <div class="scanner-box">
                            <div class="scanner-viewport" id="scannerViewport">
                                <video id="scannerVideo" autoplay playsinline muted></video>
                                <canvas id="scannerCanvas" style="display: none;"></canvas>

                                <div class="scanner-overlay" id="scannerOverlay">
                                    <div class="scanner-reticle">
                                        <span class="reticle-corner tl"></span>
                                        <span class="reticle-corner tr"></span>
                                        <span class="reticle-corner bl"></span>
                                        <span class="reticle-corner br"></span>
                                        <div class="scanner-beam"></div>
                                    </div>
                                    <span class="scanner-hint-pill" id="scannerStatusText">
                                        Tap "Start Camera Scanner" or "Open Phone Camera"
                                    </span>
                                </div>
                            </div>

                            <div class="scanner-controls">
                                <button type="button" id="startCameraBtn" class="btn btn-primary scanner-ctrl-btn">
                                    📷 Start Camera Scanner
                                </button>
                                <button type="button" id="switchCameraBtn" class="btn btn-outline scanner-ctrl-btn" style="display: none;">
                                    🔄 Switch Camera
                                </button>
                                <button type="button" id="captureScanBtn" class="btn btn-primary scanner-ctrl-btn" style="display: none; background: #0f766e;">
                                    ✨ Capture &amp; Scan Leaf
                                </button>
                                <button type="button" id="stopCameraBtn" class="btn btn-secondary scanner-ctrl-btn" style="display: none; color: #fff;">
                                    ✖ Stop
                                </button>
                            </div>

                            <div class="mobile-native-cam-wrap">
                                <span style="font-size: 0.82rem; color: var(--text-secondary);">On a smartphone? You can also use your native camera directly:</span>
                                <button type="button" id="nativeMobileCamBtn" class="btn btn-outline" style="padding: 8px 16px; font-size: 0.9rem; border-radius: var(--radius-sm); cursor: pointer;">
                                    📲 Open Phone Camera App
                                </button>
                            </div>
                        </div>
                    </div>

                    <!-- Instant Preview -->
                    <div id="previewContainer" class="preview-container">
                        <div style="background: var(--primary-soft); color: var(--primary-dark); font-size: 0.8rem; font-weight: 700; padding: 6px 10px;" id="previewBadge">
                            Selected Leaf Preview
                        </div>
                        <img id="previewImg" class="preview-img" src="#" alt="Leaf Preview">
                    </div>

                    <button type="submit" id="submitBtn" class="btn btn-primary" style="width: 100%; padding: 14px; font-size: 1.05rem; font-weight: 700; border-radius: var(--radius-sm); border: none; cursor: pointer; display: flex; justify-content: center; align-items: center; gap: 10px; margin-top: 10px;">
                        <span id="spinner" style="display: none;">⏳</span>
                        <span id="btnText">Analyze Leaf with AI</span>
                    </button>
                </form>

                <!-- Guidance Tips -->
                <div style="margin-top: 25px; text-align: left; background: var(--surface-bg); padding: 18px; border-radius: var(--radius-sm); font-size: 0.88rem; border: 1px solid var(--border-color);">
                    <strong style="color: var(--primary-dark); display: block; margin-bottom: 8px;">📸 Best Practices for Accurate Scanning:</strong>
                    <ul style="padding-left: 20px; color: var(--text-secondary); line-height: 1.6;">
                        <li>Hold your mobile camera steady so the symptomatic leaf fills the green scanner frame.</li>
                        <li>Scan in clear natural daylight to avoid heavy shadows or camera flash glare.</li>
                        <li>Focus clearly on lesions, spots, rings, yellowing tips, or rust pustules.</li>
                        <li>All scans (registered farmers and guest visitors) are securely logged in MySQL.</li>
                    </ul>
                </div>
            </div>
        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
