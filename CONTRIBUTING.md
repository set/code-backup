# Contributing to VSCode Config Export 🤝

Thank you for your interest in contributing to VSCode Config Export! This guide will help you get started.

## 🚀 Quick Start for Contributors

1. **Fork the repository**
2. **Clone your fork**
   ```bash
   git clone https://github.com/YOUR_USERNAME/vscode-config-export.git
   cd vscode-config-export
   ```
3. **Create a feature branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```
4. **Make your changes**
5. **Test your changes** (see Testing section below)
6. **Commit and push**
   ```bash
   git add .
   git commit -m "feat: your descriptive commit message"
   git push origin feature/your-feature-name
   ```
7. **Create a Pull Request**

## 🛠️ Development Setup

### Prerequisites
- **Operating System**: macOS, Linux, or Windows
- **VSCode**: Latest version with CLI tools installed
- **Git**: For version control
- **Python 3.6+**: For the Python export script (optional)
- **Bash/Zsh**: For shell scripts (macOS/Linux)

### Local Development
```bash
# Clone the repository
git clone https://github.com/YOUR_USERNAME/vscode-config-export.git
cd vscode-config-export

# Make scripts executable (macOS/Linux)
chmod +x export.sh install.sh export.py

# Test the export functionality
./export.sh

# Test the install functionality (be careful - this modifies your VSCode config)
# Recommended: Test in a VM or backup your config first
./install.sh
```

## 🧪 Testing

### Manual Testing
1. **Export Test**: Run export scripts and verify all files are created correctly
2. **Install Test**: Test installation on a clean VSCode setup
3. **Cross-Platform**: Test on different operating systems
4. **Edge Cases**: Test with missing files, no extensions, etc.

### Test Cases to Cover
- [ ] Export with existing VSCode configuration
- [ ] Export with minimal/empty VSCode configuration  
- [ ] Install on clean VSCode installation
- [ ] Install with existing VSCode configuration
- [ ] Archive creation and extraction
- [ ] Error handling (missing VSCode CLI, invalid paths, etc.)
- [ ] Cross-platform compatibility

### Testing Checklist
```bash
# Test export functionality
./export.sh                    # Should create all config files
./export.py                    # Python version should work
# Windows: export.bat

# Verify exported files
ls -la *.json *.txt            # Check files exist
cat extensions.txt             # Should list extensions
cat settings.json              # Should be valid JSON

# Test install functionality (use with caution)
./install.sh                  # Should prompt for confirmation
# Windows: install.bat
```

## 📝 Code Style Guidelines

### Shell Scripts (Bash)
- Use `#!/bin/bash` shebang
- Enable strict mode: `set -e`
- Use meaningful variable names in UPPERCASE for constants
- Add comments for complex logic
- Handle errors gracefully with informative messages
- Use consistent formatting (2-space indentation)

### Python Scripts
- Follow PEP 8 style guidelines
- Use type hints where appropriate
- Add docstrings for classes and functions
- Handle exceptions gracefully
- Use pathlib for file operations
- Support Python 3.6+

### Documentation
- Use clear, concise language
- Include code examples for all major features
- Add emojis for visual appeal and better scanning
- Keep README.md up to date with new features
- Document breaking changes in CHANGELOG.md

## 🐛 Bug Reports

When reporting bugs, please include:

1. **Operating System**: macOS 14.0, Ubuntu 22.04, Windows 11, etc.
2. **VSCode Version**: Output of `code --version`
3. **Script Used**: export.sh, export.py, install.sh, etc.
4. **Expected Behavior**: What you expected to happen
5. **Actual Behavior**: What actually happened
6. **Error Messages**: Full error output if any
7. **Steps to Reproduce**: Detailed steps to reproduce the issue

**Bug Report Template:**
```markdown
**Environment:**
- OS: [e.g., macOS 14.0]
- VSCode Version: [e.g., 1.85.0]
- Script: [e.g., export.sh]

**Expected Behavior:**
[Describe what you expected]

**Actual Behavior:**
[Describe what happened]

**Steps to Reproduce:**
1. Run `./export.sh`
2. [Additional steps]

**Error Output:**
```
[Paste any error messages here]
```

**Additional Context:**
[Any other relevant information]
```

## 💡 Feature Requests

We welcome feature requests! Please:

1. **Check existing issues** to avoid duplicates
2. **Describe the use case** - why is this feature needed?
3. **Provide examples** - how would it work?
4. **Consider implementation** - any ideas on how to implement it?

**Feature Request Template:**
```markdown
**Problem/Use Case:**
[Describe the problem this feature would solve]

**Proposed Solution:**
[Describe your proposed solution]

**Alternative Solutions:**
[Describe any alternative solutions you've considered]

**Additional Context:**
[Any other context, screenshots, or examples]
```

## 🚀 Types of Contributions

We appreciate all kinds of contributions:

- **🐛 Bug fixes**: Fix issues in existing functionality
- **✨ New features**: Add new export/import capabilities
- **📚 Documentation**: Improve README, add examples, fix typos
- **🧪 Testing**: Add test cases, improve testing procedures
- **🎨 UI/UX**: Improve script output, error messages, user experience
- **🔧 DevOps**: Improve build processes, CI/CD, automation
- **🌍 Localization**: Add support for different languages
- **📱 Platform Support**: Add support for new platforms or VSCode variants

## 📋 Commit Message Guidelines

We use [Conventional Commits](https://www.conventionalcommits.org/) format:

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

### Types:
- `feat`: A new feature
- `fix`: A bug fix
- `docs`: Documentation only changes
- `style`: Changes that do not affect the meaning of the code
- `refactor`: A code change that neither fixes a bug nor adds a feature
- `perf`: A code change that improves performance
- `test`: Adding missing tests or correcting existing tests
- `chore`: Changes to the build process or auxiliary tools

### Examples:
```bash
feat: add support for VS Code Insiders
fix: handle missing extensions.txt file gracefully
docs: update installation instructions for Windows
refactor: improve error handling in export.sh
test: add cross-platform compatibility tests
chore: add GitHub Actions workflow
```

## 🔄 Release Process

1. **Version Bump**: Update version in relevant files
2. **Changelog**: Update CHANGELOG.md with new features and fixes
3. **Testing**: Ensure all tests pass on all platforms
4. **Tagging**: Create a git tag with the version number
5. **Release**: Create a GitHub release with release notes

## 📞 Getting Help

- **GitHub Issues**: For bug reports and feature requests
- **GitHub Discussions**: For questions and general discussion
- **README**: Check the main README for usage instructions

## 🎉 Recognition

Contributors will be:
- Added to the Contributors section in README.md
- Mentioned in release notes for their contributions
- Given credit in the project documentation

Thank you for contributing to VSCode Config Export! 🙏
