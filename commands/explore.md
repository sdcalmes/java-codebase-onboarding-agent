---
name: explore
description: Explore and map a codebase or directory
agent: codebase-cartographer
---

# /project:explore

Get a high-level map and understanding of a codebase or directory.

## Usage

```
/project:explore              # Explore current directory
/project:explore ./submodule  # Explore specific path
/project:explore --quick      # Fast summary only
```

## Arguments

| Argument | Description |
|----------|-------------|
| (none) | Explore current directory |
| `<path>` | Explore specific directory |
| `--quick` | Quick summary only |

## What It Does

1. **Analyzes Structure**
   - Identifies modules and packages
   - Counts lines of code by type
   - Detects build system (Maven/Gradle)

2. **Finds Entry Points**
   - REST controllers and endpoints
   - Main classes
   - Scheduled jobs
   - Event consumers (Kafka, RabbitMQ)

3. **Detects Technologies**
   - Frameworks (Spring Boot, etc.)
   - Libraries (Lombok, MapStruct, etc.)
   - Databases (PostgreSQL, MongoDB, etc.)
   - Messaging (Kafka, RabbitMQ, etc.)

4. **Identifies Important Files**
   - Most imported classes
   - Largest files
   - Most changed files (git history)

5. **Generates Overview**
   - Creates `docs/architecture/overview.md`

## Output

### Full Mode (default)

```
📍 Codebase Exploration: my-project
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

## System Purpose
E-commerce platform for digital products...

## Technology Stack
| Layer      | Technology    | Version |
|------------|---------------|---------|
| Language   | Java          | 17      |
| Framework  | Spring Boot   | 3.2     |
| Database   | PostgreSQL    | 15      |
...

## Modules
| Module   | Purpose              |
|----------|----------------------|
| auth     | Authentication       |
| orders   | Order processing     |
...

## Entry Points
- POST /api/v1/orders - Create order
- GET /api/v1/users/{id} - Get user
...
```

### Quick Mode (--quick)

```
📍 Quick Overview: my-project
━━━━━━━━━━━━━━━━━━━━━━━━━━━━

Spring Boot 3.2 application with 5 modules.
Technologies: Java 17, PostgreSQL, Kafka, Redis
Entry points: 23 REST endpoints, 3 Kafka consumers

Modules: auth, users, orders, payments, notifications
```

## Examples

### Explore current repo
```
/project:explore
```

### Explore a submodule
```
/project:explore ./services/payment-service
```

### Quick summary
```
/project:explore --quick
```

### Explore specific path with quick mode
```
/project:explore ./backend --quick
```

## Scripts Used

The cartographer runs these scripts from `skills/codebase-explorer/scripts/`:

- `analyze-structure.sh` - Structure and tech detection
- `find-entrypoints.sh` - Entry points
- `dep-graph.sh` - Dependencies
- `hot-files.sh` - Important files
- `find-seams.sh` - Module boundaries

## Tips

- Run this first when joining a new project
- Use `--quick` for a fast overview
- The full exploration generates PR-able documentation
- Re-run after major changes to update the overview
