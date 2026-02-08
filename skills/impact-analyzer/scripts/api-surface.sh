#!/usr/bin/env bash
# api-surface.sh — Detect API endpoints affected by a file change
# Usage: ./api-surface.sh <file-path> [search-root]
#
# Scans for route definitions, controllers, and API handlers that reference
# the changed file or its exports

set -euo pipefail

TARGET="${1:?Usage: api-surface.sh <file-path> [search-root]}"
SEARCH_ROOT="${2:-.}"

BASENAME=$(basename "$TARGET" | sed 's/\.[^.]*$//')

echo "=== API Surface Analysis ==="
echo "Target: $TARGET"
echo ""

# --- Express/Fastify/Koa routes (JS/TS) ---
echo "--- Express/Fastify/Koa Route Definitions ---"
grep -rn --include="*.ts" --include="*.js" \
  -E "(router\.(get|post|put|patch|delete|all)|app\.(get|post|put|patch|delete|all))\s*\(" \
  "$SEARCH_ROOT" 2>/dev/null | \
  grep -v node_modules || true
echo ""

# --- Next.js / Remix API routes ---
echo "--- Next.js / Remix API Routes ---"
find "$SEARCH_ROOT" \( -path "*/node_modules" -o -path "*/.git" \) -prune -o \
  \( -path "*/api/*" -o -path "*/app/api/*" -o -path "*/pages/api/*" \) \
  -name "*.ts" -o -name "*.js" -type f -print 2>/dev/null | \
  xargs grep -l "$BASENAME" 2>/dev/null || true
echo ""

# --- Django/Flask/FastAPI routes (Python) ---
echo "--- Python Web Framework Routes ---"
{
  # Flask/FastAPI decorators
  grep -rn --include="*.py" \
    -E "@(app|router|api)\.(get|post|put|patch|delete|route)\(" \
    "$SEARCH_ROOT" 2>/dev/null | grep -v __pycache__ || true

  # Django urls.py
  grep -rn --include="*.py" -E "(path|url)\(" \
    "$SEARCH_ROOT" 2>/dev/null | grep -i "url" | grep -v __pycache__ || true
} | sort -u
echo ""

# --- Go HTTP handlers ---
echo "--- Go HTTP Handlers ---"
grep -rn --include="*.go" \
  -E "(HandleFunc|Handle|Get|Post|Put|Delete|Patch)\(" \
  "$SEARCH_ROOT" 2>/dev/null | grep -v vendor/ || true
echo ""

# --- OpenAPI/Swagger specs ---
echo "--- OpenAPI/Swagger Specifications ---"
find "$SEARCH_ROOT" \( -path "*/node_modules" -o -path "*/.git" \) -prune -o \
  \( -name "openapi.*" -o -name "swagger.*" -o -name "api-spec.*" \) \
  -type f -print 2>/dev/null || true
echo ""

# --- GraphQL schemas ---
echo "--- GraphQL Schemas ---"
find "$SEARCH_ROOT" \( -path "*/node_modules" -o -path "*/.git" \) -prune -o \
  \( -name "*.graphql" -o -name "*.gql" -o -name "schema.*" \) \
  -type f -print 2>/dev/null | head -20 || true

{
  grep -rn --include="*.ts" --include="*.js" --include="*.py" \
    -E "(type Query|type Mutation|@Query|@Mutation|@Resolver)" \
    "$SEARCH_ROOT" 2>/dev/null | grep -v node_modules || true
}
echo ""

# --- gRPC proto files ---
echo "--- gRPC Proto Definitions ---"
find "$SEARCH_ROOT" \( -path "*/node_modules" -o -path "*/.git" \) -prune -o \
  -name "*.proto" -type f -print 2>/dev/null | \
  xargs grep -l "service\|rpc " 2>/dev/null || true
echo ""

# --- Files that reference the target in route context ---
echo "--- Route Files Referencing Target ---"
grep -rn --include="*.ts" --include="*.js" --include="*.py" --include="*.go" \
  -E "(route|controller|handler|endpoint|api)" \
  "$SEARCH_ROOT" 2>/dev/null | \
  grep -i "$BASENAME" | grep -v node_modules | grep -v __pycache__ | head -30 || true

echo ""
echo "=== End of API Surface Analysis ==="
