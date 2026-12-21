@echo off
title Build PlantDiseaseDetectionSystem WAR
echo ===================================================================
echo Building AI Plant Disease Detection Web Application (WAR)
echo ===================================================================
cd /d "%~dp0"

where mvn >nul 2>&1
if %errorlevel% equ 0 (
    echo [*] Found Apache Maven. Packaging via Maven...
    call mvn clean package
    if %errorlevel% equ 0 (
        echo.
        echo ===================================================================
        echo [SUCCESS] WAR generated at: target\PlantDiseaseDetectionSystem.war
        echo Deploy this WAR into Apache Tomcat 10.1 webapps/ directory!
        echo ===================================================================
    ) else (
        echo [ERROR] Maven build failed.
    )
    pause
    exit /b %errorlevel%
)

echo [!] Apache Maven not found on PATH.
echo [*] You can import this project into Eclipse, IntelliJ IDEA, NetBeans,
echo     or VS Code, or install Maven to build the WAR package automatically.
echo [*] Ensure Apache Tomcat 10.1 is used as the deployment server.
pause
