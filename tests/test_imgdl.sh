#!/usr/bin/env bash
# Basic smoke & unit tests for imgdl (no internet required)

set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"
IMGDL="${PROJECT_ROOT}/bin/imgdl"

PASS=0
FAIL=0

assert_eq() {
    local label="$1"
    local expected="$2"
    local actual="$3"
    if [[ "$expected" == "$actual" ]]; then
        printf "[PASS] %s\n" "$label"
        PASS=$((PASS + 1))
    else
        printf "[FAIL] %s (expected: '%s', actual: '%s')\n" "$label" "$expected" "$actual"
        FAIL=$((FAIL + 1))
    fi
}

assert_status() {
    local label="$1"
    local expected_code="$2"
    shift 2
    "$@" >/dev/null 2>&1
    local actual_code=$?
    assert_eq "$label" "$expected_code" "$actual_code"
}

# 1. Syntax checks
assert_status "bash -n bin/imgdl" 0 bash -n "$IMGDL"
assert_status "bash -n install.sh" 0 bash -n "${PROJECT_ROOT}/install.sh"
assert_status "bash -n src/utils.sh" 0 bash -n "${PROJECT_ROOT}/src/utils.sh"
assert_status "bash -n src/downloader.sh" 0 bash -n "${PROJECT_ROOT}/src/downloader.sh"
assert_status "bash -n src/converter.sh" 0 bash -n "${PROJECT_ROOT}/src/converter.sh"

# 2. CLI flags
assert_status "--help exits 0" 0 "$IMGDL" --help
assert_status "--version exits 0" 0 "$IMGDL" --version
assert_status "install.sh --help exits 0" 0 "${PROJECT_ROOT}/install.sh" --help
assert_status "no URL exits 1" 1 "$IMGDL"
assert_status "invalid quality exits 1" 1 "$IMGDL" -q 150 https://example.com/a.jpg
assert_status "invalid tool exits 1" 1 "$IMGDL" -t invalid https://example.com/a.jpg

# 3. Utility functions
# shellcheck source=../src/utils.sh
source "${PROJECT_ROOT}/src/utils.sh"

assert_eq "filename_from_url strips query" "photo.jpg" "$(filename_from_url 'https://example.com/img/photo.jpg?size=large#top')"
assert_status "is_valid_url accepts https" 0 is_valid_url "https://example.com/a.png"
assert_status "is_valid_url rejects ftp" 1 is_valid_url "ftp://example.com/a.png"

printf "\nSummary: %d passed, %d failed\n" "$PASS" "$FAIL"
(( FAIL == 0 ))
