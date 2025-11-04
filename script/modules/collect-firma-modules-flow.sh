#!/bin/bash

# ============================================================================
# FIRMA HUKUM - MODULE FLOW COLLECTION SCRIPT v2.0
# PART 1: Core Functions & Configuration
# ============================================================================

# Warna untuk output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
NC='\033[0m'

# Path base
PROJECT_ROOT="d:/PROJECT/FIRMA-HUKUM/client/src"
OUTPUT_DIR="collections/modules"

# ============================================================================
# DISPLAY FUNCTIONS
# ============================================================================

show_header() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║   Firma Hukum - Module Flow Collection v2.0       ║${NC}"
    echo -e "${BLUE}║   Complete Coverage - All Features & Core         ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
}

show_main_menu() {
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
    echo -e "${YELLOW}12.${NC} Collect ALL Modules + Core"
    echo -e "${YELLOW}13.${NC} Custom Selection (Multiple Modules)"
    echo -e "${CYAN}╠══════════════════════════════════════════════════╣${NC}"
    echo -e "${YELLOW} 0.${NC} Exit"
    echo -e "${CYAN}╚══════════════════════════════════════════════════╝${NC}"
    echo ""
}

show_statistics() {
    local output_file=$1
    
    echo ""
    echo -e "${GREEN}✅ Collection completed!${NC}"
    echo -e "Output: ${BLUE}$output_file${NC}"
    
    if command -v wc &> /dev/null; then
        local total_lines=$(wc -l < "$output_file" 2>/dev/null || echo "0")
        local total_size=$(du -h "$output_file" 2>/dev/null | cut -f1 || echo "0")
        local file_count=$(grep -c "^FILE:" "$output_file" 2>/dev/null || echo "0")
        
        echo ""
        echo -e "${BLUE}╔════════════════════════════════════════╗${NC}"
        echo -e "${BLUE}║         Collection Statistics          ║${NC}"
        echo -e "${BLUE}╠════════════════════════════════════════╣${NC}"
        echo -e "${BLUE}║${NC} Files:  ${YELLOW}$(printf '%4d' $file_count)${NC}                        ${BLUE}║${NC}"
        echo -e "${BLUE}║${NC} Lines:  ${YELLOW}$(printf '%10s' $total_lines)${NC}                ${BLUE}║${NC}"
        echo -e "${BLUE}║${NC} Size:   ${YELLOW}$(printf '%10s' $total_size)${NC}                ${BLUE}║${NC}"
        echo -e "${BLUE}╚════════════════════════════════════════╝${NC}"
    fi
}

# ============================================================================
# FILE PROCESSING FUNCTIONS
# ============================================================================

should_skip_file() {
    local filename=$1
    
    [[ "$filename" == ".gitkeep" ]] && return 0
    [[ "$filename" == *.spec.ts ]] && return 0
    [[ "$filename" == *.spec.tsx ]] && return 0
    [[ "$filename" == *.test.ts ]] && return 0
    [[ "$filename" == *.test.tsx ]] && return 0
    
    return 1
}

