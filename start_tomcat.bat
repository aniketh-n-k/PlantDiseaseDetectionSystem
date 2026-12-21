@echo off
title Apache Tomcat 10.1 - Plant Disease Detection System
echo ===================================================================
echo Starting Apache Tomcat 10.1 Server...
echo ===================================================================

if "%JAVA_HOME%"=="" (
    set "JAVA_HOME=C:\Program Files\Java\jdk-21.0.11"
)

if "%CATALINA_HOME%"=="" (
    set "CATALINA_HOME=C:\Users\ANIKETH GOWDA\Downloads\apache-tomcat-10.1.56-windows-x64\apache-tomcat-10.1.56"
)

echo [*] JAVA_HOME is: %JAVA_HOME%
echo [*] CATALINA_HOME is: %CATALINA_HOME%
echo.
echo [*] Deploying WAR to webapps if updated...
if exist "target\PlantDiseaseDetectionSystem.war" (
    copy /Y "target\PlantDiseaseDetectionSystem.war" "%CATALINA_HOME%\webapps\" >nul
) else if exist "PlantDiseaseDetectionSystem.war" (
    copy /Y "PlantDiseaseDetectionSystem.war" "%CATALINA_HOME%\webapps\" >nul
)

echo [*] Launching Tomcat...
echo [*] Web Application will be accessible at:
echo     http://localhost:8080/PlantDiseaseDetectionSystem/
echo ===================================================================
call "%CATALINA_HOME%\bin\catalina.bat" run
