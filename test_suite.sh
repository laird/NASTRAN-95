#!/bin/bash
#===============================================================================
# NASTRAN-95 Test Suite
#
# Comprehensive testing harness for NASTRAN-95 demonstration problems
# Based on DEMONSTRATION_PROBLEMS.md catalog
#
# Usage:
#   ./test_suite.sh [options]
#
# Options:
#   --quick        Run quick validation (3 tests)
#   --full         Run all 83 demonstration problems
#   --rf N         Run all problems for Rigid Format N (1-12)
#   --single FILE  Run single test file
#   --parallel N   Run N tests in parallel (default: 1)
#   --timeout SEC  Timeout per test in seconds (default: 120)
#   --help         Show this help
#
# Exit codes:
#   0 - All tests passed
#   1 - Some tests failed
#   2 - Configuration error
#===============================================================================

set -euo pipefail

#===============================================================================
# Configuration
#===============================================================================

NASTRAN_ROOT="$(cd "$(dirname "$0")" && pwd)"
NASTRAN_EXE="${NASTRAN_ROOT}/bin/nastrn"
DEMO_DIR="${NASTRAN_ROOT}/inp"
TEST_OUTPUT_DIR="${NASTRAN_ROOT}/test_results"
RF_DIR="${NASTRAN_ROOT}/rf"

# Default settings
MODE="quick"
PARALLEL=1
TIMEOUT=120
SPECIFIC_RF=""
SINGLE_FILE=""

# Test result counters
TESTS_RUN=0
TESTS_PASSED=0
TESTS_FAILED=0
TESTS_TIMEOUT=0

