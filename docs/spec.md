# Codebase Onboarding System: Project Specification

## Executive Summary

Build a **portable AI-assisted codebase onboarding system** for rapidly understanding large Java codebases (especially monoliths). The system should be built as a Claude Code plugin with compatibility for GitHub Copilot's custom agents system.

**Primary use case**: A developer joining a new team who needs to quickly understand an unfamiliar, large codebase.

---

## Problem Statement

When joining a new team with a large, established codebase:
- There's no systematic approach to learning the code
- Tribal knowledge is scattered or undocumented
- It's hard to know what to explore first
- Progress isn't tracked, leading to repeated exploration
- Documentation generated during onboarding is often lost

---

## Solution Requirements

Build a plugin/toolkit that provides:

1. **Automated analysis scripts** - Bash scripts that analyze Java codebases
2. **AI agents** - Specialized agents for different exploration tasks
3. **Structured methodology** - A six-phase onboarding process
4. **Progress tracking** - YAML-based progress file
5. **Documentation templates** - Standardized output formats
6. **Cross-platform compatibility** - Works with Claude Code AND GitHub Copilot

---

## Architecture

### Component Hierarchy

```
┌─────────────────────────────────────────────────────────────────┐
│                  onboarding-orchestrator                         │
│         (drives the 6-phase process, tracks progress)            │
└─────────────────────────────────────────────────────────────────┘
                            │
            ┌───────────────┼───────────────┐
            ▼               ▼               ▼
    ┌──────────────┐ ┌──────────────┐ ┌──────────────┐
    │ cartographer │ │ archaeologist│ │    skills    │
    │  (high-level │ │ (deep-dive   │ │  (scripts &  │
    │   mapping)   │ │  exploration)│ │  methodology)│
    └──────────────┘ └──────────────┘ └──────────────┘
```

### Required Directory Structure

```
codebase-onboarding/
├── plugin.json                          # Claude Code plugin manifest
├── README.md                            # User documentation
├── agents/
│   ├── onboarding-orchestrator.md       # Main orchestration agent
│   ├── codebase-cartographer.md         # High-level exploration
│   └── module-archaeologist.md          # Deep-dive exploration
├── commands/
│   ├── onboard.md                       # /project:onboard command
│   ├── explore.md                       # /project:explore command
│   └── dive.md                          # /project:dive command
├── skills/
│   ├── codebase-explorer/
│   │   ├── SKILL.md                     # Exploration methodology
│   │   └── scripts/
│   │       ├── analyze-structure.sh     # Module overview, LOC, tech detection
│   │       ├── find-entrypoints.sh      # REST controllers, main classes, consumers
│   │       ├── dep-graph.sh             # Maven/Gradle dependency analysis
│   │       ├── hot-files.sh             # Most-imported, largest, most-changed
│   │       ├── find-god-classes.sh      # Oversized classes detection
│   │       ├── find-circular-deps.sh    # Package cycle detection
│   │       ├── map-vertical-slice.sh    # API → Service → Repo → Entity tracing
│   │       └── find-seams.sh            # Module boundary identification
│   └── onboarding-system/
│       ├── SKILL.md                     # 6-phase onboarding methodology
│       └── templates/
│           ├── progress.yml             # Progress tracker template
│           ├── setup-notes.md           # Phase 1 output template
│           ├── overview.md              # Phase 2 output template
│           ├── domain-glossary.md       # Phase 3 output template
│           ├── module-notes.md          # Phase 4 per-module template
│           ├── cross-cutting.md         # Phase 5 output template
│           └── journal.md               # Personal learning log template
└── scripts/
    └── build-copilot.sh                 # Generates GitHub Copilot version
```

---

## The Six Onboarding Phases

The methodology should guide users through these phases in order:

| Phase | Name | Goal | Output Location |
|-------|------|------|-----------------|
| 1 | Setup | Build & run locally | `docs/architecture/setup-notes.md` |
| 2 | Cartography | High-level architecture map | `docs/architecture/overview.md` |
| 3 | Domain | Business concepts & glossary | `docs/architecture/domain-glossary.md` |
| 4 | Modules | Deep-dive key modules | `docs/architecture/modules/*.md` |
| 5 | Cross-cutting | Auth, logging, config patterns | `docs/architecture/cross-cutting.md` |
| 6 | Contribute | Ship first change | Personal journal |

