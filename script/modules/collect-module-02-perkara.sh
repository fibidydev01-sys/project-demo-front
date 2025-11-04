#!/bin/bash

# ============================================================================
# MODULE 02: PERKARA (Case Management)
# ============================================================================

GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

PROJECT_ROOT="d:/PROJECT/FIRMA-HUKUM/client/src"
OUTPUT_DIR="collections/modules"
OUTPUT_FILE="$OUTPUT_DIR/module-02-perkara.txt"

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
    
    for ext in ts tsx js jsx css; do
        for file in "$full_path"/*.$ext; do
            if [ -f "$file" ]; then
                local filename=$(basename "$file")
                should_skip_file "$filename" && continue
                process_file "$file" "$output_file" "$PROJECT_ROOT"
            fi
        done
    done
    
    for subdir in "$full_path"/*; do
        if [ -d "$subdir" ]; then
            for ext in ts tsx js jsx css; do
                for file in "$subdir"/*.$ext; do
                    if [ -f "$file" ]; then
                        local filename=$(basename "$file")
                        should_skip_file "$filename" && continue
                        process_file "$file" "$output_file" "$PROJECT_ROOT"
                    fi
                done
            done
        fi
    done
    
    return 0
}

main() {
    echo -e "${CYAN}╔════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║  MODULE 02: PERKARA (Case Management)             ║${NC}"
    echo -e "${CYAN}╚════════════════════════════════════════════════════╝${NC}"
    echo ""
    
    if [ ! -d "$PROJECT_ROOT" ]; then
        echo -e "${RED}ERROR: Project path not found: $PROJECT_ROOT${NC}"
        exit 1
    fi
    
    mkdir -p "$OUTPUT_DIR"
    rm -f "$OUTPUT_FILE"
    
    cat > "$OUTPUT_FILE" << EOF
================================================
FIRMA HUKUM CLIENT - MODULE 02: PERKARA
Generated: $(date)
Module: Case Management System
================================================

EOF
    
    echo -e "${BLUE}📂 App Routes...${NC}"
    collect_folder_if_exists "app/(dashboard)/perkara" "$OUTPUT_FILE"
    
    echo -e "${BLUE}📝 Types & Interfaces...${NC}"
    collect_if_exists "types/entities/perkara.ts" "$OUTPUT_FILE"
    collect_if_exists "types/dto/perkara.dto.ts" "$OUTPUT_FILE"
    
    echo -e "${BLUE}🔌 API Layer...${NC}"
    collect_if_exists "lib/api/perkara.api.ts" "$OUTPUT_FILE"
    
    echo -e "${BLUE}🪝 Custom Hooks...${NC}"
    collect_if_exists "lib/hooks/use-perkara.ts" "$OUTPUT_FILE"
    
    echo -e "${BLUE}📦 State Stores...${NC}"
    collect_if_exists "lib/stores/perkara.store.ts" "$OUTPUT_FILE"
    
    echo -e "${BLUE}✅ Validation Schemas...${NC}"
    collect_if_exists "lib/schemas/perkara.schema.ts" "$OUTPUT_FILE"
    
    echo -e "${BLUE}📋 Form Components...${NC}"
    collect_if_exists "components/forms/perkara-form.tsx" "$OUTPUT_FILE"
    
    echo -e "${BLUE}📊 Table Components...${NC}"
    collect_if_exists "components/tables/perkara-table.tsx" "$OUTPUT_FILE"
    
    echo -e "${BLUE}🎴 Card Components...${NC}"
    collect_if_exists "components/cards/perkara-card.tsx" "$OUTPUT_FILE"
    
    echo ""
    echo -e "${CYAN}📎 Additional Perkara Components...${NC}"
    
    echo -e "${BLUE}  → Catatan (Notes)...${NC}"
    collect_if_exists "components/forms/catatan-form.tsx" "$OUTPUT_FILE"
    collect_if_exists "lib/api/catatan.api.ts" "$OUTPUT_FILE"
    collect_if_exists "types/entities/catatan.ts" "$OUTPUT_FILE"
    collect_if_exists "types/dto/catatan.dto.ts" "$OUTPUT_FILE"
    collect_if_exists "lib/schemas/catatan.schema.ts" "$OUTPUT_FILE"
    
    echo -e "${BLUE}  → Tim Perkara...${NC}"
    collect_if_exists "components/forms/tim-perkara-form.tsx" "$OUTPUT_FILE"
    collect_if_exists "lib/api/tim.api.ts" "$OUTPUT_FILE"
    collect_if_exists "types/entities/tim-perkara.ts" "$OUTPUT_FILE"
    collect_if_exists "types/dto/tim-perkara.dto.ts" "$OUTPUT_FILE"
    
    echo "" >> "$OUTPUT_FILE"
    echo "================================================" >> "$OUTPUT_FILE"
    echo "END OF MODULE 02: PERKARA" >> "$OUTPUT_FILE"
    echo "================================================" >> "$OUTPUT_FILE"
    
    echo ""
    echo -e "${GREEN}✅ Module 02: PERKARA collected successfully!${NC}"
    echo -e "Output: ${BLUE}$OUTPUT_FILE${NC}"
    
    if command -v wc &> /dev/null; then
        local total_lines=$(wc -l < "$OUTPUT_FILE" 2>/dev/null || echo "0")
        local file_count=$(grep -c "^FILE:" "$OUTPUT_FILE" 2>/dev/null || echo "0")
        echo -e "Files: ${YELLOW}$file_count${NC} | Lines: ${YELLOW}$total_lines${NC}"
    fi
    echo ""
}

main "$@"