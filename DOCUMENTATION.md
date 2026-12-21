# PROJECT DOCUMENTATION
## AI-Based Plant Disease Detection and Advisory System

---

### 1. Abstract
Agriculture is the foundation of the global food supply and rural economic sustenance. However, foliar crop diseases caused by fungal, bacterial, and viral pathogens result in global crop yield reductions exceeding 20–40% annually. Traditional disease identification relies on manual visual scouting by agricultural extension officers or laboratory biological testing, both of which are labor-intensive, geographically constrained, and often delayed until irreversible crop damage has transpired. 

This project develops an **AI-Based Plant Disease Detection and Advisory System**, a web-based decision support portal that allows farmers to upload photographs of symptomatic plant leaves and receive instantaneous disease diagnosis with high statistical confidence. Powered by a Deep Learning Convolutional Neural Network (CNN) and implemented using Java 17, Jakarta Servlets 6.0, Apache Tomcat 10.1, and MySQL 8.0 following the Model-View-Controller (MVC) and Data Access Object (DAO) software engineering patterns, the system matches predicted pathologies against a curated agronomic knowledge base. Farmers receive immediate symptoms validation, cultural and biological prevention protocols, and certified chemical/organic management measures to safeguard crop health.

---

### 2. Problem Statement
Farmers in developing and rural agricultural belts face critical bottlenecks in combating foliar crop diseases:
1. **Scarcity of Agronomists:** The ratio of certified agricultural extension experts to rural farmers is severely imbalanced, leaving farmers without timely advice during pest outbreaks.
2. **Misdiagnosis and Chemical Misuse:** Visual symptoms of distinct diseases (such as early blight versus late blight or bacterial leaf spots) often appear deceptively similar to untrained eyes. Inaccurate diagnosis causes inappropriate chemical pesticide application, leading to pesticide resistance, soil toxicity, financial loss, and crop mortality.
3. **Absence of Historical Record Keeping:** Smallholder farmers lack centralized records of recurring disease outbreaks across seasons, impeding predictive crop rotation planning.

---

### 3. Existing System
In existing agricultural setups:
- Farmers physically bring leaf specimens to regional research stations or state agricultural universities.
- Diagnosis is performed through manual reference books or subjective human ocular inspection.
- When digital portals exist, they often consist of static non-interactive PDF manuals or over-complicated systems requiring high-bandwidth connections and complex setups.
- **Drawbacks:** Slow turnaround times (3–7 days), high transportation costs, subjective human misdiagnosis, lack of personalized follow-up, and zero integration with automated image intelligence.

---

### 4. Proposed System
The proposed system implements an accessible, responsive, and beginner-friendly web application:
- **Instant Image Upload:** Farmers capture a leaf image via mobile or desktop camera and upload it through a lightweight web interface.
- **Deep Learning Vision:** A Convolutional Neural Network (CNN) extracts spatial hierarchical features from leaf textures, lesions, margins, and chlorosis distributions to classify the disease.
- **Automated Advisory Generation:** The system fetches verified agronomic management strategies (symptoms, cultural prevention, chemical control) from a relational MySQL database.
- **Longitudinal Record Tracking:** Maintains personal inspection logs with date stamps, confidence ratings, and sample thumbnails.
- **Administrative Oversight:** Enables agricultural scientists to enrich the disease advisory library and monitor regional infection trends.

---

### 5. Objectives
1. Design an intuitive, responsive web application using Java Servlets, JSP, and Vanilla CSS without unnecessary third-party dependencies.
2. Implement a Convolutional Neural Network (CNN) trained on benchmark leaf disease datasets (PlantVillage) to accurately diagnose pathologies across multiple staple crops (Tomato, Potato, Pepper Bell, Corn).
3. Architect a loosely coupled, high-performance integration between the Java Jakarta EE backend and the Python AI prediction engine via standard REST/JSON protocols.
4. Provide structured, practical advisory reports detailing disease symptoms, prevention mechanisms, and curative measures.
5. Guarantee strict data integrity and security through PreparedStatement queries, SHA-256 password hashing, and multipart file validation.

---

### 6. Scope
- **Target Audience:** Smallholder farmers, commercial agricultural managers, greenhouse operators, agricultural students, and government extension workers.
- **Supported Crops:** Tomato, Potato, Pepper Bell, and Corn (expandable to additional cultivars).
- **Core Pathologies:** Early Blight, Late Blight, Bacterial Spot, Common Rust, and Healthy baseline foliage.
- **Operational Boundaries:** Focuses on foliar (leaf) symptoms. Requires standard internet or local intranet connectivity between browser and application server.

