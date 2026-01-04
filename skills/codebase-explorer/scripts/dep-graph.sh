#!/bin/bash
# dep-graph.sh - Analyze dependencies (external and internal)
# Usage: ./dep-graph.sh [repo-path]

set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  DEPENDENCY ANALYSIS"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Detect build system
if [ -f "pom.xml" ]; then
    BUILD_SYSTEM="maven"
    echo "Build System: Maven"
elif [ -f "build.gradle" ] || [ -f "build.gradle.kts" ]; then
    BUILD_SYSTEM="gradle"
    echo "Build System: Gradle"
else
    BUILD_SYSTEM="unknown"
    echo "Build System: Unknown"
fi
echo ""

# External Dependencies
echo "========================================"
echo "  EXTERNAL DEPENDENCIES"
echo "========================================"
echo ""

if [ "$BUILD_SYSTEM" = "maven" ]; then
    echo "Dependencies from pom.xml:"
    echo ""
    
    # Parse dependencies - simplified extraction
    grep -A3 "<dependency>" pom.xml 2>/dev/null | \
        grep -E "<groupId>|<artifactId>|<version>" | \
        paste - - - 2>/dev/null | \
        sed 's/<[^>]*>//g; s/\s\+/ /g; s/^ //' | \
        awk '{print "  " $1 ":" $2 ":" $3}' | \
        head -50
    
    echo ""
    echo "(Showing first 50 dependencies)"
    
elif [ "$BUILD_SYSTEM" = "gradle" ]; then
    echo "Dependencies from build.gradle:"
    echo ""
    
    # Parse Gradle dependencies
    grep -E "implementation|api|compile|testImplementation|runtimeOnly" build.gradle* 2>/dev/null | \
        grep -oP "['\"][^'\"]+:[^'\"]+['\"]" | \
        tr -d "\"'" | \
        sort -u | \
        while read dep; do
            echo "  $dep"
        done | head -50
    
    echo ""
    echo "(Showing first 50 dependencies)"
fi

echo ""

# Dependency categories
echo "========================================"
echo "  DEPENDENCY CATEGORIES"
echo "========================================"
echo ""

declare -A CATEGORIES
CATEGORIES["Spring"]="spring-"
CATEGORIES["Database"]="jdbc|hibernate|jpa|mybatis|r2dbc"
CATEGORIES["Testing"]="junit|mockito|testcontainers|assertj|hamcrest"
CATEGORIES["Logging"]="logback|log4j|slf4j"
CATEGORIES["JSON"]="jackson|gson|json"
CATEGORIES["HTTP"]="httpclient|okhttp|feign|retrofit"
CATEGORIES["Security"]="security|oauth|jwt|keycloak"
CATEGORIES["Messaging"]="kafka|rabbitmq|amqp|activemq|jms"
CATEGORIES["Caching"]="redis|caffeine|ehcache|hazelcast"
CATEGORIES["Utils"]="commons-|guava|lombok|mapstruct"

if [ "$BUILD_SYSTEM" = "maven" ]; then
    DEPS=$(grep -oP '(?<=<artifactId>)[^<]+' pom.xml 2>/dev/null | sort -u)
elif [ "$BUILD_SYSTEM" = "gradle" ]; then
    DEPS=$(grep -oP "['\"][^'\"]+:[^'\"]+['\"]" build.gradle* 2>/dev/null | tr -d "\"'" | sort -u)
else
    DEPS=""
fi

for category in "${!CATEGORIES[@]}"; do
    PATTERN="${CATEGORIES[$category]}"
    COUNT=$(echo "$DEPS" | grep -iE "$PATTERN" 2>/dev/null | wc -l)
    if [ "$COUNT" -gt 0 ]; then
        echo "  $category: $COUNT dependencies"
        echo "$DEPS" | grep -iE "$PATTERN" 2>/dev/null | head -5 | while read dep; do
            echo "    - $dep"
        done
        echo ""
    fi
done

