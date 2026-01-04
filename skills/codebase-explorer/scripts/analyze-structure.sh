#!/bin/bash
# analyze-structure.sh - Analyze overall codebase structure
# Usage: ./analyze-structure.sh [repo-path]

set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  CODEBASE STRUCTURE ANALYSIS"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Detect build system
echo "========================================"
echo "  BUILD SYSTEM"
echo "========================================"
if [ -f "pom.xml" ]; then
    echo "Build System: Maven"
    BUILD_SYSTEM="maven"
    # Check for multi-module
    if grep -q "<modules>" pom.xml 2>/dev/null; then
        echo "Type: Multi-module project"
        echo ""
        echo "Modules:"
        grep -oP '(?<=<module>)[^<]+' pom.xml | while read module; do
            echo "  - $module"
        done
    else
        echo "Type: Single module project"
    fi
elif [ -f "build.gradle" ] || [ -f "build.gradle.kts" ]; then
    echo "Build System: Gradle"
    BUILD_SYSTEM="gradle"
    if [ -f "settings.gradle" ] || [ -f "settings.gradle.kts" ]; then
        echo "Type: Multi-module project"
        echo ""
        echo "Modules:"
        grep -oP "include\s*['\"]([^'\"]+)['\"]" settings.gradle* 2>/dev/null | \
            sed "s/.*['\"]\\([^'\"]*\\)['\"].*/  - \\1/" || echo "  (could not parse modules)"
    else
        echo "Type: Single module project"
    fi
else
    echo "Build System: Unknown (no pom.xml or build.gradle found)"
    BUILD_SYSTEM="unknown"
fi
echo ""

# Directory structure
echo "========================================"
echo "  TOP-LEVEL STRUCTURE"
echo "========================================"
echo ""
ls -la | grep "^d" | awk '{print "  " $NF}' | grep -v "^\\.\\.$" | head -20
echo ""

# Source directories
echo "========================================"
echo "  SOURCE DIRECTORIES"
echo "========================================"
echo ""
find . -type d -name "java" 2>/dev/null | head -10 | while read dir; do
    echo "  $dir"
done
echo ""

# Package structure
echo "========================================"
echo "  TOP PACKAGES"
echo "========================================"
echo ""
SRC_MAIN=$(find . -path "*/src/main/java" -type d 2>/dev/null | head -1)
if [ -n "$SRC_MAIN" ]; then
    find "$SRC_MAIN" -mindepth 1 -maxdepth 4 -type d 2>/dev/null | \
        sed "s|$SRC_MAIN/||" | \
        sort | \
        head -30 | \
        while read pkg; do
            echo "  $pkg"
        done
else
    echo "  No src/main/java directory found"
fi
echo ""

# Lines of code
echo "========================================"
echo "  LINES OF CODE"
echo "========================================"
echo ""
echo "  File Type          Files    Lines"
echo "  ---------          -----    -----"

# Java files
JAVA_FILES=$(find . -name "*.java" -type f 2>/dev/null | wc -l)
JAVA_LINES=$(find . -name "*.java" -type f -exec cat {} + 2>/dev/null | wc -l)
printf "  %-18s %6d   %7d\n" "Java" "$JAVA_FILES" "$JAVA_LINES"

# XML files
XML_FILES=$(find . -name "*.xml" -type f 2>/dev/null | wc -l)
XML_LINES=$(find . -name "*.xml" -type f -exec cat {} + 2>/dev/null | wc -l)
printf "  %-18s %6d   %7d\n" "XML" "$XML_FILES" "$XML_LINES"

# YAML/YML files
YAML_FILES=$(find . \( -name "*.yaml" -o -name "*.yml" \) -type f 2>/dev/null | wc -l)
YAML_LINES=$(find . \( -name "*.yaml" -o -name "*.yml" \) -type f -exec cat {} + 2>/dev/null | wc -l)
printf "  %-18s %6d   %7d\n" "YAML" "$YAML_FILES" "$YAML_LINES"

# Properties files
PROPS_FILES=$(find . -name "*.properties" -type f 2>/dev/null | wc -l)
PROPS_LINES=$(find . -name "*.properties" -type f -exec cat {} + 2>/dev/null | wc -l)
printf "  %-18s %6d   %7d\n" "Properties" "$PROPS_FILES" "$PROPS_LINES"

# SQL files
SQL_FILES=$(find . -name "*.sql" -type f 2>/dev/null | wc -l)
SQL_LINES=$(find . -name "*.sql" -type f -exec cat {} + 2>/dev/null | wc -l)
printf "  %-18s %6d   %7d\n" "SQL" "$SQL_FILES" "$SQL_LINES"

