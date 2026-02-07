#!/usr/bin/env bash
# find-tests.sh — Find all test files related to a given source file or symbol
# Usage: ./find-tests.sh <file-or-symbol> [search-root]
#
# Searches for:
# 1. Co-located test files (same directory, .test.* / .spec.* / _test.*)
# 2. Mirror test files (in __tests__/, tests/, test/, spec/ directories)
# 3. Test files that import/reference the target
# 4. Test fixtures and factories related to the target

set -euo pipefail

TARGET="${1:?Usage: find-tests.sh <file-or-symbol> [search-root]}"
SEARCH_ROOT="${2:-.}"

# Extract basename without extension
FILENAME=$(basename "$TARGET")
NAME_NO_EXT=$(echo "$FILENAME" | sed 's/\.[^.]*$//')

echo "=== Test Discovery Report ==="
echo "Target: $TARGET"
echo "Base name: $NAME_NO_EXT"
echo "Search root: $SEARCH_ROOT"
echo ""

# --- 1. Co-located test files ---
echo "--- Co-located Tests ---"
DIRNAME=$(dirname "$TARGET")
if [ -d "$SEARCH_ROOT/$DIRNAME" ] 2>/dev/null; then
  find "$SEARCH_ROOT/$DIRNAME" -maxdepth 1 \( \
    -name "${NAME_NO_EXT}.test.*" -o \
    -name "${NAME_NO_EXT}.spec.*" -o \
    -name "${NAME_NO_EXT}_test.*" -o \
    -name "test_${NAME_NO_EXT}.*" \
  \) 2>/dev/null | sort || true
fi
echo ""

# --- 2. Mirror test directories ---
echo "--- Mirror Test Directories ---"
find "$SEARCH_ROOT" \( -path "*/node_modules" -o -path "*/.git" -o -path "*/vendor" \) -prune -o \
  \( -path "*/__tests__/*${NAME_NO_EXT}*" -o \
     -path "*/tests/*${NAME_NO_EXT}*" -o \
     -path "*/test/*${NAME_NO_EXT}*" -o \
     -path "*/spec/*${NAME_NO_EXT}*" \) \
  -type f -print 2>/dev/null | sort || true
echo ""

# --- 3. Test files that reference the target ---
echo "--- Test Files Referencing Target ---"
{
  # JS/TS test files
  grep -rl --include="*.test.*" --include="*.spec.*" --include="*_test.*" \
    -E "(${NAME_NO_EXT}|${FILENAME})" \
    "$SEARCH_ROOT" 2>/dev/null || true

  # Python test files
  grep -rl --include="test_*.py" --include="*_test.py" \
    -E "${NAME_NO_EXT}" \
    "$SEARCH_ROOT" 2>/dev/null || true

  # Go test files
  grep -rl --include="*_test.go" \
    -E "${NAME_NO_EXT}" \
    "$SEARCH_ROOT" 2>/dev/null || true

  # Rust test files
  grep -rl --include="*.rs" -E "#\[cfg\(test\)\]" \
    "$SEARCH_ROOT" 2>/dev/null | while read -r f; do
    if grep -q "$NAME_NO_EXT" "$f" 2>/dev/null; then
      echo "$f"
    fi
  done || true

  # Java/Kotlin test files
  grep -rl --include="*Test.java" --include="*Test.kt" --include="*Spec.java" --include="*Spec.kt" \
    -E "${NAME_NO_EXT}" \
    "$SEARCH_ROOT" 2>/dev/null || true
} | sort -u
echo ""

# --- 4. Test fixtures and factories ---
echo "--- Related Fixtures & Factories ---"
find "$SEARCH_ROOT" \( -path "*/node_modules" -o -path "*/.git" -o -path "*/vendor" \) -prune -o \
  \( -path "*/fixtures/*" -o -path "*/factories/*" -o -path "*/__fixtures__/*" -o -path "*/conftest*" -o -path "*/testdata/*" \) \
  -type f -print 2>/dev/null | \
  xargs grep -l "${NAME_NO_EXT}" 2>/dev/null | sort || true

echo ""
echo "=== End of Test Discovery ==="
