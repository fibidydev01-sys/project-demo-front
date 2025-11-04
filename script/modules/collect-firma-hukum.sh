#!/bin/bash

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
OUTPUT_DIR="collections"

# Function untuk menampilkan header
show_header() {
    clear
    echo -e "${BLUE}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║    Firma Hukum Client Collection v1.3             ║${NC}"
    echo -e "${BLUE}║    Next.js App Structure Collection System        ║${NC}"
    echo -e "${BLUE}║    (Auto-skip components/ui + Fixed Middleware)   ║${NC}"
    echo -e "${BLUE}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function untuk menampilkan menu utama
show_main_menu() {
    echo -e "${CYAN}╔══════════════════ APP ROUTES ════════════════════╗${NC}"
    echo -e "${YELLOW} 1.${NC} Auth Routes (Login & Register)"
    echo -e "${YELLOW} 2.${NC} Dashboard Routes (Main Dashboard)"
    echo -e "${YELLOW} 3.${NC} Klien Module (Client Management)"
    echo -e "${YELLOW} 4.${NC} Perkara Module (Case Management)"
    echo -e "${YELLOW} 5.${NC} Dokumen Module (Document Management)"
    echo -e "${YELLOW} 6.${NC} Tugas Module (Task Management)"
    echo -e "${YELLOW} 7.${NC} Sidang Module (Court Schedule)"
    echo -e "${YELLOW} 8.${NC} Konflik Module (Conflict Check)"
    echo -e "${YELLOW} 9.${NC} Tim Module (Team Management)"
    echo -e "${YELLOW}10.${NC} Laporan Module (Reports)"
    echo -e "${YELLOW}11.${NC} Pengaturan Module (Settings)"
    echo -e "${CYAN}╠═══════════════════ COMPONENTS ═══════════════════╣${NC}"
    echo -e "${YELLOW}12.${NC} All Components ${MAGENTA}(skip ui/)${NC}"
    echo -e "${YELLOW}13.${NC} Cards Components"
    echo -e "${YELLOW}14.${NC} Forms Components"
    echo -e "${YELLOW}15.${NC} Tables Components"
    echo -e "${YELLOW}16.${NC} Layout Components (Header, Sidebar)"
    echo -e "${YELLOW}17.${NC} Shared Components (Badges, Search, etc)"
    echo -e "${YELLOW}18.${NC} Modals Components (Dialogs)"
    echo -e "${YELLOW}19.${NC} Widgets Components"
    echo -e "${CYAN}╠═══════════════ LIB & UTILITIES ══════════════════╣${NC}"
    echo -e "${YELLOW}20.${NC} API Layer (All API Services)"
    echo -e "${YELLOW}21.${NC} Hooks (Custom React Hooks)"
    echo -e "${YELLOW}22.${NC} Stores (State Management)"
    echo -e "${YELLOW}23.${NC} Schemas (Validation Schemas)"
    echo -e "${YELLOW}24.${NC} Types (TypeScript Definitions)"
    echo -e "${YELLOW}25.${NC} Utils & Config"
    echo -e "${CYAN}╠═══════════════ QUICK OPTIONS ════════════════════╣${NC}"
    echo -e "${YELLOW}26.${NC} Collect ALL ${MAGENTA}(skip ui/)${NC}"
    echo -e "${YELLOW}27.${NC} Collect All App Routes"
    echo -e "${YELLOW}28.${NC} Collect All Lib"
    echo -e "${YELLOW}29.${NC} Custom Selection (Multiple)"
    echo -e "${CYAN}╠══════════════════════════════════════════════════╣${NC}"
    echo -e "${YELLOW} 0.${NC} Exit"
    echo -e "${CYAN}╚══════════════════════════════════════════════════╝${NC}"
    echo ""
}

# Function untuk check dan skip direktori
should_skip_directory() {
    local dir=$1
    local relative_dir=${dir#$2/}
    
    # Skip standard build directories
    [[ "$relative_dir" == *"node_modules"* ]] && return 0
    [[ "$relative_dir" == *"dist"* ]] && return 0
    [[ "$relative_dir" == *"build"* ]] && return 0
    [[ "$relative_dir" == *".next"* ]] && return 0
    [[ "$relative_dir" == ".git"* ]] && return 0
    
    # SKIP components/ui (auto-generated shadcn/ui)
    [[ "$relative_dir" == "components/ui"* ]] && return 0
    
    return 1
}

# Function untuk check dan skip file
should_skip_file() {
    local filename=$1
    
    [[ "$filename" == ".gitkeep" ]] && return 0
    [[ "$filename" == *.spec.ts ]] && return 0
    [[ "$filename" == *.spec.tsx ]] && return 0
    [[ "$filename" == *.test.ts ]] && return 0
    [[ "$filename" == *.test.tsx ]] && return 0
    [[ "$filename" == ".env" ]] && return 0
    [[ "$filename" == ".env.local" ]] && return 0
    [[ "$filename" == ".env.development" ]] && return 0
    [[ "$filename" == ".env.production" ]] && return 0
    [[ "$filename" == "package-lock.json" ]] && return 0
    [[ "$filename" == "yarn.lock" ]] && return 0
    [[ "$filename" == "pnpm-lock.yaml" ]] && return 0
    [[ "$filename" == "favicon.ico" ]] && return 0
    
    return 1
}

# Function untuk memproses file
process_file() {
    local file=$1
    local output_file=$2
    local base_path=$3
    local relative_path=${file#$base_path/}
    
    echo -e "${GREEN}  ✓ Processing: $relative_path${NC}"
    
    echo "================================================" >> "$output_file"
    echo "FILE: $relative_path" >> "$output_file"
    echo "================================================" >> "$output_file"
    echo "" >> "$output_file"
    
    cat "$file" >> "$output_file"
    
    echo "" >> "$output_file"
    echo "" >> "$output_file"
}

# Function untuk memproses direktori
process_directory() {
    local dir=$1
    local output_file=$2
    local base_path=$3
    
    should_skip_directory "$dir" "$base_path" && return
    
    # Process common file types for Next.js/React
    for ext in ts tsx js jsx json yml yaml md html css scss sass mjs; do
        for file in "$dir"/*.$ext; do
            if [ -f "$file" ]; then
                local filename=$(basename "$file")
                should_skip_file "$filename" && continue
                process_file "$file" "$output_file" "$base_path"
            fi
        done
    done
    
    # Process subdirectories
    for subdir in "$dir"/*; do
        if [ -d "$subdir" ]; then
            process_directory "$subdir" "$output_file" "$base_path"
        fi
    done
}

# Function untuk collect folder
collect_folder() {
    local folder_name=$1
    local folder_path=$2
    local output_file=$3
    
    echo ""
    echo -e "${YELLOW}📂 Collecting: $folder_name${NC}"
    
    if [ ! -d "$folder_path" ]; then
        echo -e "${RED}  ✗ Path not found: $folder_path${NC}"
        return 1
    fi
    
    echo "" >> "$output_file"
    echo "################################################" >> "$output_file"
    echo "#  FOLDER: $folder_name" >> "$output_file"
    echo "#  Path: ${folder_path#$PROJECT_ROOT/}" >> "$output_file"
    echo "################################################" >> "$output_file"
    echo "" >> "$output_file"
    
    process_directory "$folder_path" "$output_file" "$PROJECT_ROOT"
    
    echo -e "${GREEN}  ✓ Completed: $folder_name${NC}"
    return 0
}

# Function untuk collect specific files
collect_files() {
    local description=$1
    local output_file=$2
    shift 2
    local files=("$@")
    
    echo ""
    echo -e "${YELLOW}📄 Collecting: $description${NC}"
    
    echo "" >> "$output_file"
    echo "################################################" >> "$output_file"
    echo "#  $description" >> "$output_file"
    echo "################################################" >> "$output_file"
    echo "" >> "$output_file"
    
    for file in "${files[@]}"; do
        local full_path="$PROJECT_ROOT/$file"
        if [ -f "$full_path" ]; then
            process_file "$full_path" "$output_file" "$PROJECT_ROOT"
        else
            echo -e "${RED}  ✗ File not found: $file${NC}"
        fi
    done
    
    echo -e "${GREEN}  ✓ Completed: $description${NC}"
}

# Function untuk show statistics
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
        echo -e "${MAGENTA}Note: components/ui/ skipped (auto-generated)${NC}"
    fi
}

# Function untuk custom selection
custom_selection() {
    local output_file="$OUTPUT_DIR/firma-hukum-custom.txt"
    
    echo ""
    echo -e "${CYAN}Select modules/components (comma-separated):${NC}"
    echo ""
    echo -e "${YELLOW}APP ROUTES:${NC}"
    echo -e "${YELLOW}1${NC}=Auth  ${YELLOW}2${NC}=Dashboard  ${YELLOW}3${NC}=Klien  ${YELLOW}4${NC}=Perkara  ${YELLOW}5${NC}=Dokumen  ${YELLOW}6${NC}=Tugas"
    echo -e "${YELLOW}7${NC}=Sidang  ${YELLOW}8${NC}=Konflik  ${YELLOW}9${NC}=Tim  ${YELLOW}10${NC}=Laporan  ${YELLOW}11${NC}=Pengaturan"
    echo ""
    echo -e "${YELLOW}COMPONENTS:${NC}"
    echo -e "${YELLOW}12${NC}=AllComponents${MAGENTA}(skip ui)${NC}  ${YELLOW}13${NC}=Cards  ${YELLOW}14${NC}=Forms  ${YELLOW}15${NC}=Tables"
    echo -e "${YELLOW}16${NC}=Layouts  ${YELLOW}17${NC}=Shared  ${YELLOW}18${NC}=Modals  ${YELLOW}19${NC}=Widgets"
    echo ""
    echo -e "${YELLOW}LIB:${NC}"
    echo -e "${YELLOW}20${NC}=API  ${YELLOW}21${NC}=Hooks  ${YELLOW}22${NC}=Stores  ${YELLOW}23${NC}=Schemas  ${YELLOW}24${NC}=Types  ${YELLOW}25${NC}=Utils"
    echo ""
    echo -ne "${GREEN}Your selection: ${NC}"
    read -r selections
    
    # Create header
    rm -f "$output_file"
    cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - CUSTOM COLLECTION
Generated: $(date)
Selected Components: $selections
Note: components/ui/ auto-skipped
================================================

EOF
    
    # Parse selections
    IFS=',' read -ra SELECTED <<< "$selections"
    
    for sel in "${SELECTED[@]}"; do
        sel=$(echo "$sel" | xargs)
        case $sel in
            1) collect_folder "AUTH ROUTES" "$PROJECT_ROOT/app/(auth)" "$output_file" ;;
            2) 
                collect_files "DASHBOARD MAIN" "$output_file" \
                    "app/(dashboard)/page.tsx" \
                    "app/(dashboard)/layout.tsx"
                ;;
            3) collect_folder "KLIEN MODULE" "$PROJECT_ROOT/app/(dashboard)/klien" "$output_file" ;;
            4) collect_folder "PERKARA MODULE" "$PROJECT_ROOT/app/(dashboard)/perkara" "$output_file" ;;
            5) collect_folder "DOKUMEN MODULE" "$PROJECT_ROOT/app/(dashboard)/dokumen" "$output_file" ;;
            6) collect_folder "TUGAS MODULE" "$PROJECT_ROOT/app/(dashboard)/tugas" "$output_file" ;;
            7) collect_folder "SIDANG MODULE" "$PROJECT_ROOT/app/(dashboard)/sidang" "$output_file" ;;
            8) collect_folder "KONFLIK MODULE" "$PROJECT_ROOT/app/(dashboard)/konflik" "$output_file" ;;
            9) collect_folder "TIM MODULE" "$PROJECT_ROOT/app/(dashboard)/tim" "$output_file" ;;
            10) collect_folder "LAPORAN MODULE" "$PROJECT_ROOT/app/(dashboard)/laporan" "$output_file" ;;
            11) collect_folder "PENGATURAN MODULE" "$PROJECT_ROOT/app/(dashboard)/pengaturan" "$output_file" ;;
            12) collect_folder "ALL COMPONENTS (skip ui/)" "$PROJECT_ROOT/components" "$output_file" ;;
            13) collect_folder "CARDS COMPONENTS" "$PROJECT_ROOT/components/cards" "$output_file" ;;
            14) collect_folder "FORMS COMPONENTS" "$PROJECT_ROOT/components/forms" "$output_file" ;;
            15) collect_folder "TABLES COMPONENTS" "$PROJECT_ROOT/components/tables" "$output_file" ;;
            16) collect_folder "LAYOUT COMPONENTS" "$PROJECT_ROOT/components/layouts" "$output_file" ;;
            17) collect_folder "SHARED COMPONENTS" "$PROJECT_ROOT/components/shared" "$output_file" ;;
            18) collect_folder "MODALS COMPONENTS" "$PROJECT_ROOT/components/modals" "$output_file" ;;
            19) collect_folder "WIDGETS COMPONENTS" "$PROJECT_ROOT/components/widgets" "$output_file" ;;
            20) collect_folder "API LAYER" "$PROJECT_ROOT/lib/api" "$output_file" ;;
            21) 
                collect_folder "CUSTOM HOOKS" "$PROJECT_ROOT/lib/hooks" "$output_file"
                ;;
            22) collect_folder "STATE STORES" "$PROJECT_ROOT/lib/stores" "$output_file" ;;
            23) collect_folder "SCHEMAS" "$PROJECT_ROOT/lib/schemas" "$output_file" ;;
            24) collect_folder "TYPES" "$PROJECT_ROOT/types" "$output_file" ;;
            25) 
                collect_folder "UTILS" "$PROJECT_ROOT/lib/utils" "$output_file"
                collect_folder "CONFIG" "$PROJECT_ROOT/lib/config" "$output_file"
                ;;
            *) echo -e "${RED}Invalid selection: $sel${NC}" ;;
        esac
    done
    
    # Footer
    echo "" >> "$output_file"
    echo "================================================" >> "$output_file"
    echo "END OF CUSTOM COLLECTION" >> "$output_file"
    echo "================================================" >> "$output_file"
    
    show_statistics "$output_file"
}

# Main execution
main() {
    show_header
    
    # Check if base path exists
    if [ ! -d "$PROJECT_ROOT" ]; then
        echo -e "${RED}ERROR: Project path not found: $PROJECT_ROOT${NC}"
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
            output_file="$OUTPUT_DIR/firma-auth-routes.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - AUTH ROUTES
Generated: $(date)
Routes: Login & Register
================================================

EOF
            collect_folder "AUTH ROUTES" "$PROJECT_ROOT/app/(auth)" "$output_file"
            ;;
        2)
            output_file="$OUTPUT_DIR/firma-dashboard-main.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - DASHBOARD MAIN
Generated: $(date)
Main Dashboard Page & Layout
================================================

EOF
            collect_files "DASHBOARD MAIN" "$output_file" \
                "app/(dashboard)/page.tsx" \
                "app/(dashboard)/layout.tsx"
            # Also collect legacy dashboard if exists
            if [ -d "$PROJECT_ROOT/app/dashboard" ]; then
                collect_folder "LEGACY DASHBOARD" "$PROJECT_ROOT/app/dashboard" "$output_file"
            fi
            ;;
        3)
            output_file="$OUTPUT_DIR/firma-klien-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - KLIEN MODULE
Generated: $(date)
Client Management Module
================================================

EOF
            collect_folder "KLIEN MODULE" "$PROJECT_ROOT/app/(dashboard)/klien" "$output_file"
            ;;
        4)
            output_file="$OUTPUT_DIR/firma-perkara-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - PERKARA MODULE
Generated: $(date)
Case Management Module
================================================

EOF
            collect_folder "PERKARA MODULE" "$PROJECT_ROOT/app/(dashboard)/perkara" "$output_file"
            ;;
        5)
            output_file="$OUTPUT_DIR/firma-dokumen-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - DOKUMEN MODULE
Generated: $(date)
Document Management Module
================================================

EOF
            collect_folder "DOKUMEN MODULE" "$PROJECT_ROOT/app/(dashboard)/dokumen" "$output_file"
            ;;
        6)
            output_file="$OUTPUT_DIR/firma-tugas-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - TUGAS MODULE
Generated: $(date)
Task Management Module
================================================

EOF
            collect_folder "TUGAS MODULE" "$PROJECT_ROOT/app/(dashboard)/tugas" "$output_file"
            ;;
        7)
            output_file="$OUTPUT_DIR/firma-sidang-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - SIDANG MODULE
Generated: $(date)
Court Schedule Module
================================================

EOF
            collect_folder "SIDANG MODULE" "$PROJECT_ROOT/app/(dashboard)/sidang" "$output_file"
            ;;
        8)
            output_file="$OUTPUT_DIR/firma-konflik-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - KONFLIK MODULE
Generated: $(date)
Conflict Check Module
================================================

EOF
            collect_folder "KONFLIK MODULE" "$PROJECT_ROOT/app/(dashboard)/konflik" "$output_file"
            ;;
        9)
            output_file="$OUTPUT_DIR/firma-tim-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - TIM MODULE
Generated: $(date)
Team Management Module
================================================

EOF
            collect_folder "TIM MODULE" "$PROJECT_ROOT/app/(dashboard)/tim" "$output_file"
            ;;
        10)
            output_file="$OUTPUT_DIR/firma-laporan-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - LAPORAN MODULE
Generated: $(date)
Reports Module
================================================

EOF
            collect_folder "LAPORAN MODULE" "$PROJECT_ROOT/app/(dashboard)/laporan" "$output_file"
            ;;
        11)
            output_file="$OUTPUT_DIR/firma-pengaturan-module.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - PENGATURAN MODULE
Generated: $(date)
Settings Module
================================================

EOF
            collect_folder "PENGATURAN MODULE" "$PROJECT_ROOT/app/(dashboard)/pengaturan" "$output_file"
            ;;
        12)
            output_file="$OUTPUT_DIR/firma-all-components.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - ALL COMPONENTS
Generated: $(date)
All React Components (skip ui/)
================================================

EOF
            collect_folder "ALL COMPONENTS" "$PROJECT_ROOT/components" "$output_file"
            ;;
        13)
            output_file="$OUTPUT_DIR/firma-cards.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - CARDS COMPONENTS
Generated: $(date)
================================================

EOF
            collect_folder "CARDS COMPONENTS" "$PROJECT_ROOT/components/cards" "$output_file"
            ;;
        14)
            output_file="$OUTPUT_DIR/firma-forms.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - FORMS COMPONENTS
Generated: $(date)
================================================

EOF
            collect_folder "FORMS COMPONENTS" "$PROJECT_ROOT/components/forms" "$output_file"
            ;;
        15)
            output_file="$OUTPUT_DIR/firma-tables.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - TABLES COMPONENTS
Generated: $(date)
================================================

EOF
            collect_folder "TABLES COMPONENTS" "$PROJECT_ROOT/components/tables" "$output_file"
            ;;
        16)
            output_file="$OUTPUT_DIR/firma-layouts.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - LAYOUT COMPONENTS
Generated: $(date)
Header, Sidebar, Dashboard Layout
================================================

EOF
            collect_folder "LAYOUT COMPONENTS" "$PROJECT_ROOT/components/layouts" "$output_file"
            ;;
        17)
            output_file="$OUTPUT_DIR/firma-shared.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - SHARED COMPONENTS
Generated: $(date)
Reusable Shared Components
================================================

EOF
            collect_folder "SHARED COMPONENTS" "$PROJECT_ROOT/components/shared" "$output_file"
            ;;
        18)
            output_file="$OUTPUT_DIR/firma-modals.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - MODALS COMPONENTS
Generated: $(date)
Dialog & Modal Components
================================================

EOF
            collect_folder "MODALS COMPONENTS" "$PROJECT_ROOT/components/modals" "$output_file"
            ;;
        19)
            output_file="$OUTPUT_DIR/firma-widgets.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - WIDGETS COMPONENTS
Generated: $(date)
Dashboard Widget Components
================================================

EOF
            collect_folder "WIDGETS COMPONENTS" "$PROJECT_ROOT/components/widgets" "$output_file"
            ;;
        20)
            output_file="$OUTPUT_DIR/firma-api.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - API LAYER
Generated: $(date)
All API Services
================================================

EOF
            collect_folder "API LAYER" "$PROJECT_ROOT/lib/api" "$output_file"
            ;;
        21)
            output_file="$OUTPUT_DIR/firma-hooks.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - CUSTOM HOOKS
Generated: $(date)
React Custom Hooks
================================================

EOF
            collect_folder "CUSTOM HOOKS" "$PROJECT_ROOT/lib/hooks" "$output_file"
            ;;
        22)
            output_file="$OUTPUT_DIR/firma-stores.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - STATE STORES
Generated: $(date)
State Management Stores
================================================

EOF
            collect_folder "STATE STORES" "$PROJECT_ROOT/lib/stores" "$output_file"
            ;;
        23)
            output_file="$OUTPUT_DIR/firma-schemas.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - VALIDATION SCHEMAS
Generated: $(date)
Zod Validation Schemas
================================================

EOF
            collect_folder "VALIDATION SCHEMAS" "$PROJECT_ROOT/lib/schemas" "$output_file"
            ;;
        24)
            output_file="$OUTPUT_DIR/firma-types.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - TYPE DEFINITIONS
Generated: $(date)
TypeScript Types & Interfaces
================================================

EOF
            collect_folder "TYPE DEFINITIONS" "$PROJECT_ROOT/types" "$output_file"
            ;;
        25)
            output_file="$OUTPUT_DIR/firma-utils-config.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - UTILS & CONFIG
Generated: $(date)
Utility Functions & Configuration
================================================

EOF
            collect_folder "UTILS" "$PROJECT_ROOT/lib/utils" "$output_file"
            collect_folder "CONFIG" "$PROJECT_ROOT/lib/config" "$output_file"
            ;;
        26)
            output_file="$OUTPUT_DIR/firma-complete.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - COMPLETE COLLECTION
Generated: $(date)
Full Client App Source Code
Note: components/ui/ skipped (auto-generated)
================================================

EOF
            # ROOT FILES (middleware.ts, etc)
            collect_files "ROOT FILES" "$output_file" \
                "middleware.ts"
            
            # App Routes - ALL MODULES
            collect_folder "AUTH ROUTES" "$PROJECT_ROOT/app/(auth)" "$output_file"
            collect_folder "DASHBOARD ROUTES" "$PROJECT_ROOT/app/(dashboard)" "$output_file"
            
            # Error pages
            if [ -d "$PROJECT_ROOT/app/403" ]; then
                collect_folder "ERROR PAGES" "$PROJECT_ROOT/app/403" "$output_file"
            fi
            
            # Legacy dashboard (if exists)
            if [ -d "$PROJECT_ROOT/app/dashboard" ]; then
                collect_folder "LEGACY DASHBOARD" "$PROJECT_ROOT/app/dashboard" "$output_file"
            fi
            
            # Root App Files
            collect_files "ROOT APP FILES" "$output_file" \
                "app/layout.tsx" \
                "app/page.tsx" \
                "app/providers.tsx" \
                "app/globals.css" \
                "app/not-found.tsx"
            
            # API Routes
            if [ -d "$PROJECT_ROOT/app/api" ]; then
                collect_folder "API ROUTES" "$PROJECT_ROOT/app/api" "$output_file"
            fi
            
            # Components (ui/ will be auto-skipped)
            collect_folder "COMPONENTS" "$PROJECT_ROOT/components" "$output_file"
            
            # Lib
            collect_folder "LIB" "$PROJECT_ROOT/lib" "$output_file"
            
            # Types
            collect_folder "TYPES" "$PROJECT_ROOT/types" "$output_file"
            ;;
        27)
            output_file="$OUTPUT_DIR/firma-all-routes.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - ALL APP ROUTES
Generated: $(date)
All Next.js App Routes
================================================

EOF
            # ROOT FILES
            collect_files "ROOT FILES" "$output_file" \
                "middleware.ts"
            
            collect_folder "AUTH ROUTES" "$PROJECT_ROOT/app/(auth)" "$output_file"
            collect_folder "DASHBOARD ROUTES" "$PROJECT_ROOT/app/(dashboard)" "$output_file"
            
            if [ -d "$PROJECT_ROOT/app/403" ]; then
                collect_folder "ERROR PAGES" "$PROJECT_ROOT/app/403" "$output_file"
            fi
            
            if [ -d "$PROJECT_ROOT/app/dashboard" ]; then
                collect_folder "LEGACY DASHBOARD" "$PROJECT_ROOT/app/dashboard" "$output_file"
            fi
            
            if [ -d "$PROJECT_ROOT/app/api" ]; then
                collect_folder "API ROUTES" "$PROJECT_ROOT/app/api" "$output_file"
            fi
            
            collect_files "ROOT APP FILES" "$output_file" \
                "app/layout.tsx" \
                "app/page.tsx" \
                "app/providers.tsx" \
                "app/globals.css" \
                "app/not-found.tsx"
            ;;
        28)
            output_file="$OUTPUT_DIR/firma-all-lib.txt"
            cat > "$output_file" << EOF
================================================
FIRMA HUKUM CLIENT - ALL LIB
Generated: $(date)
API, Hooks, Stores, Schemas, Utils, Config
================================================

EOF
            collect_folder "LIB" "$PROJECT_ROOT/lib" "$output_file"
            collect_folder "TYPES" "$PROJECT_ROOT/types" "$output_file"
            ;;
        29)
            custom_selection
            echo ""
            echo -e "${GREEN}✨ Process completed successfully!${NC}"
            echo ""
            exit 0
            ;;
        0)
            echo -e "${YELLOW}Exiting...${NC}"
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice!${NC}"
            exit 1
            ;;
    esac
    
    # Show statistics if output file was created
    if [ -n "$output_file" ]; then
        echo "" >> "$output_file"
        echo "================================================" >> "$output_file"
        echo "END OF COLLECTION" >> "$output_file"
        echo "================================================" >> "$output_file"
        
        show_statistics "$output_file"
    fi
    
    echo ""
    echo -e "${GREEN}✨ Process completed successfully!${NC}"
    echo ""
}

# Run main
main "$@"