### Progress Tracking

Progress should be stored in `.claude/onboarding-progress.yml` with this structure:

```yaml
project: project-name
started: 2025-01-15
current_phase: 2

phases:
  setup:
    status: complete          # not_started | in_progress | complete
    completed: 2025-01-15
  cartography:
    status: in_progress
    started: 2025-01-16
    modules_identified: []
  domain:
    status: not_started
    entities_documented: []
  modules:
    status: not_started
    explored: []
    pending: [auth, payments, orders]
  cross_cutting:
    status: not_started
    areas_covered: []
  contribute:
    status: not_started
    first_pr: null

questions:
  - "How does the auth token refresh work?"
  - "Who owns the payments module?"

contacts:
  - name: "Jane Smith"
    role: "Tech Lead"
    area: "Payments"

learnings:
  - "The 'legacy' package is deprecated"

bookmarks:
  - path: "src/main/java/com/example/Application.java"
    description: "Main entry point"
```

---

## Agent Specifications

### 1. Onboarding Orchestrator

**Purpose**: Drives the entire onboarding process, tracks progress, coordinates other agents.

**Required capabilities**:
- Initialize/load progress tracking file
- Guide user through phases in order
- Invoke cartographer and archaeologist as subagents
- Generate documentation at each phase
- Report status on demand
- Track questions that need human answers

**Model**: Opus (needs complex reasoning for orchestration)

**Tools needed**: Read, Write, Bash, Glob, Grep, Agent (for subagent invocation)

**Trigger phrases**: "start onboarding", "onboarding status", "continue onboarding", "what phase am I on", "next onboarding step"

**Key behaviors**:
- On first run: Check for existing progress file, initialize if needed, start Phase 1
- On subsequent runs: Load progress, continue from current phase
- Always update progress file after completing tasks
- Celebrate phase completions

### 2. Codebase Cartographer

**Purpose**: High-level architecture mapping and orientation.

**Required capabilities**:
- Run structure analysis scripts automatically
- Identify modules, technologies, architectural patterns
- Find all entry points (REST, scheduled, event-driven)
- Generate architecture overview document
- Suggest exploration order for modules

**Model**: Sonnet (cost-efficient for many file reads)

**Tools needed**: Read, Bash, Write, Glob, Grep

**Trigger phrases**: "map this codebase", "give me an overview", "explore this repo", "help me understand this project"

**Output format should include**:
- What the codebase does (purpose statement)
- Technology stack table
- Module map with purposes
- Key entry points by type
- Architecture pattern identification
- Recommended exploration order

### 3. Module Archaeologist

**Purpose**: Deep-dive into specific modules, packages, or classes.

**Required capabilities**:
- Trace execution paths through code
- Document business logic and rules
- Map dependencies (what it uses, what uses it)
- Identify tests and coverage
- Generate per-module documentation
- Run vertical slice analysis for entities

**Model**: Sonnet

**Tools needed**: Read, Bash, Write, Glob, Grep

**Trigger phrases**: "dig into", "explain how X works", "trace the flow of", "deep dive on", "understand this module"

**Investigation sequence**:
1. Package structure → What's here?
2. Interfaces → What's the contract?
3. Tests → What's the expected behavior?
4. Entry points → Where does execution start?
5. Core classes → How is it implemented?
6. Dependencies → What does it rely on?
7. Configuration → How is it configured?

---

## Analysis Scripts Requirements

All scripts should:
- Be written in Bash (zero dependencies, works everywhere)
- Accept a repo path as first argument (default to current directory)
- Auto-detect Maven vs Gradle
- Produce human-readable output with clear sections
- Work on Mac and Linux

### Script Specifications

| Script | Purpose | Key Outputs |
|--------|---------|-------------|
| `analyze-structure.sh` | Overall codebase structure | Modules, packages, LOC by type, frameworks detected |
| `find-entrypoints.sh` | Where execution begins | Main classes, @SpringBootApplication, @RestController, @Scheduled, @KafkaListener |
| `dep-graph.sh` | Dependency analysis | External deps from build file, internal package dependencies |
| `hot-files.sh` | Important files to know | Most-imported classes, largest files, most git commits, most TODOs |
| `find-god-classes.sh` | Code smells | Classes >500 lines, >20 methods, >30 imports, many injected dependencies |
| `find-circular-deps.sh` | Coupling issues | Bidirectional package dependencies, A→B→C→A cycles |
| `map-vertical-slice.sh` | Entity tracing | Given entity name, find Controller → Service → Repository → Entity → Table |
| `find-seams.sh` | Module boundaries | Domain clusters, API groupings, event handlers, external clients, low-coupling packages |

