
#!/usr/bin/env bash
#
# ============================================
#       RIMEL SERVER INSTALLER
#       Module: Blueprint Addon Manager
#       Maintained by Rimel
# ============================================

set -Eeuo pipefail

# Configuration
GITHUB_RAW="https://raw.githubusercontent.com/RimelGaming/pterodactyl-installer/main"
ASSET_DIR="assets"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${CYAN}[ADDON]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check Blueprint CLI
if ! command -v blueprint >/dev/null 2>&1; then
    error "Blueprint CLI not found. Install Blueprint first."
    exit 1
fi

# Addon installation
install_addon() {
    local filename="$1"
    local url="${GITHUB_RAW}/${ASSET_DIR}/${filename}"
    local temp_file

    temp_file=$(mktemp --suffix=.blueprint)

    clear

    echo -e "${CYAN}========================================${NC}"
    echo " Installing: $filename"
    echo -e "${CYAN}========================================${NC}"
    echo ""

    log "Downloading addon..."

    if ! curl -fL "$url" -o "$temp_file"; then
        rm -f "$temp_file"
        error "Addon download failed."
        return 1
    fi

    if [[ ! -s "$temp_file" ]]; then
        rm -f "$temp_file"
        error "Downloaded addon is empty."
        return 1
    fi

    success "Addon downloaded."

    log "Installing Blueprint addon..."

    if blueprint -install "$temp_file"; then
        success "$filename installed successfully."
    else
        error "Addon installation failed."
        rm -f "$temp_file"
        return 1
    fi

    rm -f "$temp_file"
}

# Main menu
while true; do
    clear

    echo -e "${CYAN}"
    echo "========================================"
    echo "       RIMEL BLUEPRINT ADDON MANAGER"
    echo "========================================"
    echo -e "${NC}"

    echo -e "${GREEN}[1]${NC} Nebula"
    echo -e "${GREEN}[2]${NC} MCPlugins"
    echo -e "${GREEN}[3]${NC} MCLogs"

    echo ""
    echo -e "${YELLOW}[0]${NC} Back / Exit"
    echo ""
    echo "========================================"

    read -rp "Select an addon: " choice

    case "$choice" in
        1)
            install_addon "nebula.blueprint" || true
            read -rp "Press Enter to continue..."
            ;;
        2)
            install_addon "mcplugins.blueprint" || true
            read -rp "Press Enter to continue..."
            ;;
        3)
            install_addon "mclogs.blueprint" || true
            read -rp "Press Enter to continue..."
            ;;
        0)
            exit 0
            ;;
        *)
            error "Invalid option."
            sleep 2
            ;;
    esac
done
