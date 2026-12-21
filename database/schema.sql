-- ====================================================================
-- AI-Based Plant Disease Detection and Advisory System
-- Database Schema: plant_disease_db
-- Compatibility: MySQL 5.7+ / MySQL 8.0+
-- ====================================================================

CREATE DATABASE IF NOT EXISTS plant_disease_db;
USE plant_disease_db;

-- --------------------------------------------------------------------
-- 1. Table: users
-- --------------------------------------------------------------------
DROP TABLE IF EXISTS site_reviews;
DROP TABLE IF EXISTS medicine_suggestions;
DROP TABLE IF EXISTS visit_logs;
DROP TABLE IF EXISTS chat_logs;
DROP TABLE IF EXISTS auth_logs;
DROP TABLE IF EXISTS detection_history;
DROP TABLE IF EXISTS disease_info;
DROP TABLE IF EXISTS users;

CREATE TABLE users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    address VARCHAR(255),
    role VARCHAR(20) DEFAULT 'USER',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 2. Table: disease_info
-- --------------------------------------------------------------------
CREATE TABLE disease_info (
    disease_id INT PRIMARY KEY AUTO_INCREMENT,
    crop_name VARCHAR(100) NOT NULL,
    disease_name VARCHAR(150) NOT NULL,
    symptoms TEXT NOT NULL,
    prevention TEXT NOT NULL,
    management TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uk_crop_disease (crop_name, disease_name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 3. Table: detection_history (supports registered users & guests)
-- --------------------------------------------------------------------
CREATE TABLE detection_history (
    detection_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    visitor_name VARCHAR(100) DEFAULT 'Guest Visitor',
    scan_source VARCHAR(30) DEFAULT 'FILE_UPLOAD',
    ip_address VARCHAR(45),
    crop_name VARCHAR(100) NOT NULL,
    disease_name VARCHAR(150) NOT NULL,
    confidence DOUBLE NOT NULL,
    image_path VARCHAR(255) NOT NULL,
    detected_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 4. Table: auth_logs (tracks LOGIN, LOGOUT, and REGISTER events)
-- --------------------------------------------------------------------
CREATE TABLE auth_logs (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    user_name VARCHAR(100),
    email VARCHAR(100) NOT NULL,
    role VARCHAR(20),
    event_type VARCHAR(20) NOT NULL,
    ip_address VARCHAR(45),
    user_agent VARCHAR(255),
    event_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 5. Table: chat_logs (stores AI Support Chatbot interactions & Admin suggestions)
-- --------------------------------------------------------------------
CREATE TABLE chat_logs (
    chat_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    visitor_label VARCHAR(100) DEFAULT 'Guest Visitor',
    user_message TEXT NOT NULL,
    bot_reply TEXT NOT NULL,
    admin_suggestion TEXT NULL,
    suggestion_by VARCHAR(100) NULL,
    suggested_at TIMESTAMP NULL,
    status VARCHAR(20) DEFAULT 'OPEN',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 6. Table: visit_logs (tracks who viewed Disease Guide or checked pages)
-- --------------------------------------------------------------------
CREATE TABLE visit_logs (
    visit_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    visitor_name VARCHAR(100) DEFAULT 'Guest Visitor',
    visitor_email VARCHAR(100) NULL,
    page_name VARCHAR(60) NOT NULL,
    viewed_topic VARCHAR(150) NULL,
    ip_address VARCHAR(45),
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 7. Table: medicine_suggestions (private to Admin inbox only)
-- --------------------------------------------------------------------
CREATE TABLE medicine_suggestions (
    suggestion_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    submitter_name VARCHAR(100) DEFAULT 'Guest Farmer',
    submitter_email VARCHAR(100) NULL,
    disease_name VARCHAR(120) NOT NULL,
    medicine_name VARCHAR(150) NOT NULL,
    opinion_text TEXT NOT NULL,
    status VARCHAR(20) DEFAULT 'NEW',
    admin_note TEXT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- --------------------------------------------------------------------
-- 8. Table: site_reviews (public reviews visible to users & admin)
-- --------------------------------------------------------------------
CREATE TABLE site_reviews (
    review_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT NULL,
    reviewer_name VARCHAR(100) DEFAULT 'Farmer Visitor',
    reviewer_email VARCHAR(100) NULL,
    rating INT NOT NULL,
    review_text TEXT NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ====================================================================
-- SEED DATA INSERTIONS
-- Default Password for both demo accounts is: admin123 / farmer123
-- SHA-256 hashed passwords with standard college demo salt
-- ====================================================================

-- Insert Demo Admin (password: admin123)
-- SHA-256 of "admin123": 240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9
INSERT INTO users (name, email, password, phone, address, role) VALUES
('System User', 'admin@agriai.com', '240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9', '9876543210', 'Agricultural Research Center', 'USER'),
('Ramesh Kumar (Farmer)', 'farmer@agriai.com', '26c07fc7be1668f8ea7e3801d4ffdbf33de487a593a69028936ec49f2c89f6ab', '9123456780', 'Green Valley Farm, Village Road', 'USER');
-- password for farmer is "farmer123": 26c07fc7be1668f8ea7e3801d4ffdbf33de487a593a69028936ec49f2c89f6ab

-- Insert Plant Disease Advisory Knowledge Base
INSERT INTO disease_info (crop_name, disease_name, symptoms, prevention, management) VALUES
(
    'Tomato',
    'Tomato Early Blight',
    'Small brown to black spots with concentric rings (target board pattern) develop on older lower leaves. Spots enlarge up to 1/2 inch. Leaves eventually turn yellow, wither, and drop prematurely. Dark, sunken cankers may form on stems and fruit rot near stem attachment.',
    '1. Practice crop rotation with non-solanaceous crops for 2-3 years.\n2. Ensure proper plant spacing (18-24 inches) for air circulation.\n3. Water at the base of plants using drip irrigation; keep leaves dry.\n4. Apply organic mulch around plants to prevent soil-borne spores from splashing onto foliage.\n5. Remove and destroy infected lower leaves early.',
    '1. Apply copper-based organic fungicides (Bordeaux mixture 1%) at first sign of symptoms.\n2. In severe cases, spray systemic fungicides like Mancozeb (2g/L) or Chlorothalonil every 7-10 days.\n3. Avoid overhead sprinkler irrigation.\n4. Sanitize all pruning shears and farming tools after treating affected plants.'
),
(
    'Tomato',
    'Tomato Late Blight',
    'Water-soaked, pale greenish-black irregular lesions appear on leaves, rapidly expanding. White fuzzy fungal growth appears on leaf undersides in high humidity. Fruit develops firm, brown, greasy lesions. Stems show dark greasy blotches.',
    '1. Plant certified disease-free seeds and certified resistant cultivars.\n2. Avoid overhead irrigation and late evening watering.\n3. Space plants generously to promote rapid drying of foliage.\n4. Eliminate volunteer tomato and potato plants nearby which act as reservoirs.',
    '1. Immediately prune and burn heavily affected foliage to contain spore dispersion.\n2. Apply preventative contact fungicides containing Copper Hydroxide or Mancozeb.\n3. In epidemic conditions, apply systemic products like Metalaxyl-M + Mancozeb.\n4. Harvest unaffected green fruits immediately if infection is widespread.'
),
(
    'Tomato',
    'Tomato Bacterial Spot',
    'Small, circular, dark brown to black water-soaked spots (1-3mm) with yellow halos on leaves. Lesions may coalesce, causing severe foliage drop and sunscald on fruits. Fruits develop raised, scab-like rough black specks.',
    '1. Use certified hot-water treated or pathogen-free certified seeds.\n2. Rotate away from peppers and tomatoes for at least two consecutive seasons.\n3. Avoid working in the field when foliage is wet from dew or rain.\n4. Disinfect greenhouse benches, stakes, and pruning tools regularly.',
    '1. Spray preventative Copper Hydroxide mixed with Mancozeb to control bacterial populations.\n2. Apply plant growth-promoting rhizobacteria or biological bio-pesticides like Bacillus subtilis.\n3. Remove and safely dispose of infected crop residues after harvest.'
),
(
    'Tomato',
    'Tomato Healthy',
    'Vibrant uniform green foliage with no visible necrotic lesions, discoloration, or leaf curling. Stems are sturdy, flowers develop normally, and fruit shows smooth, unblemished surface development.',
    '1. Maintain balanced N-P-K fertilization (avoid excessive nitrogen).\n2. Adhere to consistent soil moisture levels to avoid blossom end rot.\n3. Stake or cage plants to maintain upright growth and airflow.\n4. Monitor weekly for early insect or pathogen activity.',
    'Continue standard agronomic practices: adequate watering, balanced compost application, regular weeding, and periodic beneficial neem oil sprays.'
),
(
    'Potato',
    'Potato Early Blight',
    'Dark brown spots with characteristic concentric rings develop on mature lower foliage. Affected areas turn dry and papery. Tubers may develop dark, shallow, circular dry rot lesions.',
    '1. Use certified disease-free seed tubers.\n2. Implement a 3 to 4 year rotation with non-host crops like legumes or cereals.\n3. Maintain optimal plant nutrition, particularly nitrogen and potassium levels.\n4. Destroy all volunteer potato plants around the fields.',
    '1. Spray protective fungicides such as Mancozeb 75 WP (2.5 g/L) or Chlorothalonil at canopy closure.\n2. Follow up with Azoxystrobin if early lesions appear.\n3. Ensure vine desiccation 10-14 days before harvest to allow skins to mature.'
),
(
    'Potato',
    'Potato Late Blight',
    'Water-soaked lesions on leaf tips and margins that turn brown/purplish-black rapidly. White mildew mold appears on the underside in cool, damp weather. Tubers show reddish-brown dry granular rot extending into the flesh.',
    '1. Plant only certified disease-free seed potatoes.\n2. Hill up potatoes thoroughly to create a deep soil barrier protecting tubers from washing spores.\n3. Destroy cull piles and volunteer potatoes in early spring.\n4. Monitor weather conditions (blight warnings during prolonged rainy cool periods).',
    '1. Spray systemic fungicides (Cymoxanil + Mancozeb or Dimethomorph) promptly at first blight alert.\n2. Cut and destroy infected foliage (haulm destruction) before harvesting to avoid tuber contamination.\n3. Store harvested tubers in well-ventilated, cool, dry conditions.'
),
(
    'Potato',
    'Potato Healthy',
    'Lush, full green canopy with uniform leaf expansion. No spotting, curling, or chlorosis. Healthy root and stolon network supporting firm developing tubers.',
    '1. Maintain regular soil moisture without waterlogging.\n2. Apply balanced organic manure and micronutrients.\n3. Perform regular scouting for Colorado potato beetles and aphid vectors.',
    'Maintain optimal irrigation scheduling, weed management, and timely hilling up around the base of the stems.'
),
(
    'Pepper Bell',
    'Pepper Bell Bacterial Spot',
    'Small, yellow-green spots on leaves that turn dark brown with greasy, water-soaked margins. Leaves turn yellow and drop prematurely, causing sunscald on exposed fruit. Fruits exhibit raised, rough, wart-like spots.',
    '1. Purchase certified disease-free seeds and transplants.\n2. Rotate with corn, beans, or brassicas for a minimum of 2 years.\n3. Avoid overhead sprinkling; use drip or furrow irrigation.\n4. Disinfect farm tools and washing crates between uses.',
    '1. Apply fixed copper sprays combined with Mancozeb at 7 to 10 day intervals during wet periods.\n2. Remove heavily infected plants immediately to prevent neighborhood spread.\n3. Deep-till plant residues into soil directly after final harvest.'
),
(
    'Pepper Bell',
    'Pepper Bell Healthy',
    'Glossy dark green leaves, vigorous branching, abundant flowering, and firm, thick-walled peppers without blemishes or surface sunken spots.',
    '1. Ensure well-drained, sandy loam soil with pH 6.0 to 6.8.\n2. Provide consistent moisture during blossoming and fruit set.\n3. Apply calcium supplements to guard against blossom end rot.',
    'Maintain normal fertilization schedule, organic mulch layer for moisture conservation, and routine pest scouting.'
),
(
    'Corn (Maize)',
    'Corn Common Rust',
    'Golden-brown to cinnamon-brown powdery pustules (uredinia) on both upper and lower leaf surfaces. Pustules rupture the epidermis, releasing powdery spores. In severe cases, leaves turn yellow and die prematurely.',
    '1. Plant rust-resistant or tolerant corn hybrids.\n2. Practice early planting to escape late-season heavy spore flights.\n3. Ensure balanced soil potassium to boost natural plant immunity.',
    '1. Foliar fungicides (such as Pyraclostrobin or Tebuconazole) are recommended if rust appears before tasseling on susceptible varieties.\n2. Deep plow fields after harvest to bury residue and reduce overwintering spore reservoirs.'
),
(
    'Rice',
    'Rice Healthy',
    'Uniform deep-green, upright narrow leaf blades free of diamond lesions, brown spots, or marginal chlorotic streaks. Vigorous tillering and clean panicle emergence.',
    '1. Use certified high-yielding disease-resistant rice varieties.\n2. Maintain balanced nitrogen, phosphorus, and potassium nutrition; avoid excess nitrogen.\n3. Maintain proper water management and recommended hill spacing for airflow.',
    'Continue regular field scouting, balanced fertilizer split applications, and timely weed management.'
),
(
    'Rice',
    'Rice Leaf Blast',
    'Spindle- or diamond-shaped lesions on leaves with grayish-white centers and dark brown to reddish-brown margins. Lesions may coalesce, causing leaf drying and severe stunting in nurseries and main fields.',
    '1. Grow blast-resistant paddy cultivars and treat seeds before sowing.\n2. Avoid excessive nitrogen fertilization and maintain continuous shallow flooding.\n3. Remove weed hosts around bunds and destroy infected crop stubble.',
    '1. Spray Tricyclazole 75 WP (0.6 g/L) or Isoprothiolane 40 EC (1.5 mL/L) at initial lesion appearance.\n2. Repeat application at 10-14 day intervals during humid cloudy weather.\n3. Apply biological control agents such as Pseudomonas fluorescens as foliar sprays.'
),
(
    'Rice',
    'Rice Brown Spot',
    'Circular to oval dark brown spots with distinct yellow chlorotic halos scattered across leaf blades. Severe infections cause leaf senescence, reduced grain filling, and discolored kernels.',
    '1. Treat seeds with Carbendazim or Pseudomonas fluorescens prior to nursery sowing.\n2. Correct soil potassium, silicon, and zinc deficiencies.\n3. Use clean, certified seed and manage irrigation evenly to avoid drought stress.',
    '1. Spray Mancozeb 75 WP (2.5 g/L) or Propiconazole 25 EC (1 mL/L) at early tillering and boot stages.\n2. Supplement foliage with potassium-rich nutrients if soil is deficient.'
),
(
    'Rice',
    'Rice Bacterial Leaf Blight',
    'Water-soaked yellowish to straw-colored wavy stripes starting at leaf tips and margins, progressing downward. Milky bacterial ooze may appear on young lesions in humid mornings before drying into white crusts.',
    '1. Plant resistant rice varieties and avoid clipping seedling tips during transplanting.\n2. Drain excess standing water during severe outbreaks and avoid excessive nitrogen.\n3. Keep irrigation channels and bunds free of collateral weed hosts.',
    '1. Spray Copper Hydroxide or Streptocycline + Copper Oxychloride as advised by local agronomists.\n2. Apply fresh cow dung extract (2%) or Pseudomonas fluorescens bio-sprays as preventative biocontrol.'
),
(
    'Arecanut',
    'Arecanut Healthy',
    'Lush green, arched pinnate fronds with firm, unblemished leaflets, strong crown growth, and healthy green nuts in well-formed bunches.',
    '1. Maintain good drainage in arecanut gardens to avoid root waterlogging.\n2. Apply recommended annual organic compost, neem cake, and balanced NPK + micronutrients.\n3. Practice intercropping sanitation and regular crown cleaning before monsoon.',
    'Continue routine mulching, drip irrigation during summer, and prophylactic pre-monsoon Bordeaux mixture spraying.'
),
(
    'Arecanut',
    'Arecanut Yellow Leaf Disease',
    'Progressive yellowing beginning at the tips of inner and lower whorl leaflets, spreading inward along the lamina while midribs often remain green initially. Advanced stages show necrosis of leaflet tips, reduced crown size, and kernel blackening.',
    '1. Ensure proper drainage and avoid water stagnation in low-lying gardens.\n2. Remove severely debilitated, unproductive palms to limit phytoplasma vector spread.\n3. Control sucking insect vectors (plant hoppers) and apply enriched organic manure with Trichoderma.',
    '1. Apply balanced NPK along with magnesium sulfate, zinc, and boron micronutrients to sustain palm vigor.\n2. Incorporate neem cake (2 kg/palm) and beneficial bio-consortia around the root zone.\n3. Maintain strict phytosanitation and avoid planting suckers from affected gardens.'
),
(
    'Arecanut',
    'Arecanut Leaf Spot',
    'Small, irregular reddish-brown to dark brown spots with yellow halos on leaflets that enlarge and coalesce into dry necrotic blight patches, weakening young seedlings and adult palms.',
    '1. Provide adequate shade for young seedlings in nurseries and avoid overhead watering late in the day.\n2. Prune and destroy severely infected older fronds.\n3. Maintain balanced potassium and organic matter in the basin.',
    '1. Spray Bordeaux mixture (1%) or Mancozeb (2.5 g/L) covering both leaf surfaces.\n2. In severe nursery infections, alternate with Copper Oxychloride (2.5 g/L) at 15-day intervals.'
),
(
    'Arecanut',
    'Arecanut Mahali (Koleroga)',
    'Dark green water-soaked lesions on tender nuts and frond bases during heavy monsoon rains, rapidly turning dark brown/black with white felt-like fungal mycelial growth and heavy premature nut drop.',
    '1. Clean palm crowns and remove dried spathes and fallen infected nuts before monsoon onset.\n2. Cover developing bunches with polythene covers where feasible in high-rainfall zones.\n3. Improve garden ventilation and drainage.',
    '1. Give prophylactic spraying of 1% Bordeaux mixture on bunches just before the onset of South-West monsoon.\n2. Repeat spray after 40-45 days during breaks in heavy rain, adding a suitable sticker/adjuvant.\n3. Collect and burn all dropped infected nuts to prevent inoculum buildup.'
),
(
    'Coffee',
    'Coffee Healthy',
    'Glossy dark green opposite leaves with smooth margins, sturdy plagiotropic branches, and healthy cherry development without chlorosis or pustules.',
    '1. Maintain optimal regulated overhead shade (30-40%) in coffee estates.\n2. Prune dead wood and suckers periodically for light penetration and airflow.\n3. Apply balanced nutrition and mulching to preserve soil moisture.',
    'Follow scheduled pruning, shade regulation, and routine pre- and post-monsoon monitoring.'
),
(
    'Coffee',
    'Coffee Leaf Rust',
    'Pale yellow translucent spots on the upper leaf surface corresponding to powdery orange-yellow to rust-colored spore masses (uredinia) on the underside. Heavy infection causes severe defoliation and dieback.',
    '1. Cultivate rust-tolerant Arabica selections or Robusta varieties where suitable.\n2. Maintain balanced shade and timely pruning to avoid overly humid microclimates.\n3. Ensure adequate potassium and boron fertilization to strengthen foliage.',
    '1. Apply 0.5% Bordeaux mixture pre-monsoon and post-monsoon.\n2. Under high disease pressure, spray systemic fungicides such as Hexaconazole or Epoxiconazole as recommended by coffee boards.'
),
(
    'Coffee',
    'Coffee Brown Eye Spot',
    'Circular brown spots with a distinct light gray to whitish necrotic center surrounded by a dark brown ring and bright yellow halo (eye-spot appearance), common in nurseries and unshaded plants.',
    '1. Maintain proper overhead shade (50% in nurseries) and avoid water stress.\n2. Provide balanced nitrogen and potassium nutrition.\n3. Space nursery polybags adequately for air circulation.',
    '1. Spray Carbendazim (1 g/L) or Mancozeb (2.5 g/L) or 1% Bordeaux mixture at 15-20 day intervals.\n2. Remove and destroy heavily blighted nursery leaves.'
),
(
    'Black Pepper',
    'Black Pepper Healthy',
    'Heart-shaped glossy dark green leaves climbing vigorously along standards, with uniform spike set and healthy green runner shoots.',
    '1. Plant disease-free rooted cuttings raised in solarized or Trichoderma-enriched potting media.\n2. Provide proper drainage channels between pepper standards during monsoon.\n3. Lop shade tree branches before monsoon to allow filtered sunlight.',
    'Maintain organic mulch around vine basins, regular Trichoderma application, and prophylactic pre-monsoon copper sprays.'
),
(
    'Black Pepper',
    'Black Pepper Quick Wilt (Foot Rot)',
    'Dark brown to black water-soaked lesions with characteristic fimbriate (feathery) margins on lower leaves, progressing rapidly to yellowing, defoliation, and collar/root rot causing sudden vine collapse.',
    '1. Ensure strict field drainage to prevent waterlogging around vine collars.\n2. Tie runner shoots up onto standards before monsoon so foliage does not touch soil.\n3. Apply Trichoderma harzianum enriched neem cake around vine basins before rains.',
    '1. Drench vine basins and spray foliage with 1% Bordeaux mixture or Potassium Phosphonate (0.3%) at monsoon onset and mid-monsoon.\n2. Paste stem collars with Bordeaux paste up to 50 cm height.\n3. Isolate and drench neighboring vines immediately if a vine shows wilt symptoms.'
),
(
    'Black Pepper',
    'Black Pepper Anthracnose (Pollu)',
    'Dark brown to black sunken necrotic lesions with concentric rings and yellow halos on leaves, plus blackened necrotic spikes and hollow (pollu) berries.',
    '1. Regulate overhead shade before monsoon to prevent excessive canopy wetness.\n2. Prune and burn infected spikes and dead vines after harvest.\n3. Avoid mechanical damage to vines during weeding.',
    '1. Spray 1% Bordeaux mixture or Carbendazim + Mancozeb (2 g/L) during spike emergence and berry development.\n2. Ensure thorough coverage of foliage and fruiting spikes.'
);
