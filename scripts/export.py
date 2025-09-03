#!/usr/bin/env python3
"""
VSCode Configuration Exporter (Python)
This script will export your current VSCode settings, keybindings, and extensions
"""

import os
import sys
import platform
import subprocess
import shutil
import json
from datetime import datetime
from pathlib import Path


class VSCodeExporter:
    def __init__(self):
        self.os_name = platform.system()
        self.export_dir = Path.cwd()
        self.vscode_user_dir = self._get_vscode_user_dir()
        
    def _get_vscode_user_dir(self):
        """Get VSCode user directory based on OS"""
        if self.os_name == "Darwin":  # macOS
            return Path.home() / "Library/Application Support/Code/User"
        elif self.os_name == "Linux":
            return Path.home() / ".config/Code/User"
        elif self.os_name == "Windows":
            return Path(os.environ.get("APPDATA", "")) / "Code/User"
        else:
            print(f"⚠️  Unknown OS: {self.os_name}. Assuming Linux paths.")
            return Path.home() / ".config/Code/User"
    
    def _check_requirements(self):
        """Check if VSCode CLI is available and user directory exists"""
        # Check VSCode CLI
        try:
            subprocess.run(["code", "--version"], capture_output=True, check=True)
            print("✅ VSCode CLI found")
        except (subprocess.CalledProcessError, FileNotFoundError):
            print("❌ VSCode CLI (code) not found in PATH.")
            print("Please ensure VSCode is installed and 'code' command is available.")
            return False
        
        # Check user directory
        if not self.vscode_user_dir.exists():
            print(f"❌ VSCode user directory not found: {self.vscode_user_dir}")
            print("Please ensure VSCode has been run at least once.")
            return False
        
        print("✅ VSCode user directory found")
        return True
    
    def export_settings(self):
        """Export VSCode settings"""
        print("📋 Exporting settings...")
        settings_file = self.vscode_user_dir / "settings.json"
        export_file = self.export_dir / "settings.json"
        
        if settings_file.exists():
            shutil.copy2(settings_file, export_file)
            print("✅ settings.json exported")
        else:
            # Create empty settings file
            with open(export_file, 'w') as f:
                json.dump({}, f, indent=4)
            print("⚠️  settings.json not found, created empty settings file")
    
    def export_keybindings(self):
        """Export VSCode keybindings"""
        print("⌨️  Exporting keybindings...")
        keybindings_file = self.vscode_user_dir / "keybindings.json"
        export_file = self.export_dir / "keybindings.json"
        
        if keybindings_file.exists():
            shutil.copy2(keybindings_file, export_file)
            print("✅ keybindings.json exported")
        else:
            # Create empty keybindings file
            with open(export_file, 'w') as f:
                f.write("// Place your key bindings in this file to override the defaults\n")
                f.write("[\n]\n")
            print("⚠️  keybindings.json not found, created empty keybindings file")
    
    def export_extensions(self):
        """Export VSCode extensions"""
        print("🧩 Exporting extensions...")
        
        try:
            # Export simple extension list
            result = subprocess.run(
                ["code", "--list-extensions"], 
                capture_output=True, 
                text=True, 
                check=True
            )
            
            extensions_file = self.export_dir / "extensions.txt"
            with open(extensions_file, 'w') as f:
                f.write(result.stdout)
            
            extension_count = len(result.stdout.strip().split('\n')) if result.stdout.strip() else 0
            print(f"✅ {extension_count} extensions exported to extensions.txt")
            
            # Export extensions with versions
            result_versions = subprocess.run(
                ["code", "--list-extensions", "--show-versions"], 
                capture_output=True, 
                text=True, 
                check=True
            )
            
            extensions_versions_file = self.export_dir / "extensions-with-versions.txt"
            with open(extensions_versions_file, 'w') as f:
                f.write(result_versions.stdout)
            
            print("✅ Extensions with versions exported to extensions-with-versions.txt")
            
        except subprocess.CalledProcessError as e:
            print(f"❌ Failed to export extensions: {e}")
            return False
        
        return True
    
    def update_readme(self):
        """Update README with current date and VSCode version"""
        print("📝 Updating README...")
        readme_file = self.export_dir / "README.md"
        
        if not readme_file.exists():
            print("⚠️  README.md not found, skipping update")
            return
        
        try:
            # Get VSCode version
            result = subprocess.run(
                ["code", "--version"], 
                capture_output=True, 
                text=True, 
                check=True
            )
            vscode_version = result.stdout.strip().split('\n')[0]
            current_date = datetime.now().strftime("%Y-%m-%d %H:%M:%S")
            
            # Read and update README
            with open(readme_file, 'r') as f:
                content = f.read()
            
            # Update date and version placeholders
            content = content.replace(
                "*Generated on: $(date)*", 
                f"*Generated on: {current_date}*"
            )
            content = content.replace(
                "*VSCode Version: Check with `code --version`*", 
                f"*VSCode Version: {vscode_version}*"
            )
            
            with open(readme_file, 'w') as f:
                f.write(content)
            
            print("✅ README.md updated with current date and VSCode version")
            
        except subprocess.CalledProcessError as e:
            print(f"⚠️  Could not get VSCode version: {e}")
    
    def create_archive(self):
        """Create ZIP archive if requested"""
        try:
            import zipfile
        except ImportError:
            print("❌ zipfile module not available, skipping archive creation")
            return
        
        response = input("\n📦 Create a ZIP archive of the exported configuration? (y/N): ")
        if response.lower() != 'y':
            return
        
        timestamp = datetime.now().strftime("%Y%m%d-%H%M%S")
        archive_name = f"vscode-config-{timestamp}.zip"
        
        print(f"📦 Creating ZIP archive: {archive_name}")
        
        files_to_zip = [
            "settings.json",
            "keybindings.json", 
            "extensions.txt",
            "extensions-with-versions.txt",
            "install.sh",
            "install.bat",
            "export.sh",
            "export.bat",
            "export.py",
            "README.md"
        ]
        
        try:
            with zipfile.ZipFile(archive_name, 'w', zipfile.ZIP_DEFLATED) as zipf:
                for file_name in files_to_zip:
                    file_path = self.export_dir / file_name
                    if file_path.exists():
                        zipf.write(file_path, file_name)
            
            print(f"✅ Archive created: {archive_name}")
            
        except Exception as e:
            print(f"❌ Failed to create archive: {e}")
    
    def show_summary(self):
        """Show export summary"""
        print("\n" + "="*40)
        print("📊 Export Summary")
        print("="*40)
        
        files_info = [
            ("📋 settings.json", "settings.json"),
            ("⌨️  keybindings.json", "keybindings.json"),
            ("🧩 extensions.txt", "extensions.txt")
        ]
        
        for desc, filename in files_info:
            file_path = self.export_dir / filename
            if file_path.exists():
                size = file_path.stat().st_size
                print(f"{desc}: {size} bytes")
        
        # Count extensions
        extensions_file = self.export_dir / "extensions.txt"
        if extensions_file.exists():
            try:
                with open(extensions_file, 'r') as f:
                    extensions = [line.strip() for line in f if line.strip()]
                    print(f"🧩 Extensions: {len(extensions)} total")
            except:
                pass
        
        print(f"\n📁 All files exported to: {self.export_dir}")
        print("\n🚀 Next steps:")
        print("   1. Review the exported files")
        print("   2. Share with others or commit to version control")
        print("   3. Use install scripts to install on other machines")
    
    def run(self):
        """Main export process"""
        print("="*40)
        print("VSCode Configuration Exporter (Python)")
        print("="*40)
        print()
        
        print(f"Detected OS: {self.os_name}")
        print(f"VSCode User Directory: {self.vscode_user_dir}")
        print(f"Export Directory: {self.export_dir}")
        print()
        
        if not self._check_requirements():
            return False
        
        print("\n🚀 Starting VSCode configuration export...")
        
        # Confirm with user
        response = input("This will export your current VSCode configuration. Continue? (Y/n): ")
        if response.lower() == 'n':
            print("❌ Export cancelled")
            return False
        
        print()
        
        # Perform exports
        try:
            self.export_settings()
            self.export_keybindings()
            self.export_extensions()
            self.update_readme()
            self.create_archive()
            self.show_summary()
            
            print("\n✅ Export completed successfully!")
            return True
            
        except KeyboardInterrupt:
            print("\n❌ Export cancelled by user")
            return False
        except Exception as e:
            print(f"\n❌ Export failed: {e}")
            return False


if __name__ == "__main__":
    exporter = VSCodeExporter()
    success = exporter.run()
    sys.exit(0 if success else 1)
