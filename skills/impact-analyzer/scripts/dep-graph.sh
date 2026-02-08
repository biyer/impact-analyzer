#!/usr/bin/env bash
# dep-graph.sh — Generate a dependency graph for a given file
# Usage: ./dep-graph.sh <file-path> [search-root] [max-depth]
#
# Outputs a tree-style dependency graph and a Mermaid diagram
# showing who imports the target (reverse dependency graph)

set -euo pipefail

TARGET="${1:?Usage: dep-graph.sh <file-path> [search-root] [max-depth]}"
SEARCH_ROOT="${2:-.}"
MAX_DEPTH="${3:-3}"

# Normalize: strip search root prefix if present
TARGET_REL=$(echo "$TARGET" | sed "s|^${SEARCH_ROOT}/||")
BASENAME=$(basename "$TARGET" | sed 's/\.[^.]*$//')

echo "=== Dependency Graph ==="
echo "Target: $TARGET_REL"
echo "Max depth: $MAX_DEPTH"
echo ""

# Collect all dependents into a temp file
TMPFILE=$(mktemp)
trap 'rm -f "$TMPFILE"' EXIT

# Function to find direct importers of a file
find_importers() {
  local target_name="$1"
  local base=$(basename "$target_name" | sed 's/\.[^.]*$//')

  grep -rl --include="*.ts" --include="*.tsx" --include="*.js" --include="*.jsx" \
    --include="*.py" --include="*.go" --include="*.rs" --include="*.java" --include="*.kt" \
    -E "(import.*${base}|require.*${base}|from\s+.*${base}|use\s+.*${base})" \
    "$SEARCH_ROOT" 2>/dev/null | \
    grep -v node_modules | grep -v .git | grep -v vendor | \
    sed "s|^${SEARCH_ROOT}/||" | sort -u || true
}

# --- Tree-style output ---
echo "--- Reverse Dependency Tree ---"
echo "$TARGET_REL"

# Level 1: Direct importers
LEVEL1=$(find_importers "$BASENAME")
if [ -n "$LEVEL1" ]; then
  echo "$LEVEL1" | while read -r dep1; do
    echo "  -> $dep1"

    if [ "$MAX_DEPTH" -ge 2 ]; then
      dep1_base=$(basename "$dep1" | sed 's/\.[^.]*$//')
      LEVEL2=$(find_importers "$dep1_base")
      if [ -n "$LEVEL2" ]; then
        echo "$LEVEL2" | head -10 | while read -r dep2; do
          # Avoid circular deps
          if [ "$dep2" != "$TARGET_REL" ] && [ "$dep2" != "$dep1" ]; then
            echo "    -> $dep2"

            if [ "$MAX_DEPTH" -ge 3 ]; then
              dep2_base=$(basename "$dep2" | sed 's/\.[^.]*$//')
              LEVEL3=$(find_importers "$dep2_base")
              if [ -n "$LEVEL3" ]; then
                echo "$LEVEL3" | head -5 | while read -r dep3; do
                  if [ "$dep3" != "$TARGET_REL" ] && [ "$dep3" != "$dep1" ] && [ "$dep3" != "$dep2" ]; then
                    echo "      -> $dep3"
                  fi
                done
              fi
            fi
          fi
        done
      fi
    fi
  done
fi

echo ""

# --- Mermaid diagram ---
echo "--- Mermaid Diagram ---"
echo "graph TD"

if [ -n "$LEVEL1" ]; then
  # Sanitize node names for Mermaid (replace / and . with _)
  TARGET_NODE=$(echo "$TARGET_REL" | sed 's/[\/\.\-]/_/g')
  echo "  ${TARGET_NODE}[\"$TARGET_REL\"]"

  echo "$LEVEL1" | head -20 | while read -r dep; do
    DEP_NODE=$(echo "$dep" | sed 's/[\/\.\-]/_/g')
    echo "  ${DEP_NODE}[\"$dep\"] --> ${TARGET_NODE}"
  done
fi

echo ""
echo "=== End of Dependency Graph ==="
