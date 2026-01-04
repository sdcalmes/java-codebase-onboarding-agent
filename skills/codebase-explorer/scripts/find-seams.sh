#!/bin/bash
# find-seams.sh - Identify module boundaries and natural seams in the codebase
# Usage: ./find-seams.sh [repo-path]

# Don't use set -e as many greps may return empty results
# set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  MODULE SEAMS ANALYSIS"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "Looking for natural boundaries and module seams..."
echo ""

# Find source directory
SRC_MAIN=$(find . -path "*/src/main/java" -type d 2>/dev/null | head -1)

if [ -z "$SRC_MAIN" ]; then
    echo "WARNING: No src/main/java directory found"
    SRC_MAIN="."
fi

# Get base package
BASE_PACKAGE=$(find "$SRC_MAIN" -name "*.java" -type f 2>/dev/null | head -1 | xargs grep "^package " 2>/dev/null | sed 's/package //; s/;//' | cut -d. -f1-3)

echo "Base package: $BASE_PACKAGE"
echo ""

# Domain clusters - packages that seem to form a cohesive unit
echo "========================================"
echo "  DOMAIN CLUSTERS"
echo "========================================"
echo ""
echo "Top-level domain packages (potential bounded contexts):"
echo ""

# Find second-level packages and count their contents
find "$SRC_MAIN" -mindepth 4 -maxdepth 4 -type d 2>/dev/null | \
    while read dir; do
        PKG_NAME=$(basename "$dir")
        JAVA_COUNT=$(find "$dir" -name "*.java" -type f 2>/dev/null | wc -l)
        if [ "$JAVA_COUNT" -gt 3 ]; then
            echo "$JAVA_COUNT $dir $PKG_NAME"
        fi
    done | \
    sort -rn | \
    head -20 | \
    while read count dir name; do
        # Check for typical domain structure indicators
        HAS_ENTITY=$(find "$dir" -name "*.java" -exec grep -l "@Entity\|@Document" {} \; 2>/dev/null | wc -l)
        HAS_SERVICE=$(find "$dir" -name "*Service*.java" -type f 2>/dev/null | wc -l)
        HAS_CONTROLLER=$(find "$dir" -name "*Controller*.java" -o -name "*Resource*.java" 2>/dev/null | wc -l)
        HAS_REPOSITORY=$(find "$dir" -name "*Repository*.java" -o -name "*Repo.java" 2>/dev/null | wc -l)
        
        COMPLETENESS=""
        [ "$HAS_ENTITY" -gt 0 ] && COMPLETENESS="${COMPLETENESS}E"
        [ "$HAS_SERVICE" -gt 0 ] && COMPLETENESS="${COMPLETENESS}S"
        [ "$HAS_CONTROLLER" -gt 0 ] && COMPLETENESS="${COMPLETENESS}C"
        [ "$HAS_REPOSITORY" -gt 0 ] && COMPLETENESS="${COMPLETENESS}R"
        
        if [ -n "$COMPLETENESS" ]; then
            printf "  %-20s %3d files [%s]\n" "$name" "$count" "$COMPLETENESS"
            echo "      $dir"
        fi
    done

echo ""
echo "  Legend: E=Entities, S=Services, C=Controllers, R=Repositories"
echo ""

# API groupings - REST endpoints by base path
echo "========================================"
echo "  API GROUPINGS"
echo "========================================"
echo ""
echo "REST endpoints grouped by base path:"
echo ""

grep -rh "@RequestMapping\|@GetMapping\|@PostMapping\|@PutMapping\|@DeleteMapping" \
    --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    grep -oP '["'\'']/[^"'\'']*["'\'']' | \
    tr -d "\"'" | \
    cut -d'/' -f2 | \
    sort | uniq -c | sort -rn | \
    head -15 | \
    while read count path; do
        if [ -n "$path" ]; then
            printf "  /%s - %d endpoints\n" "$path" "$count"
        fi
    done

echo ""

# Event handlers - async boundaries
echo "========================================"
echo "  EVENT HANDLERS (Async Boundaries)"
echo "========================================"
echo ""

echo "Kafka Topics:"
grep -rh "@KafkaListener" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    grep -oP 'topics?\s*=\s*["'\''][^"'\'']+["'\'']' | \
    tr -d "\"'" | sed 's/topics\?=//' | \
    sort -u | \
    while read topic; do
        echo "  - $topic"
    done

echo ""
echo "RabbitMQ Queues:"
grep -rh "@RabbitListener" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    grep -oP 'queues?\s*=\s*["'\''][^"'\'']+["'\'']' | \
    tr -d "\"'" | sed 's/queues\?=//' | \
    sort -u | \
    while read queue; do
        echo "  - $queue"
    done

echo ""
echo "Spring Events:"
grep -rln "@EventListener\|ApplicationEventPublisher" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        CLASS=$(basename "$file" .java)
        echo "  - $CLASS"
    done | head -15

echo ""

# External clients - integration points
echo "========================================"
echo "  EXTERNAL CLIENTS"
echo "========================================"
echo ""
echo "HTTP Clients (outbound integrations):"

