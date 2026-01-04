---
name: onboard
description: Start or continue the codebase onboarding process
agent: onboarding-orchestrator
---

# /project:onboard

Start or continue the structured codebase onboarding process.

## Usage

```
/project:onboard              # Start or continue onboarding
/project:onboard status       # Check current progress
/project:onboard phase 3      # Jump to specific phase
/project:onboard reset        # Start fresh
```

## Arguments

| Argument | Description |
|----------|-------------|
| (none) | Continue from current phase |
| `status` | Display current progress |
| `phase N` | Jump to phase N (1-6) |
| `reset` | Clear progress and start over |

## The Six Phases

1. **Setup** - Build & run locally
2. **Cartography** - High-level architecture map
3. **Domain** - Business concepts & glossary
4. **Modules** - Deep-dive key modules
5. **Cross-cutting** - Auth, logging, config patterns
6. **Contribute** - Ship first change

## What Happens

### First Run
1. Creates `.claude/onboarding-progress.yml` to track progress
2. Checks for `.claude/onboarding-context.md` for project-specific context
3. Starts Phase 1 (Setup)

### Subsequent Runs
1. Loads existing progress
2. Reports current status
3. Continues from where you left off

## Generated Documentation

**Shareable (in repo):**
```
docs/architecture/
├── overview.md           # Phase 2
├── setup-notes.md        # Phase 1
├── domain-glossary.md    # Phase 3
├── cross-cutting.md      # Phase 5
└── modules/
    └── *.md              # Phase 4
```

**Personal (local):**
```
~/.claude/onboarding/{project}/
├── journal.md            # Learning log
└── questions.md          # Things to ask
```

## Examples

### Start onboarding
```
/project:onboard
```

### Check progress
```
/project:onboard status
```
Output:
```
📊 Onboarding Progress for my-project
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Phase 1: Setup         ✅ Complete
Phase 2: Cartography   🔄 In Progress (60%)
Phase 3: Domain        ⏳ Not Started
Phase 4: Modules       ⏳ Not Started
Phase 5: Cross-cutting ⏳ Not Started
Phase 6: Contribute    ⏳ Not Started

Current: Phase 2 - Mapping the architecture
Next: Identify remaining entry points
```

### Jump to a phase
```
/project:onboard phase 4
```

### Start over
```
/project:onboard reset
```

## Tips

- Complete phases in order for best results
- Don't skip the setup phase, even if you think you know the project
- Take notes in your journal as you go
- Questions are tracked - you can ask humans later
- Documentation is designed to be PR'd to the repo
