#!/usr/bin/env bash

# Collect test descriptions and metadata for spec validation.
#
# This script scans Minitest files and extracts test descriptions,
# file paths, and requirement metadata tags from inline comments. Output is JSON for easy
# parsing by the sdd:validate command.
#
# Usage: ./collect-test-descriptions.sh [OPTIONS]
#
# OPTIONS:
#   --json              Output in JSON format (default)
#   --requirement TAG   Filter tests by requirement metadata tag (e.g., "FR-001")
#   --help, -h          Show help message
#
# OUTPUTS:
#   JSON array of test descriptions with file paths and metadata.
#
# PREREQUISITES:
#   - Ruby must be available
#   - Test files should be under test/

set -e

# Parse command line arguments
JSON_MODE=true
REQUIREMENT_FILTER=""

for arg in "$@"; do
    case "$arg" in
        --json)
            JSON_MODE=true
            ;;
        --requirement)
            shift
            REQUIREMENT_FILTER="$1"
            ;;
        --help|-h)
            cat << 'EOF'
Usage: collect-test-descriptions.sh [OPTIONS]

Collect test descriptions and metadata for spec validation.

OPTIONS:
  --json              Output in JSON format (default)
  --requirement TAG   Filter tests by requirement tag (e.g., "FR-001")
  --help, -h          Show this help message

EXAMPLES:
  # Collect all test descriptions
  ./collect-test-descriptions.sh

  # Filter to a specific requirement
  ./collect-test-descriptions.sh --requirement FR-001

EOF
            exit 0
            ;;
    esac
done

# Source common functions
SCRIPT_DIR="$(CDPATH="" cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "$SCRIPT_DIR/common.sh"

REPO_ROOT=$(get_repo_root)
cd "$REPO_ROOT"

# Collect test files
TEST_FILES=$(find test -type f -name "*_test.rb" 2>/dev/null || true)

if [[ -z "$TEST_FILES" ]]; then
  echo '{"tests":[],"count":0,"summary":"No test files found"}'
  exit 0
fi

TMP_JSON=$(mktemp)
{
  echo '{"tests":['
  first=true
  while IFS= read -r file; do
    [[ -z "$file" ]] && continue
    line_no=0
    pending_requirement=""
    while IFS= read -r line; do
      line_no=$((line_no + 1))

      if [[ "$line" =~ ^[[:space:]]*#[[:space:]]*requirement:[[:space:]]*([A-Za-z0-9_-]+) ]]; then
        pending_requirement="${BASH_REMATCH[1]}"
        continue
      fi

      if [[ "$line" =~ test[[:space:]]+\"([^\"]+)\"[[:space:]]+do ]]; then
        description="${BASH_REMATCH[1]}"

        if [[ -n "$REQUIREMENT_FILTER" && "$pending_requirement" != "$REQUIREMENT_FILTER" ]]; then
          pending_requirement=""
          continue
        fi

        if [[ "$first" == true ]]; then
          first=false
        else
          echo ','
        fi

        esc_description=$(printf '%s' "$description" | sed 's/"/\\"/g')
        esc_file=$(printf '%s' "$file" | sed 's/"/\\"/g')
        test_id="${file}:${line_no}"
        esc_test_id=$(printf '%s' "$test_id" | sed 's/"/\\"/g')

        if [[ -n "$pending_requirement" ]]; then
          printf '{"id":"%s","description":"%s","file_path":"%s","line_number":%d,"status":"unknown","requirement":"%s"}' \
            "$esc_test_id" "$esc_description" "$esc_file" "$line_no" "$pending_requirement"
        else
          printf '{"id":"%s","description":"%s","file_path":"%s","line_number":%d,"status":"unknown"}' \
            "$esc_test_id" "$esc_description" "$esc_file" "$line_no"
        fi

        pending_requirement=""
      fi
    done < "$file"
  done <<< "$TEST_FILES"

  echo ']}'
} > "$TMP_JSON"

if has_jq; then
  jq '{tests: .tests, count: (.tests | length), summary: "Collected test descriptions from Minitest files"}' "$TMP_JSON"
else
  cat "$TMP_JSON"
fi

rm -f "$TMP_JSON"