# Feign clients
FEIGN_CLIENTS=$(grep -rln "@FeignClient" --include="*.java" . 2>/dev/null | grep -v "/test/")
if [ -n "$FEIGN_CLIENTS" ]; then
    echo ""
    echo "  Feign Clients:"
    echo "$FEIGN_CLIENTS" | while read file; do
        CLIENT_NAME=$(basename "$file" .java)
        URL=$(grep -oP '@FeignClient\s*\([^)]*url\s*=\s*["'\'']\K[^"'\'']+' "$file" 2>/dev/null | head -1)
        NAME=$(grep -oP '@FeignClient\s*\([^)]*name\s*=\s*["'\'']\K[^"'\'']+' "$file" 2>/dev/null | head -1)
        if [ -n "$URL" ]; then
            echo "    - $CLIENT_NAME -> $URL"
        elif [ -n "$NAME" ]; then
            echo "    - $CLIENT_NAME (service: $NAME)"
        else
            echo "    - $CLIENT_NAME"
        fi
    done
fi

# RestTemplate / WebClient usage
REST_TEMPLATE=$(grep -rln "RestTemplate\|WebClient" --include="*.java" . 2>/dev/null | grep -v "/test/" | wc -l)
if [ "$REST_TEMPLATE" -gt 0 ]; then
    echo ""
    echo "  RestTemplate/WebClient usage: $REST_TEMPLATE files"
fi

echo ""

# Low coupling packages - potential extraction candidates
echo "========================================"
echo "  LOW COUPLING PACKAGES"
echo "========================================"
echo ""
echo "Packages with few external dependencies (extraction candidates):"
echo ""

# Temporary file for analysis
DEPS_FILE=$(mktemp)
trap "rm -f $DEPS_FILE" EXIT

# For each package, count how many other packages depend on it
find "$SRC_MAIN" -mindepth 4 -maxdepth 4 -type d 2>/dev/null | \
    while read dir; do
        PKG_PATH=$(echo "$dir" | sed "s|$SRC_MAIN/||")
        PKG_NAME=$(echo "$PKG_PATH" | tr '/' '.')
        
        # Count files in this package
        FILE_COUNT=$(find "$dir" -name "*.java" -type f 2>/dev/null | wc -l)
        
        if [ "$FILE_COUNT" -gt 2 ]; then
            # Count how many other files import from this package
            IMPORT_COUNT=$(grep -rh "^import $PKG_NAME" --include="*.java" . 2>/dev/null | \
                grep -v "$PKG_PATH" | wc -l)
            
            SHORT_NAME=$(basename "$dir")
            echo "$IMPORT_COUNT $FILE_COUNT $SHORT_NAME $dir"
        fi
    done | \
    sort -n | \
    head -15 | \
    while read imports files name dir; do
        if [ "$imports" -lt 5 ]; then
            printf "  %-20s %2d files, %2d external imports\n" "$name" "$files" "$imports"
            echo "      $dir"
        fi
    done

echo ""

# Utility/Common packages
echo "========================================"
echo "  SHARED/UTILITY PACKAGES"
echo "========================================"
echo ""
echo "Packages that are widely used (shared infrastructure):"
echo ""

find "$SRC_MAIN" -type d 2>/dev/null | \
    while read dir; do
        PKG_PATH=$(echo "$dir" | sed "s|$SRC_MAIN/||")
        PKG_NAME=$(echo "$PKG_PATH" | tr '/' '.')
        
        # Count how many other packages import from this one
        IMPORT_COUNT=$(grep -rh "^import $PKG_NAME" --include="*.java" . 2>/dev/null | wc -l)
        
        if [ "$IMPORT_COUNT" -gt 20 ]; then
            SHORT_NAME=$(basename "$dir")
            echo "$IMPORT_COUNT $SHORT_NAME $dir"
        fi
    done | \
    sort -rn | \
    head -10 | \
    while read count name dir; do
        printf "  %-20s imported %3d times\n" "$name" "$count"
    done

echo ""

# Configuration packages
echo "========================================"
echo "  CONFIGURATION MODULES"
echo "========================================"
echo ""

find . -name "*Config*.java" -o -name "*Configuration*.java" 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        CONFIG_NAME=$(basename "$file" .java)
        
        # Check what it configures
        BEANS=$(grep -c "@Bean" "$file" 2>/dev/null || echo 0)
        
        if [ "$BEANS" -gt 0 ]; then
            printf "  %-30s %2d beans\n" "$CONFIG_NAME" "$BEANS"
        fi
    done | head -15

echo ""

# Suggested module boundaries
echo "========================================"
echo "  SUGGESTED MODULE BOUNDARIES"
echo "========================================"
echo ""
echo "Based on the analysis, these could be separate modules:"
echo ""

# Look for packages that have complete vertical slices
find "$SRC_MAIN" -mindepth 4 -maxdepth 4 -type d 2>/dev/null | \
    while read dir; do
        NAME=$(basename "$dir")
        
        # Check for complete structure
        HAS_ENTITY=$(find "$dir" -name "*.java" -exec grep -l "@Entity" {} \; 2>/dev/null | wc -l)
        HAS_SERVICE=$(find "$dir" -name "*Service*.java" 2>/dev/null | wc -l)
        HAS_REPOSITORY=$(find "$dir" -name "*Repository*.java" 2>/dev/null | wc -l)
        HAS_CONTROLLER=$(find "$dir" -name "*Controller*.java" -o -name "*Resource*.java" 2>/dev/null | wc -l)
        
        # Must have at least 3 of 4 components
        SCORE=$((HAS_ENTITY > 0 ? 1 : 0))
        SCORE=$((SCORE + (HAS_SERVICE > 0 ? 1 : 0)))
        SCORE=$((SCORE + (HAS_REPOSITORY > 0 ? 1 : 0)))
        SCORE=$((SCORE + (HAS_CONTROLLER > 0 ? 1 : 0)))
        
        if [ "$SCORE" -ge 3 ]; then
            FILES=$(find "$dir" -name "*.java" -type f 2>/dev/null | wc -l)
            echo "$SCORE $FILES $NAME $dir"
        fi
    done | \
    sort -rn | \
    head -10 | \
    while read score files name dir; do
        echo "  📦 $name"
        echo "      Files: $files"
        echo "      Path: $dir"
        echo ""
    done

echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
