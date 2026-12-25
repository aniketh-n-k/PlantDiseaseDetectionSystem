package com.plantdisease.util;

import com.plantdisease.model.PredictionResult;

import java.io.*;
import java.net.HttpURLConnection;
import java.net.URI;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.util.UUID;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Client for communicating with the Python AI/ML Prediction REST API.
 * Uses standard Java HttpURLConnection (no external Apache HTTP client needed).
 */
public class PythonClient {

    private static final String DEFAULT_SERVICE_URL = "http://127.0.0.1:5000/predict";
    private static final int CONNECT_TIMEOUT_MS = 8000;
    private static final int READ_TIMEOUT_MS = 20000;

    /**
     * Sends the uploaded image file to the Python prediction micro-service.
     * @param imageFile The saved leaf image file on disk
     * @return PredictionResult containing crop, disease, confidence, and status
     */
    public static PredictionResult predictDisease(File imageFile) {
        return predictDisease(imageFile, null);
    }

    /**
     * Sends the uploaded image file and optional crop selection to the Python prediction micro-service.
     * @param imageFile The saved leaf image file on disk
     * @param cropHint Optional crop selected by the user (e.g. "Rice", "Arecanut", or "auto")
     * @return PredictionResult containing crop, disease, confidence, and status
     */
    public static PredictionResult predictDisease(File imageFile, String cropHint) {
        String serviceUrl = resolvePredictUrl();

        if (imageFile == null || !imageFile.exists()) {
            return new PredictionResult(false, null, null, 0.0, "Leaf image file not found on server.");
        }

        String boundary = "----AgriAIBoundary" + UUID.randomUUID().toString().replace("-", "");
        String lineEnd = "\r\n";
        String twoHyphens = "--";

        HttpURLConnection connection = null;
        try {
            URL url = URI.create(serviceUrl).toURL();
            connection = (HttpURLConnection) url.openConnection();
            connection.setDoInput(true);
            connection.setDoOutput(true);
            connection.setUseCaches(false);
            connection.setRequestMethod("POST");
            connection.setConnectTimeout(CONNECT_TIMEOUT_MS);
            connection.setReadTimeout(READ_TIMEOUT_MS);
            connection.setRequestProperty("Connection", "Keep-Alive");
            connection.setRequestProperty("User-Agent", "PlantDisease-JavaBackend/1.0");
            connection.setRequestProperty("Content-Type", "multipart/form-data; boundary=" + boundary);

            // Write optional crop hint + raw image bytes
            try (OutputStream outputStream = connection.getOutputStream();
                 FileInputStream fileInputStream = new FileInputStream(imageFile)) {

                if (cropHint != null && !cropHint.trim().isEmpty() && !"auto".equalsIgnoreCase(cropHint.trim())) {
                    String cropField = twoHyphens + boundary + lineEnd
                            + "Content-Disposition: form-data; name=\"crop\"" + lineEnd
                            + lineEnd
                            + cropHint.trim() + lineEnd;
                    outputStream.write(cropField.getBytes(StandardCharsets.UTF_8));
                }

                String partHeader = twoHyphens + boundary + lineEnd
                        + "Content-Disposition: form-data; name=\"file\"; filename=\"" + imageFile.getName() + "\"" + lineEnd
                        + "Content-Type: " + getMimeType(imageFile.getName()) + lineEnd
                        + lineEnd;
                outputStream.write(partHeader.getBytes(StandardCharsets.UTF_8));

                byte[] buffer = new byte[4096];
                int bytesRead;
                while ((bytesRead = fileInputStream.read(buffer)) != -1) {
                    outputStream.write(buffer, 0, bytesRead);
                }

                String partFooter = lineEnd + twoHyphens + boundary + twoHyphens + lineEnd;
                outputStream.write(partFooter.getBytes(StandardCharsets.UTF_8));
                outputStream.flush();
            }

            int responseCode = connection.getResponseCode();
            InputStream responseStream = (responseCode >= 200 && responseCode < 300) 
                    ? connection.getInputStream() 
                    : connection.getErrorStream();

            StringBuilder responseBuilder = new StringBuilder();
            if (responseStream != null) {
                try (BufferedReader reader = new BufferedReader(new InputStreamReader(responseStream, StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = reader.readLine()) != null) {
                        responseBuilder.append(line);
                    }
                }
            }

            String responseBody = responseBuilder.toString();
            if (responseCode == HttpURLConnection.HTTP_OK) {
                return parsePredictionResponse(responseBody);
            } else {
                String errorMsg = extractJsonString(responseBody, "error");
                if (errorMsg == null || errorMsg.isEmpty()) {
                    errorMsg = "AI service returned HTTP status " + responseCode + ": " + responseBody;
                }
                return new PredictionResult(false, null, null, 0.0, errorMsg);
            }

        } catch (java.net.ConnectException e) {
            return new PredictionResult(false, null, null, 0.0, 
                "Python AI service is not running or unreachable at " + serviceUrl 
                + ". Please start the Python service by running 'python ai_module/app.py' or 'run_python.bat'.");
        } catch (java.net.SocketTimeoutException e) {
            return new PredictionResult(false, null, null, 0.0, 
                "Timeout communicating with AI model. Please try again or check server resources.");
        } catch (Exception e) {
            return new PredictionResult(false, null, null, 0.0, 
                "Failed to communicate with AI prediction server: " + e.getMessage());
        } finally {
            if (connection != null) {
                connection.disconnect();
            }
        }
    }

