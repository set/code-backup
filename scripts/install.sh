#!/bin/bash

# VSCode Configuration Installer
# This script will install VSCode settings, keybindings, and extensions

set -e

echo "========================================="
echo "VSCode Configuration Installer"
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

# Create backup of existing configuration using backup manager
echo "📦 Creating backup of existing configuration..."
BACKUP_SCRIPT="$(dirname "$0")/backup-manager.sh"
if [ -f "$BACKUP_SCRIPT" ]; then
    TIMESTAMP=$(date +%Y%m%d-%H%M%S)
    "$BACKUP_SCRIPT" create installs "pre-install-$TIMESTAMP" >/dev/null 2>&1 || true
    echo "✅ Backup created in backups/installs/"
else
    # Fallback to old backup method if backup manager not available
    if [ -d "$VSCODE_USER_DIR" ]; then
        BACKUP_DIR="$HOME/vscode-backup-$(date +%Y%m%d-%H%M%S)"
        echo "📦 Creating fallback backup at: $BACKUP_DIR"
        mkdir -p "$BACKUP_DIR"
        
        if [ -f "$VSCODE_USER_DIR/settings.json" ]; then
            cp "$VSCODE_USER_DIR/settings.json" "$BACKUP_DIR/" 2>/dev/null || true
        fi
        
        if [ -f "$VSCODE_USER_DIR/keybindings.json" ]; then
            cp "$VSCODE_USER_DIR/keybindings.json" "$BACKUP_DIR/" 2>/dev/null || true
        fi
        
        # Backup extensions list
        code --list-extensions > "$BACKUP_DIR/extensions.txt" 2>/dev/null || true
        
        echo "✅ Fallback backup created"
    fi
fi
echo ""

# Create VSCode user directory if it doesn't exist
mkdir -p "$VSCODE_USER_DIR"

# Function to merge or copy settings
install_settings() {
    echo "📝 Installing settings..."
    
    if [ -f "settings.json" ]; then
        if [ -f "$VSCODE_USER_DIR/settings.json" ]; then
            echo "  ⚠️  Existing settings.json found."
            read -p "  Do you want to (R)eplace, (M)erge, or (S)kip? [R/M/S]: " choice
            case "$choice" in
                [Mm]* )
                    echo "  📋 Merging settings requires manual intervention."
                    echo "  Please manually merge settings.json after installation."
                    ;;
                [Ss]* )
                    echo "  ⏭️  Skipping settings.json"
                    ;;
                * )
                    cp "settings.json" "$VSCODE_USER_DIR/settings.json"
                    echo "  ✅ settings.json installed"
                    ;;
            esac
        else
            cp "settings.json" "$VSCODE_USER_DIR/settings.json"
            echo "  ✅ settings.json installed"
        fi
    else
        echo "  ⚠️  settings.json not found in export"
    fi
}

# Function to install keybindings
install_keybindings() {
    echo "⌨️  Installing keybindings..."
    
    if [ -f "keybindings.json" ]; then
        if [ -f "$VSCODE_USER_DIR/keybindings.json" ]; then
            echo "  ⚠️  Existing keybindings.json found."
            read -p "  Do you want to (R)eplace or (S)kip? [R/S]: " choice
            case "$choice" in
                [Ss]* )
                    echo "  ⏭️  Skipping keybindings.json"
                    ;;
                * )
                    cp "keybindings.json" "$VSCODE_USER_DIR/keybindings.json"
                    echo "  ✅ keybindings.json installed"
                    ;;
            esac
        else
            cp "keybindings.json" "$VSCODE_USER_DIR/keybindings.json"
            echo "  ✅ keybindings.json installed"
        fi
    else
        echo "  ⚠️  keybindings.json not found in export"
    fi
}

# Function to install extensions
install_extensions() {
    echo "🧩 Installing extensions..."
    
    if [ -f "extensions.txt" ]; then
        echo "  Found $(wc -l < extensions.txt) extensions to install"
        echo ""
        
        total=$(wc -l < extensions.txt | tr -d ' ')
        current=0
        
        while IFS= read -r extension || [ -n "$extension" ]; do
            if [ -n "$extension" ]; then
                current=$((current + 1))
                echo "  [$current/$total] Installing $extension..."
                code --install-extension "$extension" --force 2>/dev/null || {
                    echo "    ⚠️  Failed to install $extension"
                }
            fi
        done < "extensions.txt"
        
        echo "  ✅ Extensions installation complete"
    else
        echo "  ⚠️  extensions.txt not found in export"
    fi
}

# Main installation process
echo "Starting installation..."
echo ""

install_settings
echo ""

install_keybindings
echo ""

read -p "Do you want to install all extensions? This may take a while. [Y/n]: " install_ext
if [[ ! "$install_ext" =~ ^[Nn]$ ]]; then
    install_extensions
else
    echo "⏭️  Skipping extensions installation"
    echo "  You can install them later by running:"
    echo "  while read ext; do code --install-extension \"\$ext\"; done < extensions.txt"
fi

echo ""
echo "========================================="
echo "✅ Installation Complete!"
echo "========================================="
echo ""
echo "📌 Notes:"
echo "  • Backup saved at: ${BACKUP_DIR:-No backup created}"
echo "  • Restart VSCode for all changes to take effect"
echo "  • Review settings.json if you chose to merge settings"
echo ""
echo "Thank you for using VSCode Configuration Installer!"