---

## Documentation Templates

Each template should be a markdown file with:
- Clear section headers
- Tables where appropriate
- Placeholder text showing what to fill in
- Comments indicating which phase generates it

### Required Templates

1. **progress.yml** - YAML progress tracker (structure shown above)

2. **setup-notes.md** - Phase 1 output
   - Prerequisites table (tool, version, installation)
   - Quick start commands
   - Environment variables
   - Common issues & fixes
   - Useful commands
   - Local URLs

3. **overview.md** - Phase 2 output
   - System purpose
   - High-level architecture diagram (ASCII)
   - Technology stack table
   - Module map table
   - Entry points by type
   - External integrations
   - Configuration profiles

4. **domain-glossary.md** - Phase 3 output
   - Core entities table
   - Entity relationship diagram (ASCII)
   - Status enums with transitions
   - Business rules
   - Term glossary
   - Acronyms

5. **module-notes.md** - Phase 4 per-module output
   - Purpose (one sentence)
   - Key classes table
   - Entry points / API
   - Data flow diagram
   - Dependencies (uses/used by)
   - Configuration
   - Business rules
   - Known issues / tech debt
   - Questions

6. **cross-cutting.md** - Phase 5 output
   - Authentication method and flow
   - Authorization model
   - Logging framework and levels
   - Error handling patterns
   - Configuration management
   - Caching strategy
   - Transaction management

7. **journal.md** - Personal learning log
   - Quick reference commands
   - Key people table
   - Daily entries structure
   - Questions (pending/answered)
   - Code bookmarks
   - Gotchas discovered
   - First PR notes

---

## Slash Commands

### /project:onboard

```
/project:onboard              # Start or continue onboarding
/project:onboard status       # Check current progress
/project:onboard phase 3      # Jump to specific phase
/project:onboard reset        # Start fresh
```

Invokes the onboarding-orchestrator agent.

### /project:explore

```
/project:explore              # Explore current directory
/project:explore ./submodule  # Explore specific path
/project:explore --quick      # Fast summary only
```

Invokes the codebase-cartographer agent.

### /project:dive

```
/project:dive auth                    # Dive into auth module
/project:dive com.example.payments    # Dive into package
/project:dive OrderService            # Dive into specific class
/project:dive User --vertical         # Trace entity from API to DB
```

Invokes the module-archaeologist agent.

---

## Cross-Platform Compatibility

The system must work with both Claude Code and GitHub Copilot.

### Format Comparison

| Aspect | Claude Code | GitHub Copilot |
|--------|-------------|----------------|
| Agent location | `agents/*.md` | `.github/agents/*.agent.md` |
| Skill location | `skills/*/SKILL.md` | `.github/skills/*/SKILL.md` |
| Plugin manifest | `plugin.json` | N/A (uses repo structure) |
| Tool names | `Read`, `Bash`, `Write`, `Glob`, `Grep` | `read`, `terminal`, `edit`, `search`, `fetch` |
| Model syntax | `model: sonnet` | `model: claude-sonnet-4` |
| Subagent invocation | `Agent` tool | `handoffs` in frontmatter |
| File extension | `.md` | `.agent.md` |

### Build Script Requirements

Create `scripts/build-copilot.sh` that:

1. Creates output structure: `dist/copilot/.github/{agents,skills}`

2. Transforms agent frontmatter:
   ```python
   TOOL_MAPPING = {
       "Read": "read",
       "Bash": "terminal", 
       "Write": "edit",
       "Glob": "search",
       "Grep": "search",
       "Agent": None,  # Copilot uses handoffs instead
   }
   
   MODEL_MAPPING = {
       "sonnet": "claude-sonnet-4.5",
       "opus": "claude-opus-4.5",
   }
   ```

3. Changes file extensions from `.md` to `.agent.md`

4. Copies skills to `.github/skills/` (same format, different location)

5. Scripts are 100% portable (no changes needed)

### Dual-Platform Repository Structure

The final repo should support both platforms:

