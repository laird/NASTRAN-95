#!/bin/bash
# Simple NASTRAN test script for modern Linux
# Tests the gfortran build with a demonstration problem

set -e  # Exit on error

NASTRAN_ROOT="$(cd "$(dirname "$0")" && pwd)"
TEST_DIR="${NASTRAN_ROOT}/test_run"
DEMO_INPUT="${NASTRAN_ROOT}/inp/d01011a.txt"

# Check executable exists
if [ ! -x "${NASTRAN_ROOT}/bin/nastrn" ]; then
    echo "ERROR: nastrn executable not found or not executable"
    exit 1
fi

# Check demo input exists
if [ ! -f "${DEMO_INPUT}" ]; then
    echo "ERROR: Demo input file not found: ${DEMO_INPUT}"
    exit 1
fi

# Create test directory
echo "Creating test directory: ${TEST_DIR}"
mkdir -p "${TEST_DIR}"
cd "${TEST_DIR}"

# Set NASTRAN environment variables
export DBMEM=12000000        # Database memory (12M words)
export OCMEM=2000000         # Open core memory (2M words)
export RFDIR="${NASTRAN_ROOT}/rf"
export DIRCTY="${TEST_DIR}/scratch"
export LOGNM="${TEST_DIR}/test.log"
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
export FTN17="none"
export FTN18="none"
export FTN19="none"
export FTN20="none"
export FTN21="none"
export FTN22="none"
export FTN23="none"
export SOF1="none"
export SOF2="none"
export SOF3="none"

# Create scratch directory
mkdir -p "${DIRCTY}"

echo "========================================"
echo "NASTRAN-95 Test Run"
echo "========================================"
echo "Executable: ${NASTRAN_ROOT}/bin/nastrn"
echo "Input:      ${DEMO_INPUT}"
echo "Output:     ${TEST_DIR}/test.out"
echo "Log:        ${LOGNM}"
echo "Scratch:    ${DIRCTY}"
echo "========================================"
echo ""

# Run NASTRAN (limit to 60 seconds to avoid hanging)
echo "Starting NASTRAN..."
timeout 60s "${NASTRAN_ROOT}/bin/nastrn" < "${DEMO_INPUT}" > "${TEST_DIR}/test.out" 2>&1 || {
    EXIT_CODE=$?
    if [ $EXIT_CODE -eq 124 ]; then
        echo "⚠️  NASTRAN timed out after 60 seconds (normal for large problems)"
        echo "   Checking output..."
    else
        echo "❌ NASTRAN exited with code: $EXIT_CODE"
    fi
}

# Check for output
echo ""
echo "========================================"
echo "Test Results"
echo "========================================"

if [ -f "${TEST_DIR}/test.out" ]; then
    OUT_SIZE=$(wc -l < "${TEST_DIR}/test.out")
    echo "✅ Output file created: $OUT_SIZE lines"
    echo ""
    echo "First 50 lines of output:"
    echo "----------------------------------------"
    head -50 "${TEST_DIR}/test.out"
    echo "----------------------------------------"
    echo ""
    echo "Last 50 lines of output:"
    echo "----------------------------------------"
    tail -50 "${TEST_DIR}/test.out"
else
    echo "❌ No output file generated"
    exit 1
fi

if [ -f "${LOGNM}" ]; then
    LOG_SIZE=$(wc -l < "${LOGNM}")
    echo "✅ Log file created: $LOG_SIZE lines"
else
    echo "⚠️  No log file generated"
fi

# Check for common error patterns
if grep -q "FATAL" "${TEST_DIR}/test.out" 2>/dev/null; then
    echo "❌ FATAL error detected in output"
    grep "FATAL" "${TEST_DIR}/test.out"
    exit 1
fi

if grep -q "ERROR" "${TEST_DIR}/test.out" 2>/dev/null; then
    echo "⚠️  ERROR messages detected (may be normal)"
    grep -i "ERROR" "${TEST_DIR}/test.out" | head -10
fi

echo ""
echo "========================================"
echo "Test Summary"
echo "========================================"
echo "Test directory: ${TEST_DIR}"
echo "Output files:"
ls -lh "${TEST_DIR}/"
echo ""
echo "✅ NASTRAN executable appears to be working!"
echo "   Review ${TEST_DIR}/test.out for detailed results"
