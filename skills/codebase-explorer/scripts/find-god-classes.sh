#!/bin/bash
# find-god-classes.sh - Find oversized classes that are code smells
# Usage: ./find-god-classes.sh [repo-path]

set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  GOD CLASS DETECTION"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""
echo "Looking for code smells indicating oversized/overloaded classes..."
echo ""

# Thresholds
LINE_THRESHOLD=500
METHOD_THRESHOLD=20
IMPORT_THRESHOLD=30
INJECTION_THRESHOLD=10

# Classes with more than 500 lines
echo "========================================"
echo "  LARGE CLASSES (>$LINE_THRESHOLD lines)"
echo "========================================"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        LINES=$(wc -l < "$file" | tr -d ' ')
        if [ "$LINES" -gt "$LINE_THRESHOLD" ]; then
            echo "$LINES $file"
        fi
    done | \
    sort -rn | \
    while read line; do
        lines=$(echo "$line" | awk '{print $1}')
        file=$(echo "$line" | awk '{print $2}')
        if [ -n "$file" ]; then
            CLASS_NAME=$(basename "$file" .java)
            printf "  ⚠️  %s: %d lines\n" "$CLASS_NAME" "$lines"
            echo "      $file"
            echo ""
        fi
    done

# Classes with more than 20 methods
echo "========================================"
echo "  MANY METHODS (>$METHOD_THRESHOLD methods)"
echo "========================================"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        # Count method definitions (simplified - public/private/protected followed by return type and name)
        METHODS=$(grep -cE "^\s*(public|private|protected)\s+(\w+\s+)+\w+\s*\(" "$file" 2>/dev/null | head -1 || echo 0)
        METHODS=$(echo "$METHODS" | tr -d ' ')
        if [ -n "$METHODS" ] && [ "$METHODS" -gt "$METHOD_THRESHOLD" ] 2>/dev/null; then
            echo "$METHODS $file"
        fi
    done | \
    sort -rn | \
    head -20 | \
    while read line; do
        count=$(echo "$line" | awk '{print $1}')
        file=$(echo "$line" | awk '{print $2}')
        if [ -n "$file" ] && [ -n "$count" ]; then
            CLASS_NAME=$(basename "$file" .java)
            printf "  ⚠️  %s: %d methods\n" "$CLASS_NAME" "$count"
            echo "      $file"
            echo ""
        fi
    done

# Classes with more than 30 imports
echo "========================================"
echo "  MANY IMPORTS (>$IMPORT_THRESHOLD imports)"
echo "========================================"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        IMPORTS=$(grep -c "^import " "$file" 2>/dev/null | head -1 || echo 0)
        IMPORTS=$(echo "$IMPORTS" | tr -d ' ')
        if [ -n "$IMPORTS" ] && [ "$IMPORTS" -gt "$IMPORT_THRESHOLD" ] 2>/dev/null; then
            echo "$IMPORTS $file"
        fi
    done | \
    sort -rn | \
    head -20 | \
    while read line; do
        count=$(echo "$line" | awk '{print $1}')
        file=$(echo "$line" | awk '{print $2}')
        if [ -n "$file" ] && [ -n "$count" ]; then
            CLASS_NAME=$(basename "$file" .java)
            printf "  ⚠️  %s: %d imports\n" "$CLASS_NAME" "$count"
            echo "      $file"
            echo ""
        fi
    done

# Classes with many injected dependencies
echo "========================================"
echo "  MANY DEPENDENCIES (>$INJECTION_THRESHOLD injections)"
echo "========================================"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        # Count @Autowired, @Inject, or constructor injection patterns
        INJECTIONS=$(grep -cE "@Autowired|@Inject|private final \w+ \w+;" "$file" 2>/dev/null | head -1 || echo 0)
        INJECTIONS=$(echo "$INJECTIONS" | tr -d ' ')
        if [ -n "$INJECTIONS" ] && [ "$INJECTIONS" -gt "$INJECTION_THRESHOLD" ] 2>/dev/null; then
            echo "$INJECTIONS $file"
        fi
    done | \
    sort -rn | \
    head -20 | \
    while read line; do
        count=$(echo "$line" | awk '{print $1}')
        file=$(echo "$line" | awk '{print $2}')
        if [ -n "$file" ] && [ -n "$count" ]; then
            CLASS_NAME=$(basename "$file" .java)
            printf "  ⚠️  %s: %d injected dependencies\n" "$CLASS_NAME" "$count"
            echo "      $file"
            echo ""
        fi
    done