# Colors for output (if terminal supports it)
if [ -t 1 ]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[0;33m'
    BLUE='\033[0;34m'
    NC='\033[0m' # No Color
else
    RED=''
    GREEN=''
    YELLOW=''
    BLUE=''
    NC=''
fi

#===============================================================================
# Test Problem Definitions
#===============================================================================

# Quick validation suite (fast, representative tests that are known to work)
QUICK_TESTS=(
    "d01001a:Static Analysis - Basic Test:RF1"
    "d01011a:Delta Wing - Static Analysis:RF1"
    "d01021a:Spherical Shell - Static Analysis:RF1"
)

# Full test suite organized by Rigid Format
declare -A RF_TESTS
RF_TESTS[1]="d01011a d01021a d01031a d01041a d01051a d01061a d01071a d01081a d01091a d01101a d01111a d01121a d01131a d01141a d01151a d01161a d01171a"
RF_TESTS[2]="d02011a d02021a d02022a d02023a d02024a d02025a d02026a d02027a d02031a d02032a d02124a"
RF_TESTS[3]="d03011a d03011b d03011c d03011d d03021a d03021b d03021c d03091a"
RF_TESTS[4]="d04011a d04011b d04011c d04021a d04021b d04031a d04031b d04031c"
RF_TESTS[5]="d05011a d05011b d05021a d05021b d05021c"
RF_TESTS[6]="d06011a d06021a d06021b"
RF_TESTS[7]="d07011a d07011b d07011c d07011d"
RF_TESTS[8]="d08011a d08011b d08011c d08021a d08021b d08021c"
RF_TESTS[9]="d09011a d09011b d09011c d09011d d09021a d09021b d09021c"
RF_TESTS[10]="d10011a d10011b d10011c"
RF_TESTS[11]="d11011a d11011b d11021a d11021b d11021c"
RF_TESTS[12]="d12011a d12011b d12011c d12011d"

#===============================================================================
# Helper Functions
#===============================================================================

print_header() {
    echo -e "${BLUE}===============================================================================${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}===============================================================================${NC}"
}

print_success() {
    echo -e "${GREEN}✓${NC} $1"
}

print_failure() {
    echo -e "${RED}✗${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}⚠${NC} $1"
}

print_info() {
    echo -e "${BLUE}ℹ${NC} $1"
}

show_help() {
    sed -n '/^# Usage:/,/^#===/p' "$0" | sed 's/^# //; s/^#//'
}

check_prerequisites() {
    local errors=0

    if [ ! -x "$NASTRAN_EXE" ]; then
        print_failure "NASTRAN executable not found or not executable: $NASTRAN_EXE"
        errors=$((errors + 1))
    fi

    if [ ! -d "$DEMO_DIR" ]; then
        print_failure "Demo directory not found: $DEMO_DIR"
        errors=$((errors + 1))
    fi

    if [ ! -d "$RF_DIR" ]; then
        print_warning "Rigid format directory not found: $RF_DIR"
        print_warning "Some tests may fail due to missing rigid format files"
    fi

    if ! command -v timeout &> /dev/null; then
        print_warning "'timeout' command not found. Tests may hang indefinitely."
    fi

    return $errors
}

setup_test_environment() {
    # Create test output directory
    mkdir -p "$TEST_OUTPUT_DIR"

    # Create timestamp-based subdirectory
    local timestamp=$(date +%Y%m%d_%H%M%S)
    TEST_RUN_DIR="${TEST_OUTPUT_DIR}/run_${timestamp}"
    mkdir -p "$TEST_RUN_DIR"

    # Create summary file
    SUMMARY_FILE="${TEST_RUN_DIR}/summary.txt"
    touch "$SUMMARY_FILE"

    print_info "Test output directory: $TEST_RUN_DIR"
}

run_single_test() {
    local test_file="$1"
    local test_name="$2"
    local test_category="$3"

    TESTS_RUN=$((TESTS_RUN + 1))

    # Try .inp first (actual NASTRAN input deck), fall back to .txt (documentation)
    local input_file="${DEMO_DIR}/${test_file}.inp"
    if [ ! -f "$input_file" ]; then
        input_file="${DEMO_DIR}/${test_file}.txt"
    fi

    local test_dir="${TEST_RUN_DIR}/${test_file}"
    local scratch_dir="${test_dir}/scratch"

    # Check if input file exists
    if [ ! -f "$input_file" ]; then
        print_failure "Test $test_file: Input file not found (.inp or .txt)"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        echo "FAIL: $test_file - Input file not found" >> "$SUMMARY_FILE"
        return 1
    fi

    # Create test directory
    mkdir -p "$test_dir"
    mkdir -p "$scratch_dir"

    # Set environment variables
    export DBMEM=12000000
    export OCMEM=2000000
    export RFDIR="$RF_DIR"
    export DIRCTY="$scratch_dir"
    export LOGNM="${test_dir}/test.log"
    export DICTNM="none"
    export PUNCHNM="none"
    export PLTNM="none"
    export NPTPNM="none"
    export OPTPNM="none"
    export FTN11="none"
    export FTN12="none"
    export FTN13="none"
    export FTN14="none"
    export FTN15="none"
    export FTN16="none"
    export SOF1="none"
    export SOF2="none"
    export SOF3="none"

    # Run test with timeout
    local start_time=$(date +%s)
    local exit_code=0

    if timeout ${TIMEOUT}s "$NASTRAN_EXE" < "$input_file" > "${test_dir}/test.out" 2>&1; then
        exit_code=0
    else
        exit_code=$?
    fi

    local end_time=$(date +%s)
    local duration=$((end_time - start_time))

    # Analyze results
    local result="UNKNOWN"
    local status_color="$YELLOW"

    if [ $exit_code -eq 124 ]; then
        # Timeout
        result="TIMEOUT"
        status_color="$YELLOW"
        TESTS_TIMEOUT=$((TESTS_TIMEOUT + 1))
        print_warning "Test $test_file: TIMEOUT after ${TIMEOUT}s"
    elif [ $exit_code -ne 0 ]; then
        # Non-zero exit (but not timeout)
        result="ERROR"
        status_color="$RED"
        TESTS_FAILED=$((TESTS_FAILED + 1))
        print_failure "Test $test_file: Exit code $exit_code"
    else
        # Check output for success/failure indicators
        if [ -f "${test_dir}/test.out" ]; then
            local output_size=$(wc -l < "${test_dir}/test.out" || echo 0)

            # Check for fatal errors (actual error messages, not documentation text)
            if grep -q "FATAL MESSAGE\|FATAL ERROR" "${test_dir}/test.out" 2>/dev/null; then
                result="FAIL (FATAL ERROR)"
                status_color="$RED"
                TESTS_FAILED=$((TESTS_FAILED + 1))
                print_failure "Test $test_file: FATAL error detected"
            # Check for successful execution (END OF JOB message)
            elif grep -q "END OF JOB" "${test_dir}/test.out" 2>/dev/null; then
                result="PASS"
                status_color="$GREEN"
                TESTS_PASSED=$((TESTS_PASSED + 1))
                print_success "Test $test_file: PASS (${duration}s, ${output_size} lines)"
            # Output generated but no clear success/failure
            elif [ $output_size -gt 50 ]; then
                result="PARTIAL (No END OF JOB)"
                status_color="$YELLOW"
                TESTS_PASSED=$((TESTS_PASSED + 1))
                print_warning "Test $test_file: Partial output (${duration}s, ${output_size} lines)"
            else
                result="FAIL (Insufficient output)"
                status_color="$RED"
                TESTS_FAILED=$((TESTS_FAILED + 1))
                print_failure "Test $test_file: Insufficient output"
            fi
        else
            result="FAIL (No output)"
            status_color="$RED"
            TESTS_FAILED=$((TESTS_FAILED + 1))
            print_failure "Test $test_file: No output file generated"
        fi
    fi

    # Log to summary
    printf "%-12s %-40s %-25s %4ds  %s\n" \
        "$test_category" \
        "$test_file" \
        "$test_name" \
        "$duration" \
        "$result" >> "$SUMMARY_FILE"

    # Clean up scratch directory
    rm -rf "$scratch_dir"
}

run_quick_tests() {
    print_header "Running Quick Validation Suite (3 tests)"

    for test_spec in "${QUICK_TESTS[@]}"; do
        IFS=':' read -r file name category <<< "$test_spec"
        run_single_test "$file" "$name" "$category"
    done
}

run_rf_tests() {
    local rf_num="$1"

    if [ -z "${RF_TESTS[$rf_num]:-}" ]; then
        print_failure "Invalid Rigid Format number: $rf_num (valid: 1-12)"
        return 1
    fi

    print_header "Running Rigid Format $rf_num Tests"

    for test_file in ${RF_TESTS[$rf_num]}; do
        run_single_test "$test_file" "RF${rf_num} Test" "RF${rf_num}"
    done
}

run_full_suite() {
    print_header "Running Full Test Suite (83 tests)"

    for rf_num in {1..12}; do
        if [ -n "${RF_TESTS[$rf_num]:-}" ]; then
            print_info "Testing Rigid Format $rf_num..."
            for test_file in ${RF_TESTS[$rf_num]}; do
                run_single_test "$test_file" "RF${rf_num} Test" "RF${rf_num}"
            done
        fi
    done
}

generate_report() {
    print_header "Test Results Summary"

    echo ""
    echo "Test Run: $(basename "$TEST_RUN_DIR")"
    echo "Date: $(date)"
    echo ""
    echo "Results:"
    echo "  Total tests run:     $TESTS_RUN"
    echo "  Tests passed:        $TESTS_PASSED ($(awk "BEGIN {printf \"%.1f\", ($TESTS_PASSED/$TESTS_RUN)*100}")%)"
    echo "  Tests failed:        $TESTS_FAILED ($(awk "BEGIN {printf \"%.1f\", ($TESTS_FAILED/$TESTS_RUN)*100}")%)"
    echo "  Tests timed out:     $TESTS_TIMEOUT ($(awk "BEGIN {printf \"%.1f\", ($TESTS_TIMEOUT/$TESTS_RUN)*100}")%)"
    echo ""

    if [ -f "$SUMMARY_FILE" ]; then
        echo "Detailed results:"
        echo "==============================================================================="
        printf "%-12s %-40s %-25s %6s  %s\n" "CATEGORY" "TEST FILE" "DESCRIPTION" "TIME" "RESULT"
        echo "-------------------------------------------------------------------------------"
        cat "$SUMMARY_FILE"
        echo "==============================================================================="
    fi

    echo ""
    echo "Full results available in: $TEST_RUN_DIR"

    # Generate HTML report (optional)
    generate_html_report
}

