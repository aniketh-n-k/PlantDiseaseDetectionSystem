/**
 * AI-Based Plant Disease Detection System
 * Frontend UI, Mobile Camera Scanner, AI Support Chatbot & Auth Logic
 */

document.addEventListener("DOMContentLoaded", function () {
    // ----------------------------------------------------
    // 1. Mobile Navigation Menu Toggle
    // ----------------------------------------------------
    const mobileNavToggle = document.getElementById("mobileNavToggle");
    const navMenu = document.getElementById("navMenu");
    if (mobileNavToggle && navMenu) {
        mobileNavToggle.addEventListener("click", function () {
            navMenu.classList.toggle("open");
        });
    }

    // ----------------------------------------------------
    // 2. Login Page: Password Toggle & Demo Fill Buttons
    // ----------------------------------------------------
    const togglePasswordBtn = document.getElementById("togglePasswordBtn");
    const passwordInput = document.getElementById("password");
    if (togglePasswordBtn && passwordInput) {
        togglePasswordBtn.addEventListener("click", function () {
            const isHidden = passwordInput.type === "password";
            passwordInput.type = isHidden ? "text" : "password";
            togglePasswordBtn.textContent = isHidden ? "🙈" : "👁️";
        });
    }

    const demoButtons = document.querySelectorAll(".demo-fill-btn");
    const emailInput = document.getElementById("email");
    if (demoButtons.length > 0 && emailInput && passwordInput) {
        demoButtons.forEach(function (btn) {
            btn.addEventListener("click", function () {
                emailInput.value = btn.getAttribute("data-email") || "";
                passwordInput.value = btn.getAttribute("data-pass") || "";
                emailInput.focus();
            });
        });
    }

    // ----------------------------------------------------
    // 3. Image Upload, Mobile Scanner & Live Preview
    // ----------------------------------------------------
    const dropzone = document.getElementById("dropzone");
    const fileInput = document.getElementById("imageInput");
    const mobileCameraInput = document.getElementById("mobileCameraInput");
    const scanSourceInput = document.getElementById("scanSource");
    const previewContainer = document.getElementById("previewContainer");
    const previewImg = document.getElementById("previewImg");
    const previewBadge = document.getElementById("previewBadge");
    const uploadForm = document.getElementById("uploadForm");
    const submitBtn = document.getElementById("submitBtn");
    const btnText = document.getElementById("btnText");
    const spinner = document.getElementById("spinner");

    const tabUploadBtn = document.getElementById("tabUploadBtn");
    const tabScannerBtn = document.getElementById("tabScannerBtn");
    const uploadModePanel = document.getElementById("uploadModePanel");
    const scannerModePanel = document.getElementById("scannerModePanel");

    const scannerViewport = document.getElementById("scannerViewport");
    const scannerVideo = document.getElementById("scannerVideo");
    const scannerCanvas = document.getElementById("scannerCanvas");
    const scannerStatusText = document.getElementById("scannerStatusText");
    const startCameraBtn = document.getElementById("startCameraBtn");
    const switchCameraBtn = document.getElementById("switchCameraBtn");
    const captureScanBtn = document.getElementById("captureScanBtn");
    const stopCameraBtn = document.getElementById("stopCameraBtn");
    const nativeMobileCamBtn = document.getElementById("nativeMobileCamBtn");

    let activeStream = null;
    let currentFacingMode = "environment";

    if (tabUploadBtn && tabScannerBtn && uploadModePanel && scannerModePanel) {
        tabUploadBtn.addEventListener("click", function () {
            tabUploadBtn.classList.add("active");
            tabScannerBtn.classList.remove("active");
            uploadModePanel.style.display = "block";
            scannerModePanel.style.display = "none";
            stopCameraStream();
        });

        tabScannerBtn.addEventListener("click", function () {
            tabScannerBtn.classList.add("active");
            tabUploadBtn.classList.remove("active");
            uploadModePanel.style.display = "none";
            scannerModePanel.style.display = "block";
        });
    }

    async function startCameraStream(facingMode) {
        if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
            if (scannerStatusText) {
                scannerStatusText.textContent = "Live camera requires HTTPS/localhost. Tap 'Open Phone Camera App' below!";
            }
            return;
        }
        stopCameraStream();
        try {
            if (scannerStatusText) scannerStatusText.textContent = "Starting camera...";
            activeStream = await navigator.mediaDevices.getUserMedia({
                video: { facingMode: { ideal: facingMode }, width: { ideal: 1280 }, height: { ideal: 720 } },
                audio: false
            });
            if (scannerVideo) {
                scannerVideo.srcObject = activeStream;
                await scannerVideo.play();
            }
            if (scannerViewport) scannerViewport.classList.add("scanning");
            if (scannerStatusText) scannerStatusText.textContent = "Align leaf inside green frame & tap Capture";
            if (startCameraBtn) startCameraBtn.style.display = "none";
            if (switchCameraBtn) switchCameraBtn.style.display = "inline-block";
            if (captureScanBtn) captureScanBtn.style.display = "inline-block";
            if (stopCameraBtn) stopCameraBtn.style.display = "inline-block";
        } catch (err) {
            if (scannerStatusText) {
                scannerStatusText.textContent = "Camera blocked or unavailable. Use 'Open Phone Camera App' below.";
            }
        }
    }

    function stopCameraStream() {
        if (activeStream) {
            activeStream.getTracks().forEach(function (track) { track.stop(); });
            activeStream = null;
        }
        if (scannerVideo) scannerVideo.srcObject = null;
        if (scannerViewport) scannerViewport.classList.remove("scanning");
        if (scannerStatusText) scannerStatusText.textContent = 'Tap "Start Camera Scanner" or "Open Phone Camera"';
        if (startCameraBtn) startCameraBtn.style.display = "inline-block";
        if (switchCameraBtn) switchCameraBtn.style.display = "none";
        if (captureScanBtn) captureScanBtn.style.display = "none";
        if (stopCameraBtn) stopCameraBtn.style.display = "none";
    }

    if (startCameraBtn) {
        startCameraBtn.addEventListener("click", function () {
            startCameraStream(currentFacingMode);
        });
    }

    if (switchCameraBtn) {
        switchCameraBtn.addEventListener("click", function () {
            currentFacingMode = currentFacingMode === "environment" ? "user" : "environment";
            startCameraStream(currentFacingMode);
        });
    }

    if (stopCameraBtn) {
        stopCameraBtn.addEventListener("click", stopCameraStream);
    }

    if (captureScanBtn && scannerVideo && scannerCanvas && fileInput) {
        captureScanBtn.addEventListener("click", function () {
            if (!activeStream || scannerVideo.videoWidth === 0) {
                alert("Camera stream is not ready yet.");
                return;
            }
            scannerCanvas.width = scannerVideo.videoWidth;
            scannerCanvas.height = scannerVideo.videoHeight;
            const ctx = scannerCanvas.getContext("2d");
            ctx.drawImage(scannerVideo, 0, 0, scannerCanvas.width, scannerCanvas.height);

            scannerCanvas.toBlob(function (blob) {
                if (!blob) return;
                const scannedFile = new File([blob], "mobile_leaf_scan_" + Date.now() + ".jpg", { type: "image/jpeg" });
                const dt = new DataTransfer();
                dt.items.add(scannedFile);
                fileInput.files = dt.files;

                if (scanSourceInput) scanSourceInput.value = "MOBILE_SCANNER";
                handleFileSelect(scannedFile, "📱 Captured via Camera Scanner");
                stopCameraStream();
            }, "image/jpeg", 0.92);
        });
    }

    if (nativeMobileCamBtn && mobileCameraInput) {
        nativeMobileCamBtn.addEventListener("click", function () {
            mobileCameraInput.click();
        });

        mobileCameraInput.addEventListener("change", function () {
            if (this.files && this.files[0] && fileInput) {
                const dt = new DataTransfer();
                dt.items.add(this.files[0]);
                fileInput.files = dt.files;
                if (scanSourceInput) scanSourceInput.value = "MOBILE_SCANNER";
                handleFileSelect(this.files[0], "📲 Captured via Mobile Camera");
            }
        });
    }

    if (dropzone && fileInput) {
        dropzone.addEventListener("click", () => fileInput.click());

        dropzone.addEventListener("dragover", (e) => {
            e.preventDefault();
            dropzone.classList.add("dragover");
        });

        dropzone.addEventListener("dragleave", () => {
            dropzone.classList.remove("dragover");
        });

        dropzone.addEventListener("drop", (e) => {
            e.preventDefault();
            dropzone.classList.remove("dragover");
            if (e.dataTransfer.files.length > 0) {
                fileInput.files = e.dataTransfer.files;
                if (scanSourceInput) scanSourceInput.value = "FILE_UPLOAD";
                handleFileSelect(fileInput.files[0], "📁 Uploaded Leaf Photo");
            }
        });

        fileInput.addEventListener("change", function () {
            if (this.files && this.files[0]) {
                if (scanSourceInput) scanSourceInput.value = "FILE_UPLOAD";
                handleFileSelect(this.files[0], "📁 Uploaded Leaf Photo");
            }
        });
    }

    function handleFileSelect(file, badgeLabel) {
        const validTypes = ["image/jpeg", "image/jpg", "image/png", "image/webp"];
        if (file.type && !validTypes.includes(file.type)) {
            alert("Please select a valid image file (JPG, PNG, or WEBP).");
            if (fileInput) fileInput.value = "";
            if (previewContainer) previewContainer.style.display = "none";
            return;
        }

        if (file.size > 10 * 1024 * 1024) {
            alert("Image size exceeds 10MB. Please choose a smaller file.");
            if (fileInput) fileInput.value = "";
            if (previewContainer) previewContainer.style.display = "none";
            return;
        }

        const reader = new FileReader();
        reader.onload = function (e) {
            if (previewImg && previewContainer) {
                previewImg.src = e.target.result;
                previewContainer.style.display = "block";
                if (previewBadge && badgeLabel) previewBadge.textContent = badgeLabel;
            }
        };
        reader.readAsDataURL(file);
    }

    if (uploadForm && submitBtn) {
        uploadForm.addEventListener("submit", function (e) {
            if (fileInput && (!fileInput.files || fileInput.files.length === 0)) {
                e.preventDefault();
                alert("Please capture a leaf scan or upload a leaf image first.");
                return;
            }
            stopCameraStream();
            submitBtn.disabled = true;
            if (btnText) btnText.textContent = "Analyzing Leaf with AI Model...";
            if (spinner) spinner.style.display = "inline-block";
        });
    }

    // ----------------------------------------------------
    // 4. Floating AI Bilingual Voice & Text Support Chatbot
    // ----------------------------------------------------
    const chatbotToggleBtn = document.getElementById("chatbotToggleBtn");
    const chatbotCloseBtn = document.getElementById("chatbotCloseBtn");
    const chatbotWidget = document.getElementById("chatbotWidget");
    const chatMessages = document.getElementById("chatMessages");
    const chatForm = document.getElementById("chatForm");
    const chatInput = document.getElementById("chatInput");
    const chatSendBtn = document.getElementById("chatSendBtn");
    const chatMicBtn = document.getElementById("chatMicBtn");
    const chatVoiceToggleBtn = document.getElementById("chatVoiceToggleBtn");
    const chatVoiceStatus = document.getElementById("chatVoiceStatus");
    const chatVoiceStatusText = document.getElementById("chatVoiceStatusText");
    const langEnBtn = document.getElementById("langEnBtn");
    const langKnBtn = document.getElementById("langKnBtn");
    const chatExpandBtn = document.getElementById("chatExpandBtn");
    const chatClearBtn = document.getElementById("chatClearBtn");
    const agriVoiceAudio = document.getElementById("agriVoiceAudio");
    const quickChips = document.querySelectorAll(".chat-chip");

    let selectedChatLang = "en";
    let autoVoiceEnabled = true;
    let activeSpeechRec = null;
    let activeMicLang = null;
    let isRecordingVoice = false;
    let audioUnlocked = false;
    let chatHistory = [];
    const initialChatMarkup = chatMessages ? chatMessages.innerHTML : "";

    // Warm up browser speech synthesis voices immediately
    if (window.speechSynthesis && typeof window.speechSynthesis.getVoices === "function") {
        window.speechSynthesis.getVoices();
        window.speechSynthesis.onvoiceschanged = function () {
            window.speechSynthesis.getVoices();
        };
    }

    // Silent 1-frame WAV to unlock HTMLAudioElement inside user gesture on mobile/Chrome
    const SILENT_WAV = "data:audio/wav;base64,UklGRigAAABXQVZFZm10IBIAAAABAAEARKwAAIhYAQACABAAAABkYXRhAgAAAAEA";

    function unlockVoiceAudio() {
        if (audioUnlocked || !agriVoiceAudio) return;
        try {
            agriVoiceAudio.src = SILENT_WAV;
            const p = agriVoiceAudio.play();
            if (p && typeof p.then === "function") {
                p.then(function () {
                    agriVoiceAudio.pause();
                    audioUnlocked = true;
                }).catch(function () {});
            }
        } catch (e) {}
    }

    function stopAllVoiceOutput() {
        if (agriVoiceAudio) {
            try {
                agriVoiceAudio.pause();
                agriVoiceAudio.currentTime = 0;
            } catch (e) {}
        }
        if (window.speechSynthesis) {
            try {
                window.speechSynthesis.cancel();
            } catch (e) {}
        }
    }

    function cleanSpeechText(text) {
        return (text || "")
            .replace(/[•✨⚠️📷📱📲🤖👋🌾🌴☕🌿🍅🥔🫑🌽🔍🛡️💊🎙️🔊]/g, "")
            .replace(/\s+/g, " ")
            .trim()
            .slice(0, 750);
    }

    function findNativeVoice(lang) {
        if (!window.speechSynthesis) return null;
        const voices = window.speechSynthesis.getVoices() || [];
        if (lang === "kn") {
            return voices.find(function (v) {
                return v.lang && v.lang.toLowerCase().startsWith("kn");
            }) || null;
        }
        return voices.find(function (v) {
            return v.lang && v.lang.toLowerCase().startsWith("en-in");
        }) || voices.find(function (v) {
            return v.lang && v.lang.toLowerCase().startsWith("en");
        }) || null;
    }

    function speakNative(cleanText, lang, voiceObj, triggerBtn, origLabel) {
        if (!window.speechSynthesis) return false;
        try {
            const utter = new SpeechSynthesisUtterance(cleanText);
            utter.lang = lang === "kn" ? "kn-IN" : (voiceObj && voiceObj.lang ? voiceObj.lang : "en-IN");
            if (voiceObj) utter.voice = voiceObj;
            utter.rate = 1.0;
            if (triggerBtn) {
                triggerBtn.textContent = lang === "kn" ? "🔊 ಕೇಳುತ್ತಿದೆ..." : "🔊 Playing...";
                utter.onend = function () {
                    if (origLabel) triggerBtn.textContent = origLabel;
                };
                utter.onerror = function () {
                    if (origLabel) triggerBtn.textContent = origLabel;
                };
            }
            window.speechSynthesis.speak(utter);
            return true;
        } catch (e) {
            return false;
        }
    }

    function speakChatbotText(text, lang, triggerBtn) {
        const cleanText = cleanSpeechText(text);
        if (!cleanText || !chatbotWidget) return;
        stopAllVoiceOutput();

        const resolvedLang = lang === "kn" ? "kn" : "en";
        const origLabel = triggerBtn ? triggerBtn.textContent : null;

        // Instant zero-latency native speech when the browser has a matching EN or KN voice
        const nativeVoice = findNativeVoice(resolvedLang);
        if (nativeVoice && speakNative(cleanText, resolvedLang, nativeVoice, triggerBtn, origLabel)) {
            return;
        }

        // Stream MP3 audio from /tts (cached in Python RAM) when no native KN/EN voice exists
        const contextPath = chatbotWidget.getAttribute("data-context-path") || "";
        const ttsUrl = contextPath + "/tts?lang=" + encodeURIComponent(resolvedLang)
            + "&text=" + encodeURIComponent(cleanText);
        const player = agriVoiceAudio || new Audio();

        if (triggerBtn) {
            triggerBtn.textContent = resolvedLang === "kn" ? "⏳ ಧ್ವನಿ..." : "⏳ Loading...";
        }

        player.onplaying = function () {
            if (triggerBtn) {
                triggerBtn.textContent = resolvedLang === "kn" ? "🔊 ಕೇಳುತ್ತಿದೆ..." : "🔊 Playing...";
            }
        };
        player.onended = function () {
            if (triggerBtn && origLabel) {
                triggerBtn.textContent = origLabel;
            }
        };
        player.onerror = function () {
            if (triggerBtn && origLabel) {
                triggerBtn.textContent = origLabel;
            }
            speakNative(cleanText, resolvedLang, null, null, null);
        };

        player.src = ttsUrl;
        const playPromise = player.play();
        if (playPromise && typeof playPromise.catch === "function") {
            playPromise.catch(function () {
                if (triggerBtn && origLabel) triggerBtn.textContent = origLabel;
                speakNative(cleanText, resolvedLang, null, null, null);
            });
        }
    }

    function setChatLanguage(lang) {
        selectedChatLang = lang === "kn" ? "kn" : "en";
        if (langEnBtn) langEnBtn.classList.toggle("active", selectedChatLang === "en");
        if (langKnBtn) langKnBtn.classList.toggle("active", selectedChatLang === "kn");
        if (chatInput) {
            chatInput.placeholder = selectedChatLang === "kn"
                ? "ಕನ್ನಡ ಅಥವಾ English ನಲ್ಲಿ ಕೇಳಿ (🎙️)..."
                : "Speak 🎙️ or type in English / ಕನ್ನಡ...";
        }
    }

    if (langEnBtn) {
        langEnBtn.addEventListener("click", function () { setChatLanguage("en"); });
    }
    if (langKnBtn) {
        langKnBtn.addEventListener("click", function () { setChatLanguage("kn"); });
    }

    if (chatVoiceToggleBtn) {
        chatVoiceToggleBtn.addEventListener("click", function () {
            autoVoiceEnabled = !autoVoiceEnabled;
            chatVoiceToggleBtn.textContent = autoVoiceEnabled ? "🔊" : "🔇";
            chatVoiceToggleBtn.title = autoVoiceEnabled ? "Auto Voice Reply ON" : "Auto Voice Reply MUTED";
            if (!autoVoiceEnabled) stopAllVoiceOutput();
        });
    }

    if (chatbotToggleBtn && chatbotWidget) {
        chatbotToggleBtn.addEventListener("click", function () {
            const isHidden = chatbotWidget.style.display === "none" || chatbotWidget.style.display === "";
            chatbotWidget.style.display = isHidden ? "flex" : "none";
            if (isHidden && chatInput) chatInput.focus();
            if (!isHidden) stopAllVoiceOutput();
        });
    }

    if (chatbotCloseBtn && chatbotWidget) {
        chatbotCloseBtn.addEventListener("click", function () {
            chatbotWidget.style.display = "none";
            stopAllVoiceOutput();
        });
    }

    function escapeHtml(str) {
        return (str || "")
            .replace(/&/g, "&amp;")
            .replace(/</g, "&lt;")
            .replace(/>/g, "&gt;")
            .replace(/"/g, "&quot;");
    }

    function formatInlineMarkdown(escapedLine) {
        return escapedLine
            .replace(/`([^`]+)`/g, "<code>$1</code>")
            .replace(/\*\*([^*]+)\*\*/g, "<strong>$1</strong>")
            .replace(/\*([^*]+)\*/g, "<em>$1</em>");
    }

    function renderChatMarkdown(rawText) {
        const lines = (rawText || "").split(/\r?\n/);
        let html = "";
        let inUl = false;
        let inOl = false;

        function closeLists() {
            if (inUl) { html += "</ul>"; inUl = false; }
            if (inOl) { html += "</ol>"; inOl = false; }
        }

        for (let i = 0; i < lines.length; i++) {
            const trimmed = lines[i].trim();
            if (!trimmed) {
                closeLists();
                continue;
            }
            if (/^#{1,4}\s+/.test(trimmed)) {
                closeLists();
                html += "<h4>" + formatInlineMarkdown(escapeHtml(trimmed.replace(/^#{1,4}\s+/, ""))) + "</h4>";
            } else if (/^[-•]\s+/.test(trimmed)) {
                if (inOl) { html += "</ol>"; inOl = false; }
                if (!inUl) { html += "<ul>"; inUl = true; }
                html += "<li>" + formatInlineMarkdown(escapeHtml(trimmed.replace(/^[-•]\s+/, ""))) + "</li>";
            } else if (/^\d+\.\s+/.test(trimmed)) {
                if (inUl) { html += "</ul>"; inUl = false; }
                if (!inOl) { html += "<ol>"; inOl = true; }
                html += "<li>" + formatInlineMarkdown(escapeHtml(trimmed.replace(/^\d+\.\s+/, ""))) + "</li>";
            } else {
                closeLists();
                html += "<p>" + formatInlineMarkdown(escapeHtml(trimmed)) + "</p>";
            }
        }
        closeLists();
        return html || "<p>" + escapeHtml(rawText || "") + "</p>";
    }

    function bindGreetingSpeakButtons() {
        document.querySelectorAll(".chat-speak-btn").forEach(function (btn) {
            btn.addEventListener("click", function () {
                unlockVoiceAudio();
                speakChatbotText(btn.getAttribute("data-text"), btn.getAttribute("data-lang"), btn);
            });
        });
    }

    if (chatExpandBtn && chatbotWidget) {
        chatExpandBtn.addEventListener("click", function () {
            const expanded = chatbotWidget.classList.toggle("expanded");
            chatExpandBtn.textContent = expanded ? "🗗" : "⛶";
        });
    }

    if (chatClearBtn && chatMessages) {
        chatClearBtn.addEventListener("click", function () {
            stopAllVoiceOutput();
            chatHistory = [];
            chatMessages.innerHTML = initialChatMarkup;
            bindGreetingSpeakButtons();
        });
    }

    // Bind Listen button on initial greeting message
    bindGreetingSpeakButtons();

    function appendTypingIndicator() {
        if (!chatMessages) return null;
        const wrapper = document.createElement("div");
        wrapper.className = "chat-msg chat-msg-bot";
        const innerWrap = document.createElement("div");
        innerWrap.className = "chat-bubble-wrap";
        const bubble = document.createElement("div");
        bubble.className = "chat-bubble";
        bubble.innerHTML = '<span class="typing-dots"><span></span><span></span><span></span></span>';
        innerWrap.appendChild(bubble);
        wrapper.appendChild(innerWrap);
        chatMessages.appendChild(wrapper);
        chatMessages.scrollTop = chatMessages.scrollHeight;
        return wrapper;
    }

    function appendChatMessage(text, isUser, msgLang, streamEffect) {
        if (!chatMessages) return null;
        const wrapper = document.createElement("div");
        wrapper.className = "chat-msg " + (isUser ? "chat-msg-user" : "chat-msg-bot");

        if (isUser) {
            const bubble = document.createElement("div");
            bubble.className = "chat-bubble";
            bubble.textContent = text;
            wrapper.appendChild(bubble);
        } else {
            const innerWrap = document.createElement("div");
            innerWrap.className = "chat-bubble-wrap";

            const bubble = document.createElement("div");
            bubble.className = "chat-bubble";
            innerWrap.appendChild(bubble);

            if (streamEffect && text && text.length > 20) {
                const words = text.split(/(\s+)/);
                let idx = 0;
                let partial = "";
                const timer = setInterval(function () {
                    const step = Math.min(idx + 6, words.length);
                    while (idx < step) {
                        partial += words[idx++];
                    }
                    bubble.innerHTML = renderChatMarkdown(partial);
                    chatMessages.scrollTop = chatMessages.scrollHeight;
                    if (idx >= words.length) {
                        clearInterval(timer);
                    }
                }, 18);
            } else {
                bubble.innerHTML = renderChatMarkdown(text);
            }

            if (msgLang) {
                const actionsRow = document.createElement("div");
                actionsRow.className = "chat-actions-row";

                const speakBtn = document.createElement("button");
                speakBtn.type = "button";
                speakBtn.className = "chat-speak-btn";
                speakBtn.textContent = msgLang === "kn" ? "🔊 ಕೇಳಿ (Listen)" : "🔊 Listen";
                speakBtn.addEventListener("click", function () {
                    unlockVoiceAudio();
                    speakChatbotText(text, msgLang, speakBtn);
                });
                actionsRow.appendChild(speakBtn);

                const copyBtn = document.createElement("button");
                copyBtn.type = "button";
                copyBtn.className = "chat-copy-btn";
                copyBtn.textContent = "📋 Copy";
                copyBtn.addEventListener("click", function () {
                    if (navigator.clipboard && navigator.clipboard.writeText) {
                        navigator.clipboard.writeText(text).then(function () {
                            copyBtn.textContent = "✓ Copied";
                            setTimeout(function () { copyBtn.textContent = "📋 Copy"; }, 1500);
                        }).catch(function () {});
                    }
                });
                actionsRow.appendChild(copyBtn);

                innerWrap.appendChild(actionsRow);
            }
            wrapper.appendChild(innerWrap);
        }

        chatMessages.appendChild(wrapper);
        chatMessages.scrollTop = chatMessages.scrollHeight;
        return wrapper;
    }

    async function sendChatQuery(queryText, explicitLang) {
        const trimmed = (queryText || "").trim();
        if (!trimmed || !chatbotWidget) return;

        unlockVoiceAudio();
        appendChatMessage(trimmed, true);
        if (chatInput) chatInput.value = "";
        if (chatSendBtn) chatSendBtn.disabled = true;

        const langToSend = explicitLang || selectedChatLang || "auto";
        const typingEl = appendTypingIndicator();
        const contextPath = chatbotWidget.getAttribute("data-context-path") || "";
        const ctx = window.AGRI_CHAT_CONTEXT || {};
        const recentHistory = chatHistory.slice(-6);

        try {
            const resp = await fetch(contextPath + "/chat", {
                method: "POST",
                headers: { "Content-Type": "application/json" },
                body: JSON.stringify({
                    message: trimmed,
                    crop: ctx.crop || "",
                    disease: ctx.disease || "",
                    lang: langToSend,
                    history: recentHistory
                })
            });
            const data = await resp.json();
            if (typingEl && typingEl.parentNode) typingEl.remove();

            const replyText = data.reply || "Sorry, I could not generate a response right now.";
            const replyLang = data.lang || selectedChatLang || "en";
            if (replyLang === "kn" || replyLang === "en") {
                setChatLanguage(replyLang);
            }
            chatHistory.push({ role: "user", text: trimmed });
            chatHistory.push({ role: "assistant", text: replyText });
            if (chatHistory.length > 16) {
                chatHistory = chatHistory.slice(-12);
            }

            appendChatMessage(replyText, false, replyLang, true);

            if (autoVoiceEnabled) {
                speakChatbotText(replyText, replyLang);
            }
        } catch (err) {
            if (typingEl && typingEl.parentNode) typingEl.remove();
            appendChatMessage("Network error reaching the support assistant. Please try again.", false, "en", false);
        } finally {
            if (chatSendBtn) chatSendBtn.disabled = false;
            if (chatInput) chatInput.focus();
        }
    }

    function resetMicButton() {
        isRecordingVoice = false;
        activeMicLang = null;
        if (chatMicBtn) chatMicBtn.classList.remove("recording");
        if (chatVoiceStatus) chatVoiceStatus.style.display = "none";
    }

    if (chatMicBtn) {
        chatMicBtn.addEventListener("click", function () {
            const SpeechRec = window.SpeechRecognition || window.webkitSpeechRecognition;
            if (!SpeechRec) {
                appendChatMessage(
                    selectedChatLang === "kn"
                        ? "ದಯವಿಟ್ಟು ವಾಯ್ಸ್ ಇನ್‌ಪುಟ್‌ಗಾಗಿ Google Chrome ಅಥವಾ Edge ಬ್ರೌಸರ್ ಬಳಸಿ (ಅಥವಾ ಕೆಳಗೆ ಟೈಪ್ ಮಾಡಿ)."
                        : "Voice microphone requires Chrome, Edge, or Android Chrome. You can still type your question and listen to voice replies!",
                    false,
                    selectedChatLang
                );
                return;
            }

            if (isRecordingVoice && activeSpeechRec) {
                try { activeSpeechRec.stop(); } catch (e) {}
                return;
            }

            const micLang = selectedChatLang === "kn" ? "kn" : "en";
            stopAllVoiceOutput();
            unlockVoiceAudio();

            activeSpeechRec = new SpeechRec();
            activeSpeechRec.lang = micLang === "kn" ? "kn-IN" : "en-IN";
            activeSpeechRec.continuous = false;
            activeSpeechRec.interimResults = true;
            activeSpeechRec.maxAlternatives = 1;

            let finalTranscript = "";
            let hadSpeechError = false;
            let submitted = false;
            isRecordingVoice = true;
            activeMicLang = micLang;
            chatMicBtn.classList.add("recording");
            if (chatVoiceStatus) chatVoiceStatus.style.display = "flex";
            if (chatVoiceStatusText) {
                chatVoiceStatusText.textContent = micLang === "kn"
                    ? "ಕನ್ನಡದಲ್ಲಿ ಮಾತನಾಡಿ... (Listening in Kannada)"
                    : "Listening (English / ಕನ್ನಡ)... Speak now";
            }

            function submitCapturedSpeech(rawText) {
                if (submitted) return;
                const cleaned = (rawText || "").trim();
                if (!cleaned) return;
                submitted = true;
                resetMicButton();
                sendChatQuery(cleaned, "auto");
            }

            activeSpeechRec.onresult = function (event) {
                let interim = "";
                for (let i = event.resultIndex; i < event.results.length; i++) {
                    const transcript = event.results[i][0].transcript;
                    if (event.results[i].isFinal) {
                        finalTranscript += transcript + " ";
                    } else {
                        interim += transcript;
                    }
                }
                if (chatInput) {
                    chatInput.value = (finalTranscript + interim).trim();
                }
                if (finalTranscript.trim()) {
                    try { activeSpeechRec.stop(); } catch (e) {}
                    submitCapturedSpeech(finalTranscript);
                }
            };

            activeSpeechRec.onerror = function (event) {
                hadSpeechError = true;
                resetMicButton();
                const err = event && event.error ? event.error : "unknown";
                let errMsgEn = "Voice input could not start (" + err + "). Please type your question or tap a topic below.";
                let errMsgKn = "ಧ್ವನಿ ಇನ್‌ಪುಟ್ ಪ್ರಾರಂಭವಾಗಲಿಲ್ಲ (" + err + "). ದಯವಿಟ್ಟು ಕೆಳಗೆ ಟೈಪ್ ಮಾಡಿ ಅಥವಾ ವಿಷಯವನ್ನು ಆಯ್ಕೆಮಾಡಿ.";
                if (err === "not-allowed" || err === "service-not-allowed") {
                    errMsgEn = "Microphone access was denied or blocked in this browser. Allow mic permission in Chrome/Edge, or type below.";
                    errMsgKn = "ಮೈಕ್ರೊಫೋನ್ ಅನುಮತಿ ನಿರಾಕರಿಸಲಾಗಿದೆ. Chrome/Edge ನಲ್ಲಿ ಮೈಕ್ ಅನುಮತಿಸಿ ಅಥವಾ ಕೆಳಗೆ ಟೈಪ್ ಮಾಡಿ.";
                } else if (err === "no-speech") {
                    errMsgEn = "No speech was heard. Tap 🎙️ and speak clearly into your microphone.";
                    errMsgKn = "ಧ್ವನಿ ಕೇಳಿಸಲಿಲ್ಲ. ದಯವಿಟ್ಟು 🎙️ ಒತ್ತಿ ಸ್ಪಷ್ಟವಾಗಿ ಮಾತನಾಡಿ.";
                } else if (err === "audio-capture") {
                    errMsgEn = "No working microphone was detected on this device. Please connect a mic or type your question below.";
                    errMsgKn = "ಮೈಕ್ರೊಫೋನ್ ಕಂಡುಬಂದಿಲ್ಲ. ದಯವಿಟ್ಟು ಮೈಕ್ ಸಂಪರ್ಕಿಸಿ ಅಥವಾ ಕೆಳಗೆ ಟೈಪ್ ಮಾಡಿ.";
                } else if (err === "network") {
                    errMsgEn = "Browser speech-to-text network error. Try Google Chrome/Android Chrome, or type/tap a topic below (voice replies will still play!).";
                    errMsgKn = "ಬ್ರೌಸರ್ ವಾಯ್ಸ್-ಟು-ಟೆಕ್ಸ್ಟ್ ನೆಟ್‌ವರ್ಕ್ ದೋಷ. Google Chrome ಬಳಸಿ ಅಥವಾ ಕೆಳಗೆ ಟೈಪ್ ಮಾಡಿ (ಉತ್ತರ ಧ್ವನಿಯಲ್ಲಿ ಕೇಳಿಸುತ್ತದೆ!).";
                }
                if (err !== "aborted") {
                    appendChatMessage(micLang === "kn" ? errMsgKn : errMsgEn, false, micLang);
                }
            };

            activeSpeechRec.onend = function () {
                const fallbackText = (finalTranscript || (chatInput ? chatInput.value : "")).trim();
                resetMicButton();
                if (!submitted && fallbackText) {
                    submitCapturedSpeech(fallbackText);
                } else if (!submitted && !hadSpeechError) {
                    appendChatMessage(
                        micLang === "kn"
                            ? "ಧ್ವನಿ ಗುರುತಿಸಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು 🎙️ ಒತ್ತಿ ಮತ್ತೊಮ್ಮೆ ಮಾತನಾಡಿ ಅಥವಾ ಟೈಪ್ ಮಾಡಿ."
                            : "Couldn't capture speech. Tap 🎙️ and speak again, or type your question below.",
                        false,
                        micLang
                    );
                }
            };

            try {
                activeSpeechRec.start();
            } catch (e) {
                resetMicButton();
            }
        });
    }

    if (chatForm && chatInput) {
        chatForm.addEventListener("submit", function (e) {
            e.preventDefault();
            sendChatQuery(chatInput.value, "auto");
        });
    }

    if (quickChips.length > 0) {
        quickChips.forEach(function (chip) {
            chip.addEventListener("click", function () {
                const q = chip.getAttribute("data-query");
                const cLang = chip.getAttribute("data-lang") || selectedChatLang;
                if (q) sendChatQuery(q, cLang);
            });
        });
    }

    // ----------------------------------------------------
    // 5. Auto-dismiss Transient Alerts after 6 seconds
    // ----------------------------------------------------
    const alerts = document.querySelectorAll(".alert");
    alerts.forEach(function (alertBox) {
        setTimeout(function () {
            alertBox.style.transition = "opacity 0.6s ease";
            alertBox.style.opacity = "0";
            setTimeout(function () {
                alertBox.remove();
            }, 600);
        }, 6000);
    });
});