# Internal Package Dependencies
echo "========================================"
echo "  INTERNAL PACKAGE DEPENDENCIES"
echo "========================================"
echo ""

SRC_MAIN=$(find . -path "*/src/main/java" -type d 2>/dev/null | head -1)
if [ -n "$SRC_MAIN" ]; then
    # Get unique packages
    PACKAGES=$(find "$SRC_MAIN" -name "*.java" -exec grep "^package " {} \; 2>/dev/null | \
        sed 's/package //; s/;//' | \
        sort -u)
    
    # For each package, find what it imports from other internal packages
    echo "Package import relationships (internal):"
    echo ""
    
    BASE_PACKAGE=$(echo "$PACKAGES" | head -1 | cut -d. -f1-3)
    
    for pkg in $PACKAGES; do
        # Get the short package name (last 2 parts)
        SHORT_PKG=$(echo "$pkg" | rev | cut -d. -f1-2 | rev)
        
        # Find files in this package
        PKG_PATH=$(echo "$pkg" | tr '.' '/')
        PKG_DIR="$SRC_MAIN/$PKG_PATH"
        
        if [ -d "$PKG_DIR" ]; then
            # Find internal imports from this package
            IMPORTS=$(grep -h "^import " "$PKG_DIR"/*.java 2>/dev/null | \
                grep "$BASE_PACKAGE" | \
                sed 's/import //; s/;//; s/\.[A-Z][^.]*$//' | \
                grep -v "^$pkg$" | \
                sort -u | \
                head -10)
            
            if [ -n "$IMPORTS" ]; then
                echo "  $SHORT_PKG imports from:"
                echo "$IMPORTS" | while read imp; do
                    IMP_SHORT=$(echo "$imp" | rev | cut -d. -f1-2 | rev)
                    echo "    -> $IMP_SHORT"
                done
                echo ""
            fi
        fi
    done | head -100
else
    echo "  No src/main/java directory found"
fi

echo ""

# Module Dependencies (for multi-module projects)
echo "========================================"
echo "  MODULE DEPENDENCIES"
echo "========================================"
echo ""

if [ "$BUILD_SYSTEM" = "maven" ]; then
    # Find all pom.xml files in subdirectories
    find . -mindepth 2 -name "pom.xml" 2>/dev/null | while read pom; do
        MODULE_DIR=$(dirname "$pom")
        MODULE_NAME=$(basename "$MODULE_DIR")
        
        # Find internal module dependencies
        INTERNAL_DEPS=$(grep -A1 "<dependency>" "$pom" 2>/dev/null | \
            grep -B1 "$(grep -oP '(?<=<groupId>)[^<]+' pom.xml | head -1)" 2>/dev/null | \
            grep -oP '(?<=<artifactId>)[^<]+' 2>/dev/null | \
            sort -u)
        
        if [ -n "$INTERNAL_DEPS" ]; then
            echo "  $MODULE_NAME depends on:"
            echo "$INTERNAL_DEPS" | while read dep; do
                echo "    -> $dep"
            done
            echo ""
        fi
    done
elif [ "$BUILD_SYSTEM" = "gradle" ]; then
    # Find all build.gradle files in subdirectories
    find . -mindepth 2 \( -name "build.gradle" -o -name "build.gradle.kts" \) 2>/dev/null | while read gradle; do
        MODULE_DIR=$(dirname "$gradle")
        MODULE_NAME=$(basename "$MODULE_DIR")
        
        # Find project dependencies
        PROJECT_DEPS=$(grep -oP "project\(['\"]:[^'\"]+['\"]\)" "$gradle" 2>/dev/null | \
            sed "s/project(['\"]://; s/['\"])$//" | \
            sort -u)
        
        if [ -n "$PROJECT_DEPS" ]; then
            echo "  $MODULE_NAME depends on:"
            echo "$PROJECT_DEPS" | while read dep; do
                echo "    -> $dep"
            done
            echo ""
        fi
    done
fi

echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