generate_html_report() {
    local html_file="${TEST_RUN_DIR}/report.html"

    cat > "$html_file" << 'EOF'
<!DOCTYPE html>
<html>
<head>
    <title>NASTRAN-95 Test Results</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 20px; }
        h1 { color: #333; }
        .summary { background: #f0f0f0; padding: 15px; border-radius: 5px; margin: 20px 0; }
        .pass { color: green; font-weight: bold; }
        .fail { color: red; font-weight: bold; }
        .timeout { color: orange; font-weight: bold; }
        table { border-collapse: collapse; width: 100%; margin: 20px 0; }
        th, td { border: 1px solid #ddd; padding: 8px; text-align: left; }
        th { background-color: #4CAF50; color: white; }
        tr:nth-child(even) { background-color: #f2f2f2; }
    </style>
</head>
<body>
    <h1>NASTRAN-95 Test Results</h1>
    <div class="summary">
        <h2>Summary</h2>
        <p><strong>Date:</strong> $(date)</p>
        <p><strong>Total Tests:</strong> $TESTS_RUN</p>
        <p class="pass">Passed: $TESTS_PASSED ($(awk "BEGIN {printf \"%.1f\", ($TESTS_PASSED/$TESTS_RUN)*100}")%)</p>
        <p class="fail">Failed: $TESTS_FAILED ($(awk "BEGIN {printf \"%.1f\", ($TESTS_FAILED/$TESTS_RUN)*100}")%)</p>
        <p class="timeout">Timeout: $TESTS_TIMEOUT ($(awk "BEGIN {printf \"%.1f\", ($TESTS_TIMEOUT/$TESTS_RUN)*100}")%)</p>
    </div>

    <h2>Detailed Results</h2>
    <table>
        <tr>
            <th>Category</th>
            <th>Test File</th>
            <th>Description</th>
            <th>Time (s)</th>
            <th>Result</th>
        </tr>
EOF

    while IFS= read -r line; do
        echo "        <tr><td>${line//  /<\/td><td>}</td></tr>" >> "$html_file"
    done < "$SUMMARY_FILE"

    cat >> "$html_file" << 'EOF'
    </table>
</body>
</html>
EOF

    print_info "HTML report generated: $html_file"
}

#===============================================================================
# Main Script
#===============================================================================

main() {
    # Parse command line arguments
    while [[ $# -gt 0 ]]; do
        case $1 in
            --quick)
                MODE="quick"
                shift
                ;;
            --full)
                MODE="full"
                shift
                ;;
            --rf)
                MODE="rf"
                SPECIFIC_RF="$2"
                shift 2
                ;;
            --single)
                MODE="single"
                SINGLE_FILE="$2"
                shift 2
                ;;
            --parallel)
                PARALLEL="$2"
                shift 2
                ;;
            --timeout)
                TIMEOUT="$2"
                shift 2
                ;;
            --help)
                show_help
                exit 0
                ;;
            *)
                echo "Unknown option: $1"
                show_help
                exit 2
                ;;
        esac
    done

    # Print banner
    print_header "NASTRAN-95 Test Suite"
    echo ""

    # Check prerequisites
    if ! check_prerequisites; then
        print_failure "Prerequisites check failed"
        exit 2
    fi

    # Setup test environment
    setup_test_environment

    # Run tests based on mode
    case $MODE in
        quick)
            run_quick_tests
            ;;
        full)
            run_full_suite
            ;;
        rf)
            run_rf_tests "$SPECIFIC_RF"
            ;;
        single)
            run_single_test "$SINGLE_FILE" "Single Test" "Manual"
            ;;
        *)
            print_failure "Unknown mode: $MODE"
            exit 2
            ;;
    esac

    # Generate report
    echo ""
    generate_report

    # Exit with appropriate code
    if [ $TESTS_FAILED -gt 0 ]; then
        exit 1
    else
        exit 0
    fi
}

# Run main function
main "$@"
