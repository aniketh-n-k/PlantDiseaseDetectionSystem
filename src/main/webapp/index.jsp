<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.net.URLEncoder" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>AgriAI LeafDoctor - AI Plant Disease Detection &amp; Voice Advisory</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/style.css?v=2">
</head>
<body>

    <jsp:include page="/views/common/navbar.jsp" />

    <main class="main-wrapper">
        <div class="container">

            <!-- Modern Split Hero Section -->
            <section class="hero-modern">
                <div class="hero-grid">
                    <div>
                        <div class="hero-pill">
                            <span>✨</span>
                            <span>AI Precision Farming &bull; English &amp; ಕನ್ನಡ Voice</span>
                        </div>
                        <h1 class="hero-title">Protect Your Crops with Instant AI Leaf Diagnosis</h1>
                        <p class="hero-subtitle">
                            Scan plant leaves directly from your mobile camera, diagnose diseases across 8 major crops
                            in real time, and get instant ChatGPT-style agronomic &amp; voice guidance in English and Kannada.
                        </p>

                        <div class="hero-cta-row">
                            <a href="<%= request.getContextPath() %>/detect" class="hero-cta-primary">
                                <span>📱</span>
                                <span>Scan Leaf Now</span>
                            </a>
                            <button type="button" class="hero-cta-secondary" onclick="var b=document.getElementById('chatbotToggleBtn'); if(b) b.click();">
                                <span>🎙️</span>
                                <span>Ask AI Assistant</span>
                            </button>
                            <a href="<%= request.getContextPath() %>/diseases" class="hero-cta-secondary">
                                <span>📖</span>
                                <span>Disease Guide</span>
                            </a>
                        </div>

                        <div class="hero-metrics">
                            <div class="hero-metric-item">
                                <strong>8 Crops</strong>
                                <span>Rice, Arecanut, Coffee &amp; more</span>
                            </div>
                            <div class="hero-metric-item">
                                <strong>24 Classes</strong>
                                <span>Fungal, Bacterial &amp; Healthy</span>
                            </div>
                            <div class="hero-metric-item">
                                <strong>EN + ಕನ್ನಡ</strong>
                                <span>Instant Voice &amp; Chat Help</span>
                            </div>
                            <div class="hero-metric-item">
                                <strong>Guest Ready</strong>
                                <span>No Login Needed to Scan</span>
                            </div>
                        </div>
                    </div>

                    <!-- Interactive Live Product Showcase Card -->
                    <div class="hero-showcase-card" aria-hidden="true">
                        <div class="showcase-top-bar">
                            <span>🔬 Live Leaf Scanner Preview</span>
                            <span class="showcase-live-badge">● AI Engine Online</span>
                        </div>

                        <div class="showcase-scan-frame">
                            <div style="font-size: 3.4rem; line-height: 1; margin-bottom: 8px;">🌾</div>
                            <div style="font-weight: 700; font-size: 0.95rem; color: #dcfce7;">
                                Mobile Camera &amp; Photo Upload
                            </div>
                            <div style="font-size: 0.8rem; color: rgba(255,255,255,0.8); margin-top: 4px;">
                                Align symptomatic leaf inside green scanner reticle
                            </div>
                        </div>

                        <div class="showcase-result-row">
                            <div>
                                <div style="font-size: 0.72rem; font-weight: 700; color: var(--primary-color); text-transform: uppercase;">
                                    Sample AI Diagnosis
                                </div>
                                <div style="font-weight: 800; font-size: 1rem; color: #991b1b;">
                                    ⚠️ Rice Leaf Blast
                                </div>
                            </div>
                            <span style="background: #dcfce7; color: #166534; padding: 5px 10px; border-radius: 999px; font-weight: 800; font-size: 0.82rem;">
                                96.9% Match
                            </span>
                        </div>

                        <div class="showcase-voice-bar">
                            <span style="font-size: 1.2rem;">🎙️</span>
                            <span>
                                <strong>AgriAI Voice:</strong> &ldquo;Spray Tricyclazole 75 WP (0.6 g/L)...&rdquo; / ಕನ್ನಡ ಧ್ವನಿ ಸಿದ್ಧ
                            </span>
                        </div>
                    </div>
                </div>
            </section>

            <!-- Capabilities Section -->
            <div class="section-heading-wrap">
                <span class="section-kicker">Smart Agro-Tech Suite</span>
                <h2 class="section-title">Everything Farmers Need in One Portal</h2>
                <p class="section-sub">
                    Built on Java Jakarta EE MVC, MySQL, and a Python AI engine for fast, reliable field diagnosis.
                </p>
            </div>

            <div class="grid-4" style="margin-bottom: 52px;">
                <div class="feature-card-modern">
                    <div class="feature-icon-box">📱</div>
                    <h3 class="card-title">Mobile Leaf Scanner</h3>
                    <p class="card-desc">
                        Use your smartphone camera directly or drag-and-drop leaf images for instant pathological analysis.
                    </p>
                </div>

                <div class="feature-card-modern">
                    <div class="feature-icon-box">🎙️</div>
                    <h3 class="card-title">Bilingual Voice AI</h3>
                    <p class="card-desc">
                        Ask questions by voice or text in English or ಕನ್ನಡ and receive fast, structured ChatGPT-style answers.
                    </p>
                </div>

                <div class="feature-card-modern">
                    <div class="feature-icon-box">🛡️</div>
                    <h3 class="card-title">Treatment &amp; Dosage</h3>
                    <p class="card-desc">
                        Get verified symptoms, organic biocontrols, 1% Bordeaux mix ratios, and certified chemical management.
                    </p>
                </div>

                <div class="feature-card-modern">
                    <div class="feature-icon-box">📊</div>
                    <h3 class="card-title">Database Tracking</h3>
                    <p class="card-desc">
                        Automatically records registered farmer and guest leaf checks, chat logs, and login/logout history in MySQL.
                    </p>
                </div>
            </div>

            <!-- 4-Step Workflow -->
            <div class="steps-container">
                <div class="section-heading-wrap" style="margin-bottom: 28px;">
                    <span class="section-kicker">Simple Workflow</span>
                    <h3 class="section-title" style="font-size: 1.65rem;">From Leaf Photo to Treatment in 4 Steps</h3>
                </div>
                <div class="grid-4">
                    <div class="step-card-modern">
                        <span class="step-num-badge">STEP 1</span>
                        <div style="font-size: 2rem; margin: 10px 0 8px 0;">📸</div>
                        <h4 style="font-size: 1.05rem; margin-bottom: 6px;">Scan or Upload</h4>
                        <p style="font-size: 0.88rem; color: var(--text-secondary);">
                            Snap a clear daylight photo using Mobile Scanner or upload from gallery.
                        </p>
                    </div>
                    <div class="step-card-modern">
                        <span class="step-num-badge">STEP 2</span>
                        <div style="font-size: 2rem; margin: 10px 0 8px 0;">🧠</div>
                        <h4 style="font-size: 1.05rem; margin-bottom: 6px;">AI Leaf Analysis</h4>
                        <p style="font-size: 0.88rem; color: var(--text-secondary);">
                            Python AI microservice inspects leaf lesions, rings, chlorosis, and spots.
                        </p>
                    </div>
                    <div class="step-card-modern">
                        <span class="step-num-badge">STEP 3</span>
                        <div style="font-size: 2rem; margin: 10px 0 8px 0;">💡</div>
                        <h4 style="font-size: 1.05rem; margin-bottom: 6px;">Instant Diagnosis</h4>
                        <p style="font-size: 0.88rem; color: var(--text-secondary);">
                            View predicted crop disease, confidence bar, and saved report.
                        </p>
                    </div>
                    <div class="step-card-modern">
                        <span class="step-num-badge">STEP 4</span>
                        <div style="font-size: 2rem; margin: 10px 0 8px 0;">🌿</div>
                        <h4 style="font-size: 1.05rem; margin-bottom: 6px;">Voice &amp; Advisory</h4>
                        <p style="font-size: 0.88rem; color: var(--text-secondary);">
                            Follow curated remedies or ask follow-ups in English &amp; ಕನ್ನಡ voice.
                        </p>
                    </div>
                </div>
            </div>

            <!-- Interactive Supported Crops Grid -->
            <section class="crops-showcase-panel">
                <div class="section-heading-wrap" style="margin-bottom: 10px;">
                    <span class="section-kicker">Supported Crops</span>
                    <h3 class="section-title" style="font-size: 1.65rem;">Explore Diseases by Crop</h3>
                    <p class="section-sub">Click any crop card below to view verified symptoms, prevention, and management guides.</p>
                </div>

                <div class="crop-grid-cards">
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Rice", "UTF-8") %>">
                        <span class="crop-tile-emoji">🌾</span>
                        <span class="crop-tile-meta"><strong>Rice (ಭತ್ತ)</strong><span>4 conditions &bull; Blast, Brown Spot</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Arecanut", "UTF-8") %>">
                        <span class="crop-tile-emoji">🌴</span>
                        <span class="crop-tile-meta"><strong>Arecanut (ಅಡಿಕೆ)</strong><span>4 conditions &bull; YLD, Mahali</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Coffee", "UTF-8") %>">
                        <span class="crop-tile-emoji">☕</span>
                        <span class="crop-tile-meta"><strong>Coffee (ಕಾಫಿ)</strong><span>3 conditions &bull; Rust, Eye Spot</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Black Pepper", "UTF-8") %>">
                        <span class="crop-tile-emoji">🌿</span>
                        <span class="crop-tile-meta"><strong>Black Pepper (ಕಾಳುಮೆಣಸು)</strong><span>3 conditions &bull; Quick Wilt, Pollu</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Tomato", "UTF-8") %>">
                        <span class="crop-tile-emoji">🍅</span>
                        <span class="crop-tile-meta"><strong>Tomato (ಟೊಮೆಟೊ)</strong><span>4 conditions &bull; Early &amp; Late Blight</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Potato", "UTF-8") %>">
                        <span class="crop-tile-emoji">🥔</span>
                        <span class="crop-tile-meta"><strong>Potato (ಆಲೂಗಡ್ಡೆ)</strong><span>3 conditions &bull; Blights &amp; Healthy</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Pepper Bell", "UTF-8") %>">
                        <span class="crop-tile-emoji">🫑</span>
                        <span class="crop-tile-meta"><strong>Pepper Bell</strong><span>2 conditions &bull; Bacterial Spot</span></span>
                    </a>
                    <a class="crop-tile-link" href="<%= request.getContextPath() %>/diseases?crop=<%= URLEncoder.encode("Corn (Maize)", "UTF-8") %>">
                        <span class="crop-tile-emoji">🌽</span>
                        <span class="crop-tile-meta"><strong>Corn (Maize)</strong><span>Common Rust Pathology</span></span>
                    </a>
                </div>
            </section>

            <!-- Disease Medicine Suggestion Bar (Admin-Only) & Website Reviews -->
            <jsp:include page="/views/common/community-feedback.jsp">
                <jsp:param name="returnTo" value="/" />
            </jsp:include>

            <!-- Admin Email Support Card -->
            <section class="card" style="margin-bottom: 30px; padding: 28px 30px; border-left: 5px solid var(--primary-color); display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 20px;">
                <div>
                    <span class="section-kicker" style="margin-bottom: 8px;">Direct Agronomist Admin Support</span>
                    <h3 style="font-size: 1.35rem; font-weight: 800; color: var(--text-primary); margin-bottom: 6px;">
                        📧 Still Have Crop Questions? Email Our Admin
                    </h3>
                    <p style="color: var(--text-secondary); font-size: 0.94rem; max-width: 620px;">
                        Farmers and visitors can send leaf photos, field symptoms, or follow-up queries directly to our
                        administrator email at <strong style="color: var(--primary-dark);">anikethgowda0@gmail.com</strong> for personalized suggestions.
                    </p>
                </div>
                <div style="display: flex; gap: 10px; flex-wrap: wrap; align-items: center;">
                    <a href="mailto:anikethgowda0@gmail.com?subject=AgriAI%20Plant%20Disease%20Query"
                       class="btn btn-primary" style="padding: 11px 20px; border-radius: 10px; font-weight: 700;">
                        ✉️ Email anikethgowda0@gmail.com
                    </a>
                    <button type="button" class="btn btn-outline"
                            style="padding: 11px 16px; border-radius: 10px; font-weight: 700; cursor: pointer;"
                            onclick="var b=this; if(navigator.clipboard){navigator.clipboard.writeText('anikethgowda0@gmail.com').then(function(){b.textContent='✓ Copied Email'; setTimeout(function(){b.textContent='📋 Copy Email';},1800);});}">
                        📋 Copy Email
                    </button>
                </div>
            </section>

            <!-- Bottom Call-to-Action -->
            <section class="bottom-cta-banner">
                <div>
                    <h3 style="font-size: 1.5rem; font-weight: 800; margin-bottom: 6px;">
                        Ready to Check Your Crop Health?
                    </h3>
                    <p style="opacity: 0.9; font-size: 0.95rem; max-width: 580px;">
                        Start scanning immediately as a guest or sign in to keep a personal farm history log.
                    </p>
                </div>
                <div style="display: flex; gap: 12px; flex-wrap: wrap;">
                    <a href="<%= request.getContextPath() %>/detect" class="hero-cta-primary">
                        📱 Open Leaf Scanner
                    </a>
                    <a href="<%= request.getContextPath() %>/login" class="hero-cta-secondary">
                        🔑 Farmer Login
                    </a>
                </div>
            </section>

        </div>
    </main>

    <jsp:include page="/views/common/footer.jsp" />

</body>
</html>
