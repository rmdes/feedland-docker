#!/bin/bash
set -euo pipefail

# FeedLand Docker entrypoint
# Generates config.json from environment variables, then starts FeedLand.

CONFIG="/project/config.json"

# Defaults
: "${FEEDLAND_DOMAIN:?FEEDLAND_DOMAIN is required}"
: "${MYSQL_PASSWORD:?MYSQL_PASSWORD is required}"
: "${MYSQL_DATABASE:=feedland}"
: "${MYSQL_USER:=feedland}"
: "${FEEDLAND_PRODUCT_NAME:=FeedLand}"
: "${ENABLE_NEW_USERS:=true}"

# SMTP — defaults to built-in Mailpit; override in .env for real delivery
: "${SMTP_HOST:=mailpit}"
: "${SMTP_PORT:=1025}"
: "${SMTP_USERNAME:=}"
: "${SMTP_PASSWORD:=}"
: "${MAIL_SENDER:=feedland@localhost}"

# Generate config.json
cat > "$CONFIG" <<EOF
{
    "port": 1452,

    "flWebsocketEnabled": true,
    "websocketPort": 1462,
    "urlWebsocketServerForClient": "wss://${FEEDLAND_DOMAIN}/",

    "myDomain": "${FEEDLAND_DOMAIN}",
    "urlFeedlandApp": "https://${FEEDLAND_DOMAIN}/",
    "urlServerForClient": "https://${FEEDLAND_DOMAIN}/",
    "urlServerForEmail": "https://${FEEDLAND_DOMAIN}/",

    "smtpHost": "${SMTP_HOST}",
    "smtpPort": ${SMTP_PORT},
    "smtpUsername": "${SMTP_USERNAME}",
    "smtpPassword": "${SMTP_PASSWORD}",
    "mailSender": "${MAIL_SENDER}",
    "confirmEmailSubject": "${FEEDLAND_PRODUCT_NAME} confirmation",
    "confirmationExpiresAfter": 86400,
    "flUseDatabaseForConfirmations": true,

    "database": {
        "host": "mysql",
        "port": 3306,
        "user": "${MYSQL_USER}",
        "password": "${MYSQL_PASSWORD}",
        "charset": "utf8mb4",
        "connectionLimit": 100,
        "database": "${MYSQL_DATABASE}",
        "debug": false,
        "flLogQueries": false,
        "flQueueAllRequests": false,
        "flUseMySql2": true
    },

    "flEnableNewUsers": ${ENABLE_NEW_USERS},
    "productName": "${FEEDLAND_PRODUCT_NAME}",
    "productNameForDisplay": "${FEEDLAND_PRODUCT_NAME}",
    "urlServerHomePageSource": "http://scripting.com/code/feedland/home/index.html"
}
EOF

# Validate JSON
node -e "JSON.parse(require('fs').readFileSync('$CONFIG', 'utf8'))" || {
  echo "ERROR: Generated config.json is not valid JSON" >&2
  cat "$CONFIG" >&2
  exit 1
}

echo "Generated config.json for domain: ${FEEDLAND_DOMAIN}"

exec node feedland.js
