#!/bin/bash

# VSCode Configuration Exporter
# This script will export your current VSCode settings, keybindings, and extensions

set -e

echo "========================================="
echo "VSCode Configuration Exporter"
echo "========================================="
echo ""

# Detect OS
OS="Unknown"
if [[ "$OSTYPE" == "darwin"* ]]; then
    OS="macOS"
    VSCODE_USER_DIR="$HOME/Library/Application Support/Code/User"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    OS="Linux"
    VSCODE_USER_DIR="$HOME/.config/Code/User"
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "cygwin" ]] || [[ "$OSTYPE" == "win32" ]]; then
    OS="Windows"
    VSCODE_USER_DIR="$APPDATA/Code/User"
else
    echo "⚠️  Warning: Could not detect OS. Assuming Linux paths."
    VSCODE_USER_DIR="$HOME/.config/Code/User"
fi

echo "Detected OS: $OS"
echo "VSCode User Directory: $VSCODE_USER_DIR"
echo ""

# Check if VSCode is installed
if ! command -v code &> /dev/null; then
    echo "❌ VSCode CLI (code) not found in PATH."
    echo "Please ensure VSCode is installed and 'code' command is available."
    echo "You may need to install it from VSCode: CMD+Shift+P > 'Shell Command: Install 'code' command in PATH'"
    exit 1
fi

echo "✅ VSCode CLI found"
echo ""

# Check if VSCode user directory exists
if [ ! -d "$VSCODE_USER_DIR" ]; then
    echo "❌ VSCode user directory not found: $VSCODE_USER_DIR"
    echo "Please ensure VSCode has been run at least once to create the user directory."
    exit 1
fi

echo "✅ VSCode user directory found"
echo ""

# Get current directory (where the export files will be saved)
EXPORT_DIR="$(pwd)"
echo "📁 Export directory: $EXPORT_DIR"
echo ""

# Function to create backup before export
create_export_backup() {
    echo "📦 Creating backup before export..."
    local backup_script="$EXPORT_DIR/scripts/backup-manager.sh"
    
    if [ -f "$backup_script" ]; then
        local timestamp=$(date +%Y%m%d-%H%M%S)
        "$backup_script" create exports "pre-export-$timestamp" >/dev/null 2>&1 || true
        echo "✅ Backup created in backups/exports/"
    else
        echo "⚠️  Backup script not found, skipping backup"
    fi
}

# Function to export settings
export_settings() {
    echo "📋 Exporting settings..."
    if [ -f "$VSCODE_USER_DIR/settings.json" ]; then
        cp "$VSCODE_USER_DIR/settings.json" "$EXPORT_DIR/"
        echo "✅ settings.json exported"
    else
        echo "⚠️  settings.json not found, creating empty settings file"
        echo "{}" > "$EXPORT_DIR/settings.json"
    fi
}

# Function to export keybindings
export_keybindings() {
    echo "⌨️  Exporting keybindings..."
    if [ -f "$VSCODE_USER_DIR/keybindings.json" ]; then
        cp "$VSCODE_USER_DIR/keybindings.json" "$EXPORT_DIR/"
        echo "✅ keybindings.json exported"
    else
        echo "⚠️  keybindings.json not found, creating empty keybindings file"
        echo "// Place your key bindings in this file to override the defaults" > "$EXPORT_DIR/keybindings.json"
        echo "[]" >> "$EXPORT_DIR/keybindings.json"
    fi
}

# Function to export extensions
export_extensions() {
    echo "🧩 Exporting extensions..."
    
    # Export simple extension list
    code --list-extensions > "$EXPORT_DIR/extensions.txt"
    if [ $? -eq 0 ]; then
        EXTENSION_COUNT=$(wc -l < "$EXPORT_DIR/extensions.txt")
        echo "✅ $EXTENSION_COUNT extensions exported to extensions.txt"
    else
        echo "❌ Failed to export extensions list"
        return 1
    fi
    
    # Export extensions with versions
    code --list-extensions --show-versions > "$EXPORT_DIR/extensions-with-versions.txt"
    if [ $? -eq 0 ]; then
        echo "✅ Extensions with versions exported to extensions-with-versions.txt"
    else
        echo "❌ Failed to export extensions with versions"
    fi
}

