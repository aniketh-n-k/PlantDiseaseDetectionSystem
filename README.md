# AI-Based Plant Disease Detection and Advisory System
**Final Year / College Degree Capstone Project**  
*Technology Stack: Java 17 | Apache Tomcat 10.1 | Jakarta Servlet 6.0 | MySQL 8.0 | Python 3 | CNN Deep Learning*

---

## 📌 Project Overview
The **AI-Based Plant Disease Detection and Advisory System** is a web-based agricultural intelligence portal designed to help farmers, horticulturists, and agronomists identify plant foliar pathologies from leaf photographs.

Using a Convolutional Neural Network (CNN) integrated with a Java Jakarta EE MVC web backend and MySQL database, the system classifies diseases with real-time confidence scores and provides actionable agronomic guidance—including symptoms, cultural prevention techniques, and certified chemical/biological management practices.

---

## 🏗️ System Architecture & Technology Stack

```
                   +----------------------------------+
                   |           Web Browser            |
                   | (HTML5 / Vanilla CSS / JS / JSP) |
                   +-----------------+----------------+
                                     |  HTTP (Port 8080)
                                     v
                   +----------------------------------+
                   |       Apache Tomcat 10.1         |
                   |      (Jakarta Servlet 6.0)       |
                   |  com.plantdisease.controller.*   |
                   +--------+----------------+--------+
                            |                |
             DAO Pattern    |                | HTTP POST Multipart
             (JDBC Prepared)|                | JSON Response (Port 5000)
                            v                v
            +-------------------+   +--------------------+
            |   MySQL Database  |   | Python Prediction  |
            | (plant_disease_db)|   |   Microservice     |
            |                   |   |    (Flask + CNN)   |
            +-------------------+   +--------------------+
```

### Stack Breakdown
- **Frontend:** Responsive HTML5, Vanilla CSS3 (Agricultural Theme), JavaScript (Fetch, Drag & Drop, Live Image Preview).
- **Backend:** Java 17, Jakarta Servlets 6.0 (`jakarta.servlet.*`), JSP (JavaServer Pages), JDBC.
- **Architecture Pattern:** Model-View-Controller (MVC) + Data Access Object (DAO) Pattern.
- **Database:** MySQL 8.0+ (`plant_disease_db`).
- **AI/ML Engine:** Python 3.10+, TensorFlow/Keras, NumPy, Pillow, Flask REST API.

---

## 🗄️ Database Setup (MySQL)

1. Open your MySQL client (MySQL Workbench, Command Line, or phpMyAdmin).
2. Execute the provided script at `database/schema.sql`:
   ```bash
   mysql -u root -p < database/schema.sql
   ```
3. The script creates:
   - Database: `plant_disease_db`
   - Tables: `users`, `disease_info`, `detection_history`
   - Default Administrator account: `admin@agriai.com` / `admin123`
   - Default Farmer account: `farmer@agriai.com` / `farmer123`
   - Seed advisory records for 24 major crop diseases (Tomato, Potato, Pepper Bell, Corn, Rice, Arecanut, Coffee, Black Pepper).

> **Database Configuration:**  
> If your MySQL root password is not `root`, update credentials in [DBConnection.java](file:///C:/Users/ANIKETH%20GOWDA/.gemini/antigravity-ide/scratch/PlantDiseaseDetectionSystem/src/main/java/com/plantdisease/util/DBConnection.java) or supply JVM system properties:
> `-Ddb.user=root -Ddb.pass=yourpassword`

---

## 🐍 Python AI Prediction Microservice Setup

1. Open a command terminal in the project directory:
   ```bash
   cd ai_module
   ```
2. Install Python dependencies:
   ```bash
   pip install -r requirements.txt
   ```
3. Start the prediction server:
   ```bash
   python app.py
   ```
   *(Or double-click `run_python.bat`)*
4. Verify server health:
   - Open browser or terminal: `http://127.0.0.1:5000/health`
   - Should return: `{"status": "healthy", "supported_classes": 24}`

---

## ☕ Web Application Deployment (Apache Tomcat 10.1)

### Option A: Using Apache Maven (Recommended)
1. In the project root directory, run:
   ```bash
   mvn clean package
   ```
2. Maven generates the WAR file: `target/PlantDiseaseDetectionSystem.war`.
3. Copy `PlantDiseaseDetectionSystem.war` into Tomcat's `webapps/` folder:
   ```bash
   copy target\PlantDiseaseDetectionSystem.war C:\apache-tomcat-10.1.x\webapps\
   ```
4. Start Tomcat (`bin\startup.bat`).
5. Access the application in your browser:
   ```
   http://localhost:8080/PlantDiseaseDetectionSystem/
   ```

### Option B: Using Eclipse / IntelliJ IDEA / NetBeans
1. Open IDE and choose **Import Existing Maven Project**.
2. Select the directory: `C:\Users\ANIKETH GOWDA\.gemini\antigravity-ide\scratch\PlantDiseaseDetectionSystem`.
3. Configure **Apache Tomcat 10.1** as the server runtime.
4. Add MySQL Connector JAR to the project deployment assembly if needed.
5. Click **Run on Server**.

---

## 🔑 Default Evaluation Accounts

| Role | Email | Password | Access Capabilities |
| :--- | :--- | :--- | :--- |
| **System Admin** | `admin@agriai.com` | `admin123` | Full CRUD on Disease Knowledge Base, User Registry, Global Foliar Logs |
| **Farmer (User)** | `farmer@agriai.com` | `farmer123` | Leaf Scan & AI Diagnosis, Personal History, Advisory Encyclopedia |

---

## 📸 Sample Images for Testing
Pre-generated synthetic and realistic leaf samples are available in `ai_module/sample_images/`:
- `tomato_healthy.jpg` &rarr; Tomato Healthy
- `tomato_early_blight.jpg` &rarr; Tomato Early Blight
- `tomato_late_blight.jpg` &rarr; Tomato Late Blight
- `tomato_bacterial_spot.jpg` &rarr; Tomato Bacterial Spot
- `potato_healthy.jpg` &rarr; Potato Healthy
- `potato_early_blight.jpg` &rarr; Potato Early Blight
- `potato_late_blight.jpg` &rarr; Potato Late Blight
- `pepper_healthy.jpg` &rarr; Pepper Bell Healthy
- `pepper_bacterial_spot.jpg` &rarr; Pepper Bell Bacterial Spot
- `corn_rust.jpg` &rarr; Corn Common Rust

Upload any of these test images directly on the **Scan Leaf** page to observe immediate, accurate AI diagnosis!
