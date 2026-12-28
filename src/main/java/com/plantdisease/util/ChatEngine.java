package com.plantdisease.util;

import com.plantdisease.model.DiseaseInfo;

import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * Offline chat answering, used when the Python AI service gives no reply.
 * Answers only what was asked, asks when the question is unclear, and
 * understands follow-ups from earlier messages. All agronomy text comes
 * from the disease_info table (except the standard Bordeaux recipe).
 */
public final class ChatEngine {

    private ChatEngine() {
    }

    private enum Intent { SYMPTOMS, TREATMENT, PREVENTION, NONE }

    /** Crop name (as stored in the database, lower case) and the words that mean it. */
    private static final String[][] CROPS = {
        {"rice", "rice", "paddy", "ಭತ್ತ"},
        {"arecanut", "arecanut", "areca", "supari", "betelnut", "ಅಡಿಕೆ"},
        {"coffee", "coffee", "ಕಾಫಿ"},
        {"pepper bell", "bell pepper", "pepper bell", "capsicum", "ದಪ್ಪ ಮೆಣಸಿನ"},
        {"black pepper", "black pepper", "pepper", "ಕಾಳುಮೆಣಸು", "ಕಾಳು ಮೆಣಸು"},
        {"tomato", "tomato", "tomatoes", "ಟೊಮೆಟೊ", "ಟೊಮ್ಯಾಟೊ"},
        {"potato", "potato", "potatoes", "ಆಲೂಗಡ್ಡೆ"},
        {"corn", "corn", "maize", "ಜೋಳ"}
    };

    private static final String[] UNSUPPORTED = {
        "banana", "mango", "wheat", "cotton", "sugarcane", "chilli", "chili", "coconut",
        "onion", "brinjal", "groundnut", "ragi", "grape", "cardamom"
    };

    /** Words in a disease name, and other words farmers use for the same disease. */
    private static final String[][] ALIASES = {
        {"early blight", "early blight"},
        {"late blight", "late blight"},
        {"bacterial spot", "bacterial spot"},
        {"common rust", "rust", "ತುಕ್ಕು"},
        {"leaf blast", "blast", "ಬೆಂಕಿ ರೋಗ"},
        {"brown spot", "brown spot"},
        {"bacterial leaf blight", "bacterial leaf blight", "bacterial blight", "blb"},
        {"yellow leaf", "yellow leaf disease", "yellow leaf", "yld", "ಹಳದಿ ಎಲೆ"},
        {"leaf spot", "leaf spot", "leaf spots", "ಎಲೆ ಚುಕ್ಕೆ"},
        {"mahali", "mahali", "koleroga", "fruit rot", "ಕೊಳೆ ರೋಗ"},
        {"leaf rust", "rust", "ತುಕ್ಕು"},
        {"brown eye", "brown eye spot", "brown eye", "eye spot"},
        {"quick wilt", "quick wilt", "foot rot", "wilt", "ಸೊರಗು"},
        {"anthracnose", "anthracnose", "pollu"}
    };

    private static final Set<String> STOP_WORDS = new HashSet<>(Arrays.asList(
        ("a an the my our is are was were be have has had on in of to for and or with it its this that these those "
        + "i me we you what which how why when do does can some getting got there they them from at as by plant "
        + "plants crop crops leaf leaves disease problem issue please help tell about am seeing see showing").split(" ")));

    private static final Pattern HISTORY_ROLE_USER = Pattern.compile(
        "\"role\"\\s*:\\s*\"user\"\\s*,\\s*\"text\"\\s*:\\s*\"");

