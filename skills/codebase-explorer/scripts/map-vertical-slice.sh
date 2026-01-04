#!/bin/bash
# map-vertical-slice.sh - Trace an entity from API to database
# Usage: ./map-vertical-slice.sh [repo-path] <entity-name>

set -e

REPO_PATH="${1:-.}"
ENTITY_NAME="${2:-}"

# If only one arg and it doesn't look like a path, treat as entity name
if [ -z "$ENTITY_NAME" ] && [ ! -d "$REPO_PATH" ]; then
    ENTITY_NAME="$REPO_PATH"
    REPO_PATH="."
fi

if [ -z "$ENTITY_NAME" ]; then
    echo "Usage: ./map-vertical-slice.sh [repo-path] <entity-name>"
    echo ""
    echo "Example: ./map-vertical-slice.sh . User"
    echo "         ./map-vertical-slice.sh /path/to/repo Order"
    exit 1
fi

cd "$REPO_PATH"

echo "========================================"
echo "  VERTICAL SLICE MAPPING"
echo "========================================"
echo ""
echo "Repository: $(pwd)"
echo "Entity: $ENTITY_NAME"
echo "Analysis Date: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# Find the entity class
echo "========================================"
echo "  1. ENTITY / DOMAIN MODEL"
echo "========================================"
echo ""

ENTITY_FILE=$(find . -name "${ENTITY_NAME}.java" -type f 2>/dev/null | grep -v "/test/" | head -1)

if [ -z "$ENTITY_FILE" ]; then
    echo "Entity file not found: ${ENTITY_NAME}.java"
    echo "Searching for files containing '$ENTITY_NAME'..."
    echo ""
    find . -name "*.java" -type f 2>/dev/null | \
        grep -v "/test/" | \
        xargs grep -l "class $ENTITY_NAME\|interface $ENTITY_NAME" 2>/dev/null | \
        head -5 | \
        while read file; do
            echo "  Possible match: $file"
        done
    echo ""