# Function to update README with current date and VSCode version
update_readme() {
    echo "📝 Updating README..."
    
    # Get VSCode version
    VSCODE_VERSION=$(code --version | head -n 1)
    CURRENT_DATE=$(date)
    
    # Update the README file
    if [ -f "$EXPORT_DIR/README.md" ]; then
        # Create a temporary file with updated content
        sed "s/\*Generated on: \$(date)\*/\*Generated on: $CURRENT_DATE\*/" "$EXPORT_DIR/README.md" > "$EXPORT_DIR/README.tmp"
        sed "s/\*VSCode Version: Check with \`code --version\`\*/\*VSCode Version: $VSCODE_VERSION\*/" "$EXPORT_DIR/README.tmp" > "$EXPORT_DIR/README.md"
        rm "$EXPORT_DIR/README.tmp"
        echo "✅ README.md updated with current date and VSCode version"
    else
        echo "⚠️  README.md not found, skipping update"
    fi
}

# Function to create a ZIP archive
create_archive() {
    local create_zip=""
    echo ""
    read -p "📦 Create a ZIP archive of the exported configuration? (y/N): " create_zip
    
    if [[ "$create_zip" =~ ^[Yy]$ ]]; then
        ARCHIVE_NAME="vscode-config-$(date +%Y%m%d-%H%M%S).zip"
        
        echo "📦 Creating ZIP archive: $ARCHIVE_NAME"
        
        # Create list of files to include
        FILES_TO_ZIP=()
        [ -f "$EXPORT_DIR/settings.json" ] && FILES_TO_ZIP+=("settings.json")
        [ -f "$EXPORT_DIR/keybindings.json" ] && FILES_TO_ZIP+=("keybindings.json")
        [ -f "$EXPORT_DIR/extensions.txt" ] && FILES_TO_ZIP+=("extensions.txt")
        [ -f "$EXPORT_DIR/extensions-with-versions.txt" ] && FILES_TO_ZIP+=("extensions-with-versions.txt")
        [ -f "$EXPORT_DIR/install.sh" ] && FILES_TO_ZIP+=("install.sh")
        [ -f "$EXPORT_DIR/export.sh" ] && FILES_TO_ZIP+=("export.sh")
        [ -f "$EXPORT_DIR/README.md" ] && FILES_TO_ZIP+=("README.md")
        
        if command -v zip &> /dev/null; then
            zip "$ARCHIVE_NAME" "${FILES_TO_ZIP[@]}"
            echo "✅ Archive created: $ARCHIVE_NAME"
        else
            echo "❌ zip command not found. Please install zip or create the archive manually."
        fi
    fi
}

# Function to show summary
show_summary() {
    echo ""
    echo "========================================="
    echo "📊 Export Summary"
    echo "========================================="
    
    if [ -f "$EXPORT_DIR/settings.json" ]; then
        SETTINGS_SIZE=$(stat -f%z "$EXPORT_DIR/settings.json" 2>/dev/null || stat -c%s "$EXPORT_DIR/settings.json" 2>/dev/null || echo "unknown")
        echo "📋 settings.json: $SETTINGS_SIZE bytes"
    fi
    
    if [ -f "$EXPORT_DIR/keybindings.json" ]; then
        KEYBINDINGS_SIZE=$(stat -f%z "$EXPORT_DIR/keybindings.json" 2>/dev/null || stat -c%s "$EXPORT_DIR/keybindings.json" 2>/dev/null || echo "unknown")
        echo "⌨️  keybindings.json: $KEYBINDINGS_SIZE bytes"
    fi
    
    if [ -f "$EXPORT_DIR/extensions.txt" ]; then
        EXTENSION_COUNT=$(wc -l < "$EXPORT_DIR/extensions.txt")
        echo "🧩 Extensions: $EXTENSION_COUNT total"
    fi
    
    echo ""
    echo "📁 All files exported to: $EXPORT_DIR"
    echo ""
    echo "🚀 Next steps:"
    echo "   1. Review the exported files"
    echo "   2. Share with others or commit to version control"
    echo "   3. Use install.sh to install on other machines"
}

# Main execution
echo "🚀 Starting VSCode configuration export..."
echo ""

# Check if user wants to proceed
read -p "This will export your current VSCode configuration. Continue? (Y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Nn]$ ]]; then
    echo "❌ Export cancelled"
    exit 0
fi

# Create backup before export
create_export_backup

# Perform exports
export_settings
export_keybindings
export_extensions
update_readme

# Create archive if requested
create_archive

# Show summary
show_summary

echo "✅ Export completed successfully!"