---

### 7. Functional Requirements
1. **User Authentication & Profiles:** Secure registration, login, session persistence, role-based access control (Farmer vs. Administrator).
2. **Leaf Image Ingestion:** Multipart file upload, client-side format and file-size validation (JPG, PNG, WEBP; max 10MB).
3. **AI Disease Inference:** Real-time dispatch of leaf images to the Python CNN service and parsing of JSON confidence outputs.
4. **Agronomic Advisory Delivery:** Automatic retrieval of verified symptom profiles, preventive cultural practices, and curative fungicides/bactericides.
5. **Detection History Archive:** Storage of historical diagnosis results, image paths, and timestamps with user-specific query filters.
6. **Disease Encyclopedia:** Searchable repository of plant pathologies accessible to farmers for educational reference.
7. **Administrator Control Panel:** Full CRUD capabilities for disease records, user directory auditing, and global scan oversight.

---

### 8. Non-Functional Requirements
- **Performance:** End-to-end diagnosis latency under 2.5 seconds under standard server conditions.
- **Accuracy:** CNN prediction confidence exceeding 85% on standard clear foliar images.
- **Usability:** Clean, high-contrast, agricultural-themed user interface operable on mobile devices and desktops.
- **Security:** Complete elimination of SQL Injection via parameterized `PreparedStatement`, protection against cross-site request forgery, secure SHA-256 password hashing, and server-side file sanitation.
- **Maintainability:** Strict adherence to MVC design and DAO separation of concerns.

---

### 9. Hardware Requirements
- **Server / Development Host:**
  - Processor: Intel Core i3/i5/i7 (2.0 GHz or higher) or AMD Ryzen equivalent.
  - Memory (RAM): Minimum 4 GB (8 GB recommended for concurrent model execution).
  - Storage: 20 GB available SSD/HDD storage.
- **Client (Farmer Device):**
  - Any smartphone, tablet, laptop, or desktop with a standard camera and modern web browser (Chrome, Firefox, Edge, Safari).

---

### 10. Software Requirements
- **Operating System:** Windows 10/11, Linux (Ubuntu/Debian), or macOS.
- **JDK:** Java Development Kit (JDK) 17 LTS or 21 LTS.
- **Web Application Server:** Apache Tomcat 10.1.x (Jakarta Servlet 6.0 compatible).
- **Database Server:** MySQL Server 8.0+.
- **Python Environment:** Python 3.10+ (Flask, Pillow, NumPy, TensorFlow/Keras).
- **Build Tool:** Apache Maven 3.8+ (or standalone javac compile script).

---

### 11. System Architecture

```mermaid
graph TD
    Client[Web Browser - Farmer / Admin] -->|HTTP / JSP / HTML5| Tomcat[Apache Tomcat 10.1 Web Server]
    
    subgraph Java MVC Web Application
        Tomcat --> Controller[Jakarta Servlets - Controller]
        Controller --> DAO[DAO Layer - UserDAO, DiseaseDAO, DetectionDAO]
        Controller --> ClientPy[PythonClient - REST Invoker]
        DAO --> MySQL[(MySQL 8.0 - plant_disease_db)]
    end

    subgraph Python AI Microservice
        ClientPy -->|HTTP POST Multipart| FlaskAPI[Flask REST API - Port 5000]
        FlaskAPI --> Preproc[Image Preprocessing & Normalization]
        Preproc --> CNN[Convolutional Neural Network Engine]
        CNN --> Softmax[Softmax Prediction Head]
        Softmax -->|JSON: Crop, Disease, Confidence| FlaskAPI
    end
```

---

### 12. Data Flow Diagrams (DFD)

#### Level 0 DFD (Context Diagram)
```mermaid
graph LR
    Farmer([Farmer / User]) -->|Upload Leaf Photo| System[AI Plant Disease System]
    System -->|Diagnosis & Advisory Report| Farmer
    Admin([System Admin]) -->|Manage Disease Data & Inspect Users| System
    System -->|System Logs & Summaries| Admin
```

#### Level 1 DFD
```mermaid
graph TD
    User([User]) -->|Register / Login Credentials| P1[1.0 Authentication Process]
    P1 --> D1[(Users Table)]
    
    User -->|Submit Leaf Image| P2[2.0 Image Upload & Validation]
    P2 -->|Stream Image File| P3[3.0 AI Prediction Dispatcher]
    P3 --> PyService[Python CNN Service]
    PyService -->|Crop, Disease, Confidence| P3
    
    P3 --> P4[4.0 Advisory Retrieval & Log Process]
    P4 --> D2[(Disease Info Table)]
    P4 --> D3[(Detection History Table)]
    P4 -->|Render Result & Advice| User
```

