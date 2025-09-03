#!/bin/bash

# VSCode Config Export - Backup Manager
# Manages backups of VSCode configurations with git-ignored storage

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Backup configuration
BACKUP_BASE_DIR="$(dirname "$0")/../backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

# Detect OS and set VSCode directory
if [[ "$OSTYPE" == "darwin"* ]]; then
    VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    VSCODE_USER_DIR="$HOME/.config/Code/User"
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
    VSCODE_USER_DIR="$APPDATA/Code/User"
else
    VSCODE_USER_DIR="$HOME/.config/Code/User"
fi

# Ensure backup directories exist
ensure_backup_dirs() {
    mkdir -p "$BACKUP_BASE_DIR"/{exports,installs,originals,archives}
}

# Create a backup of current VSCode configuration
create_backup() {
    local backup_type="$1"
    local backup_name="$2"
    
    if [ -z "$backup_type" ]; then
        backup_type="manual"
    fi
    
    if [ -z "$backup_name" ]; then
        backup_name="backup-$TIMESTAMP"
    fi
    
    local backup_dir="$BACKUP_BASE_DIR/$backup_type/$backup_name"
    
    echo -e "${BLUE}Creating backup: $backup_name${NC}"
    
    mkdir -p "$backup_dir"
    
    # Backup settings
    if [ -f "$VSCODE_USER_DIR/settings.json" ]; then
        cp "$VSCODE_USER_DIR/settings.json" "$backup_dir/"
        echo -e "${GREEN}✅ Backed up settings.json${NC}"
    else
        echo -e "${YELLOW}⚠️  settings.json not found${NC}"
    fi
    
    # Backup keybindings
    if [ -f "$VSCODE_USER_DIR/keybindings.json" ]; then
        cp "$VSCODE_USER_DIR/keybindings.json" "$backup_dir/"
        echo -e "${GREEN}✅ Backed up keybindings.json${NC}"
    else
        echo -e "${YELLOW}⚠️  keybindings.json not found${NC}"
    fi
    
    # Backup extensions list
    if command -v code >/dev/null 2>&1; then
        code --list-extensions > "$backup_dir/extensions.txt"
        code --list-extensions --show-versions > "$backup_dir/extensions-with-versions.txt"
        echo -e "${GREEN}✅ Backed up extensions list${NC}"
    else
        echo -e "${YELLOW}⚠️  VSCode CLI not available, skipping extensions backup${NC}"
    fi
    
    # Create metadata
    cat > "$backup_dir/backup-info.json" << EOF
{
  "timestamp": "$TIMESTAMP",
  "backup_type": "$backup_type",
  "backup_name": "$backup_name",
  "created_by": "$(whoami)",
  "system": "$(uname -s)",
  "vscode_version": "$(code --version 2>/dev/null | head -n1 || echo 'unknown')",
  "backup_dir": "$backup_dir"
}
EOF
    
    echo -e "${GREEN}✅ Backup created: $backup_dir${NC}"
    return 0
}