    /**
     * Parses the JSON response received from the Python prediction API.
     * Built-in regex parser ensures zero dependency on external JSON libraries.
     */
    private static PredictionResult parsePredictionResponse(String json) {
        try {
            String crop = extractJsonString(json, "crop");
            String disease = extractJsonString(json, "disease");
            double confidence = extractJsonDouble(json, "confidence");
            String status = extractJsonString(json, "status");

            if (crop != null && disease != null && !"error".equalsIgnoreCase(status)) {
                return new PredictionResult(true, crop, disease, confidence, null);
            } else {
                String error = extractJsonString(json, "error");
                return new PredictionResult(false, null, null, 0.0, error != null ? error : "Invalid JSON response from AI server: " + json);
            }
        } catch (Exception e) {
            return new PredictionResult(false, null, null, 0.0, "Failed to parse AI response: " + e.getMessage());
        }
    }

    /**
     * Iterative O(n) JSON string extractor (safe against regex StackOverflowError on long Unicode/Kannada replies).
     */
    public static String extractJsonString(String json, String key) {
        if (json == null || key == null) return null;
        Pattern keyPattern = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\"");
        Matcher matcher = keyPattern.matcher(json);
        if (!matcher.find()) {
            return null;
        }
        int start = matcher.end();
        StringBuilder raw = new StringBuilder();
        boolean escaped = false;
        for (int i = start; i < json.length(); i++) {
            char c = json.charAt(i);
            if (escaped) {
                raw.append(c);
                escaped = false;
            } else if (c == '\\') {
                raw.append(c);
                escaped = true;
            } else if (c == '"') {
                return unescapeJson(raw.toString());
            } else {
                raw.append(c);
            }
        }
        return null;
    }

    private static String resolvePredictUrl() {
        String prop = System.getProperty("ai.service.url");
        if (prop != null && !prop.trim().isEmpty()) {
            return prop.trim();
        }
        String env = System.getenv("AI_SERVICE_URL");
        if (env != null && !env.trim().isEmpty()) {
            return env.trim();
        }
        return DEFAULT_SERVICE_URL;
    }

    private static String getServiceEndpointUrl(String endpointPath) {
        String basePredictUrl = resolvePredictUrl();
        if (basePredictUrl.endsWith("/predict")) {
            return basePredictUrl.substring(0, basePredictUrl.length() - "/predict".length()) + endpointPath;
        }
        return "http://127.0.0.1:5000" + endpointPath;
    }

    /**
     * Calls the Python AI chatbot endpoint (/chat) and returns the reply string,
     * or null if the Python service is offline.
     */
    public static String askChatbot(String message, String contextCrop, String contextDisease) {
        String[] result = askChatbotWithLang(message, contextCrop, contextDisease, "auto");
        return result != null ? result[0] : null;
    }

    public static String extractJsonArray(String json, String key) {
        if (json == null) return "[]";
        Pattern p = Pattern.compile("\"" + Pattern.quote(key) + "\"\\s*:\\s*\\[");
        Matcher m = p.matcher(json);
        if (!m.find()) return "[]";
        int start = m.end() - 1;
        int depth = 0;
        boolean inStr = false;
        for (int i = start; i < json.length(); i++) {
            char c = json.charAt(i);
            if (c == '\\' && inStr) {
                i++;
                continue;
            }
            if (c == '"') {
                inStr = !inStr;
            } else if (!inStr) {
                if (c == '[') depth++;
                else if (c == ']') {
                    depth--;
                    if (depth == 0) {
                        return json.substring(start, i + 1);
                    }
                }
            }
        }
        return "[]";
    }

    /**
     * Calls the Python AI chatbot endpoint (/chat) with language preference
     * and returns [reply, resolvedLang], or null if the Python service is offline.
     */
    public static String[] askChatbotWithLang(String message, String contextCrop, String contextDisease, String lang) {
        return askChatbotWithLang(message, contextCrop, contextDisease, lang, "[]");
    }

    /**
     * Calls the Python AI chatbot endpoint (/chat) with conversation history.
     */
    public static String[] askChatbotWithLang(String message, String contextCrop, String contextDisease, String lang, String historyJson) {
        String chatUrl = getServiceEndpointUrl("/chat");
        String safeLang = (lang != null && !lang.trim().isEmpty()) ? lang.trim() : "auto";
        String safeHistory = (historyJson != null && historyJson.trim().startsWith("[")) ? historyJson.trim() : "[]";

        HttpURLConnection connection = null;
        try {
            URL url = URI.create(chatUrl).toURL();
            connection = (HttpURLConnection) url.openConnection();
            connection.setDoInput(true);
            connection.setDoOutput(true);
            connection.setRequestMethod("POST");
            connection.setConnectTimeout(4000);
            connection.setReadTimeout(10000);
            connection.setRequestProperty("Content-Type", "application/json; charset=UTF-8");

            String payload = "{\"message\":\"" + escapeJson(message) + "\","
                    + "\"crop\":\"" + escapeJson(contextCrop != null ? contextCrop : "") + "\","
                    + "\"disease\":\"" + escapeJson(contextDisease != null ? contextDisease : "") + "\","
                    + "\"lang\":\"" + escapeJson(safeLang) + "\","
                    + "\"history\":" + safeHistory + "}";

            try (OutputStream os = connection.getOutputStream()) {
                os.write(payload.getBytes(StandardCharsets.UTF_8));
            }

            if (connection.getResponseCode() == HttpURLConnection.HTTP_OK) {
                StringBuilder sb = new StringBuilder();
                try (BufferedReader reader = new BufferedReader(
                        new InputStreamReader(connection.getInputStream(), StandardCharsets.UTF_8))) {
                    String line;
                    while ((line = reader.readLine()) != null) {
                        sb.append(line);
                    }
                }
                String json = sb.toString();
                String reply = extractJsonString(json, "reply");
                String replyLang = extractJsonString(json, "lang");
                if (reply != null) {
                    return new String[]{reply, replyLang != null ? replyLang : "en"};
                }
            }
        } catch (Exception e) {
            System.err.println("[PythonClient] askChatbotWithLang fallback (AI service unreachable): " + e.getMessage());
        } finally {
            if (connection != null) {
                connection.disconnect();
            }
        }
        return null;
    }

    /**
     * Fetches MP3 speech audio bytes from the Python AI /tts endpoint.
     */
    public static byte[] fetchTtsAudio(String text, String lang) {
        String ttsUrl = getServiceEndpointUrl("/tts");
        String safeLang = "kn".equalsIgnoreCase(lang) ? "kn" : "en";
        HttpURLConnection connection = null;
        try {
            URL url = URI.create(ttsUrl).toURL();
            connection = (HttpURLConnection) url.openConnection();
            connection.setDoInput(true);
            connection.setDoOutput(true);
            connection.setRequestMethod("POST");
            connection.setConnectTimeout(4000);
            connection.setReadTimeout(12000);
            connection.setRequestProperty("Content-Type", "application/json; charset=UTF-8");

            String payload = "{\"text\":\"" + escapeJson(text) + "\",\"lang\":\"" + safeLang + "\"}";
            try (OutputStream os = connection.getOutputStream()) {
                os.write(payload.getBytes(StandardCharsets.UTF_8));
            }

            if (connection.getResponseCode() == HttpURLConnection.HTTP_OK) {
                try (InputStream is = connection.getInputStream();
                     ByteArrayOutputStream buffer = new ByteArrayOutputStream()) {
                    byte[] chunk = new byte[4096];
                    int n;
                    while ((n = is.read(chunk)) != -1) {
                        buffer.write(chunk, 0, n);
                    }
                    return buffer.toByteArray();
                }
            }
        } catch (Exception e) {
            System.err.println("[PythonClient] fetchTtsAudio unavailable: " + e.getMessage());
        } finally {
            if (connection != null) {
                connection.disconnect();
            }
        }
        return null;
    }

    public static String escapeJson(String input) {
        if (input == null) return "";
        StringBuilder sb = new StringBuilder();
        for (int i = 0; i < input.length(); i++) {
            char c = input.charAt(i);
            switch (c) {
                case '\\': sb.append("\\\\"); break;
                case '"':  sb.append("\\\""); break;
                case '\n': sb.append("\\n"); break;
                case '\r': sb.append("\\r"); break;
                case '\t': sb.append("\\t"); break;
                default:
                    if (c < 0x20) {
                        sb.append(String.format("\\u%04x", (int) c));
                    } else {
                        sb.append(c);
                    }
            }
        }
        return sb.toString();
    }

    private static String unescapeJson(String s) {
        StringBuilder sb = new StringBuilder(s.length());
        for (int i = 0; i < s.length(); i++) {
            char c = s.charAt(i);
            if (c == '\\' && i + 1 < s.length()) {
                char next = s.charAt(++i);
                switch (next) {
                    case 'n': sb.append('\n'); break;
                    case 'r': sb.append('\r'); break;
                    case 't': sb.append('\t'); break;
                    case '"': sb.append('"'); break;
                    case '\\': sb.append('\\'); break;
                    case '/': sb.append('/'); break;
                    case 'u':
                        if (i + 4 < s.length()) {
                            try {
                                int code = Integer.parseInt(s.substring(i + 1, i + 5), 16);
                                sb.append((char) code);
                                i += 4;
                            } catch (NumberFormatException ex) {
                                sb.append("\\u");
                            }
                        } else {
                            sb.append("\\u");
                        }
                        break;
                    default: sb.append(next);
                }
            } else {
                sb.append(c);
            }
        }
        return sb.toString();
    }

    private static double extractJsonDouble(String json, String key) {
        Pattern pattern = Pattern.compile("\"" + key + "\"\\s*:\\s*([0-9]+(?:\\.[0-9]+)?)");
        Matcher matcher = pattern.matcher(json);
        if (matcher.find()) {
            return Double.parseDouble(matcher.group(1));
        }
        return 0.0;
    }

    private static String getMimeType(String filename) {
        String lower = filename.toLowerCase();
        if (lower.endsWith(".png")) return "image/png";
        if (lower.endsWith(".jpg") || lower.endsWith(".jpeg")) return "image/jpeg";
        if (lower.endsWith(".webp")) return "image/webp";
        return "application/octet-stream";
    }
}