    public static String reply(String message, String contextCrop, String contextDisease,
                               String lang, String historyJson, List<DiseaseInfo> all) {
        boolean kn = "kn".equals(lang);
        String q = normalize(message);

        if (q.matches("(hi+|hello|hey|namaste|namaskara|good (morning|afternoon|evening)|ನಮಸ್ಕಾರ)( there| sir| madam)?")) {
            return kn ? "ನಮಸ್ಕಾರ! ನಿಮ್ಮ ಬೆಳೆ ಯಾವುದು ಮತ್ತು ಏನು ಸಮಸ್ಯೆ ಕಾಣುತ್ತಿದೆ?"
                      : "Hello! Which crop are you growing, and what problem are you seeing?";
        }
        if (q.matches("(ok |okay )?(thanks|thank you|thx|ಧನ್ಯವಾದ|ಧನ್ಯವಾದಗಳು)( so much| a lot)?|bye|goodbye")) {
            return kn ? "ಸ್ವಾಗತ! ಬೇರೆ ಪ್ರಶ್ನೆ ಇದ್ದರೆ ಕೇಳಿ."
                      : "You're welcome! Ask me any time you have another crop question.";
        }

        Intent intent = intentOf(q);
        boolean organic = has(q, "organic") || has(q, "natural") || has(q, "bio") || q.contains("ಸಾವಯವ");
        String crop = cropOf(q);
        List<DiseaseInfo> named = namedDiseases(q, crop, all);

        if ((has(q, "bordeaux") || has(q, "bordo") || q.contains("ಬೋರ್ಡೋ"))
                && (named.isEmpty() || has(q, "prepare") || has(q, "make") || q.contains("ತಯಾರಿ"))) {
            return bordeaux(kn);
        }

        if (crop == null && named.isEmpty()) {
            for (String other : UNSUPPORTED) {
                if (has(q, other)) {
                    return (kn ? "ಕ್ಷಮಿಸಿ, ಈ ಬೆಳೆಯ ಮಾಹಿತಿ ನನ್ನಲ್ಲಿ ಇಲ್ಲ. ನಾನು ಸಹಾಯ ಮಾಡಬಹುದಾದ ಬೆಳೆಗಳು: "
                               : "Sorry, I don't have information on " + other + " yet. I can help with: ")
                            + cropList(all) + ".";
                }
            }
            if (has(q, "scan") || has(q, "camera") || has(q, "upload") || has(q, "photo")) {
                return kn ? "1. ಮೆನುವಿನಲ್ಲಿ **Scan Leaf** ತೆರೆಯಿರಿ.\n2. ಕ್ಯಾಮೆರಾ ಅಥವಾ ಫೋಟೋ ಅಪ್‌ಲೋಡ್ ಆಯ್ಕೆಮಾಡಿ.\n3. ಹಗಲು ಬೆಳಕಿನಲ್ಲಿ ಎಲೆಯ ಚಿತ್ರ ತೆಗೆದು **Analyze Leaf with AI** ಒತ್ತಿ."
                          : "To scan a leaf:\n1. Open **Scan Leaf** in the top menu.\n2. Use the camera scanner or upload a photo.\n3. Capture one leaf in daylight and tap **Analyze Leaf with AI**.";
            }
            if (has(q, "login") || has(q, "logout") || has(q, "account") || has(q, "register") || has(q, "guest")) {
                return kn ? "ಲಾಗಿನ್ ಇಲ್ಲದೆಯೂ ಎಲೆ ಸ್ಕ್ಯಾನ್ ಮಾಡಬಹುದು. ನಿಮ್ಮ ಸ್ಕ್ಯಾನ್ ಇತಿಹಾಸ ನೋಡಲು Register ಅಥವಾ Login ಮಾಡಿ."
                          : "You can scan leaves as a guest. Register or log in if you want your own dashboard and scan history.";
            }
        }

        if (all.isEmpty()) {
            return kn ? "ರೋಗ ಮಾಹಿತಿ ಈಗ ಲಭ್ಯವಿಲ್ಲ. ದಯವಿಟ್ಟು ಸ್ವಲ್ಪ ಸಮಯದ ನಂತರ ಪ್ರಯತ್ನಿಸಿ."
                      : "I can't reach the disease database right now. Please try again shortly.";
        }

        List<String> history = userTurns(historyJson);
        String previous = history.isEmpty() ? "" : normalize(history.get(history.size() - 1));

        // "late blight" after talking about tomato means tomato late blight
        if (crop == null && named.size() > 1) {
            String earlier = lastCrop(history);
            List<DiseaseInfo> narrowed = namedDiseases(q, earlier, all);
            if (earlier != null && !narrowed.isEmpty()) {
                named = narrowed;
            }
        }
        // "arecanut" after "how to treat leaf spots" completes the earlier question
        if (named.isEmpty() && crop != null && intent == Intent.NONE && words(q).size() <= 1) {
            named = namedDiseases(previous, crop, all);
            intent = intentOf(previous);
        }

        // "leaf spots" happens on many crops, so don't assume which one
        if (crop == null && lastCrop(history) == null && (has(q, "leaf spot") || has(q, "leaf spots"))) {
            return kn ? "ಯಾವ ಬೆಳೆಯಲ್ಲಿ ಎಲೆ ಚುಕ್ಕೆ ಕಾಣುತ್ತಿದೆ? (" + cropList(all) + ")"
                      : "Which crop are the leaf spots on? (" + cropList(all) + ")";
        }

        if (named.size() == 1) {
            return answer(named.get(0), intent, organic, kn);
        }
        if (named.size() > 1) {
            return askWhich(named, kn);
        }

        // A bare crop name is usually the answer to "which crop?", so reuse the earlier question
        String symptomText = q;
        String searchCrop = crop;
        if (crop != null && intent == Intent.NONE && words(q).size() <= 1) {
            intent = intentOf(previous);
            symptomText = q + " " + previous;
        }

        // Symptoms described in the user's own words
        List<DiseaseInfo> matches = matchSymptoms(symptomText, searchCrop, all);
        if (!matches.isEmpty()) {
            if (searchCrop == null) {
                return kn ? "ಯಾವ ಬೆಳೆಯಲ್ಲಿ ಈ ಲಕ್ಷಣಗಳು ಕಾಣುತ್ತಿವೆ? (" + cropList(all) + ")"
                          : "Which crop is this on? (" + cropList(all) + ")";
            }
            if (matches.size() > 1) {
                return askWhich(matches, kn);
            }
            DiseaseInfo d = matches.get(0);
            String body = answer(d, intent == Intent.NONE ? Intent.TREATMENT : intent, organic, kn);
            return (kn ? "ಇದು **" + d.getDiseaseName() + "** ಇರಬಹುದು. ಖಚಿತಪಡಿಸಲು ಎಲೆಯನ್ನು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ.\n\n"
                       : "This sounds most like **" + d.getDiseaseName() + "**. Scan the leaf to confirm it.\n\n")
                    + body.substring(body.indexOf('\n') + 1);
        }

        // Follow-up such as "how do I treat it?"
        boolean followUp = intent != Intent.NONE || organic || q.matches("(yes|yes please|ok|okay|tell me more|more|ಹೌದು)");
        if (followUp) {
            DiseaseInfo last = lastDisease(history, contextCrop, contextDisease, crop, all);
            if (last != null) {
                return answer(last, intent == Intent.NONE ? Intent.TREATMENT : intent, organic, kn);
            }
        }

        if (crop == null && followUp) {
            crop = lastCrop(history);
        }
        if (crop != null) {
            List<DiseaseInfo> ofCrop = new ArrayList<>();
            for (DiseaseInfo d : all) {
                if (isCrop(d, crop) && !isHealthy(d)) {
                    ofCrop.add(d);
                }
            }
            if (!ofCrop.isEmpty()) {
                return askWhich(ofCrop, kn);
            }
        }
        if (followUp) {
            return kn ? "ಯಾವ ಬೆಳೆ ಮತ್ತು ಯಾವ ರೋಗದ ಬಗ್ಗೆ ಕೇಳುತ್ತಿದ್ದೀರಿ?"
                      : "Which crop and disease do you mean? You can also just describe what the leaf looks like.";
        }
        return kn ? "ನನಗೆ ಅರ್ಥವಾಗಲಿಲ್ಲ. ಬೆಳೆಯ ಹೆಸರು ಮತ್ತು ಲಕ್ಷಣಗಳನ್ನು ತಿಳಿಸಿ."
                  : "I'm not sure I understood. I help with diseases of " + cropList(all)
                    + ". Tell me the crop and what you see, for example: \"my tomato leaves have dark rings\".";
    }

