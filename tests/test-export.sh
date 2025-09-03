#!/bin/bash

# VSCode Config Export - Test Suite
# Tests the export functionality across different scenarios

set -e

echo "========================================="
echo "VSCode Config Export - Test Suite"
echo "========================================="
echo

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Test counters
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TOTAL=0

# Test functions
run_test() {
    local test_name="$1"
    local test_command="$2"
    
    echo -n "Testing: $test_name... "
    TESTS_TOTAL=$((TESTS_TOTAL + 1))
    
    if eval "$test_command" &>/dev/null; then
        echo -e "${GREEN}PASS${NC}"
        TESTS_PASSED=$((TESTS_PASSED + 1))
    else
        echo -e "${RED}FAIL${NC}"
        TESTS_FAILED=$((TESTS_FAILED + 1))
    fi
}

# Setup test environment
setup_test_env() {
    TEST_DIR="/tmp/vscode-config-test-$$"
    mkdir -p "$TEST_DIR"
    cp -r "$(dirname "$0")/../"* "$TEST_DIR/" 2>/dev/null || true
    cd "$TEST_DIR"
}

# Cleanup test environment
cleanup_test_env() {
    cd /
    rm -rf "$TEST_DIR" 2>/dev/null || true
}

# Test: VSCode CLI availability
test_vscode_cli() {
    command -v code >/dev/null 2>&1
}

# Test: Export script exists and is executable
test_export_script_exists() {
    [ -f "scripts/export.sh" ] && [ -x "scripts/export.sh" ]
}

# Test: Install script exists and is executable  
test_install_script_exists() {
    [ -f "scripts/install.sh" ] && [ -x "scripts/install.sh" ]
}

# Test: Python script exists and is executable
test_python_script_exists() {
    [ -f "scripts/export.py" ] && [ -x "scripts/export.py" ]
}

# Test: Required directories exist
test_required_files() {
    [ -f "README.md" ] && [ -f "LICENSE" ] && [ -f "CONTRIBUTING.md" ]
}

# Test: Export creates required files
test_export_functionality() {
    # Skip if VSCode not available
    if ! command -v code >/dev/null 2>&1; then
        return 1
    fi
    
    # Run export with auto-confirmation
    echo "Y" | ./scripts/export.sh >/dev/null 2>&1
    
    # Check if files were created
    [ -f "settings.json" ] && [ -f "keybindings.json" ] && [ -f "extensions.txt" ]
}

# Test: JSON files are valid
test_json_validity() {
    if [ -f "settings.json" ]; then
        python3 -m json.tool settings.json >/dev/null 2>&1
    else
        return 1
    fi
}

# Main test execution
main() {
    echo "Setting up test environment..."
    setup_test_env
    
    echo "Running tests..."
    echo
    
    # Basic file tests
    run_test "Export script exists" "test_export_script_exists"
    run_test "Install script exists" "test_install_script_exists"  
    run_test "Python script exists" "test_python_script_exists"
    run_test "Required documentation files" "test_required_files"
    
    # VSCode availability
    run_test "VSCode CLI available" "test_vscode_cli"
    
    # Functional tests (only if VSCode is available)
    if command -v code >/dev/null 2>&1; then
        run_test "Export functionality" "test_export_functionality"
        run_test "JSON validity" "test_json_validity"
    else
        echo -e "${YELLOW}Skipping functional tests - VSCode CLI not available${NC}"
    fi
    
    echo
    echo "========================================="
    echo "Test Results"
    echo "========================================="
    echo "Total tests: $TESTS_TOTAL"
    echo -e "Passed: ${GREEN}$TESTS_PASSED${NC}"
    echo -e "Failed: ${RED}$TESTS_FAILED${NC}"
    
    if [ $TESTS_FAILED -eq 0 ]; then
        echo -e "${GREEN}All tests passed!${NC}"
    else
        echo -e "${RED}Some tests failed!${NC}"
    fi
    
    # Cleanup
    cleanup_test_env
    
    # Exit with error if any tests failed
    exit $TESTS_FAILED
}

# Run main function
main "$@"