---

### 13. Use Case Diagram
```mermaid
graph LR
    Farmer([Farmer])
    Admin([Administrator])

    Farmer --> UC1(Register Account)
    Farmer --> UC2(Login / Logout)
    Farmer --> UC3(Upload Leaf Photo)
    Farmer --> UC4(View Diagnosis & Advisory)
    Farmer --> UC5(View Personal Scan History)
    Farmer --> UC6(Browse Disease Library)

    Admin --> UC2
    Admin --> UC7(Manage Disease Records - CRUD)
    Admin --> UC8(Audit Registered Users)
    Admin --> UC9(Inspect Global Scan Logs)
```

---

### 14. Entity-Relationship (ER) Diagram
```mermaid
erDiagram
    USERS ||--o{ DETECTION_HISTORY : performs
    USERS {
        int user_id PK
        string name
        string email UK
        string password
        string phone
        string address
        string role
        timestamp created_at
    }

    DISEASE_INFO {
        int disease_id PK
        string crop_name
        string disease_name
        text symptoms
        text prevention
        text management
        timestamp created_at
    }

    DETECTION_HISTORY {
        int detection_id PK
        int user_id FK
        string crop_name
        string disease_name
        double confidence
        string image_path
        timestamp detected_at
    }
```

---

### 15. Database Design
The application utilizes three normalized relational tables in `plant_disease_db`:

1. **`users` Table:** Stores farmer and administrator credentials and demographics.
2. **`disease_info` Table:** Stores the authoritative agronomic knowledge base. Unique constraint on `(crop_name, disease_name)`.
3. **`detection_history` Table:** Maintains foliar inspection logs with foreign key constraint referencing `users(user_id)` with `ON DELETE CASCADE`.

---

### 16. Module Description

| Module | Primary Responsibilities | Key Classes / Files |
| :--- | :--- | :--- |
| **Authentication Module** | Handles user registration, SHA-256 password hashing, credential validation, and session lifecycle. | `RegisterServlet.java`, `LoginServlet.java`, `LogoutServlet.java`, `PasswordUtil.java` |
| **Detection Module** | Handles multipart image upload, validates MIME/extension, executes Python REST query, compiles diagnosis. | `DetectDiseaseServlet.java`, `PythonClient.java`, `upload.jsp`, `result.jsp` |
| **Advisory & History Module** | Renders personal scan history, formats confidence metrics, and delivers symptom/treatment advice. | `HistoryServlet.java`, `DiseaseInfoServlet.java`, `history.jsp`, `disease-info.jsp` |
| **Administration Module** | Provides administrative oversight, user management, and full CRUD operations on disease data. | `AdminServlet.java`, `AdminDiseaseServlet.java`, `admin-dashboard.jsp` |
| **AI Inference Module** | Preprocesses raw image bytes, runs CNN forward pass, and returns predicted crop, pathology, and confidence. | `ai_module/app.py`, `ai_module/train_model.py`, `ai_module/classes.json` |

---

### 17. AI/ML Methodology
1. **Data Acquisition:** Foliar imagery from open agricultural repositories (PlantVillage dataset) covering healthy and symptomatic leaves.
2. **Preprocessing:** Image normalization to $[0, 1]$ floating-point values and spatial uniform resizing to $128 \times 128$ pixels.
3. **Data Augmentation:** Random rotations, horizontal flips, zooming, and shear transformations to prevent overfitting.
4. **Model Architecture:** Multi-stage Convolutional Neural Network with 4 convolutional blocks followed by fully-connected dense classification layers.
5. **Inference Pipeline:** Image upload &rarr; Tensor conversion &rarr; Forward propagation &rarr; Softmax probability distribution &rarr; Argmax label mapping.

---

### 18. CNN Architecture Explanation

```
Input Image (128x128x3)
        │
        ▼
[Conv2D (32 filters, 3x3, ReLU)] ──► [BatchNormalization] ──► [MaxPooling2D (2x2)]
        │
        ▼
[Conv2D (64 filters, 3x3, ReLU)] ──► [BatchNormalization] ──► [MaxPooling2D (2x2)]
        │
        ▼
[Conv2D (128 filters, 3x3, ReLU)] ──► [BatchNormalization] ──► [MaxPooling2D (2x2)]
        │
        ▼
[Conv2D (128 filters, 3x3, ReLU)] ──► [BatchNormalization] ──► [MaxPooling2D (2x2)]
        │
        ▼
[Flatten Layer] ──► [Dense (256 units, ReLU)] ──► [Dropout (0.5)]
        │
        ▼
[Dense Output Layer (10 classes, Softmax)]
```