    private static String answer(DiseaseInfo d, Intent intent, boolean organic, boolean kn) {
        String symptoms = safe(d.getSymptoms());
        String prevention = safe(d.getPrevention());
        String management = safe(d.getManagement());
        StringBuilder sb = new StringBuilder("**").append(safe(d.getDiseaseName())).append("**\n");
        if (kn) {
            sb.append("(ವಿವರಗಳು ಸದ್ಯ ಇಂಗ್ಲಿಷ್‌ನಲ್ಲಿ ಮಾತ್ರ ಲಭ್ಯ)\n");
        }
        if (organic && (intent == Intent.TREATMENT || intent == Intent.NONE)) {
            List<String> lines = new ArrayList<>();
            for (String line : (management + "\n" + prevention).split("\\r?\\n")) {
                if (line.toLowerCase().matches(".*(organic|bordeaux|biological|bio-|neem|trichoderma|pseudomonas|bacillus|cow dung).*")) {
                    // Drop lines that also name a synthetic chemical
                    if (!line.toLowerCase().matches(".*(mancozeb|carbendazim|chlorothalonil|hexaconazole|streptocycline).*")) {
                        lines.add("- " + line.replaceFirst("^\\d+\\.\\s*", ""));
                    }
                }
            }
            if (lines.isEmpty()) {
                sb.append(kn ? "ಈ ರೋಗಕ್ಕೆ ಸಾವಯವ ಚಿಕಿತ್ಸೆ ದಾಖಲಾಗಿಲ್ಲ. ಕೃಷಿ ಅಧಿಕಾರಿಯನ್ನು ಸಂಪರ್ಕಿಸಿ."
                             : "I don't have an organic-only treatment recorded for this one. Please ask your local agriculture officer.");
            } else {
                sb.append(kn ? "**ಸಾವಯವ ಕ್ರಮಗಳು:**\n" : "**Organic options:**\n").append(String.join("\n", lines));
            }
            return sb.toString();
        }
        if (intent == Intent.SYMPTOMS) {
            sb.append(kn ? "**ಲಕ್ಷಣಗಳು:**\n" : "**Symptoms:**\n").append(symptoms)
              .append(kn ? "\n\nಚಿಕಿತ್ಸೆ ತಿಳಿಸಲೇ?" : "\n\nWould you like the treatment?");
        } else if (intent == Intent.PREVENTION) {
            sb.append(kn ? "**ತಡೆಗಟ್ಟುವಿಕೆ:**\n" : "**Prevention:**\n").append(prevention);
        } else if (intent == Intent.TREATMENT) {
            sb.append(kn ? "**ಚಿಕಿತ್ಸೆ:**\n" : "**Treatment:**\n").append(management)
              .append(kn ? "\n\nಸಿಂಪಡಿಸುವ ಮೊದಲು ಲೇಬಲ್ ಓದಿ." : "\n\nCheck the product label before spraying.");
        } else {
            sb.append(symptoms)
              .append(kn ? "\n\nಚಿಕಿತ್ಸೆ ಅಥವಾ ತಡೆಗಟ್ಟುವಿಕೆ, ಯಾವುದು ಬೇಕು?" : "\n\nDo you want the treatment or how to prevent it?");
        }
        return sb.toString();
    }

