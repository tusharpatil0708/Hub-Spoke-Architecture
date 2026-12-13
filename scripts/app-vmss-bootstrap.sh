
#!/bin/sh

# ============================================================
# App VMSS Bootstrap Script
# Purpose: Configure and deploy the Flask application container
# Platform: Ubuntu Linux
# Shell: POSIX /bin/sh
# ============================================================

set -eu

# ------------------------------------------------------------
# 1. Logging Configuration
# ------------------------------------------------------------

LOG_FILE="/var/log/app-vmss-bootstrap.log"

touch "$LOG_FILE"
chmod 600 "$LOG_FILE"

exec >> "$LOG_FILE" 2>&1

umask 077

echo "============================================================"
echo "App VMSS bootstrap started"
echo "Date: $(date)"
echo "============================================================"

# ------------------------------------------------------------
# 2. Terraform-Provided Configuration
# ------------------------------------------------------------

KEY_VAULT_URI="${key_vault_uri}"
KEY_VAULT_URI=$(printf '%s' "$KEY_VAULT_URI" | sed 's:/*$::')

DOCKER_IMAGE="${docker_image}"
CONTAINER_NAME="${container_name}"

APP_PORT="${app_port}"
HEALTH_CHECK_PATH="${health_check_path}"

DB_SERVER="${db_server}"
DB_NAME="${db_name}"
DB_DRIVER="${db_driver}"

DOCKERHUB_USERNAME_SECRET="${dockerhub_username_secret}"
DOCKERHUB_TOKEN_SECRET="${dockerhub_token_secret}"

SQL_USERNAME_SECRET="${sql_username_secret}"
SQL_PASSWORD_SECRET="${sql_password_secret}"

echo "Application configuration loaded"
echo "Container name: $CONTAINER_NAME"
echo "Docker image: $DOCKER_IMAGE"
echo "Application port: $APP_PORT"
echo "Health-check path: $HEALTH_CHECK_PATH"
echo "Database configuration loaded"

# ------------------------------------------------------------
# 3. Validate Required Configuration
# ------------------------------------------------------------

if [ -z "$KEY_VAULT_URI" ] ||
   [ -z "$DOCKER_IMAGE" ] ||
   [ -z "$CONTAINER_NAME" ] ||
   [ -z "$APP_PORT" ] ||
   [ -z "$HEALTH_CHECK_PATH" ] ||
   [ -z "$DB_SERVER" ] ||
   [ -z "$DB_NAME" ] ||
   [ -z "$DB_DRIVER" ] ||
   [ -z "$DOCKERHUB_USERNAME_SECRET" ] ||
   [ -z "$DOCKERHUB_TOKEN_SECRET" ] ||
   [ -z "$SQL_USERNAME_SECRET" ] ||
   [ -z "$SQL_PASSWORD_SECRET" ]; then

    echo "ERROR: Required application configuration is missing"
    exit 1
fi

case "$APP_PORT" in
    *[!0-9]* | "")
        echo "ERROR: Application port must be numeric"
        exit 1
        ;;
esac

if [ "$APP_PORT" -lt 1 ] || [ "$APP_PORT" -gt 65535 ]; then
    echo "ERROR: Application port is outside the valid range"
    exit 1
fi