# Combined score - classes with multiple issues
echo "========================================"
echo "  GOD CLASS CANDIDATES (multiple issues)"
echo "========================================"
echo ""
echo "Classes exceeding multiple thresholds:"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        LINES=$(wc -l < "$file" | tr -d ' ')
        METHODS=$(grep -cE "^\s*(public|private|protected)\s+(\w+\s+)+\w+\s*\(" "$file" 2>/dev/null | head -1 | tr -d ' ' || echo 0)
        IMPORTS=$(grep -c "^import " "$file" 2>/dev/null | head -1 | tr -d ' ' || echo 0)
        INJECTIONS=$(grep -cE "@Autowired|@Inject|private final \w+ \w+;" "$file" 2>/dev/null | head -1 | tr -d ' ' || echo 0)
        
        # Set defaults if empty
        METHODS=${METHODS:-0}
        IMPORTS=${IMPORTS:-0}
        INJECTIONS=${INJECTIONS:-0}
        
        ISSUES=0
        ISSUE_DESC=""
        
        if [ "$LINES" -gt "$LINE_THRESHOLD" ] 2>/dev/null; then
            ISSUES=$((ISSUES + 1))
            ISSUE_DESC="$ISSUE_DESC ${LINES}L"
        fi
        if [ "$METHODS" -gt "$METHOD_THRESHOLD" ] 2>/dev/null; then
            ISSUES=$((ISSUES + 1))
            ISSUE_DESC="$ISSUE_DESC ${METHODS}M"
        fi
        if [ "$IMPORTS" -gt "$IMPORT_THRESHOLD" ] 2>/dev/null; then
            ISSUES=$((ISSUES + 1))
            ISSUE_DESC="$ISSUE_DESC ${IMPORTS}I"
        fi
        if [ "$INJECTIONS" -gt "$INJECTION_THRESHOLD" ] 2>/dev/null; then
            ISSUES=$((ISSUES + 1))
            ISSUE_DESC="$ISSUE_DESC ${INJECTIONS}D"
        fi
        
        if [ "$ISSUES" -ge 2 ] 2>/dev/null; then
            echo "$ISSUES $file $ISSUE_DESC"
        fi
    done | \
    sort -rn | \
    head -15 | \
    while read line; do
        issues=$(echo "$line" | awk '{print $1}')
        file=$(echo "$line" | awk '{print $2}')
        desc=$(echo "$line" | cut -d' ' -f3-)
        if [ -n "$file" ]; then
            CLASS_NAME=$(basename "$file" .java)
            echo "  🚨 $CLASS_NAME"
            echo "      Issues:$desc"
            echo "      (L=lines, M=methods, I=imports, D=dependencies)"
            echo "      $file"
            echo ""
        fi
    done

# Services with many responsibilities
echo "========================================"
echo "  OVERLOADED SERVICES"
echo "========================================"
echo ""
echo "Services that might be doing too much:"
echo ""

find . -name "*Service.java" -o -name "*ServiceImpl.java" 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        if [ -f "$file" ]; then
            LINES=$(wc -l < "$file" | tr -d ' ')
            METHODS=$(grep -cE "^\s*public\s+\w+\s+\w+\s*\(" "$file" 2>/dev/null | head -1 | tr -d ' ' || echo 0)
            METHODS=${METHODS:-0}
            
            if [ "$LINES" -gt 300 ] 2>/dev/null || [ "$METHODS" -gt 15 ] 2>/dev/null; then
                echo "$LINES $METHODS $file"
            fi
        fi
    done | \
    sort -rn | \
    head -10 | \
    while read line; do
        lines=$(echo "$line" | awk '{print $1}')
        methods=$(echo "$line" | awk '{print $2}')
        file=$(echo "$line" | awk '{print $3}')
        if [ -n "$file" ]; then
            CLASS_NAME=$(basename "$file" .java)
            printf "  %s: %d lines, %d public methods\n" "$CLASS_NAME" "$lines" "$methods"
            echo "      $file"
            echo ""
        fi
    done

echo ""
echo "========================================"
echo "  RECOMMENDATIONS"
echo "========================================"
echo ""
echo "Consider refactoring classes with:"
echo "  - More than $LINE_THRESHOLD lines → Split into smaller classes"
echo "  - More than $METHOD_THRESHOLD methods → Extract related methods to new classes"
echo "  - More than $IMPORT_THRESHOLD imports → Too many dependencies, needs decomposition"
echo "  - More than $INJECTION_THRESHOLD injections → Violates Single Responsibility Principle"
echo ""
echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