    private static String bordeaux(boolean kn) {
        if (kn) {
            return "**1% ಬೋರ್ಡೋ ಮಿಶ್ರಣ (100 ಲೀಟರ್)**\n"
                    + "1. 1 ಕೆಜಿ ಮೈಲುತುತ್ತವನ್ನು 50 ಲೀಟರ್ ನೀರಿನಲ್ಲಿ ಕರಗಿಸಿ.\n"
                    + "2. 1 ಕೆಜಿ ಸುಣ್ಣವನ್ನು ಬೇರೆ 50 ಲೀಟರ್ ನೀರಿನಲ್ಲಿ ಕರಗಿಸಿ.\n"
                    + "3. ಮೈಲುತುತ್ತ ದ್ರಾವಣವನ್ನು ಸುಣ್ಣದ ನೀರಿಗೆ ನಿಧಾನವಾಗಿ ಸುರಿಯುತ್ತಾ ಕಲಕಿ.\n"
                    + "4. ಪ್ಲಾಸ್ಟಿಕ್ ಪಾತ್ರೆ ಬಳಸಿ ಮತ್ತು ಅದೇ ದಿನ ಸಿಂಪಡಿಸಿ.";
        }
        return "**1% Bordeaux mixture (100 litres)**\n"
                + "1. Dissolve 1 kg copper sulphate in 50 L of water.\n"
                + "2. Mix 1 kg lime in another 50 L of water.\n"
                + "3. Pour the copper solution slowly into the lime water while stirring.\n"
                + "4. Use plastic or wooden containers, not metal, and spray the same day.\n\n"
                + "Test: dip a clean iron nail in it. A reddish coating means it needs more lime.";
    }