else
    echo "Found: $ENTITY_FILE"
    echo ""
    
    # Check if it's a JPA entity
    if grep -q "@Entity\|@Document\|@Table" "$ENTITY_FILE" 2>/dev/null; then
        echo "Type: JPA/MongoDB Entity"
        
        # Get table name
        TABLE=$(grep -oP '@Table\s*\(\s*name\s*=\s*["'\'']\K[^"'\'']+' "$ENTITY_FILE" 2>/dev/null | head -1)
        if [ -n "$TABLE" ]; then
            echo "Table: $TABLE"
        fi
        
        # Get ID field
        ID_FIELD=$(grep -B1 "@Id" "$ENTITY_FILE" 2>/dev/null | grep -oP "private\s+\w+\s+\K\w+" | head -1)
        if [ -n "$ID_FIELD" ]; then
            echo "ID Field: $ID_FIELD"
        fi
    fi
    
    # Show fields
    echo ""
    echo "Fields:"
    grep -E "^\s+private\s+\w+\s+\w+;" "$ENTITY_FILE" 2>/dev/null | \
        sed 's/^\s\+/  /' | head -15
    
    # Show relationships
    RELATIONSHIPS=$(grep -E "@OneToMany|@ManyToOne|@OneToOne|@ManyToMany" "$ENTITY_FILE" 2>/dev/null)
    if [ -n "$RELATIONSHIPS" ]; then
        echo ""
        echo "Relationships:"
        echo "$RELATIONSHIPS" | sed 's/^\s\+/  /'
    fi
fi

echo ""

# Find Repository
echo "========================================"
echo "  2. REPOSITORY"
echo "========================================"
echo ""

REPO_FILE=$(find . -name "${ENTITY_NAME}Repository.java" -o -name "${ENTITY_NAME}Repo.java" 2>/dev/null | \
    grep -v "/test/" | head -1)

if [ -z "$REPO_FILE" ]; then
    # Try to find by content
    REPO_FILE=$(grep -rl "Repository<$ENTITY_NAME\|JpaRepository<$ENTITY_NAME\|CrudRepository<$ENTITY_NAME" \
        --include="*.java" . 2>/dev/null | grep -v "/test/" | head -1)
fi

if [ -n "$REPO_FILE" ]; then
    echo "Found: $REPO_FILE"
    echo ""
    
    REPO_NAME=$(basename "$REPO_FILE" .java)
    echo "Repository: $REPO_NAME"
    
    # Show custom query methods
    echo ""
    echo "Custom Query Methods:"
    grep -E "^\s+(List|Optional|Page|\w+)\s+find\w+|@Query" "$REPO_FILE" 2>/dev/null | \
        grep -v "^import" | \
        sed 's/^\s\+/  /' | head -10
else
    echo "No repository found for $ENTITY_NAME"
    echo ""
    echo "Searching for repository patterns..."
    grep -rl "Repository" --include="*.java" . 2>/dev/null | \
        grep -v "/test/" | \
        xargs grep -l "$ENTITY_NAME" 2>/dev/null | \
        head -5 | \
        while read file; do
            echo "  Possible: $file"
        done
fi

echo ""

# Find Service
echo "========================================"
echo "  3. SERVICE"
echo "========================================"
echo ""

SERVICE_FILE=$(find . -name "${ENTITY_NAME}Service.java" -o -name "${ENTITY_NAME}ServiceImpl.java" 2>/dev/null | \
    grep -v "/test/" | head -1)

if [ -z "$SERVICE_FILE" ]; then
    # Try to find by content
    SERVICE_FILE=$(grep -rl "class \w*${ENTITY_NAME}\w*Service" --include="*.java" . 2>/dev/null | \
        grep -v "/test/" | head -1)
fi

if [ -n "$SERVICE_FILE" ]; then
    echo "Found: $SERVICE_FILE"
    echo ""
    
    SERVICE_NAME=$(basename "$SERVICE_FILE" .java)
    echo "Service: $SERVICE_NAME"
    
    # Show public methods
    echo ""
    echo "Public Methods:"
    grep -E "^\s+public\s+\w+\s+\w+\s*\(" "$SERVICE_FILE" 2>/dev/null | \
        sed 's/^\s\+/  /; s/{.*//' | head -10
    
    # Show dependencies
    echo ""
    echo "Dependencies:"
    grep -E "@Autowired|private final \w+ \w+;" "$SERVICE_FILE" 2>/dev/null | \
        grep -oP "private final \K\w+|@Autowired\s+\K\w+" | \
        head -10 | while read dep; do
            echo "  - $dep"
        done
else
    echo "No service found for $ENTITY_NAME"
    echo ""
    echo "Searching for service patterns..."
    find . -name "*Service*.java" -type f 2>/dev/null | \
        grep -v "/test/" | \
        xargs grep -l "$ENTITY_NAME" 2>/dev/null | \
        head -5 | \
        while read file; do
            echo "  Possible: $file"
        done
fi

echo ""

# Find Controller
echo "========================================"
echo "  4. CONTROLLER / API"
echo "========================================"
echo ""

CONTROLLER_FILE=$(find . -name "${ENTITY_NAME}Controller.java" -o -name "${ENTITY_NAME}Resource.java" 2>/dev/null | \
    grep -v "/test/" | head -1)

if [ -z "$CONTROLLER_FILE" ]; then
    # Try plural
    ENTITY_PLURAL="${ENTITY_NAME}s"
    CONTROLLER_FILE=$(find . -name "${ENTITY_PLURAL}Controller.java" -o -name "${ENTITY_PLURAL}Resource.java" 2>/dev/null | \
        grep -v "/test/" | head -1)
fi

if [ -z "$CONTROLLER_FILE" ]; then
    # Try to find by content
    CONTROLLER_FILE=$(grep -rl "@RestController\|@Controller" --include="*.java" . 2>/dev/null | \
        xargs grep -l "$ENTITY_NAME" 2>/dev/null | grep -v "/test/" | head -1)
fi

if [ -n "$CONTROLLER_FILE" ]; then
    echo "Found: $CONTROLLER_FILE"
    echo ""
    
    CONTROLLER_NAME=$(basename "$CONTROLLER_FILE" .java)
    echo "Controller: $CONTROLLER_NAME"
    
    # Get base mapping
    BASE_MAPPING=$(grep -oP '@RequestMapping\s*\(\s*["'\'']\K[^"'\'']+' "$CONTROLLER_FILE" 2>/dev/null | head -1)
    if [ -z "$BASE_MAPPING" ]; then
        BASE_MAPPING=$(grep -oP '@RequestMapping\s*\(\s*value\s*=\s*["'\'']\K[^"'\'']+' "$CONTROLLER_FILE" 2>/dev/null | head -1)
    fi
    
    if [ -n "$BASE_MAPPING" ]; then
        echo "Base Path: $BASE_MAPPING"
    fi
    
    # Show endpoints
    echo ""
    echo "Endpoints:"
    grep -E "@(Get|Post|Put|Delete|Patch)Mapping" "$CONTROLLER_FILE" 2>/dev/null | \
        while read line; do
            METHOD=$(echo "$line" | grep -oP "@\K(Get|Post|Put|Delete|Patch)")
            PATH=$(echo "$line" | grep -oP '["'\'']\K[^"'\'']+' | head -1)
            if [ -n "$PATH" ]; then
                printf "  %-6s %s%s\n" "$METHOD" "$BASE_MAPPING" "$PATH"
            else
                printf "  %-6s %s\n" "$METHOD" "$BASE_MAPPING"
            fi
        done | head -10
else
    echo "No controller found for $ENTITY_NAME"
    echo ""
    echo "Searching for controller patterns..."
    find . -name "*Controller*.java" -o -name "*Resource*.java" 2>/dev/null | \
        grep -v "/test/" | \
        xargs grep -l "$ENTITY_NAME" 2>/dev/null | \
        head -5 | \
        while read file; do
            echo "  Possible: $file"
        done
fi

echo ""

# Find DTOs
echo "========================================"
echo "  5. DTOs / REQUEST-RESPONSE"
echo "========================================"
echo ""

DTO_FILES=$(find . \( -name "${ENTITY_NAME}DTO.java" -o -name "${ENTITY_NAME}Dto.java" \
    -o -name "${ENTITY_NAME}Request.java" -o -name "${ENTITY_NAME}Response.java" \
    -o -name "Create${ENTITY_NAME}*.java" -o -name "Update${ENTITY_NAME}*.java" \) \
    -type f 2>/dev/null | grep -v "/test/")

if [ -n "$DTO_FILES" ]; then
    echo "Found DTOs:"
    echo "$DTO_FILES" | while read file; do
        DTO_NAME=$(basename "$file" .java)
        echo "  - $DTO_NAME"
        echo "    $file"
    done
else
    echo "No explicit DTOs found for $ENTITY_NAME"
    echo ""
    echo "Searching for DTO patterns..."
    find . -name "*DTO*.java" -o -name "*Dto*.java" -o -name "*Request*.java" -o -name "*Response*.java" 2>/dev/null | \
        grep -v "/test/" | \
        xargs grep -l "$ENTITY_NAME" 2>/dev/null | \
        head -5 | \
        while read file; do
            echo "  Possible: $file"
        done
fi

echo ""

# Find Mapper
echo "========================================"
echo "  6. MAPPER"
echo "========================================"
echo ""

MAPPER_FILE=$(find . -name "${ENTITY_NAME}Mapper.java" -type f 2>/dev/null | grep -v "/test/" | head -1)

if [ -n "$MAPPER_FILE" ]; then
    echo "Found: $MAPPER_FILE"
    echo ""
    
    # Check if MapStruct
    if grep -q "@Mapper" "$MAPPER_FILE" 2>/dev/null; then
        echo "Type: MapStruct"
    fi
else
    echo "No mapper found for $ENTITY_NAME"
fi

echo ""

# Find Tests
echo "========================================"
echo "  7. TESTS"
echo "========================================"
echo ""

TEST_FILES=$(find . -path "*/test/*" \( -name "*${ENTITY_NAME}*Test.java" -o -name "*${ENTITY_NAME}*IT.java" \) -type f 2>/dev/null)

if [ -n "$TEST_FILES" ]; then
    echo "Found tests:"
    echo "$TEST_FILES" | while read file; do
        TEST_NAME=$(basename "$file" .java)
        echo "  - $TEST_NAME"
        echo "    $file"
    done
else
    echo "No dedicated tests found for $ENTITY_NAME"
fi

echo ""

# Summary diagram
echo "========================================"
echo "  DATA FLOW DIAGRAM"
echo "========================================"
echo ""
echo "  ┌─────────────────┐"
echo "  │   Controller    │  API Layer"
echo "  │ ${ENTITY_NAME}Controller │"
echo "  └────────┬────────┘"
echo "           │"
echo "           ▼"
echo "  ┌─────────────────┐"
echo "  │     Service     │  Business Logic"
echo "  │ ${ENTITY_NAME}Service   │"
echo "  └────────┬────────┘"
echo "           │"
echo "           ▼"
echo "  ┌─────────────────┐"
echo "  │   Repository    │  Data Access"
echo "  │${ENTITY_NAME}Repository│"
echo "  └────────┬────────┘"
echo "           │"
echo "           ▼"
echo "  ┌─────────────────┐"
echo "  │     Entity      │  Domain Model"
echo "  │   ${ENTITY_NAME}         │"
echo "  └────────┬────────┘"
echo "           │"
echo "           ▼"
echo "     ┌───────────┐"
echo "     │ Database  │"
echo "     └───────────┘"
echo ""

echo "========================================"
echo "  ANALYSIS COMPLETE"
echo "========================================"
