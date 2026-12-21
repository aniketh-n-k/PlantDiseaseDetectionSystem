# Stage 1: Build Java WAR
FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /build
COPY pom.xml .
COPY src ./src
RUN mvn -B package -DskipTests

# Stage 2: Runtime (Tomcat 10.1 + Python AI Flask Service)
FROM tomcat:10.1-jdk17
ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 python3-pip python3-venv default-mysql-client sed \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY ai_module ./ai_module
COPY database ./database
COPY docker/entrypoint.sh /app/entrypoint.sh

RUN sed -i 's/\r$//' /app/entrypoint.sh && chmod +x /app/entrypoint.sh
RUN python3 -m venv /opt/venv \
    && /opt/venv/bin/pip install --no-cache-dir -r /app/ai_module/requirements-cloud.txt

# Deploy WAR and redirect root "/" -> "/PlantDiseaseDetectionSystem/"
COPY --from=builder /build/target/PlantDiseaseDetectionSystem.war /usr/local/tomcat/webapps/PlantDiseaseDetectionSystem.war
RUN mkdir -p /usr/local/tomcat/webapps/ROOT \
    && printf '<%% response.sendRedirect("/PlantDiseaseDetectionSystem/"); %%>' > /usr/local/tomcat/webapps/ROOT/index.jsp

EXPOSE 8080
CMD ["/app/entrypoint.sh"]
