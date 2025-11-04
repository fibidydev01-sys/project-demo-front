#!/bin/bash

# ============================================================================
# FIRMA HUKUM - MASTER MODULE COLLECTOR
# Centralized script to run individual module collectors
# ============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_header() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Firma Hukum - Module Collector Master v3.0      ║${NC}"
    echo -e "${BLUE}║   Modular Architecture - Individual Scripts        ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
}

show_menu() {
    echo -e "${CYAN}╔═══════════════ FEATURE MODULES ══════════════════╗${NC}"
    echo -e "${YELLOW} 1.${NC} Konflik Module ${MAGENTA}(Conflict of Interest)${NC}"
    echo -e "${YELLOW} 2.${NC} Perkara Module ${MAGENTA}(Case Management)${NC}"
    echo -e "${YELLOW} 3.${NC} Klien Module ${MAGENTA}(Client Management)${NC}"
    echo -e "${YELLOW} 4.${NC} Dokumen Module ${MAGENTA}(Document Management)${NC}"
    echo -e "${YELLOW} 5.${NC} Tugas Module ${MAGENTA}(Task Management)${NC}"
    echo -e "${YELLOW} 6.${NC} Sidang Module ${MAGENTA}(Court Hearing)${NC}"
    echo -e "${YELLOW} 7.${NC} Tim Module ${MAGENTA}(Team Management)${NC}"
    echo -e "${YELLOW} 8.${NC} Laporan Module ${MAGENTA}(Reports & Analytics)${NC}"
    echo -e "${YELLOW} 9.${NC} Auth Module ${MAGENTA}(Authentication)${NC}"
    echo -e "${YELLOW}10.${NC} Dashboard Module ${MAGENTA}(Main Dashboard)${NC}"
    echo -e "${YELLOW}11.${NC} Core Infrastructure ${MAGENTA}(Config, Utils, Shared)${NC}"
    echo -e "${CYAN}╠═══════════════ QUICK OPTIONS ════════════════════╣${NC}"
    echo -e "${YELLOW}12.${NC} Collect ALL Modules (Sequential)"
    echo -e "${YELLOW}13.${NC} Custom Selection (Multiple Modules)"
    echo -e "${CYAN}╠══════════════════════════════════════════════════╣${NC}"
    echo -e "${YELLOW} 0.${NC} Exit"
    echo -e "${CYAN}╚══════════════════════════════════════════════════╝${NC}"
    echo ""
}

run_module_script() {
    local module_number=$1
    local module_name=$2
    local script_name="collect-module-${module_number}-*.sh"
    
    local script_path=$(find "$SCRIPT_DIR" -name "$script_name" | head -1)
    
    if [ ! -f "$script_path" ]; then
        echo -e "${RED}ERROR: Script not found: $script_name${NC}"
        return 1
    fi
    
    echo ""
    echo -e "${CYAN}════════════════════════════════════════════════════${NC}"
    echo -e "${CYAN}Running Module ${module_number}: ${module_name}${NC}"
    echo -e "${CYAN}════════════════════════════════════════════════════${NC}"
    
    bash "$script_path"
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✓ Module ${module_number} completed successfully${NC}"
        return 0
    else
        echo -e "${RED}✗ Module ${module_number} failed${NC}"
        return 1
    fi
}

collect_all_modules() {
    local start_time=$(date +%s)
    local success_count=0
    local fail_count=0
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collecting ALL Modules (1-11)                     ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    local modules=(
        "01:konflik:Konflik"
        "02:perkara:Perkara"
        "03:klien:Klien"
        "04:dokumen:Dokumen"
        "05:tugas:Tugas"
        "06:sidang:Sidang"
        "07:tim:Tim"
        "08:laporan:Laporan"
        "09:auth:Auth"
        "10:dashboard:Dashboard"
        "11:core:Core Infrastructure"
    )
    
    for module in "${modules[@]}"; do
        IFS=':' read -r num key name <<< "$module"
        
        if run_module_script "$num" "$name"; then
            ((success_count++))
        else
            ((fail_count++))
        fi
        
        echo ""
        sleep 1
    done
    
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collection Summary                                ║${NC}"
    echo -e "${CYAN}╠════════════════════════════════════════════════════╣${NC}"
    echo -e "${CYAN}║${NC} Success: ${GREEN}$(printf '%2d' $success_count)${NC} modules                            ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC} Failed:  ${RED}$(printf '%2d' $fail_count)${NC} modules                            ${CYAN}║${NC}"
    echo -e "${CYAN}║${NC} Duration: ${YELLOW}$(printf '%3d' $duration)${NC} seconds                         ${CYAN}║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
}

custom_selection() {
    echo ""
    echo -e "${CYAN}Select modules (comma-separated numbers):${NC}"
    echo -e "${YELLOW}Example: 1,2,5,11${NC}"
    echo ""
    echo -ne "${GREEN}Your selection: ${NC}"
    read -r selections
    
    if [ -z "$selections" ]; then
        echo -e "${RED}No selection made${NC}"
        return 1
    fi
    
    IFS=',' read -ra SELECTED <<< "$selections"
    
    local module_map=(
        [1]="01:Konflik"
        [2]="02:Perkara"
        [3]="03:Klien"
        [4]="04:Dokumen"
        [5]="05:Tugas"
        [6]="06:Sidang"
        [7]="07:Tim"
        [8]="08:Laporan"
        [9]="09:Auth"
        [10]="10:Dashboard"
        [11]="11:Core Infrastructure"
    )
    
    for sel in "${SELECTED[@]}"; do
        sel=$(echo "$sel" | xargs)
        
        if [ "$sel" -ge 1 ] && [ "$sel" -le 11 ]; then
            IFS=':' read -r num name <<< "${module_map[$sel]}"
            run_module_script "$num" "$name"
            echo ""
            sleep 1
        else
            echo -e "${RED}Invalid selection: $sel (must be 1-11)${NC}"
        fi
    done
}

main() {
    show_header
    show_menu
    
    echo -ne "${GREEN}Enter your choice: ${NC}"
    read -r choice
    
    case $choice in
        1)  run_module_script "01" "Konflik" ;;
        2)  run_module_script "02" "Perkara" ;;
        3)  run_module_script "03" "Klien" ;;
        4)  run_module_script "04" "Dokumen" ;;
        5)  run_module_script "05" "Tugas" ;;
        6)  run_module_script "06" "Sidang" ;;
        7)  run_module_script "07" "Tim" ;;
        8)  run_module_script "08" "Laporan" ;;
        9)  run_module_script "09" "Auth" ;;
        10) run_module_script "10" "Dashboard" ;;
        11) run_module_script "11" "Core Infrastructure" ;;
        12) collect_all_modules ;;
        13) custom_selection ;;
        0)
            echo -e "${YELLOW}Exiting...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice! Please select 0-13${NC}"
            exit 1
            ;;
    esac
    
    echo ""
    echo -e "${GREEN}✨ Process completed!${NC}"
    echo ""
}

main "$@"