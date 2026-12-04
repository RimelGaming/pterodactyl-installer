
#!/usr/bin/env bash
#
# ============================================
#       RIMEL SERVER INSTALLER
#       Main Installation Menu
#       Maintained by Rimel
# ============================================

set -Eeuo pipefail

# Configuration
GITHUB_RAW="https://raw.githubusercontent.com/RimelGaming/pterodactyl-installer/main"
MODULE_DIR="modules"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Root check
if [[ $EUID -ne 0 ]]; then
    echo -e "${RED}Please run this installer as root.${NC}"
    exit 1
fi

# Execute module
run_module() {
    local module="$1"
    local url="${GITHUB_RAW}/${MODULE_DIR}/${module}.sh"

    clear
    echo -e "${CYAN}========================================${NC}"
    echo " Running module: ${module}"
    echo -e "${CYAN}========================================${NC}"
    echo ""

    if ! curl -fsSL "$url" -o /tmp/rimel-module.sh; then
        echo -e "${RED}Failed to download module: ${module}${NC}"
        read -rp "Press Enter to continue..."
        return 1
    fi

    chmod +x /tmp/rimel-module.sh

    if bash /tmp/rimel-module.sh; then
        echo ""
        echo -e "${GREEN}Module completed successfully.${NC}"
    else
        echo ""
        echo -e "${RED}Module execution failed.${NC}"
    fi

    rm -f /tmp/rimel-module.sh

    echo ""
    read -rp "Press Enter to return to menu..."
}

# Main menu
while true; do
    clear

    echo -e "${CYAN}"
    echo "========================================"
    echo "       RIMEL SERVER INSTALLER"
    echo "========================================"
    echo -e "${NC}"

    echo -e "${GREEN}[1]${NC} Install Blueprint Framework"
    echo -e "${GREEN}[2]${NC} Blueprint Addon Manager"
    
    echo ""
    echo -e "${RED}[0]${NC} Exit"

    echo ""
    echo "========================================"

    read -rp "Select an option: " choice

    case "$choice" in
        1)
            run_module "blueprint"
            ;;
        2)
            run_module "addon"
            ;;
        0)
            echo "Exiting Rimel Server Installer..."
            exit 0
            ;;
        *)
            echo -e "${YELLOW}Invalid option!${NC}"
            sleep 2
            ;;
    esac
done
