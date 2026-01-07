# Codebase Onboarding System

An AI-assisted codebase onboarding system for rapidly understanding large Java codebases (especially monoliths).

## Purpose

When joining a new team with a large, established codebase:
- There's no systematic approach to learning the code
- Tribal knowledge is scattered or undocumented
- It's hard to know what to explore first
- Progress isn't tracked, leading to repeated exploration
- Documentation generated during onboarding is often lost

This plugin solves these problems by providing structured guidance, automated analysis, and progress tracking.

## Features

- **AI Agents** - Specialized agents for different exploration tasks
- **Structured Methodology** - A six-phase onboarding process
- **Progress Tracking** - YAML-based progress file
- **Documentation Templates** - Standardized output formats
- **Automated Analysis** - Bash scripts that analyze Java codebases

## Installation

### Claude Code

Load the plugin when starting Claude Code:

```bash
claude --plugin-dir /path/to/java-codebase-onboarding-agent
```

## Quick Start

### Start Onboarding

```
/onboard
```

This will guide you through the six-phase onboarding process:

1. **Setup** - Build & run locally
2. **Cartography** - High-level architecture map
3. **Domain** - Business concepts & glossary
4. **Modules** - Deep-dive key modules
5. **Cross-cutting** - Auth, logging, config patterns
6. **Contribute** - Ship first change

### Check Progress

```
/onboard status
```

### Jump to a Phase

```
/onboard phase 3
```

### Start Over

```
/onboard reset
```

### Explore a Codebase

```
/explore              # Explore current directory
/explore ./submodule  # Explore specific path
/explore --quick      # Fast summary only
```

### Deep-Dive into a Module

```
/dive auth                    # Dive into auth module
/dive com.example.payments    # Dive into package
/dive OrderService            # Dive into specific class
/dive User --vertical         # Trace entity from API to DB
```

## Generated Documentation

After onboarding completes, you'll have:

**In the repository (shareable, PR-able):**
```
docs/architecture/
├── overview.md           # High-level architecture
├── setup-notes.md        # Build & run instructions
├── domain-glossary.md    # Business terms & entities
├── cross-cutting.md      # Auth, logging, etc.
└── modules/
    ├── auth.md           # Per-module documentation
    ├── payments.md
    └── ...
```

**Progress tracking:**
```
.claude/onboarding-progress.yml
```

## Agents

| Agent | Purpose | Model |
|-------|---------|-------|
| `onboarding-orchestrator` | Drives the 6-phase process, tracks progress | Opus |
| `codebase-cartographer` | High-level mapping and orientation | Sonnet |
| `module-archaeologist` | Deep-dive into specific modules | Sonnet |

## Analysis Scripts

Located in `skills/codebase-explorer/scripts/`:

| Script | Purpose |
|--------|---------|
| `analyze-structure.sh` | Module overview, LOC, tech detection |
| `find-entrypoints.sh` | REST controllers, main classes, consumers |
| `dep-graph.sh` | Maven/Gradle dependency analysis |
| `hot-files.sh` | Most-imported, largest, most-changed files |
| `find-god-classes.sh` | Oversized classes detection |
| `find-circular-deps.sh` | Package cycle detection |
| `map-vertical-slice.sh` | API → Service → Repo → Entity tracing |
| `find-seams.sh` | Module boundary identification |

All scripts:
- Written in Bash (zero dependencies)
- Work on Mac and Linux
- Auto-detect Maven vs Gradle
- Accept repo path as argument (default: current directory)

## Project Context

Add project-specific context that the orchestrator reads:

**Location**: `.claude/onboarding-context.md`

```markdown
# Project Context

## Business Domain
This is a [describe what the product does]

## Key Stakeholders
- Product: @person
- Architecture: @person

## Important Links
- Confluence: [url]
- Runbooks: [url]

## Known Gotchas
- The "legacy" package is deprecated, ignore it
- Module X is being rewritten, ask @person
```

## Progress Tracking

Progress is stored in `.claude/onboarding-progress.yml`:

```yaml
project: my-project
started: 2025-01-15
current_phase: 2

phases:
  setup:
    status: complete
    completed: 2025-01-15
  cartography:
    status: in_progress
    started: 2025-01-16
  # ... more phases
```

## License

MIT