- **Convolutional Layers (`Conv2D`):** Apply learnable filter kernels across spatial dimensions to detect low-level edges, textures, and high-level disease lesions.
- **Activation Function (`ReLU`):** Implements $f(x) = \max(0, x)$, introducing non-linearity to learn complex visual relationships.
- **Pooling Layers (`MaxPooling2D`):** Downsample feature maps by selecting maximum regional activations, ensuring spatial invariance and reducing computational parameters.
- **Batch Normalization:** Stabilizes gradient propagation and accelerates training convergence.
- **Dropout Layer:** Randomly deactivates 50% of hidden neurons during training to prevent co-adaptation and overfitting.
- **Softmax Layer:** Converts raw output logits into a normalized probability distribution summing to 1.0.

---

### 19. Testing Strategy
- **Unit Testing:** Individual validation of DAO query executions, SHA-256 hash generation, and image resizing routines.
- **Integration Testing:** Verification of HTTP multipart transfer from Java `DetectDiseaseServlet` to Python Flask `/predict` endpoint and JSON parsing fidelity.
- **Validation Testing:** Client-side and server-side checks for file sizes, unauthorized extensions, invalid credentials, and boundary conditions.
- **User Acceptance Testing (UAT):** Testing representative workflows for farmers and administrators to guarantee usability.

---

### 20. Test Cases

| Test Case ID | Test Scenario | Input Data | Expected Result | Status |
| :--- | :--- | :--- | :--- | :---: |
| **TC-01** | User Registration | Valid name, unique email, 6+ char password | Account created in MySQL; redirect to login with success alert | **PASS** |
| **TC-02** | Duplicate Registration | Existing registered email | Registration blocked; "Account already exists" error displayed | **PASS** |
| **TC-03** | Valid User Login | Correct email and password | Session initialized; user redirected to dashboard | **PASS** |
| **TC-04** | Invalid User Login | Incorrect password | Login rejected; "Invalid email or password" error displayed | **PASS** |
| **TC-05** | Leaf Image Upload | Valid JPG leaf photo (1.2 MB) | Image accepted, saved to `uploads/`, sent to AI service | **PASS** |
| **TC-06** | Invalid File Format | PDF document or TXT file | Upload rejected; "Unsupported image format" alert displayed | **PASS** |
| **TC-07** | AI Prediction & Result | Leaf photo with Early Blight | Disease identified with >85% confidence; symptoms & advice shown | **PASS** |
| **TC-08** | Detection History | Completed scans by user | Record listed in history table with thumbnail and timestamp | **PASS** |
| **TC-09** | Admin Disease CRUD | Add new disease entry | Entry persisted to MySQL; visible in encyclopedia and dashboard | **PASS** |
| **TC-10** | Python Service Outage | Python server offline | Graceful error: "AI service unreachable" with restart guide | **PASS** |

---

### 21. Expected Results
- Farmers can upload a leaf photograph and receive accurate diagnostic results within seconds.
- Confidence levels provide transparent clarity on diagnostic certainty.
- The advisory section furnishes practical, immediate agronomic steps to halt pathogen spread.
- Historical logs empower farmers to identify recurring seasonal infections.

---

### 22. Future Enhancements
1. **Multilingual Regional Language Support:** Localization into regional dialects (e.g., Hindi, Kannada, Tamil, Spanish) for non-English-literate farmers.
2. **Mobile Native App & Offline Edge AI:** Deployment of quantized TFLite models directly onto Android smartphones for zero-connectivity field operations.
3. **Automated Pesticide Dosage Calculators:** Dynamic calculation of fungicide chemical quantities based on acreage input by the farmer.
4. **Weather Integration:** Integrating meteorological forecasts to provide proactive disease risk alerts before humid blight-conducive weather conditions.

---

### 23. Conclusion
The **AI-Based Plant Disease Detection and Advisory System** successfully bridges the gap between state-of-the-art deep learning research and practical agricultural fieldwork. By employing clean Jakarta EE MVC architecture, direct JDBC database connectivity, and a lightweight Python neural network service, the project delivers an accessible, robust, and cost-effective digital agronomy portal. The system empowers smallholder farmers with rapid, reliable diagnostic capabilities, curtailing chemical misuse and promoting sustainable agricultural food security.
