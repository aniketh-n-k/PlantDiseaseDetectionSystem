#!/bin/bash
set -e

PORT_TO_USE="${PORT:-8080}"
echo "[Entrypoint] Configuring Tomcat HTTP port=${PORT_TO_USE}"
sed -i "s/port=\"8080\"/port=\"${PORT_TO_USE}\"/g" /usr/local/tomcat/conf/server.xml

# Resolve MySQL connection details (supports DB_* or Railway MYSQL*)
HOST="${DB_HOST:-${MYSQLHOST:-}}"
DBPORT="${DB_PORT:-${MYSQLPORT:-3306}}"
DBNAME="${DB_NAME:-${MYSQLDATABASE:-plant_disease_db}}"
DBUSER="${DB_USER:-${MYSQLUSER:-root}}"
DBPASS="${DB_PASS:-${MYSQLPASSWORD:-}}"

if [ -n "${HOST}" ] && [ -f "/app/database/schema.sql" ]; then
    echo "[Entrypoint] Checking remote MySQL (${HOST}:${DBPORT}/${DBNAME})..."
    EXISTS=$(mysql -h "${HOST}" -P "${DBPORT}" -u "${DBUSER}" -p"${DBPASS}" -N -s \
        -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='${DBNAME}' AND table_name='users';" 2>/dev/null || echo "")
    if [ "${EXISTS}" = "0" ]; then
        echo "[Entrypoint] Initializing empty database '${DBNAME}' from schema.sql..."
        grep -v -E '^(CREATE DATABASE|USE )' /app/database/schema.sql \
            | mysql -h "${HOST}" -P "${DBPORT}" -u "${DBUSER}" -p"${DBPASS}" "${DBNAME}" || true
    fi
fi

echo "[Entrypoint] Starting Python AI Service on 127.0.0.1:5000..."
/opt/venv/bin/gunicorn --chdir /app/ai_module --bind 127.0.0.1:5000 --workers 2 --threads 8 --worker-class gthread --timeout 30 app:app &

echo "[Entrypoint] Starting Apache Tomcat 10.1..."
exec /usr/local/tomcat/bin/catalina.sh run
