
#!/bin/sh
# bootstrap-script-version: 2

set -eu

LOG_FILE="/var/log/web-vmss-bootstrap.log"

exec >> "$LOG_FILE" 2>&1

echo "=========================================="
echo "Web VMSS Bootstrap Started"
echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "=========================================="

# ---------------------------------------------------
# Application files supplied by Terraform
# ---------------------------------------------------

FRONTEND_HTML_BASE64="${web_frontend_html_base64}"
NGINX_CONFIG_BASE64="${web_nginx_config_base64}"

# ---------------------------------------------------
# Install NGINX
# ---------------------------------------------------

echo "[INFO] Checking NGINX installation..."

if ! command -v nginx >/dev/null 2>&1; then
    echo "[INFO] Installing NGINX..."

    INSTALL_ATTEMPT=1
    INSTALL_MAX_ATTEMPTS=5

    while [ "$INSTALL_ATTEMPT" -le "$INSTALL_MAX_ATTEMPTS" ]; do

        if apt-get update -y &&
           DEBIAN_FRONTEND=noninteractive apt-get install -y nginx; then

            echo "[INFO] NGINX installation successful."
            break
        fi

        echo "[WARNING] NGINX installation attempt $INSTALL_ATTEMPT failed."

        if [ "$INSTALL_ATTEMPT" -lt "$INSTALL_MAX_ATTEMPTS" ]; then
            sleep 15
        fi

        INSTALL_ATTEMPT=$((INSTALL_ATTEMPT + 1))
    done

    if ! command -v nginx >/dev/null 2>&1; then
        echo "[ERROR] NGINX installation failed."
        exit 1
    fi
else
    echo "[INFO] NGINX is already installed."
fi

# ---------------------------------------------------
# Deploy frontend application
# ---------------------------------------------------

echo "[INFO] Deploying frontend application..."

mkdir -p /var/www/html

printf '%s' "$FRONTEND_HTML_BASE64" \
    | base64 --decode > /var/www/html/index.html

chown root:root /var/www/html/index.html
chmod 644 /var/www/html/index.html

# ---------------------------------------------------
# Deploy NGINX configuration
# ---------------------------------------------------

echo "[INFO] Deploying NGINX configuration..."

mkdir -p /etc/nginx/sites-available
mkdir -p /etc/nginx/sites-enabled

printf '%s' "$NGINX_CONFIG_BASE64" \
    | base64 --decode > /etc/nginx/sites-available/default

chown root:root /etc/nginx/sites-available/default
chmod 644 /etc/nginx/sites-available/default

# Enable default NGINX site
ln -sfn /etc/nginx/sites-available/default \
    /etc/nginx/sites-enabled/default

# ---------------------------------------------------
# Validate NGINX configuration
# ---------------------------------------------------

echo "[INFO] Validating NGINX configuration..."

nginx -t

# ---------------------------------------------------
# Enable and start NGINX
# ---------------------------------------------------

echo "[INFO] Enabling NGINX service..."

systemctl enable nginx

if systemctl is-active --quiet nginx; then
    echo "[INFO] Reloading NGINX..."
    systemctl reload nginx
else
    echo "[INFO] Starting NGINX..."
    systemctl start nginx
fi

# ---------------------------------------------------
# Verify deployment
# ---------------------------------------------------

echo "[INFO] Verifying frontend deployment..."

test -s /var/www/html/index.html

echo "[INFO] Verifying NGINX configuration..."

nginx -t

echo "[INFO] Verifying NGINX service..."

systemctl is-active --quiet nginx

echo "[SUCCESS] Frontend deployed successfully."
echo "[SUCCESS] NGINX configuration deployed successfully."
echo "[SUCCESS] NGINX service is active."

echo "=========================================="
echo "Web VMSS Bootstrap Completed Successfully"
echo "Date: $(date)"
echo "=========================================="
