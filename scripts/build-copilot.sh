#!/bin/bash
# build-copilot.sh - Generate GitHub Copilot compatible version
# 
# This script transforms the Claude Code plugin format into 
# GitHub Copilot's agent format.
#
# Usage: ./build-copilot.sh [output-dir]

set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
OUTPUT_DIR="${1:-$PROJECT_ROOT/dist/copilot}"

echo "========================================"
echo "  Building GitHub Copilot Version"
echo "========================================"
echo ""
echo "Source: $PROJECT_ROOT"
echo "Output: $OUTPUT_DIR"
echo ""

# Clean and create output directory
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR/.github/agents"
mkdir -p "$OUTPUT_DIR/.github/skills"

# Tool mapping: Claude Code -> GitHub Copilot
declare -A TOOL_MAP=(
    ["Read"]="read"
    ["Write"]="edit"
    ["Bash"]="execute"
    ["Glob"]="search"
    ["Grep"]="search"
    ["Agent"]="agent"
)

# Model mapping: Claude Code -> GitHub Copilot
declare -A MODEL_MAP=(
    ["opus"]="Claude Opus 4.5 (copilot)"
    ["sonnet"]="Claude Sonnet 4.5 (copilot)"
)

# Function to transform agent frontmatter
transform_agent() {
    local input_file="$1"
    local output_file="$2"
    local agent_name=$(basename "$input_file" .md)
    
    echo "  Processing agent: $agent_name"
    
    # Read the file
    local content=$(cat "$input_file")
    
    # Check if file has frontmatter
    if [[ "$content" == ---* ]]; then
        # Extract frontmatter (between first and second ---)
        local frontmatter=$(echo "$content" | sed -n '/^---$/,/^---$/p' | tail -n +2 | head -n -1)
        local body=$(echo "$content" | sed -n '/^---$/,/^---$/d; p' | tail -n +2)
        
        # Transform model
        local model=$(echo "$frontmatter" | grep "^model:" | sed 's/model: *//')
        local new_model="${MODEL_MAP[$model]:-$model}"
        
        # Transform tools to array format
        local tools_line=$(echo "$frontmatter" | grep -A100 "^tools:" | grep "^  - " | head -20)
        local new_tools=""
        while IFS= read -r tool_line; do
            local tool=$(echo "$tool_line" | sed 's/^  - //')
            local mapped="${TOOL_MAP[$tool]}"
            if [ -n "$mapped" ] && [ -n "$tool" ]; then
                if [ -z "$new_tools" ]; then
                    new_tools="  - $mapped"
                else
                    new_tools="$new_tools"$'\n'"  - $mapped"
                fi
            fi
        done <<< "$tools_line"
        
        # Remove duplicates from tools
        new_tools=$(echo "$new_tools" | sort -u)
        
        # Get other agents for handoffs (if Agent tool was present)
        local handoffs=""
        if echo "$tools_line" | grep -q "Agent"; then
            if [ "$agent_name" = "onboarding-orchestrator" ]; then
                handoffs='handoffs:
  - label: "Map Codebase"
    agent: "codebase-cartographer"
    prompt: "Create a high-level map of this codebase including architecture, modules, and key entry points."
  - label: "Deep Dive Module"
    agent: "module-archaeologist"
    prompt: "Perform a deep exploration of a specific module, tracing its dependencies and documenting its patterns."'
            fi
        fi
        
        # Build new frontmatter
        cat > "$output_file" << EOF
---
name: $agent_name
description: $(echo "$frontmatter" | grep "^description:" | sed 's/description: *//')
model: $new_model
tools:
$new_tools
EOF
        
        # Add handoffs if present
        if [ -n "$handoffs" ]; then
            echo "$handoffs" >> "$output_file"
        fi
        
        # Add trigger phrases if present
        local triggers=$(echo "$frontmatter" | grep -A100 "^trigger_phrases:" | grep "^  - " | head -20)
        if [ -n "$triggers" ]; then
            echo "trigger_phrases:" >> "$output_file"
            echo "$triggers" >> "$output_file"
        fi
        
        echo "---" >> "$output_file"
        
        # Add body
        echo "" >> "$output_file"
        echo "$body" >> "$output_file"
    else
        # No frontmatter, just copy
        cp "$input_file" "$output_file"
    fi
}

# Process agents
echo "Processing agents..."
for agent_file in "$PROJECT_ROOT/agents"/*.md; do
    if [ -f "$agent_file" ]; then
        agent_name=$(basename "$agent_file" .md)
        output_file="$OUTPUT_DIR/.github/agents/${agent_name}.agent.md"
        transform_agent "$agent_file" "$output_file"
    fi
done
echo ""

# Copy skills (same format, different location)
echo "Copying skills..."
if [ -d "$PROJECT_ROOT/skills" ]; then
    cp -r "$PROJECT_ROOT/skills"/* "$OUTPUT_DIR/.github/skills/"
    echo "  Copied skills to .github/skills/"
fi
echo ""

# Ensure scripts are executable
echo "Making scripts executable..."
find "$OUTPUT_DIR/.github/skills" -name "*.sh" -exec chmod +x {} \;
echo ""

# Create a simple README for the Copilot version
cat > "$OUTPUT_DIR/README.md" << 'EOF'
# Codebase Onboarding System (GitHub Copilot Version)

This is the GitHub Copilot compatible version of the Codebase Onboarding System.

## Installation

Copy the `.github` folder to your repository:

```bash
cp -r .github /path/to/your/repo/
```

Or for personal use across all repos:

```bash
cp -r .github/agents ~/.copilot/agents/
cp -r .github/skills ~/.copilot/skills/
```

## Agents

- **onboarding-orchestrator** - Drives the 6-phase onboarding process
- **codebase-cartographer** - High-level architecture mapping
- **module-archaeologist** - Deep-dive exploration

## Usage

Talk to the agents naturally:

- "Start onboarding"
- "Map this codebase"
- "Dig into the auth module"

## Scripts

Analysis scripts are in `.github/skills/codebase-explorer/scripts/`:

```bash
./analyze-structure.sh [path]
./find-entrypoints.sh [path]
./dep-graph.sh [path]
./hot-files.sh [path]
./find-god-classes.sh [path]
./find-circular-deps.sh [path]
./map-vertical-slice.sh [path] <entity>
./find-seams.sh [path]
```

---

*Generated by build-copilot.sh*
EOF

# Summary
echo "========================================"
echo "  Build Complete!"
echo "========================================"
echo ""
echo "Output directory: $OUTPUT_DIR"
echo ""
echo "Contents:"
echo "  .github/"
echo "    agents/"
ls -1 "$OUTPUT_DIR/.github/agents" 2>/dev/null | sed 's/^/      /'
echo "    skills/"
ls -1 "$OUTPUT_DIR/.github/skills" 2>/dev/null | sed 's/^/      /'
echo ""
echo "To use with GitHub Copilot:"
echo "  cp -r $OUTPUT_DIR/.github /path/to/your/repo/"
echo ""