process_file() {
    local file=$1
    local output_file=$2
    local base_path=$3
    local relative_path=${file#$base_path/}
    
    echo -e "${GREEN}  ✓ $relative_path${NC}"
    
    echo "================================================" >> "$output_file"
    echo "FILE: $relative_path" >> "$output_file"
    echo "================================================" >> "$output_file"
    echo "" >> "$output_file"
    
    cat "$file" >> "$output_file"
    
    echo "" >> "$output_file"
    echo "" >> "$output_file"
}

collect_if_exists() {
    local file_path=$1
    local output_file=$2
    local full_path="$PROJECT_ROOT/$file_path"
    
    if [ -f "$full_path" ]; then
        process_file "$full_path" "$output_file" "$PROJECT_ROOT"
        return 0
    fi
    return 1
}

collect_folder_if_exists() {
    local folder_path=$1
    local output_file=$2
    local full_path="$PROJECT_ROOT/$folder_path"
    
    if [ ! -d "$full_path" ]; then
        return 1
    fi
    
    local found_files=0
    
    # Process files in root folder
    for ext in ts tsx js jsx css; do
        for file in "$full_path"/*.$ext; do
            if [ -f "$file" ]; then
                local filename=$(basename "$file")
                should_skip_file "$filename" && continue
                process_file "$file" "$output_file" "$PROJECT_ROOT"
                ((found_files++))
            fi
        done
    done
    
    # Process subdirectories
    for subdir in "$full_path"/*; do
        if [ -d "$subdir" ]; then
            for ext in ts tsx js jsx css; do
                for file in "$subdir"/*.$ext; do
                    if [ -f "$file" ]; then
                        local filename=$(basename "$file")
                        should_skip_file "$filename" && continue
                        process_file "$file" "$output_file" "$PROJECT_ROOT"
                        ((found_files++))
                    fi
                done
            done
        fi
    done
    
    return 0
}

# ============================================================================
# MODULE COLLECTION FUNCTION
# ============================================================================

collect_module() {
    local module_name=$1
    local module_key=$2
    local output_file=$3
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collecting: ${YELLOW}${module_name}${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    
    # 1. APP ROUTES
    echo -e "${BLUE}📂 App Routes...${NC}"
    collect_folder_if_exists "app/(dashboard)/${module_key}" "$output_file"
    
    # 2. TYPES
    echo -e "${BLUE}📝 Types & Interfaces...${NC}"
    collect_if_exists "types/entities/${module_key}.ts" "$output_file"
    collect_if_exists "types/dto/${module_key}.dto.ts" "$output_file"
    
    # 3. API
    echo -e "${BLUE}🔌 API Layer...${NC}"
    collect_if_exists "lib/api/${module_key}.api.ts" "$output_file"
    
    # 4. HOOKS
    echo -e "${BLUE}🪝 Custom Hooks...${NC}"
    collect_if_exists "lib/hooks/use-${module_key}.ts" "$output_file"
    
    # 5. STORES
    echo -e "${BLUE}📦 State Stores...${NC}"
    collect_if_exists "lib/stores/${module_key}.store.ts" "$output_file"
    
    # 6. SCHEMAS
    echo -e "${BLUE}✅ Validation Schemas...${NC}"
    collect_if_exists "lib/schemas/${module_key}.schema.ts" "$output_file"
    
    # 7. COMPONENTS - Forms
    echo -e "${BLUE}📋 Form Components...${NC}"
    collect_if_exists "components/forms/${module_key}-form.tsx" "$output_file"
    
    # 8. COMPONENTS - Tables
    echo -e "${BLUE}📊 Table Components...${NC}"
    collect_if_exists "components/tables/${module_key}-table.tsx" "$output_file"
    
    # 9. COMPONENTS - Cards
    echo -e "${BLUE}🎴 Card Components...${NC}"
    collect_if_exists "components/cards/${module_key}-card.tsx" "$output_file"
    collect_if_exists "components/cards/${module_key}-table.tsx" "$output_file"
    
    echo -e "${GREEN}✓ Completed: ${module_name}${NC}"
}

# ============================================================================
# SPECIALIZED MODULE COLLECTORS
# ============================================================================

collect_perkara_additional() {
    local output_file=$1
    
    echo -e "${BLUE}📎 Additional Perkara Components...${NC}"
    collect_if_exists "components/forms/catatan-form.tsx" "$output_file"
    collect_if_exists "components/forms/tim-perkara-form.tsx" "$output_file"
    collect_if_exists "lib/api/catatan.api.ts" "$output_file"
    collect_if_exists "lib/api/tim.api.ts" "$output_file"
    collect_if_exists "types/entities/catatan.ts" "$output_file"
    collect_if_exists "types/dto/catatan.dto.ts" "$output_file"
    collect_if_exists "types/entities/tim-perkara.ts" "$output_file"
    collect_if_exists "types/dto/tim-perkara.dto.ts" "$output_file"
    collect_if_exists "lib/schemas/catatan.schema.ts" "$output_file"
}

collect_dokumen_additional() {
    local output_file=$1
    
    echo -e "${BLUE}📎 Additional Dokumen Components...${NC}"
    collect_if_exists "components/forms/dokumen-upload-form.tsx" "$output_file"
    collect_if_exists "components/forms/dokumen-edit-form.tsx" "$output_file"
    collect_if_exists "components/shared/dokumen-preview.tsx" "$output_file"
    collect_if_exists "components/shared/file-icon.tsx" "$output_file"
}

collect_tugas_additional() {
    local output_file=$1
    
    echo -e "${BLUE}📎 Additional Tugas Components...${NC}"
    collect_if_exists "components/modals/assign-task-dialog.tsx" "$output_file"
    collect_if_exists "components/widgets/task-list.tsx" "$output_file"
}

collect_sidang_additional() {
    local output_file=$1
    
    echo -e "${BLUE}📎 Additional Sidang Components...${NC}"
    collect_if_exists "components/cards/upcoming-sidang-card.tsx" "$output_file"
}

collect_tim_additional() {
    local output_file=$1
    
    echo -e "${BLUE}📎 Additional Tim Components...${NC}"
    collect_if_exists "lib/api/tim.api.ts" "$output_file"
    collect_if_exists "types/entities/user.ts" "$output_file"
    collect_if_exists "types/dto/users.dto.ts" "$output_file"
    collect_if_exists "types/entities/tim-perkara.ts" "$output_file"
    collect_if_exists "types/dto/tim-perkara.dto.ts" "$output_file"
    collect_if_exists "components/modals/add-team-member-dialog.tsx" "$output_file"
    collect_if_exists "components/forms/tim-perkara-form.tsx" "$output_file"
    collect_if_exists "components/shared/user-avatar.tsx" "$output_file"
    collect_if_exists "components/shared/user-nav.tsx" "$output_file"
}

collect_laporan_module() {
    local output_file=$1
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collecting: ${YELLOW}Laporan Module${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    
    echo -e "${BLUE}📂 App Routes...${NC}"
    collect_folder_if_exists "app/(dashboard)/laporan" "$output_file"
    
    echo -e "${BLUE}📎 Additional Components...${NC}"
    collect_if_exists "components/widgets/statistics-widget.tsx" "$output_file"
    collect_if_exists "components/widgets/recent-activity.tsx" "$output_file"
    collect_if_exists "lib/api/log.api.ts" "$output_file"
    collect_if_exists "types/entities/log-aktivitas.ts" "$output_file"
    collect_if_exists "types/dto/log-aktivitas.dto.ts" "$output_file"
}

collect_auth_module() {
    local output_file=$1
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collecting: ${YELLOW}Auth Module${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    
    echo -e "${BLUE}📂 App Routes...${NC}"
    collect_folder_if_exists "app/(auth)" "$output_file"
    
    echo -e "${BLUE}🔌 API & Services...${NC}"
    collect_if_exists "lib/api/auth.api.ts" "$output_file"
    collect_if_exists "lib/hooks/use-auth.ts" "$output_file"
    collect_if_exists "lib/stores/auth.store.ts" "$output_file"
    collect_if_exists "lib/schemas/auth.schema.ts" "$output_file"
    
    echo -e "${BLUE}📝 Types...${NC}"
    collect_if_exists "types/auth.ts" "$output_file"
    collect_if_exists "types/entities/user.ts" "$output_file"
    
    echo -e "${BLUE}🎨 Components...${NC}"
    collect_if_exists "components/providers/auth-provider.tsx" "$output_file"
    collect_if_exists "components/shared/user-nav.tsx" "$output_file"
    collect_if_exists "components/shared/user-avatar.tsx" "$output_file"
    
    echo -e "${BLUE}⚙️ API Routes...${NC}"
    collect_if_exists "app/api/auth/set-cookie/route.ts" "$output_file"
}

collect_dashboard_module() {
    local output_file=$1
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collecting: ${YELLOW}Dashboard Module${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    
    echo -e "${BLUE}📂 Main Pages...${NC}"
    collect_if_exists "app/page.tsx" "$output_file"
    collect_if_exists "app/(dashboard)/page.tsx" "$output_file"
    collect_if_exists "app/(dashboard)/layout.tsx" "$output_file"
    collect_if_exists "app/dashboard/page.tsx" "$output_file"
    collect_if_exists "app/dashboard/layout.tsx" "$output_file"
    
    echo -e "${BLUE}🎨 Layout Components...${NC}"
    collect_folder_if_exists "components/layouts" "$output_file"
    
    echo -e "${BLUE}📊 Widget Components...${NC}"
    collect_folder_if_exists "components/widgets" "$output_file"
    
    echo -e "${BLUE}🎴 Dashboard Cards...${NC}"
    collect_if_exists "components/cards/stats-card.tsx" "$output_file"
    
    echo -e "${BLUE}⚙️ Config...${NC}"
    collect_if_exists "lib/config/navigation.ts" "$output_file"
    collect_if_exists "lib/config/constants.ts" "$output_file"
}

collect_core_infrastructure() {
    local output_file=$1
    
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Collecting: ${YELLOW}Core Infrastructure${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    
    # Root Level
    echo -e "${BLUE}📂 Root Configuration...${NC}"
    collect_if_exists "app/layout.tsx" "$output_file"
    collect_if_exists "app/page.tsx" "$output_file"
    collect_if_exists "app/providers.tsx" "$output_file"
    collect_if_exists "app/globals.css" "$output_file"
    collect_if_exists "app/not-found.tsx" "$output_file"
    collect_if_exists "app/403/page.tsx" "$output_file"
    collect_if_exists "middleware.ts" "$output_file"
    
    # Shared Components
    echo -e "${BLUE}🎨 Shared Components...${NC}"
    collect_folder_if_exists "components/shared" "$output_file"
    collect_folder_if_exists "components/modals" "$output_file"
    collect_if_exists "components/tables/table-pagination.tsx" "$output_file"
    collect_if_exists "components/forms/form-field-wrapper.tsx" "$output_file"
    
    # Utils & Config
    echo -e "${BLUE}⚙️ Utils & Configuration...${NC}"
    collect_folder_if_exists "lib/utils" "$output_file"
    collect_folder_if_exists "lib/config" "$output_file"
    
    # Base Types
    echo -e "${BLUE}📝 Base Types...${NC}"
    collect_if_exists "types/api.ts" "$output_file"
    collect_if_exists "types/enums.ts" "$output_file"
    collect_if_exists "types/index.ts" "$output_file"
    collect_if_exists "types/entities/base.ts" "$output_file"
    
    # API Client
    echo -e "${BLUE}🔌 API Client...${NC}"
    collect_if_exists "lib/api/client.ts" "$output_file"
    
    # UI Components Library
    echo -e "${BLUE}🎨 UI Components Library...${NC}"
    collect_folder_if_exists "components/ui" "$output_file"
    
    # Additional Hooks
    echo -e "${BLUE}🪝 Common Hooks...${NC}"
    collect_if_exists "lib/hooks/use-debounce.ts" "$output_file"
    collect_if_exists "lib/hooks/use-filter.ts" "$output_file"
    collect_if_exists "lib/hooks/use-media-query.ts" "$output_file"
    collect_if_exists "lib/hooks/use-mobile.ts" "$output_file"
    collect_if_exists "lib/hooks/use-pagination.ts" "$output_file"
    collect_if_exists "lib/hooks/use-toast.ts" "$output_file"
    
    # Store Index
    echo -e "${BLUE}📦 Store Configuration...${NC}"
    collect_if_exists "lib/stores/index.ts" "$output_file"
    collect_if_exists "lib/stores/ui.store.ts" "$output_file"
    
    # Schema Index
    echo -e "${BLUE}✅ Schema Index...${NC}"
    collect_if_exists "lib/schemas/index.ts" "$output_file"
}

#!/bin/bash

# ============================================================================
# FIRMA HUKUM - MODULE FLOW COLLECTION SCRIPT v2.0
# PART 2: Main Execution Logic & Menu Handlers
# Pastikan Part 1 sudah di-source atau gabung dengan Part 1
# ============================================================================

# Source Part 1 jika dipisah (comment jika digabung)
# source ./collect-modules-part1.sh

# ============================================================================
# CUSTOM SELECTION FUNCTION
# ============================================================================

custom_selection() {
    local output_file="$OUTPUT_DIR/firma-custom-modules.txt"
    
    echo ""
    echo -e "${CYAN}Select modules (comma-separated):${NC}"
    echo -e "${YELLOW}1${NC}=Konflik  ${YELLOW}2${NC}=Perkara  ${YELLOW}3${NC}=Klien  ${YELLOW}4${NC}=Dokumen  ${YELLOW}5${NC}=Tugas"
    echo -e "${YELLOW}6${NC}=Sidang  ${YELLOW}7${NC}=Tim  ${YELLOW}8${NC}=Laporan  ${YELLOW}9${NC}=Auth  ${YELLOW}10${NC}=Dashboard  ${YELLOW}11${NC}=Core"
    echo ""
    echo -ne "${GREEN}Your selection: ${NC}"
    read -r selections
    
    # Create header
    rm -f "$output_file"
    cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - CUSTOM MODULES
Generated: $(date)
Selected Modules: $selections
================================================

EOF
    
    # Parse selections
    IFS=',' read -ra SELECTED <<< "$selections"
    
    for sel in "${SELECTED[@]}"; do
        sel=$(echo "$sel" | xargs)
        case $sel in
            1) collect_module "Konflik Module" "konflik" "$output_file" ;;
            2) 
                collect_module "Perkara Module" "perkara" "$output_file"
                collect_perkara_additional "$output_file"
                ;;
            3) collect_module "Klien Module" "klien" "$output_file" ;;
            4) 
                collect_module "Dokumen Module" "dokumen" "$output_file"
                collect_dokumen_additional "$output_file"
                ;;
            5) 
                collect_module "Tugas Module" "tugas" "$output_file"
                collect_tugas_additional "$output_file"
                ;;
            6) 
                collect_module "Sidang Module" "sidang" "$output_file"
                collect_sidang_additional "$output_file"
                ;;
            7) 
                collect_module "Tim Module" "tim" "$output_file"
                collect_tim_additional "$output_file"
                ;;
            8) collect_laporan_module "$output_file" ;;
            9) collect_auth_module "$output_file" ;;
            10) collect_dashboard_module "$output_file" ;;
            11) collect_core_infrastructure "$output_file" ;;
            *) echo -e "${RED}Invalid selection: $sel${NC}" ;;
        esac
    done
    
    # Footer
    echo "" >> "$output_file"
    echo "================================================" >> "$output_file"
    echo "END OF CUSTOM MODULES COLLECTION" >> "$output_file"
    echo "================================================" >> "$output_file"
    
    show_statistics "$output_file"
}

# ============================================================================
# COLLECT ALL MODULES FUNCTION
# ============================================================================

collect_all_modules() {
    local output_file="$OUTPUT_DIR/all-modules-complete.txt"
    
    cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - ALL MODULES COMPLETE
Generated: $(date)
Complete Feature Modules + Core Infrastructure
================================================

EOF
    
    # Step 1: Core Infrastructure
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 1/11: Core Infrastructure                    ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_core_infrastructure "$output_file"
    
    # Step 2: Auth Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 2/11: Auth Module                            ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_auth_module "$output_file"
    
    # Step 3: Dashboard Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 3/11: Dashboard Module                       ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_dashboard_module "$output_file"
    
    # Step 4: Konflik Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 4/11: Konflik Module                         ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Konflik Module" "konflik" "$output_file"
    
    # Step 5: Perkara Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 5/11: Perkara Module                         ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Perkara Module" "perkara" "$output_file"
    collect_perkara_additional "$output_file"
    
    # Step 6: Klien Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 6/11: Klien Module                           ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Klien Module" "klien" "$output_file"
    
    # Step 7: Dokumen Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 7/11: Dokumen Module                         ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Dokumen Module" "dokumen" "$output_file"
    collect_dokumen_additional "$output_file"
    
    # Step 8: Tugas Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 8/11: Tugas Module                           ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Tugas Module" "tugas" "$output_file"
    collect_tugas_additional "$output_file"
    
    # Step 9: Sidang Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 9/11: Sidang Module                          ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Sidang Module" "sidang" "$output_file"
    collect_sidang_additional "$output_file"
    
    # Step 10: Tim Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 10/11: Tim Module                            ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_module "Tim Module" "tim" "$output_file"
    collect_tim_additional "$output_file"
    
    # Step 11: Laporan Module
    echo ""
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  Step 11/11: Laporan Module                        ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    collect_laporan_module "$output_file"
    
    # Check for Pengaturan Module (if exists)
    if [ -d "$PROJECT_ROOT/app/(dashboard)/pengaturan" ]; then
        echo ""
        echo -e "${CYAN}📂 Found additional: Pengaturan Module${NC}"
        collect_folder_if_exists "app/(dashboard)/pengaturan" "$output_file"
    fi
    
    # Footer
    echo "" >> "$output_file"
    echo "================================================" >> "$output_file"
    echo "END OF ALL MODULES COLLECTION" >> "$output_file"
    echo "Generated: $(date)" >> "$output_file"
    echo "================================================" >> "$output_file"
    
    show_statistics "$output_file"
}

# ============================================================================
# MAIN EXECUTION FUNCTION
# ============================================================================

main() {
    show_header
    
    # Check if base path exists
    if [ ! -d "$PROJECT_ROOT" ]; then
        echo -e "${RED}ERROR: Project path not found: $PROJECT_ROOT${NC}"
        echo -e "${YELLOW}Please update PROJECT_ROOT variable in the script${NC}"
        exit 1
    fi
    
    # Create output directory
    mkdir -p "$OUTPUT_DIR"
    
    # Show menu
    show_main_menu
    echo -ne "${GREEN}Enter your choice: ${NC}"
    read -r choice
    
    local output_file=""
    
    case $choice in
        1)
            output_file="$OUTPUT_DIR/module-konflik.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - KONFLIK MODULE
Generated: $(date)
Module: Conflict of Interest Management
================================================

EOF
            collect_module "Konflik Module" "konflik" "$output_file"
            ;;
            
        2)
            output_file="$OUTPUT_DIR/module-perkara.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - PERKARA MODULE
Generated: $(date)
Module: Case Management System
================================================

EOF
            collect_module "Perkara Module" "perkara" "$output_file"
            collect_perkara_additional "$output_file"
            ;;
            
        3)
            output_file="$OUTPUT_DIR/module-klien.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - KLIEN MODULE
Generated: $(date)
Module: Client Management System
================================================

EOF
            collect_module "Klien Module" "klien" "$output_file"
            ;;
            
        4)
            output_file="$OUTPUT_DIR/module-dokumen.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - DOKUMEN MODULE
Generated: $(date)
Module: Document Management System
================================================

EOF
            collect_module "Dokumen Module" "dokumen" "$output_file"
            collect_dokumen_additional "$output_file"
            ;;
            
        5)
            output_file="$OUTPUT_DIR/module-tugas.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - TUGAS MODULE
Generated: $(date)
Module: Task Management System
================================================

EOF
            collect_module "Tugas Module" "tugas" "$output_file"
            collect_tugas_additional "$output_file"
            ;;
            
        6)
            output_file="$OUTPUT_DIR/module-sidang.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - SIDANG MODULE
Generated: $(date)
Module: Court Hearing Management
================================================

EOF
            collect_module "Sidang Module" "sidang" "$output_file"
            collect_sidang_additional "$output_file"
            ;;
            
        7)
            output_file="$OUTPUT_DIR/module-tim.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - TIM MODULE
Generated: $(date)
Module: Team Management System
================================================

EOF
            collect_module "Tim Module" "tim" "$output_file"
            collect_tim_additional "$output_file"
            ;;
            
        8)
            output_file="$OUTPUT_DIR/module-laporan.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - LAPORAN MODULE
Generated: $(date)
Module: Reports & Analytics System
================================================

EOF
            collect_laporan_module "$output_file"
            ;;
            
        9)
            output_file="$OUTPUT_DIR/module-auth.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - AUTH MODULE
Generated: $(date)
Module: Authentication & Authorization
================================================

EOF
            collect_auth_module "$output_file"
            ;;
            
        10)
            output_file="$OUTPUT_DIR/module-dashboard.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - DASHBOARD MODULE
Generated: $(date)
Module: Main Dashboard & Layout
================================================

EOF
            collect_dashboard_module "$output_file"
            ;;
            
        11)
            output_file="$OUTPUT_DIR/module-core-infrastructure.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - CORE INFRASTRUCTURE
Generated: $(date)
Module: Core App Configuration & Shared Resources
================================================

EOF
            collect_core_infrastructure "$output_file"
            ;;
            
        12)
            collect_all_modules
            echo ""
            echo -e "${GREEN}✨ All modules collected successfully!${NC}"
            echo ""
            exit 0
            ;;
            
        13)
            custom_selection
            echo ""
            echo -e "${GREEN}✨ Custom selection completed successfully!${NC}"
            echo ""
            exit 0
            ;;
            
        0)
            echo -e "${YELLOW}Exiting...${NC}"
            exit 0
            ;;
            
        *)
            echo -e "${RED}Invalid choice! Please select 0-13${NC}"
            exit 1
            ;;
    esac
    
    # Show statistics if output file was created
    if [ -n "$output_file" ]; then
        echo "" >> "$output_file"
        echo "================================================" >> "$output_file"
        echo "END OF MODULE COLLECTION" >> "$output_file"
        echo "Generated: $(date)" >> "$output_file"
        echo "================================================" >> "$output_file"
        
        show_statistics "$output_file"
    fi
    
    echo ""
    echo -e "${GREEN}✨ Process completed successfully!${NC}"
    echo ""
}

# ============================================================================
# SCRIPT EXECUTION
# ============================================================================

# Run main function
main "$@"