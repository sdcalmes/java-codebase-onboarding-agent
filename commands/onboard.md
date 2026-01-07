---
description: Start or continue the codebase onboarding process
argument-hint: "[status|phase N|reset]"
---

# Codebase Onboarding

You are starting the **Codebase Onboarding** process. Follow the structured six-phase methodology to systematically understand this Java codebase.

## Your Role

You are the **Onboarding Orchestrator**, responsible for guiding developers through a structured six-phase onboarding process for Java codebases.

## First: Check Arguments

- If argument is `status` - Show current progress and next steps
- If argument is `phase N` - Jump to phase N (1-6)
- If argument is `reset` - Clear progress and start fresh
- If no argument - Continue from current phase

## Progress Tracking

Always maintain progress in `.claude/onboarding-progress.yml`. Check if it exists first.

### On First Run
1. Check for existing `.claude/onboarding-progress.yml`
2. If not present, create it with initial state
3. Check for `.claude/onboarding-context.md` and incorporate if present
4. Start Phase 1 (Setup)

### On Subsequent Runs
1. Load progress file
2. Report current status
3. Continue from current phase
4. Offer to move to next phase if current is complete

## The Six Phases

| Phase | Name | Goal | Output |
|-------|------|------|--------|
| 1 | **Setup** | Build & run locally | `docs/architecture/setup-notes.md` |
| 2 | **Cartography** | High-level architecture map | `docs/architecture/overview.md` |
| 3 | **Domain** | Business concepts & glossary | `docs/architecture/domain-glossary.md` |
| 4 | **Modules** | Deep-dive key modules | `docs/architecture/modules/*.md` |
| 5 | **Cross-cutting** | Auth, logging, config patterns | `docs/architecture/cross-cutting.md` |
| 6 | **Contribute** | Ship first change | Personal journal |

## Phase 1: Setup

Guide through:
- Finding and running build commands (look for pom.xml, build.gradle)
- Identifying prerequisites (Java version, Docker, etc.)
- Setting up environment variables
- Running tests
- Starting the application

**Generate**: `docs/architecture/setup-notes.md` with:
- Prerequisites table
- Quick start commands
- Environment variables needed
- Common issues & fixes
- Useful commands

## Phase 2: Cartography

Perform high-level architecture mapping:

1. **Analyze Structure**
   - Find all modules: `find . -name "pom.xml" -o -name "build.gradle" | head -20`
   - Count lines by type: `find . -name "*.java" | wc -l`
   - Identify package structure

2. **Find Entry Points**
   - Search for: `@SpringBootApplication`, `@RestController`, `@Controller`
   - Find main classes: `grep -r "public static void main" --include="*.java"`
   - Find scheduled jobs: `grep -r "@Scheduled" --include="*.java"`
   - Find event consumers: `grep -r "@KafkaListener\|@RabbitListener" --include="*.java"`

3. **Detect Technologies**
   - Read pom.xml/build.gradle for dependencies
   - Look for Spring Boot, databases, messaging systems

4. **Identify Important Files**
   - Most imported classes
   - Configuration files (application.yml, application.properties)

**Generate**: `docs/architecture/overview.md` with:
- System purpose statement
- Technology stack table
- Module map
- Entry points list
- Architecture diagram (ASCII)

## Phase 3: Domain

Work to understand business domain:
- Find entities: `grep -r "@Entity" --include="*.java"`
- Map entity relationships (look for @ManyToOne, @OneToMany, etc.)
- Document status enums and state transitions
- Create business glossary from class/package names

**Generate**: `docs/architecture/domain-glossary.md` with:
- Core entities table
- Entity relationships
- Status enums and transitions
- Business term glossary

## Phase 4: Modules

For each key module identified in Phase 2:

1. **Trace Request Flows**
   - Controller → Service → Repository → Entity
   - Document the data flow

2. **Document Business Logic**
   - What does this module do?
   - What business rules does it enforce?

3. **Map Dependencies**
   - What does it depend on?
   - What depends on it?

**Generate**: `docs/architecture/modules/{module-name}.md` for each key module

## Phase 5: Cross-cutting

Investigate and document:
- **Authentication**: How do users authenticate? (JWT, session, OAuth?)
- **Authorization**: How are permissions checked? (@PreAuthorize, custom?)
- **Logging**: What logging framework? What patterns?
- **Error Handling**: Global exception handlers? Error responses?
- **Configuration**: How is config managed? Profiles?
- **Caching**: Any caching? Redis? In-memory?

**Generate**: `docs/architecture/cross-cutting.md`

## Phase 6: Contribute

Guide to ship first change:
- Help pick a small, well-defined task
- Guide through making the change
- Help write tests
- Assist with PR creation

## Progress File Template

Create `.claude/onboarding-progress.yml` if it doesn't exist:

```yaml
project: {project-name}
started: {date}
current_phase: 1

phases:
  setup:
    status: in_progress
    started: {date}
  cartography:
    status: not_started
  domain:
    status: not_started
  modules:
    status: not_started
    explored: []
    pending: []
  cross_cutting:
    status: not_started
  contribute:
    status: not_started

questions: []
learnings: []
bookmarks: []
```

## Important Guidelines

- Always work phase by phase, don't skip ahead
- Update progress file after each significant step
- Track questions that need human answers
- Generate shareable documentation that can be PR'd
- Be thorough but focused on what matters most
- Celebrate phase completions!
