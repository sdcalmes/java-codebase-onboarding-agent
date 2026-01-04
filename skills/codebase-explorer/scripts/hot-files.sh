#!/bin/bash
# hot-files.sh - Find the most important files to understand
# Usage: ./hot-files.sh [repo-path]

set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  HOT FILES ANALYSIS"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Most imported classes
echo "========================================"
echo "  MOST IMPORTED CLASSES"
echo "========================================"
echo ""
echo "Classes that are imported most frequently (high coupling indicators):"
echo ""

# Find all imports and count them
grep -rh "^import " --include="*.java" . 2>/dev/null | \
    grep -v "java\.\|javax\.\|org\.junit\|org\.mockito\|org\.springframework\." | \
    sed 's/import //; s/;//; s/static //' | \
    sort | uniq -c | sort -rn | \
    head -20 | \
    while read count import; do
        # Get just the class name
        CLASS_NAME=$(echo "$import" | rev | cut -d. -f1 | rev)
        printf "  %4d imports: %s\n" "$count" "$CLASS_NAME"
        echo "               ($import)"
    done

echo ""

# Largest files by line count
echo "========================================"
echo "  LARGEST FILES"
echo "========================================"
echo ""
echo "Java files with most lines of code:"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        LINES=$(wc -l < "$file")
        echo "$LINES $file"
    done | \
    sort -rn | \
    head -20 | \
    while read lines file; do
        CLASS_NAME=$(basename "$file" .java)
        printf "  %5d lines: %s\n" "$lines" "$CLASS_NAME"
        echo "               $file"
    done

echo ""

# Most git commits (if git available)
echo "========================================"
echo "  MOST CHANGED FILES (Git)"
echo "========================================"
echo ""

if git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Files with most commits (high churn):"
    echo ""
    
    git log --format=format: --name-only 2>/dev/null | \
        grep "\.java$" | \
        grep -v "^$" | \
        sort | uniq -c | sort -rn | \
        head -20 | \
        while read count file; do
            if [ -f "$file" ]; then
                CLASS_NAME=$(basename "$file" .java)
                printf "  %4d commits: %s\n" "$count" "$CLASS_NAME"
                echo "                $file"
            fi
        done
else
    echo "  Not a git repository or git not available"
fi

echo ""

# Recent changes
echo "========================================"
echo "  RECENTLY MODIFIED"
echo "========================================"
echo ""

if git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Files changed in last 30 days:"
    echo ""
    
    git log --since="30 days ago" --format=format: --name-only 2>/dev/null | \
        grep "\.java$" | \
        grep -v "^$" | \
        sort -u | \
        head -20 | \
        while read file; do
            if [ -f "$file" ]; then
                CLASS_NAME=$(basename "$file" .java)
                LAST_COMMIT=$(git log -1 --format="%ar" -- "$file" 2>/dev/null)
                echo "  $CLASS_NAME"
                echo "    $file"
                echo "    Last: $LAST_COMMIT"
                echo ""
            fi
        done
else
    echo "  Not a git repository"
fi

# Files with most TODOs/FIXMEs
echo "========================================"
echo "  FILES WITH TODOS/FIXMES"
echo "========================================"
echo ""
echo "Files with technical debt markers:"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        TODOS=$(grep -c "TODO\|FIXME\|HACK\|XXX" "$file" 2>/dev/null || echo 0)
        if [ "$TODOS" -gt 0 ]; then
            echo "$TODOS $file"
        fi
    done | \
    sort -rn | \
    head -15 | \
    while read count file; do
        if [ -n "$count" ] && [ -n "$file" ]; then
            CLASS_NAME=$(basename "$file" .java)
            printf "  %3d TODOs: %s\n" "$count" "$CLASS_NAME"
            echo "             $file"
        fi
    done

echo ""

# Files with most annotations (often important)
echo "========================================"
echo "  HEAVILY ANNOTATED FILES"
echo "========================================"
echo ""
echo "Files with many annotations (often configuration/important):"
echo ""

find . -name "*.java" -type f 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        ANNOTATIONS=$(grep -c "^[[:space:]]*@" "$file" 2>/dev/null || echo 0)
        if [ "$ANNOTATIONS" -gt 5 ]; then
            echo "$ANNOTATIONS $file"
        fi
    done | \
    sort -rn | \
    head -15 | \
    while read count file; do
        CLASS_NAME=$(basename "$file" .java)
        printf "  %3d annotations: %s\n" "$count" "$CLASS_NAME"
        echo "                   $file"
    done

echo ""

# Configuration files
echo "========================================"
echo "  KEY CONFIGURATION FILES"
echo "========================================"
echo ""

echo "Application configuration:"
find . \( -name "application*.yml" -o -name "application*.yaml" -o -name "application*.properties" \) \
    -type f 2>/dev/null | grep -v target | grep -v build | while read file; do
    LINES=$(wc -l < "$file")
    printf "  %4d lines: %s\n" "$LINES" "$file"
done

echo ""
echo "Build configuration:"
for file in pom.xml build.gradle build.gradle.kts settings.gradle settings.gradle.kts; do
    if [ -f "$file" ]; then
        LINES=$(wc -l < "$file")
        printf "  %4d lines: %s\n" "$LINES" "$file"
    fi
done

echo ""

# Interface files (contracts)
echo "========================================"
echo "  INTERFACE DEFINITIONS"
echo "========================================"
echo ""
echo "Interfaces (contracts to understand):"
echo ""

grep -rl "^public interface " --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    head -20 | \
    while read file; do
        INTERFACE_NAME=$(basename "$file" .java)
        METHODS=$(grep -c "^\s*[a-zA-Z].*(.*);" "$file" 2>/dev/null || echo 0)
        printf "  %s (%d methods)\n" "$INTERFACE_NAME" "$METHODS"
        echo "    $file"
    done

echo ""

echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