# List all backups
list_backups() {
    echo -e "${BLUE}Available Backups${NC}"
    echo "=================="
    
    for backup_type in exports installs originals archives manual; do
        local type_dir="$BACKUP_BASE_DIR/$backup_type"
        if [ -d "$type_dir" ] && [ -n "$(ls -A "$type_dir" 2>/dev/null)" ]; then
            echo -e "\n${YELLOW}$backup_type:${NC}"
            for backup_dir in "$type_dir"/*; do
                if [ -d "$backup_dir" ]; then
                    local backup_name=$(basename "$backup_dir")
                    local info_file="$backup_dir/backup-info.json"
                    
                    if [ -f "$info_file" ]; then
                        local timestamp=$(jq -r '.timestamp // "unknown"' "$info_file" 2>/dev/null || echo "unknown")
                        local created_by=$(jq -r '.created_by // "unknown"' "$info_file" 2>/dev/null || echo "unknown")
                        echo "  📁 $backup_name ($timestamp) - by $created_by"
                    else
                        # If no info file, show basic info
                        local mod_time=$(stat -f "%Sm" -t "%Y-%m-%d %H:%M" "$backup_dir" 2>/dev/null || stat -c "%y" "$backup_dir" 2>/dev/null | cut -d' ' -f1-2 || echo "unknown")
                        echo "  📁 $backup_name ($mod_time)"
                    fi
                fi
            done
        fi
    done
    
    if [ ! -d "$BACKUP_BASE_DIR" ] || [ -z "$(find "$BACKUP_BASE_DIR" -mindepth 2 -type d 2>/dev/null)" ]; then
        echo -e "${YELLOW}No backups found.${NC}"
    fi
}

# Restore from backup
restore_backup() {
    local backup_path="$1"
    
    if [ -z "$backup_path" ]; then
        echo -e "${RED}Error: Please specify backup path${NC}"
        echo "Usage: $0 restore <backup_type/backup_name>"
        echo "Example: $0 restore exports/backup-20250903-140530"
        return 1
    fi
    
    local full_backup_path="$BACKUP_BASE_DIR/$backup_path"
    
    if [ ! -d "$full_backup_path" ]; then
        echo -e "${RED}Error: Backup not found: $full_backup_path${NC}"
        return 1
    fi
    
    echo -e "${YELLOW}Restoring from backup: $backup_path${NC}"
    
    # Create a backup before restoring
    create_backup "installs" "pre-restore-$TIMESTAMP"
    
    # Restore settings
    if [ -f "$full_backup_path/settings.json" ]; then
        cp "$full_backup_path/settings.json" "$VSCODE_USER_DIR/"
        echo -e "${GREEN}✅ Restored settings.json${NC}"
    fi
    
    # Restore keybindings
    if [ -f "$full_backup_path/keybindings.json" ]; then
        cp "$full_backup_path/keybindings.json" "$VSCODE_USER_DIR/"
        echo -e "${GREEN}✅ Restored keybindings.json${NC}"
    fi
    
    # Restore extensions
    if [ -f "$full_backup_path/extensions.txt" ] && command -v code >/dev/null 2>&1; then
        echo -e "${BLUE}Restoring extensions...${NC}"
        while read -r extension; do
            if [ -n "$extension" ]; then
                echo "Installing $extension..."
                code --install-extension "$extension" 2>/dev/null || echo "Failed to install $extension"
            fi
        done < "$full_backup_path/extensions.txt"
        echo -e "${GREEN}✅ Extensions restoration completed${NC}"
    fi
    
    echo -e "${GREEN}✅ Restore completed from: $backup_path${NC}"
}

# Create archive from backup
create_archive() {
    local backup_path="$1"
    
    if [ -z "$backup_path" ]; then
        echo -e "${RED}Error: Please specify backup path${NC}"
        return 1
    fi
    
    local full_backup_path="$BACKUP_BASE_DIR/$backup_path"
    local backup_name=$(basename "$backup_path")
    local archive_name="$backup_name-$TIMESTAMP.tar.gz"
    local archive_path="$BACKUP_BASE_DIR/archives/$archive_name"
    
    if [ ! -d "$full_backup_path" ]; then
        echo -e "${RED}Error: Backup not found: $full_backup_path${NC}"
        return 1
    fi
    
    echo -e "${BLUE}Creating archive: $archive_name${NC}"
    
    tar -czf "$archive_path" -C "$BACKUP_BASE_DIR" "$backup_path"
    
    echo -e "${GREEN}✅ Archive created: $archive_path${NC}"
}

# Clean old backups
clean_old_backups() {
    local days=${1:-30}
    
    echo -e "${YELLOW}Cleaning backups older than $days days...${NC}"
    
    local count=0
    local files_removed=()
    
    for backup_type in exports installs originals; do
        local type_dir="$BACKUP_BASE_DIR/$backup_type"
        if [ -d "$type_dir" ]; then
            while IFS= read -r -d '' backup_dir; do
                if [ -d "$backup_dir" ]; then
                    files_removed+=("$backup_dir")
                    rm -rf "$backup_dir"
                    echo "Removed: $(basename "$backup_dir")"
                    ((count++))
                fi
            done < <(find "$type_dir" -mindepth 1 -maxdepth 1 -type d -mtime +"$days" -print0 2>/dev/null)
        fi
    done
    
    if [ "$count" -gt 0 ]; then
        echo -e "${BLUE}Committing backup cleanup to git...${NC}"
        cd "$(dirname "$BACKUP_BASE_DIR")" || exit 1
        git add backups/
        git commit -m "chore: clean $count old backups (older than $days days)

Removed backups:
$(printf '%s\n' "${files_removed[@]}" | sed 's|.*/||' | head -10)
$([ ${#files_removed[@]} -gt 10 ] && echo "... and $((${#files_removed[@]} - 10)) more")" || echo "No changes to commit"
        echo -e "${GREEN}✅ Cleaned $count old backups and committed to git${NC}"
    else
        echo -e "${GREEN}✅ No old backups found to clean${NC}"
    fi
}

# Show backup statistics
backup_stats() {
    echo -e "${BLUE}Backup Statistics${NC}"
    echo "=================="
    
    local total_backups=0
    local total_size=0
    
    for backup_type in exports installs originals archives manual; do
        local type_dir="$BACKUP_BASE_DIR/$backup_type"
        if [ -d "$type_dir" ]; then
            local count=$(find "$type_dir" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l)
            local size=$(du -sh "$type_dir" 2>/dev/null | cut -f1 || echo "0B")
            
            if [ "$count" -gt 0 ]; then
                echo "$backup_type: $count backups ($size)"
                total_backups=$((total_backups + count))
            fi
        fi
    done
    
    if [ "$total_backups" -eq 0 ]; then
        echo "No backups found."
        return
    fi
    
    local total_size_human=$(du -sh "$BACKUP_BASE_DIR" 2>/dev/null | cut -f1 || echo "0B")
    echo "────────────────────"
    echo "Total: $total_backups backups ($total_size_human)"
    
    # Show oldest and newest
    local oldest=$(find "$BACKUP_BASE_DIR" -name "backup-info.json" -exec jq -r '.timestamp' {} \; 2>/dev/null | sort | head -n1)
    local newest=$(find "$BACKUP_BASE_DIR" -name "backup-info.json" -exec jq -r '.timestamp' {} \; 2>/dev/null | sort | tail -n1)
    
    if [ -n "$oldest" ] && [ "$oldest" != "null" ]; then
        echo "Oldest backup: $oldest"
    fi
    if [ -n "$newest" ] && [ "$newest" != "null" ]; then
        echo "Newest backup: $newest"
    fi
}

# Show help
show_help() {
    echo "VSCode Config Export - Backup Manager"
    echo "====================================="
    echo ""
    echo "Usage: $0 <command> [options]"
    echo ""
    echo "Commands:"
    echo "  create [type] [name]     Create a new backup"
    echo "  list                     List all backups"
    echo "  restore <path>           Restore from backup"
    echo "  archive <path>           Create archive from backup"
    echo "  clean [days]             Clean backups older than N days (default: 30)"
    echo "  stats                    Show backup statistics"
    echo "  help                     Show this help"
    echo ""
    echo "Examples:"
    echo "  $0 create exports my-config"
    echo "  $0 list"
    echo "  $0 restore exports/my-config"
    echo "  $0 clean 7"
    echo ""
    echo "Backup Types:"
    echo "  exports   - Manual exports of current configuration"
    echo "  installs  - Automatic backups before installing"
    echo "  originals - Original configurations before modifications"
    echo "  archives  - Compressed backup archives"
}

# Main function
main() {
    ensure_backup_dirs
    
    case "${1:-help}" in
        "create")
            create_backup "$2" "$3"
            ;;
        "list")
            list_backups
            ;;
        "restore")
            restore_backup "$2"
            ;;
        "archive")
            create_archive "$2"
            ;;
        "clean")
            clean_old_backups "$2"
            ;;
        "stats")
            backup_stats
            ;;
        "help"|"--help"|"-h")
            show_help
            ;;
        *)
            echo -e "${RED}Unknown command: $1${NC}"
            show_help
            exit 1
            ;;
    esac
}

# Run main function with all arguments
main "$@"