    private static String askWhich(List<DiseaseInfo> options, boolean kn) {
        StringBuilder sb = new StringBuilder(kn ? "ಇವುಗಳಲ್ಲಿ ಯಾವುದು?\n" : "Which one matches what you see?\n");
        for (DiseaseInfo d : options) {
            String first = safe(d.getSymptoms()).split("\\.\\s")[0].replaceFirst("\\.$", "");
            sb.append("- **").append(safe(d.getDiseaseName())).append("**: ").append(first).append(".\n");
        }
        sb.append(kn ? "ರೋಗದ ಹೆಸರು ಹೇಳಿ, ಅಥವಾ ಎಲೆಯನ್ನು ಸ್ಕ್ಯಾನ್ ಮಾಡಿ."
                     : "Reply with the name, or scan the leaf if you're not sure.");
        return sb.toString();
    }

    private static Intent intentOf(String q) {
        if (q.matches(".*\\b(treat|treatment|cure|cured|control|manage|management|medicine|spray|fungicide|pesticide|remedy|dose|dosage|solution)s?\\b.*")
                || q.contains("what should i do") || q.contains("ಔಷಧ") || q.contains("ಚಿಕಿತ್ಸೆ") || q.contains("ನಿಯಂತ್ರಣ")) {
            return Intent.TREATMENT;
        }
        if (q.matches(".*\\b(prevent|prevention|avoid|protect)\\b.*") || q.contains("ತಡೆ")) {
            return Intent.PREVENTION;
        }
        if (q.matches(".*\\b(symptom|symptoms|sign|signs|identify|look like)\\b.*") || q.contains("ಲಕ್ಷಣ")) {
            return Intent.SYMPTOMS;
        }
        return Intent.NONE;
    }

    private static String cropOf(String q) {
        for (String[] crop : CROPS) {
            for (int i = 1; i < crop.length; i++) {
                if (has(q, crop[i])) {
                    return crop[0];
                }
            }
        }
        return null;
    }

    private static String lastCrop(List<String> history) {
        for (int i = history.size() - 1; i >= 0; i--) {
            String crop = cropOf(normalize(history.get(i)));
            if (crop != null) {
                return crop;
            }
        }
        return null;
    }

    private static List<DiseaseInfo> namedDiseases(String q, String crop, List<DiseaseInfo> all) {
        List<DiseaseInfo> found = new ArrayList<>();
        int bestLength = 0;
        for (DiseaseInfo d : all) {
            if (isHealthy(d) || (crop != null && !isCrop(d, crop))) {
                continue;
            }
            String name = d.getDiseaseName().toLowerCase();
            int length = has(q, name) ? name.length() : 0;
            for (String[] alias : ALIASES) {
                if (!name.contains(alias[0])) {
                    continue;
                }
                for (int i = 1; i < alias.length; i++) {
                    if (has(q, alias[i])) {
                        length = Math.max(length, alias[i].length());
                    }
                }
            }
            if (length > bestLength) {
                found.clear();
                bestLength = length;
            }
            if (length > 0 && length == bestLength) {
                found.add(d);
            }
        }
        return found;
    }

    /** Returns the best symptom match, or up to three when they are too close to call. */
    private static List<DiseaseInfo> matchSymptoms(String q, String crop, List<DiseaseInfo> all) {
        Set<String> asked = words(q);
        for (String[] c : CROPS) {
            for (String word : c) {
                asked.removeAll(words(word));
            }
        }
        Map<DiseaseInfo, Integer> scores = new LinkedHashMap<>();
        int best = 0;
        for (DiseaseInfo d : all) {
            if (isHealthy(d) || (crop != null && !isCrop(d, crop))) {
                continue;
            }
            Set<String> common = words(safe(d.getSymptoms()).toLowerCase());
            common.retainAll(asked);
            if (common.size() >= 2) {
                scores.put(d, common.size());
                best = Math.max(best, common.size());
            }
        }
        List<DiseaseInfo> result = new ArrayList<>();
        for (Map.Entry<DiseaseInfo, Integer> e : scores.entrySet()) {
            if (e.getValue() >= best - (best > 2 ? 0 : 1) && result.size() < 3) {
                result.add(e.getKey());
            }
        }
        return result;
    }