```
codebase-onboarding/
├── plugin.json                    # Claude Code manifest
├── README.md
├── agents/                        # Claude Code agents (source of truth)
├── skills/                        # Shared skills
├── commands/                      # Claude Code commands
├── scripts/
│   └── build-copilot.sh          # Generates Copilot version
└── dist/
    └── copilot/                   # Generated Copilot-compatible version
        └── .github/
            ├── agents/
            └── skills/
```

---

## Installation Requirements

### Claude Code

```bash
# From local path
/plugin install /path/to/codebase-onboarding

# From GitHub (once published)
/plugin install github:username/codebase-onboarding
```

### GitHub Copilot

```bash
# Copy .github folder to target repo
cp -r dist/copilot/.github /path/to/your/repo/

# Or for personal use across all repos
cp -r dist/copilot/.github/agents ~/.copilot/agents/
```

---

## Generated Documentation Structure

After onboarding completes, the target repo should have:

**Shareable (in repo, PR-able)**:
```
docs/architecture/
├── overview.md           # Phase 2
├── setup-notes.md        # Phase 1
├── domain-glossary.md    # Phase 3
├── cross-cutting.md      # Phase 5
└── modules/
    ├── auth.md           # Phase 4
    ├── payments.md       # Phase 4
    └── ...
```

**Personal (local)**:
```
~/.claude/onboarding/{project}/
├── journal.md            # Learning log
├── questions.md          # Things to ask
└── scratch/              # Working notes
```

**Progress tracking**:
```
{repo}/.claude/onboarding-progress.yml
```

---

## Project Context File

Users should be able to add project-specific context that the orchestrator reads:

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

The orchestrator should read this file if present and incorporate the knowledge.

---

## Implementation Checklist

### Phase 1: Core Plugin Structure
- [ ] Create `plugin.json` manifest
- [ ] Create `README.md` with usage documentation
- [ ] Set up directory structure

### Phase 2: Skills
- [ ] Create `skills/codebase-explorer/SKILL.md`
- [ ] Create `scripts/analyze-structure.sh`
- [ ] Create `scripts/find-entrypoints.sh`
- [ ] Create `scripts/dep-graph.sh`
- [ ] Create `scripts/hot-files.sh`
- [ ] Create `scripts/find-god-classes.sh`
- [ ] Create `scripts/find-circular-deps.sh`
- [ ] Create `scripts/map-vertical-slice.sh`
- [ ] Create `scripts/find-seams.sh`
- [ ] Make all scripts executable
- [ ] Create `skills/onboarding-system/SKILL.md`
- [ ] Create `templates/progress.yml`
- [ ] Create `templates/setup-notes.md`
- [ ] Create `templates/overview.md`
- [ ] Create `templates/domain-glossary.md`
- [ ] Create `templates/module-notes.md`
- [ ] Create `templates/cross-cutting.md`
- [ ] Create `templates/journal.md`

### Phase 3: Agents
- [ ] Create `agents/onboarding-orchestrator.md`
- [ ] Create `agents/codebase-cartographer.md`
- [ ] Create `agents/module-archaeologist.md`

### Phase 4: Commands
- [ ] Create `commands/onboard.md`
- [ ] Create `commands/explore.md`
- [ ] Create `commands/dive.md`

### Phase 5: Cross-Platform
- [ ] Create `scripts/build-copilot.sh`
- [ ] Test transformation logic
- [ ] Verify Copilot compatibility

### Phase 6: Repository Setup
- [ ] Initialize git repository
- [ ] Add `.gitignore`
- [ ] Add GitHub Actions workflow for auto-build
- [ ] Write comprehensive README
- [ ] Publish to GitHub

### Phase 7: Testing
- [ ] Test on sample Java monolith
- [ ] Verify progress tracking works
- [ ] Verify documentation generation
- [ ] Test agent coordination
- [ ] Test with GitHub Copilot CLI
- [ ] Test with VS Code + Copilot

---

## Success Criteria

The system is complete when:

1. A user can run `/project:onboard` in any Java repo and be guided through all 6 phases
2. Progress persists across sessions via the YAML file
3. Documentation is generated at each phase
4. The cartographer and archaeologist can be invoked independently
5. All 8 analysis scripts work on Maven and Gradle projects
6. The build script successfully generates Copilot-compatible versions
7. The system works in both Claude Code and GitHub Copilot

---

*Specification Version: 1.0*
*Created: December 2025*
