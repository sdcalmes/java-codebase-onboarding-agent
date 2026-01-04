#!/bin/bash
# find-circular-deps.sh - Find circular/bidirectional dependencies between packages
# Usage: ./find-circular-deps.sh [repo-path]

set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  CIRCULAR DEPENDENCY DETECTION"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Find source directory
SRC_MAIN=$(find . -path "*/src/main/java" -type d 2>/dev/null | head -1)

if [ -z "$SRC_MAIN" ]; then
    echo "ERROR: No src/main/java directory found"
    exit 1
fi

# Get base package
BASE_PACKAGE=$(find "$SRC_MAIN" -name "*.java" -type f 2>/dev/null | head -1 | xargs grep "^package " 2>/dev/null | sed 's/package //; s/;//' | cut -d. -f1-3)

if [ -z "$BASE_PACKAGE" ]; then
    echo "ERROR: Could not determine base package"
    exit 1
fi

echo "Base package: $BASE_PACKAGE"
echo "Source directory: $SRC_MAIN"
echo ""

# Create temporary files for analysis
DEPS_FILE=$(mktemp)
PACKAGES_FILE=$(mktemp)
trap "rm -f $DEPS_FILE $PACKAGES_FILE" EXIT

# Get all unique packages
find "$SRC_MAIN" -name "*.java" -type f -exec grep "^package " {} \; 2>/dev/null | \
    sed 's/package //; s/;//' | \
    sort -u > "$PACKAGES_FILE"

echo "Found $(wc -l < "$PACKAGES_FILE") packages"
echo ""

# Build dependency map: for each package, list packages it imports
echo "Analyzing package dependencies..."
echo ""

