@echo off
title Stop Apache Tomcat 10.1
if "%JAVA_HOME%"=="" set "JAVA_HOME=C:\Program Files\Java\jdk-21.0.11"
if "%CATALINA_HOME%"=="" set "CATALINA_HOME=C:\Users\ANIKETH GOWDA\Downloads\apache-tomcat-10.1.56-windows-x64\apache-tomcat-10.1.56"
call "%CATALINA_HOME%\bin\shutdown.bat"
