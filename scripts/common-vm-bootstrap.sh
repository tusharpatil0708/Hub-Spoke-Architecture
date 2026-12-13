```bash
#!/bin/sh
# bootstrap-script-version: 2

set -eu

LOG_FILE="/var/log/web-vmss-bootstrap.log"

exec >> "$LOG_FILE" 2>&1

echo "=========================================="
echo "Common VM Bootstrap Started"
echo "Date: $(date)"
echo "Hostname: $(hostname)"
echo "=========================================="

# Update package indexes
echo "[INFO] Updating package indexes..."
apt-get update -y

# Install common utilities
echo "[INFO] Installing common utilities..."

PACKAGES=(
    unzip
    jq
    curl
    wget
    ca-certificates
)

apt-get install -y "${PACKAGES[@]}"

# Verify installed utilities
echo "[INFO] Verifying common utilities..."

for PACKAGE in "${PACKAGES[@]}"; do
    dpkg-query -W -f='${Status}' "$PACKAGE" 2>/dev/null \
        | grep -q 'install ok installed'

    echo "[SUCCESS] $PACKAGE is installed."
done

echo "=========================================="
echo "Common VM Bootstrap Completed Successfully"
echo "Date: $(date)"
echo "=========================================="
```