while read pkg; do
    PKG_PATH=$(echo "$pkg" | tr '.' '/')
    PKG_DIR="$SRC_MAIN/$PKG_PATH"
    
    if [ -d "$PKG_DIR" ]; then
        # Get all imports from this package that are from our codebase
        grep -h "^import " "$PKG_DIR"/*.java 2>/dev/null | \
            grep "$BASE_PACKAGE" | \
            sed 's/import //; s/;//; s/static //' | \
            sed 's/\.[A-Z][^.]*$//' | \
            grep -v "^$pkg$" | \
            sort -u | \
            while read imported_pkg; do
                echo "$pkg -> $imported_pkg"
            done
    fi
done < "$PACKAGES_FILE" > "$DEPS_FILE"

# Bidirectional dependencies (A imports B and B imports A)
echo "========================================"
echo "  BIDIRECTIONAL DEPENDENCIES"
echo "========================================"
echo ""
echo "Packages that import each other (potential design issue):"
echo ""

FOUND_BIDIRECTIONAL=0

while read dep; do
    PKG_A=$(echo "$dep" | cut -d' ' -f1)
    PKG_B=$(echo "$dep" | cut -d' ' -f3)
    
    # Check if reverse exists
    if grep -q "^$PKG_B -> $PKG_A$" "$DEPS_FILE" 2>/dev/null; then
        # Only print once (alphabetically first)
        if [[ "$PKG_A" < "$PKG_B" ]]; then
            SHORT_A=$(echo "$PKG_A" | rev | cut -d. -f1-2 | rev)
            SHORT_B=$(echo "$PKG_B" | rev | cut -d. -f1-2 | rev)
            echo "  ⚠️  $SHORT_A <-> $SHORT_B"
            echo "      $PKG_A"
            echo "      $PKG_B"
            echo ""
            FOUND_BIDIRECTIONAL=1
        fi
    fi
done < "$DEPS_FILE"

if [ "$FOUND_BIDIRECTIONAL" -eq 0 ]; then
    echo "  ✅ No bidirectional dependencies found!"
    echo ""
fi

# Three-way cycles (A -> B -> C -> A)
echo "========================================"
echo "  THREE-WAY CYCLES"
echo "========================================"
echo ""
echo "Looking for A -> B -> C -> A patterns..."
echo ""

FOUND_CYCLES=0

while read dep1; do
    PKG_A=$(echo "$dep1" | cut -d' ' -f1)
    PKG_B=$(echo "$dep1" | cut -d' ' -f3)
    
    # Find what B imports
    grep "^$PKG_B -> " "$DEPS_FILE" 2>/dev/null | while read dep2; do
        PKG_C=$(echo "$dep2" | cut -d' ' -f3)
        
        # Check if C imports A (completing the cycle)
        if [ "$PKG_C" != "$PKG_A" ] && [ "$PKG_C" != "$PKG_B" ]; then
            if grep -q "^$PKG_C -> $PKG_A$" "$DEPS_FILE" 2>/dev/null; then
                # Only print once (use alphabetically first as anchor)
                FIRST=$(echo -e "$PKG_A\n$PKG_B\n$PKG_C" | sort | head -1)
                if [ "$PKG_A" = "$FIRST" ]; then
                    SHORT_A=$(echo "$PKG_A" | rev | cut -d. -f1-2 | rev)
                    SHORT_B=$(echo "$PKG_B" | rev | cut -d. -f1-2 | rev)
                    SHORT_C=$(echo "$PKG_C" | rev | cut -d. -f1-2 | rev)
                    echo "  🔄 $SHORT_A -> $SHORT_B -> $SHORT_C -> $SHORT_A"
                    echo ""
                    FOUND_CYCLES=1
                fi
            fi
        fi
    done
done < "$DEPS_FILE" | head -20

if [ "$FOUND_CYCLES" -eq 0 ]; then
    echo "  ✅ No three-way cycles found!"
    echo ""
fi

# Layer violations (detecting common architectural issues)
echo "========================================"
echo "  POTENTIAL LAYER VIOLATIONS"
echo "========================================"
echo ""
echo "Checking common architectural patterns..."
echo ""

# Controllers importing repositories directly
echo "Controllers -> Repositories (should go through Services):"
VIOLATIONS=0
while read dep; do
    PKG_A=$(echo "$dep" | cut -d' ' -f1)
    PKG_B=$(echo "$dep" | cut -d' ' -f3)
    
    if echo "$PKG_A" | grep -qiE "controller|resource|api|rest|web" && \
       echo "$PKG_B" | grep -qiE "repository|repo|dao"; then
        SHORT_A=$(echo "$PKG_A" | rev | cut -d. -f1-2 | rev)
        SHORT_B=$(echo "$PKG_B" | rev | cut -d. -f1-2 | rev)
        echo "  ⚠️  $SHORT_A -> $SHORT_B"
        VIOLATIONS=1
    fi
done < "$DEPS_FILE"

if [ "$VIOLATIONS" -eq 0 ]; then
    echo "  ✅ No controller->repository violations found"
fi
echo ""

# Domain/Entity importing infrastructure
echo "Domain/Entity -> Infrastructure (domain should be independent):"
VIOLATIONS=0
while read dep; do
    PKG_A=$(echo "$dep" | cut -d' ' -f1)
    PKG_B=$(echo "$dep" | cut -d' ' -f3)
    
    if echo "$PKG_A" | grep -qiE "domain|entity|model|core" && \
       echo "$PKG_B" | grep -qiE "controller|repository|infrastructure|web|api|rest"; then
        SHORT_A=$(echo "$PKG_A" | rev | cut -d. -f1-2 | rev)
        SHORT_B=$(echo "$PKG_B" | rev | cut -d. -f1-2 | rev)
        echo "  ⚠️  $SHORT_A -> $SHORT_B"
        VIOLATIONS=1
    fi
done < "$DEPS_FILE"

if [ "$VIOLATIONS" -eq 0 ]; then
    echo "  ✅ No domain->infrastructure violations found"
fi
echo ""

# Package fan-in/fan-out analysis
echo "========================================"
echo "  PACKAGE COUPLING ANALYSIS"
echo "========================================"
echo ""

echo "Most depended-upon packages (high fan-in):"
echo ""
cut -d' ' -f3 "$DEPS_FILE" | sort | uniq -c | sort -rn | head -10 | \
    while read count pkg; do
        SHORT=$(echo "$pkg" | rev | cut -d. -f1-2 | rev)
        printf "  %3d dependents: %s\n" "$count" "$SHORT"
    done

echo ""
echo "Packages with most dependencies (high fan-out):"
echo ""
cut -d' ' -f1 "$DEPS_FILE" | sort | uniq -c | sort -rn | head -10 | \
    while read count pkg; do
        SHORT=$(echo "$pkg" | rev | cut -d. -f1-2 | rev)
        printf "  %3d dependencies: %s\n" "$count" "$SHORT"
    done

echo ""
echo "========================================"
echo "  RECOMMENDATIONS"
echo "========================================"
echo ""
echo "For bidirectional dependencies:"
echo "  - Extract shared code to a new package"
echo "  - Use interfaces to break the cycle"
echo "  - Consider if packages should be merged"
echo ""
echo "For layer violations:"
echo "  - Follow: Controller -> Service -> Repository"
echo "  - Keep domain/entities free of infrastructure dependencies"
echo "  - Use dependency inversion if needed"
echo ""
echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