case "$HEALTH_CHECK_PATH" in
    /*) ;;
    *)
        echo "ERROR: Health-check path must start with /"
        exit 1
        ;;
esac

# ------------------------------------------------------------
# 4. Install Required Utilities
# ------------------------------------------------------------

echo "Checking required utilities"

if ! command -v curl >/dev/null 2>&1 ||
   ! command -v jq >/dev/null 2>&1 ||
   ! command -v sed >/dev/null 2>&1; then

    echo "Installing required utilities"

    apt-get update

    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        curl \
        jq \
        ca-certificates \
        sed
fi

# ------------------------------------------------------------
# 5. Install and Configure Docker
# ------------------------------------------------------------

echo "Checking Docker installation"

if ! command -v docker >/dev/null 2>&1; then

    echo "Docker is not installed. Installing Docker."

    apt-get update

    DEBIAN_FRONTEND=noninteractive apt-get install -y \
        docker.io

else

    echo "Docker is already installed"
fi

echo "Enabling Docker service"

systemctl enable docker
systemctl start docker

if ! systemctl is-active --quiet docker; then
    echo "ERROR: Docker service is not running"
    exit 1
fi

echo "Docker service is running"

docker --version

# ------------------------------------------------------------
# 6. Retrieve Managed Identity Access Token
# ------------------------------------------------------------

echo "Requesting Azure Managed Identity access token"

IMDS_ATTEMPT=1
IMDS_MAX_ATTEMPTS=12
ACCESS_TOKEN=""

while [ "$IMDS_ATTEMPT" -le "$IMDS_MAX_ATTEMPTS" ]; do

    if IMDS_RESPONSE=$(curl -fsS \
        --connect-timeout 10 \
        --max-time 30 \
        --get \
        --data-urlencode "api-version=2018-02-01" \
        --data-urlencode "resource=https://vault.azure.net" \
        -H "Metadata: true" \
        "http://169.254.169.254/metadata/identity/oauth2/token"); then

        if ACCESS_TOKEN=$(printf '%s' "$IMDS_RESPONSE" | jq -er '.access_token'); then
            if [ -n "$ACCESS_TOKEN" ]; then
                break
            fi
        fi
    fi

    echo "Managed Identity token attempt $IMDS_ATTEMPT failed"

    if [ "$IMDS_ATTEMPT" -lt "$IMDS_MAX_ATTEMPTS" ]; then
        sleep 10
    fi

    IMDS_ATTEMPT=$((IMDS_ATTEMPT + 1))
done

if [ -z "$ACCESS_TOKEN" ]; then
    echo "ERROR: Failed to obtain Managed Identity access token"
    exit 1
fi

echo "Managed Identity authentication successful"

# ------------------------------------------------------------
# 7. Retrieve Secrets From Azure Key Vault
# ------------------------------------------------------------

get_key_vault_secret() {

    SECRET_NAME="$1"
    SECRET_ATTEMPT=1
    SECRET_MAX_ATTEMPTS=12

    while [ "$SECRET_ATTEMPT" -le "$SECRET_MAX_ATTEMPTS" ]; do

        if SECRET_RESPONSE=$(curl -fsS \
            --connect-timeout 10 \
            --max-time 30 \
            -H "Authorization: Bearer $ACCESS_TOKEN" \
            "$KEY_VAULT_URI/secrets/$SECRET_NAME?api-version=7.4"); then

            if SECRET_VALUE=$(printf '%s' "$SECRET_RESPONSE" | jq -er '.value'); then

                if [ -n "$SECRET_VALUE" ]; then
                    printf '%s' "$SECRET_VALUE"
                    return 0
                fi
            fi
        fi

        echo "Key Vault retrieval attempt $SECRET_ATTEMPT of $SECRET_MAX_ATTEMPTS failed for secret: $SECRET_NAME" >&2

        if [ "$SECRET_ATTEMPT" -lt "$SECRET_MAX_ATTEMPTS" ]; then
            sleep 10
        fi

        SECRET_ATTEMPT=$((SECRET_ATTEMPT + 1))
    done

    echo "ERROR: Unable to retrieve Key Vault secret: $SECRET_NAME" >&2
    return 1
}

echo "Retrieving application secrets from Key Vault"

DOCKERHUB_USERNAME=$(get_key_vault_secret "$DOCKERHUB_USERNAME_SECRET")
DOCKERHUB_TOKEN=$(get_key_vault_secret "$DOCKERHUB_TOKEN_SECRET")

DB_USERNAME=$(get_key_vault_secret "$SQL_USERNAME_SECRET")
DB_PASSWORD=$(get_key_vault_secret "$SQL_PASSWORD_SECRET")

echo "Required Key Vault secrets retrieved successfully"

# ------------------------------------------------------------
# 8. Create Application Environment File
# ------------------------------------------------------------

APP_CONFIG_DIR="/etc/azure-flask-api"
APP_ENV_FILE="$APP_CONFIG_DIR/app.env"

echo "Creating application configuration directory"

install -d -m 700 "$APP_CONFIG_DIR"

echo "Creating application environment file"

cat > "$APP_ENV_FILE" <<EOF
DB_SERVER=$DB_SERVER
DB_NAME=$DB_NAME
DB_USERNAME=$DB_USERNAME
DB_PASSWORD=$DB_PASSWORD
DB_DRIVER=$DB_DRIVER
APP_PORT=$APP_PORT
EOF

chmod 600 "$APP_ENV_FILE"

echo "Application environment file created"

# ------------------------------------------------------------
# 9. Authenticate With Docker Hub
# ------------------------------------------------------------

echo "Preparing Docker Hub authentication"

DOCKER_CONFIG_DIR=$(mktemp -d)
chmod 700 "$DOCKER_CONFIG_DIR"

export DOCKER_CONFIG="$DOCKER_CONFIG_DIR"

cleanup() {
    rm -rf "$DOCKER_CONFIG_DIR"
}

trap cleanup 0

printf '%s' "$DOCKERHUB_TOKEN" | docker login \
    --username "$DOCKERHUB_USERNAME" \
    --password-stdin

echo "Docker Hub authentication successful"

# ------------------------------------------------------------
# 10. Pull Application Docker Image
# ------------------------------------------------------------

echo "Pulling application Docker image"

docker pull "$DOCKER_IMAGE"

echo "Docker image pulled successfully"

# ------------------------------------------------------------
# 11. Deploy Application Container
# ------------------------------------------------------------

echo "Checking existing application container"

if docker container inspect "$CONTAINER_NAME" >/dev/null 2>&1; then

    echo "Removing existing application container"

    docker rm -f "$CONTAINER_NAME"
fi

echo "Starting application container"

docker run -d \
    --name "$CONTAINER_NAME" \
    --restart unless-stopped \
    --publish "$APP_PORT:$APP_PORT" \
    --env-file "$APP_ENV_FILE" \
    "$DOCKER_IMAGE"

echo "Application container started"

# ------------------------------------------------------------
# 12. Run Database Migrations
# ------------------------------------------------------------

echo "Running database migrations"

MIGRATION_ATTEMPT=1
MIGRATION_MAX_ATTEMPTS=12

while [ "$MIGRATION_ATTEMPT" -le "$MIGRATION_MAX_ATTEMPTS" ]; do

    if docker exec "$CONTAINER_NAME" \
        flask --app "app:create_app()" db upgrade; then

        echo "Database migrations completed successfully"
        break
    fi

    echo "Database migration attempt $MIGRATION_ATTEMPT of $MIGRATION_MAX_ATTEMPTS failed"

    if [ "$MIGRATION_ATTEMPT" -lt "$MIGRATION_MAX_ATTEMPTS" ]; then
        sleep 10
    fi

    MIGRATION_ATTEMPT=$((MIGRATION_ATTEMPT + 1))
done

if [ "$MIGRATION_ATTEMPT" -gt "$MIGRATION_MAX_ATTEMPTS" ]; then
    echo "ERROR: Database migrations failed after all retry attempts"
    exit 1
fi

# ------------------------------------------------------------
# 12. Application Health Check
# ------------------------------------------------------------

HEALTH_CHECK_URL="http://127.0.0.1:$APP_PORT$HEALTH_CHECK_PATH"

echo "Waiting for application health check"

ATTEMPT=1
MAX_ATTEMPTS=30

while [ "$ATTEMPT" -le "$MAX_ATTEMPTS" ]; do

    if curl -fsS "$HEALTH_CHECK_URL" >/dev/null 2>&1; then

        echo "Application health check successful"
        break
    fi

    echo "Health check attempt $ATTEMPT of $MAX_ATTEMPTS failed"

    sleep 10

    ATTEMPT=$((ATTEMPT + 1))
done

if [ "$ATTEMPT" -gt "$MAX_ATTEMPTS" ]; then

    echo "ERROR: Application failed its health check"

    docker logs --tail 50 "$CONTAINER_NAME" || true

    exit 1
fi

# ------------------------------------------------------------
# 13. Final Deployment Verification
# ------------------------------------------------------------

echo "Checking application container status"

docker ps --filter "name=$CONTAINER_NAME"

echo "============================================================"
echo "App VMSS bootstrap completed successfully"
echo "Container: $CONTAINER_NAME"
echo "Health check: $HEALTH_CHECK_URL"
echo "Date: $(date)"
echo "============================================================"
