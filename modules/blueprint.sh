#!/usr/bin/env bash
#
# ============================================
#       RIMEL SERVER INSTALLER
#       Module: Blueprint Framework
#       Maintained by Rimel
# ============================================

set -Eeuo pipefail

# Configuration
PANEL_DIR="${1:-/var/www/pterodactyl}"
BLUEPRINT_URL="https://github.com/BlueprintFramework/framework/releases/latest/download/release.zip"
NODE_MAJOR="22"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${CYAN}[BLUEPRINT]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

trap 'error "Installation failed at line $LINENO."' ERR

clear

echo -e "${CYAN}"
echo "============================================"
echo "       BLUEPRINT FRAMEWORK INSTALLER"
echo "============================================"
echo -e "${NC}"

# Root check
if [[ "$EUID" -ne 0 ]]; then
    error "Run this installer as root."
fi

# OS check
if [[ ! -f /etc/os-release ]]; then
    error "Unable to identify operating system."
fi

source /etc/os-release

if [[ "$ID" != "ubuntu" && "$ID" != "debian" ]]; then
    error "Only Ubuntu and Debian are supported."
fi

# Panel directory
echo ""
read -rp "Pterodactyl directory [${PANEL_DIR}]: " CUSTOM_DIR

if [[ -n "$CUSTOM_DIR" ]]; then
    PANEL_DIR="$CUSTOM_DIR"
fi

PANEL_DIR="${PANEL_DIR%/}"

log "Panel directory: $PANEL_DIR"

# Verify Pterodactyl
if [[ ! -f "$PANEL_DIR/artisan" || ! -f "$PANEL_DIR/.env" ]]; then
    error "Pterodactyl installation not found."
fi

success "Pterodactyl installation detected."

# Check existing Blueprint
if [[ -f "$PANEL_DIR/blueprint.sh" ]]; then
    warn "Blueprint appears to be already installed."
    read -rp "Continue anyway? (y/N): " CONFIRM

    [[ "$CONFIRM" =~ ^[Yy]$ ]] || exit 0
fi

# Confirmation
echo ""
warn "This installation will modify Pterodactyl panel files."
warn "A full panel and database backup is recommended."
echo ""

read -rp "Continue with Blueprint installation? (y/N): " CONFIRM

[[ "$CONFIRM" =~ ^[Yy]$ ]] || exit 0

# Install system dependencies
log "Installing dependencies..."

apt-get update

apt-get install -y \
    ca-certificates \
    curl \
    git \
    gnupg \
    unzip \
    wget \
    zip

success "System dependencies installed."

# Check Node.js
log "Checking Node.js..."

NODE_INSTALLED=false

if command -v node >/dev/null 2>&1; then
    NODE_VERSION=$(node -p 'process.versions.node.split(".")[0]')

    if [[ "$NODE_VERSION" -ge 20 ]]; then
        NODE_INSTALLED=true
        success "Node.js $(node --version) detected."
    fi
fi

# Install Node.js 22 if required
if [[ "$NODE_INSTALLED" == false ]]; then
    log "Installing Node.js ${NODE_MAJOR}..."

    mkdir -p /etc/apt/keyrings

    curl -fsSL \
        https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
        | gpg --dearmor --yes \
        -o /etc/apt/keyrings/nodesource.gpg

    chmod 644 /etc/apt/keyrings/nodesource.gpg

    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_MAJOR}.x nodistro main" \
        > /etc/apt/sources.list.d/nodesource.list

    apt-get update
    apt-get install -y nodejs

    success "Node.js installed."
fi

# Verify npm
command -v npm >/dev/null 2>&1 || error "npm is missing."

# Install Yarn
log "Installing Yarn..."

npm install --global yarn

success "Yarn $(yarn --version) installed."

# Download Blueprint
log "Downloading Blueprint Framework..."

TEMP_DIR=$(mktemp -d)
trap 'rm -rf "$TEMP_DIR"' EXIT

curl -fL "$BLUEPRINT_URL" \
    -o "$TEMP_DIR/release.zip"

# Verify archive
unzip -t "$TEMP_DIR/release.zip" >/dev/null

success "Blueprint archive downloaded and verified."

# Extract Blueprint
log "Extracting Blueprint files..."

unzip -o "$TEMP_DIR/release.zip" -d "$PANEL_DIR"

success "Blueprint files extracted."

# Configure Blueprint
if [[ ! -f "$PANEL_DIR/.blueprintrc" ]]; then
    log "Creating Blueprint configuration..."

    cat > "$PANEL_DIR/.blueprintrc" <<'EOF'
WEBUSER="www-data";
OWNERSHIP="www-data:www-data";
USERSHELL="/bin/bash";
EOF

    success "Blueprint configuration created."
else
    warn "Existing .blueprintrc preserved."
fi

# Install Node dependencies
log "Installing Blueprint dependencies..."

cd "$PANEL_DIR"

yarn install

success "Dependencies installed."

# Verify Blueprint script
if [[ ! -f "$PANEL_DIR/blueprint.sh" ]]; then
    error "Blueprint installer script not found."
fi

# Execute Blueprint
log "Starting Blueprint setup..."

chmod +x "$PANEL_DIR/blueprint.sh"

bash "$PANEL_DIR/blueprint.sh"

# Complete
echo ""
echo -e "${GREEN}"
echo "============================================"
echo "       BLUEPRINT INSTALLATION FINISHED"
echo "============================================"
echo -e "${NC}"

echo "Panel: $PANEL_DIR"
echo "Node:  $(node --version)"
echo "Yarn:  $(yarn --version)"

success "Blueprint setup completed."
