#!/bin/bash
# find-entrypoints.sh - Find all entry points where execution begins
# Usage: ./find-entrypoints.sh [repo-path]

set -e

REPO_PATH="${1:-.}"
cd "$REPO_PATH"

echo "========================================"
echo "  ENTRY POINTS ANALYSIS"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Main classes
echo "========================================"
echo "  MAIN CLASSES"
echo "========================================"
echo ""
echo "Classes with 'public static void main':"
echo ""
grep -rn "public static void main" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    sed 's/:.*$//' | \
    sort -u | \
    while read file; do
        CLASS_NAME=$(basename "$file" .java)
        PACKAGE=$(grep "^package " "$file" 2>/dev/null | sed 's/package //; s/;//' | head -1)
        if [ -n "$PACKAGE" ]; then
            echo "  $PACKAGE.$CLASS_NAME"
            echo "    File: $file"
        else
            echo "  $CLASS_NAME"
            echo "    File: $file"
        fi
        echo ""
    done

# Spring Boot Application
echo "========================================"
echo "  SPRING BOOT APPLICATIONS"
echo "========================================"
echo ""
echo "Classes with @SpringBootApplication:"
echo ""
grep -rn "@SpringBootApplication" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    sed 's/:.*$//' | \
    sort -u | \
    while read file; do
        CLASS_NAME=$(basename "$file" .java)
        PACKAGE=$(grep "^package " "$file" 2>/dev/null | sed 's/package //; s/;//' | head -1)
        if [ -n "$PACKAGE" ]; then
            echo "  $PACKAGE.$CLASS_NAME"
        else
            echo "  $CLASS_NAME"
        fi
        echo "    File: $file"
        echo ""
    done

# REST Controllers
echo "========================================"
echo "  REST CONTROLLERS"
echo "========================================"
echo ""
grep -rln "@RestController\|@Controller" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    sort | \
    while read file; do
        CLASS_NAME=$(basename "$file" .java)
        
        # Get base mapping
        BASE_MAPPING=$(grep -oP '@RequestMapping\s*\(\s*["'\'']\K[^"'\'']+' "$file" 2>/dev/null | head -1)
        if [ -z "$BASE_MAPPING" ]; then
            BASE_MAPPING=$(grep -oP '@RequestMapping\s*\(\s*value\s*=\s*["'\'']\K[^"'\'']+' "$file" 2>/dev/null | head -1)
        fi
        
        if [ -n "$BASE_MAPPING" ]; then
            echo "  $CLASS_NAME -> $BASE_MAPPING"
        else
            echo "  $CLASS_NAME"
        fi
        
        # List endpoints
        grep -oP '@(Get|Post|Put|Delete|Patch)Mapping\s*\(\s*["'\'']\K[^"'\'']*' "$file" 2>/dev/null | \
            head -5 | while read endpoint; do
                if [ -n "$BASE_MAPPING" ]; then
                    echo "    ${BASE_MAPPING}${endpoint}"
                else
                    echo "    $endpoint"
                fi
            done
        
        echo "    File: $file"
        echo ""
    done

# Scheduled tasks
echo "========================================"
echo "  SCHEDULED TASKS"
echo "========================================"
echo ""
grep -rn "@Scheduled" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read line; do
        FILE=$(echo "$line" | cut -d: -f1)
        LINE_NUM=$(echo "$line" | cut -d: -f2)
        CLASS_NAME=$(basename "$FILE" .java)
        
        # Get method name (next line usually)
        METHOD=$(sed -n "$((LINE_NUM+1))p" "$FILE" 2>/dev/null | grep -oP '\s+\w+\s+\K\w+(?=\s*\()' | head -1)
        
        # Get schedule expression
        SCHEDULE=$(echo "$line" | grep -oP '@Scheduled\s*\([^)]+\)' | head -1)
        
        if [ -n "$METHOD" ]; then
            echo "  $CLASS_NAME.$METHOD()"
            echo "    Schedule: $SCHEDULE"
            echo "    File: $FILE:$LINE_NUM"
            echo ""
        fi
    done

# Kafka Listeners
echo "========================================"
echo "  KAFKA LISTENERS"
echo "========================================"
echo ""
grep -rn "@KafkaListener" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read line; do
        FILE=$(echo "$line" | cut -d: -f1)
        LINE_NUM=$(echo "$line" | cut -d: -f2)
        CLASS_NAME=$(basename "$FILE" .java)
        
        # Get topic
        TOPIC=$(echo "$line" | grep -oP 'topics?\s*=\s*["'\'']\K[^"'\'']+' | head -1)
        if [ -z "$TOPIC" ]; then
            TOPIC=$(echo "$line" | grep -oP 'topics?\s*=\s*\{\s*["'\'']\K[^"'\'']+' | head -1)
        fi
        
        if [ -n "$TOPIC" ]; then
            echo "  $CLASS_NAME"
            echo "    Topic: $TOPIC"
            echo "    File: $FILE:$LINE_NUM"
            echo ""
        fi
    done

# RabbitMQ Listeners
echo "========================================"
echo "  RABBITMQ LISTENERS"
echo "========================================"
echo ""
grep -rn "@RabbitListener" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read line; do
        FILE=$(echo "$line" | cut -d: -f1)
        LINE_NUM=$(echo "$line" | cut -d: -f2)
        CLASS_NAME=$(basename "$FILE" .java)
        
        # Get queue
        QUEUE=$(echo "$line" | grep -oP 'queues?\s*=\s*["'\'']\K[^"'\'']+' | head -1)
        
        if [ -n "$QUEUE" ]; then
            echo "  $CLASS_NAME"
            echo "    Queue: $QUEUE"
            echo "    File: $FILE:$LINE_NUM"
            echo ""
        fi
    done

# Event Listeners (Spring)
echo "========================================"
echo "  EVENT LISTENERS"
echo "========================================"
echo ""
grep -rn "@EventListener\|ApplicationListener" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read line; do
        FILE=$(echo "$line" | cut -d: -f1)
        LINE_NUM=$(echo "$line" | cut -d: -f2)
        CLASS_NAME=$(basename "$FILE" .java)
        
        echo "  $CLASS_NAME"
        echo "    File: $FILE:$LINE_NUM"
        echo ""
    done

# Command Line Runners
echo "========================================"
echo "  COMMAND LINE RUNNERS"
echo "========================================"
echo ""
grep -rln "implements CommandLineRunner\|implements ApplicationRunner" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        CLASS_NAME=$(basename "$file" .java)
        echo "  $CLASS_NAME"
        echo "    File: $file"
        echo ""
    done

# Servlet Filters
echo "========================================"
echo "  SERVLET FILTERS"
echo "========================================"
echo ""
grep -rln "implements Filter\|extends OncePerRequestFilter\|@WebFilter" --include="*.java" . 2>/dev/null | \
    grep -v "/test/" | \
    while read file; do
        CLASS_NAME=$(basename "$file" .java)
        echo "  $CLASS_NAME"
        echo "    File: $file"
        echo ""
    done

echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