# Kotlin files
KT_FILES=$(find . -name "*.kt" -type f 2>/dev/null | wc -l)
KT_LINES=$(find . -name "*.kt" -type f -exec cat {} + 2>/dev/null | wc -l)
printf "  %-18s %6d   %7d\n" "Kotlin" "$KT_FILES" "$KT_LINES"

echo ""
TOTAL_FILES=$((JAVA_FILES + XML_FILES + YAML_FILES + PROPS_FILES + SQL_FILES + KT_FILES))
TOTAL_LINES=$((JAVA_LINES + XML_LINES + YAML_LINES + PROPS_LINES + SQL_LINES + KT_LINES))
echo "  ---------          -----    -----"
printf "  %-18s %6d   %7d\n" "TOTAL" "$TOTAL_FILES" "$TOTAL_LINES"
echo ""

# Frameworks and technologies
echo "========================================"
echo "  DETECTED TECHNOLOGIES"
echo "========================================"
echo ""

# Spring Boot
if grep -r "spring-boot" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Spring Boot"
    # Spring version
    SPRING_VERSION=$(grep -oP 'spring-boot[^<]*<version>\K[^<]+' pom.xml 2>/dev/null | head -1)
    if [ -n "$SPRING_VERSION" ]; then
        echo "    Version: $SPRING_VERSION"
    fi
fi

# Spring Web
if grep -rq "@RestController\|@Controller\|@RequestMapping" --include="*.java" . 2>/dev/null; then
    echo "  ✓ Spring Web (REST/MVC)"
fi

# Spring Data JPA
if grep -r "spring-data-jpa\|spring-boot-starter-data-jpa" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Spring Data JPA"
fi

# Spring Security
if grep -r "spring-security\|spring-boot-starter-security" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Spring Security"
fi

# Hibernate
if grep -r "hibernate" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Hibernate"
fi

# Kafka
if grep -r "kafka" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Apache Kafka"
fi

# RabbitMQ
if grep -r "rabbitmq\|amqp" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ RabbitMQ"
fi

# Redis
if grep -r "redis" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Redis"
fi

# MongoDB
if grep -r "mongodb\|mongo" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ MongoDB"
fi

# PostgreSQL
if grep -r "postgresql\|postgres" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ PostgreSQL"
fi

# MySQL
if grep -r "mysql" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ MySQL"
fi

# Lombok
if grep -r "lombok" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Lombok"
fi

# MapStruct
if grep -r "mapstruct" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ MapStruct"
fi

# Flyway
if grep -r "flyway" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Flyway (DB migrations)"
fi

# Liquibase
if grep -r "liquibase" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Liquibase (DB migrations)"
fi

# JUnit
if grep -r "junit" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ JUnit"
fi

# Mockito
if grep -r "mockito" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Mockito"
fi

# Swagger/OpenAPI
if grep -r "swagger\|openapi\|springdoc" pom.xml build.gradle* 2>/dev/null | grep -q .; then
    echo "  ✓ Swagger/OpenAPI"
fi

# Docker
if [ -f "Dockerfile" ] || [ -f "docker-compose.yml" ] || [ -f "docker-compose.yaml" ]; then
    echo "  ✓ Docker"
fi

# Kubernetes
if [ -d "k8s" ] || [ -d "kubernetes" ] || find . -name "*.yaml" -exec grep -l "kind: Deployment\|kind: Service" {} \; 2>/dev/null | grep -q .; then
    echo "  ✓ Kubernetes"
fi

echo ""

# Test structure
echo "========================================"
echo "  TEST STRUCTURE"
echo "========================================"
echo ""
TEST_FILES=$(find . -path "*/test/*" -name "*.java" -type f 2>/dev/null | wc -l)
echo "  Test Files: $TEST_FILES"

if [ -d "src/test" ]; then
    echo ""
    echo "  Test directories:"
    find . -path "*/src/test/*" -type d -name "java" 2>/dev/null | head -5 | while read dir; do
        echo "    $dir"
    done
fi

# Integration tests
IT_FILES=$(find . -name "*IT.java" -o -name "*IntegrationTest.java" 2>/dev/null | wc -l)
if [ "$IT_FILES" -gt 0 ]; then
    echo ""
    echo "  Integration Tests: $IT_FILES files"
fi

echo ""

# Configuration files
echo "========================================"
echo "  CONFIGURATION FILES"
echo "========================================"
echo ""
find . -name "application*.properties" -o -name "application*.yml" -o -name "application*.yaml" 2>/dev/null | \
    grep -v target | grep -v build | head -10 | while read file; do
    echo "  $file"
done
echo ""

echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
