<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!-- Floating ChatGPT-Style AI Voice & Text Support Assistant (English + Kannada) -->
<div class="chatbot-launcher">
    <button type="button" id="chatbotToggleBtn" class="chatbot-toggle-btn" aria-label="Open AgriAI Voice Assistant">
        <span class="chatbot-toggle-icon">🎙️</span>
        <span class="chatbot-toggle-label">AgriAI Assistant</span>
    </button>

    <div id="chatbotWidget" class="chatbot-widget" data-context-path="<%= request.getContextPath() %>" style="display: none;" role="dialog" aria-label="AgriAI Bilingual Voice Assistant">
        <div class="chatbot-header">
            <div style="display: flex; align-items: center; gap: 10px;">
                <span class="chatbot-avatar">🤖</span>
                <div>
                    <div style="font-weight: 700; font-size: 0.95rem;">AgriAI Assistant</div>
                    <div style="font-size: 0.72rem; opacity: 0.92; display: flex; align-items: center; gap: 5px;">
                        <span class="chatbot-online-dot"></span> Instant EN &amp; ಕನ್ನಡ AI
                    </div>
                </div>
            </div>
            <div style="display: flex; align-items: center; gap: 5px;">
                <div class="chat-lang-switch" role="group" aria-label="Mic Language Mode">
                    <button type="button" class="chat-lang-btn active" data-lang="en" id="langEnBtn" title="English Mic">EN</button>
                    <button type="button" class="chat-lang-btn" data-lang="kn" id="langKnBtn" title="Kannada Mic">ಕನ್ನಡ</button>
                </div>
                <button type="button" id="chatVoiceToggleBtn" class="chatbot-icon-btn" title="Auto Voice Reply ON/OFF" aria-label="Toggle auto voice reply">🔊</button>
                <button type="button" id="chatExpandBtn" class="chatbot-icon-btn" title="Expand / Compact" aria-label="Expand chat window">⛶</button>
                <button type="button" id="chatClearBtn" class="chatbot-icon-btn" title="New Chat" aria-label="Start new chat">🗑️</button>
                <button type="button" id="chatbotCloseBtn" class="chatbot-close-btn" aria-label="Close Chatbot">&times;</button>
            </div>
        </div>

        <div id="chatMessages" class="chatbot-messages">
            <audio id="agriVoiceAudio" preload="auto" playsinline style="display: none;"></audio>
            <div class="chat-msg chat-msg-bot">
                <div class="chat-bubble-wrap">
                    <div class="chat-bubble">
                        <h4>Hello! 👋 I'm AgriAI Assistant</h4>
                        <p>Ask me about crop symptoms, fungicide dosages, organic remedies, or mobile leaf scanning in <strong>English</strong> or <strong>ಕನ್ನಡ</strong>.</p>
                    </div>
                    <div class="chat-actions-row">
                        <button type="button" class="chat-speak-btn" data-lang="en" data-text="Hello! I am AgriAI Assistant. Ask me about crop symptoms, treatments, or leaf scanning in English or Kannada.">🔊 Listen (EN)</button>
                        <button type="button" class="chat-speak-btn" data-lang="kn" data-text="ನಮಸ್ಕಾರ! ನಾನು AgriAI ಸಹಾಯಕ. ಬೆಳೆ ರೋಗಗಳು, ಲಕ್ಷಣಗಳು ಮತ್ತು ಚಿಕಿತ್ಸೆಯ ಬಗ್ಗೆ ಕನ್ನಡ ಅಥವಾ ಇಂಗ್ಲಿಷ್‌ನಲ್ಲಿ ಕೇಳಿ.">🔊 ಕೇಳಿ (ಕನ್ನಡ)</button>
                    </div>
                </div>
            </div>
        </div>

        <div id="chatVoiceStatus" class="chat-voice-status" style="display: none;">
            <span class="voice-pulse-dot"></span>
            <span id="chatVoiceStatusText">Listening...</span>
        </div>

        <div class="chatbot-quick-chips" id="chatQuickChips">
            <button type="button" class="chat-chip" data-lang="en" data-query="My tomato leaves have dark concentric spots">🍅 Tomato spots?</button>
            <button type="button" class="chat-chip" data-lang="en" data-query="How to prepare 1% Bordeaux mixture?">🧪 1% Bordeaux mix</button>
            <button type="button" class="chat-chip" data-lang="en" data-query="Organic treatment for Rice Leaf Blast">🌿 Organic Rice Blast</button>
            <button type="button" class="chat-chip" data-lang="kn" data-query="ಭತ್ತದ ಬೆಂಕಿ ರೋಗಕ್ಕೆ ಔಷಧಿ ಏನು?">🌾 ಭತ್ತದ ಬೆಂಕಿ ರೋಗ</button>
            <button type="button" class="chat-chip" data-lang="kn" data-query="ಅಡಿಕೆ ಹಳದಿ ಎಲೆ ರೋಗದ ಲಕ್ಷಣಗಳು">🌴 ಅಡಿಕೆ ಹಳದಿ ಎಲೆ</button>
            <button type="button" class="chat-chip" data-lang="kn" data-query="1% ಬೋರ್ಡೋ ಮಿಶ್ರಣ ಹೇಗೆ ತಯಾರಿಸುವುದು?">🧪 ಬೋರ್ಡೋ ಮಿಶ್ರಣ</button>
        </div>

        <form id="chatForm" class="chatbot-input-row">
            <button type="button" id="chatMicBtn" class="chatbot-mic-btn" title="Tap to speak (English / ಕನ್ನಡ)" aria-label="Tap to speak in English or Kannada">🎙️</button>
            <input type="text" id="chatInput" class="chatbot-input" placeholder="Ask anything or tap 🎙️..." autocomplete="off" required>
            <button type="submit" id="chatSendBtn" class="chatbot-send-btn" aria-label="Send message">Send</button>
        </form>
    </div>
</div>
