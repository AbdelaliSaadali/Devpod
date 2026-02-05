#!/bin/bash

# Test script for DevPod
echo "Starting DevPod global test..."

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Test counter
PASSED=0
FAILED=0

# Function to run a test
run_test() {
    local test_name=$1
    local command=$2
    local expected_status=$3
    
    echo -n "Running test: $test_name... "
    
    # Run the command and capture its output and status
    output=$($command 2>&1)
    status=$?
    
    # Check if the test passed
    if [ $status -eq $expected_status ]; then
        echo -e "${GREEN}PASSED${NC}"
        PASSED=$((PASSED + 1))
    else
        echo -e "${RED}FAILED${NC}"
        echo "Command: $command"
        echo "Expected status: $expected_status"
        echo "Got status: $status"
        echo "Output: $output"
        FAILED=$((FAILED + 1))
    fi
}

# Test 1: Check if script exists and is executable
run_test "Script existence and permissions" "test -x ./devpod.sh" 0

# Test 2: Test help command
run_test "Help command" "./devpod.sh -h" 0

# Test 3: Create Python environment
run_test "Create Python environment" "./devpod.sh -c python" 0

# Test 4: Create Node.js environment
run_test "Create Node.js environment" "./devpod.sh -c node" 0

# Test 5: Create Java environment
run_test "Create Java environment" "./devpod.sh -c java" 0

# Test 6: Test invalid language
run_test "Invalid language handling" "./devpod.sh -c invalid" 1

# Test 7: Test fork mode
run_test "Fork mode" "./devpod.sh -f -c python" 0

# Test 8: Test thread mode
run_test "Thread mode" "./devpod.sh -t -c python" 0

# Test 9: Test subshell mode
run_test "Subshell mode" "./devpod.sh -s -c python" 0

# Test 10: Check if environments were created
run_test "Python environment directory" "test -d environments/python" 0
run_test "Node.js environment directory" "test -d environments/node" 0
run_test "Java environment directory" "test -d environments/java" 0

# Test 11: Check if log directory exists
run_test "Log directory" "test -d logs" 0

# Test 12: Check if log file exists
run_test "Log file" "test -f logs/history.log" 0

# Print summary
echo -e "\nTest Summary:"
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo -e "Total: $((PASSED + FAILED))"

# Exit with status
if [ $FAILED -eq 0 ]; then
    echo -e "\n${GREEN}All tests passed successfully!${NC}"
    exit 0
else
    echo -e "\n${RED}Some tests failed. Please check the output above.${NC}"
    exit 1
fi 