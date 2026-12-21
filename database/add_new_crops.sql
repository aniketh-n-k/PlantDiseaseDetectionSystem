-- ====================================================================
-- Migration Script: Add Rice, Arecanut, Coffee & Black Pepper Diseases
-- Safe for existing databases (does NOT drop tables or existing scans)
-- Usage: mysql -u root -p < database/add_new_crops.sql
-- ====================================================================

USE plant_disease_db;

INSERT IGNORE INTO disease_info (crop_name, disease_name, symptoms, prevention, management) VALUES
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
