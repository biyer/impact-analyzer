#!/usr/bin/env bash
# trace-imports.sh — Find all files that import/require a given module
# Usage: ./trace-imports.sh <file-or-module-path> [search-root]
#
# Supports: JavaScript/TypeScript, Python, Go, Rust, Java/Kotlin

set -euo pipefail

TARGET="${1:?Usage: trace-imports.sh <file-or-module-path> [search-root]}"
SEARCH_ROOT="${2:-.}"

# Normalize target: strip extensions and leading ./
NORMALIZED=$(echo "$TARGET" | sed 's/\.\(ts\|tsx\|js\|jsx\|mjs\|cjs\|py\|go\|rs\|java\|kt\)$//' | sed 's|^\./||')

# Also get just the basename for unqualified imports
BASENAME=$(basename "$NORMALIZED")

echo "=== Import Trace Report ==="
echo "Target: $TARGET"
echo "Normalized: $NORMALIZED"
echo "Search root: $SEARCH_ROOT"
echo ""

# --- JavaScript / TypeScript ---
echo "--- JavaScript/TypeScript Imports ---"
{
  # ES6 imports: import ... from 'target'
  grep -rn --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" --include="*.mjs" --include="*.cjs" \
    -E "(import\s+.*from\s+['\"].*${BASENAME}['\"]|require\(['\"].*${BASENAME}['\"]\))" \
    "$SEARCH_ROOT" 2>/dev/null || true

  # Dynamic imports: import('target')
  grep -rn --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" \
    -E "import\(['\"].*${BASENAME}['\"]\)" \
    "$SEARCH_ROOT" 2>/dev/null || true
} | sort -u

echo ""

# --- Python ---
echo "--- Python Imports ---"
{
  # from module import ...
  grep -rn --include="*.py" \
    -E "(from\s+.*${BASENAME}\s+import|import\s+.*${BASENAME})" \
    "$SEARCH_ROOT" 2>/dev/null || true

  # importlib usage
  grep -rn --include="*.py" \
    -E "importlib\.import_module\(['\"].*${BASENAME}['\"]\)" \
    "$SEARCH_ROOT" 2>/dev/null || true
} | sort -u

echo ""

# --- Go ---
echo "--- Go Imports ---"
grep -rn --include="*.go" \
  -E "\".*${BASENAME}\"" \
  "$SEARCH_ROOT" 2>/dev/null | grep -v vendor/ | sort -u || true

echo ""

# --- Rust ---
echo "--- Rust Imports ---"
grep -rn --include="*.rs" \
  -E "(use\s+.*${BASENAME}|mod\s+${BASENAME})" \
  "$SEARCH_ROOT" 2>/dev/null | sort -u || true

echo ""

# --- Java / Kotlin ---
echo "--- Java/Kotlin Imports ---"
grep -rn --include="*.java" --include="*.kt" --include="*.kts" \
  -E "import\s+.*${BASENAME}" \
  "$SEARCH_ROOT" 2>/dev/null | sort -u || true

echo ""
echo "=== End of Import Trace ==="