    private static DiseaseInfo lastDisease(List<String> history, String contextCrop, String contextDisease,
                                           String crop, List<DiseaseInfo> all) {
        for (int i = history.size() - 1; i >= 0; i--) {
            String turn = normalize(history.get(i));
            String turnCrop = cropOf(turn);
            String narrowBy = turnCrop != null ? turnCrop : lastCrop(history.subList(0, i));
            List<DiseaseInfo> named = namedDiseases(turn, narrowBy, all);
            if (named.size() == 1 && (crop == null || isCrop(named.get(0), crop))) {
                return named.get(0);
            }
            if (turnCrop != null) {
                List<DiseaseInfo> matches = matchSymptoms(turn, turnCrop, all);
                if (matches.size() == 1 && (crop == null || isCrop(matches.get(0), crop))) {
                    return matches.get(0);
                }
                // The user moved to this crop without settling on a disease
                return null;
            }
        }
        // Result page: the disease the scanner just reported
        if (contextDisease != null && !contextDisease.trim().isEmpty()) {
            String wanted = normalize(contextDisease);
            String wantedCrop = contextCrop == null ? null : cropOf(normalize(contextCrop));
            for (DiseaseInfo d : all) {
                String name = normalize(d.getDiseaseName());
                if ((crop == null || isCrop(d, crop)) && (wantedCrop == null || isCrop(d, wantedCrop))
                        && (name.equals(wanted) || name.endsWith(" " + wanted))) {
                    return d;
                }
            }
        }
        return null;
    }

    private static List<String> userTurns(String historyJson) {
        List<String> turns = new ArrayList<>();
        if (historyJson == null || historyJson.isEmpty()) {
            return turns;
        }
        Matcher m = HISTORY_ROLE_USER.matcher(historyJson);
        while (m.find()) {
            int start = m.end();
            StringBuilder raw = new StringBuilder();
            boolean escaped = false;
            int closedAt = -1;
            for (int i = start; i < historyJson.length(); i++) {
                char c = historyJson.charAt(i);
                if (escaped) {
                    raw.append(c);
                    escaped = false;
                } else if (c == '\\') {
                    raw.append(c);
                    escaped = true;
                } else if (c == '"') {
                    closedAt = i;
                    break;
                } else {
                    raw.append(c);
                }
            }
            if (closedAt >= start) {
                String text = PythonClient.extractJsonString("{\"t\":\"" + raw + "\"}", "t");
                if (text != null) {
                    turns.add(text);
                }
            }
        }
        return turns;
    }

    private static String safe(String val) {
        return val != null ? val : "";
    }

    private static boolean isCrop(DiseaseInfo d, String crop) {
        return safe(d.getCropName()).toLowerCase().startsWith(crop);
    }

    private static boolean isHealthy(DiseaseInfo d) {
        return safe(d.getDiseaseName()).toLowerCase().endsWith("healthy");
    }

    private static String cropList(List<DiseaseInfo> all) {
        Set<String> crops = new LinkedHashSet<>();
        for (DiseaseInfo d : all) {
            String c = safe(d.getCropName());
            if (!c.isEmpty()) {
                crops.add(c);
            }
        }
        return String.join(", ", crops);
    }

    private static String normalize(String text) {
        return text == null ? "" : text.toLowerCase()
                .replaceAll("[?!.,;:\"'()_-]+", " ").replaceAll("\\s+", " ").trim();
    }

    /** Whole-word match for English; plain containment for Kannada, which takes suffixes. */
    private static boolean has(String q, String term) {
        if (term.isEmpty()) {
            return false;
        }
        if (term.charAt(0) > 127) {
            return q.contains(term);
        }
        return (" " + q + " ").contains(" " + normalize(term) + " ");
    }

    private static Set<String> words(String text) {
        Set<String> result = new HashSet<>();
        for (String w : normalize(text).split(" ")) {
            if (w.length() < 3 || STOP_WORDS.contains(w)) {
                continue;
            }
            // Light stemming so "spots", "yellowing" and "rings" match "spot", "yellow" and "ring"
            w = w.replaceFirst("(ing|ish|ly)$", "");
            if (w.length() > 3) {
                w = w.replaceFirst("s$", "").replaceFirst("e$", "");
            }
            result.add(w);
        }
        return result;
    }
}
