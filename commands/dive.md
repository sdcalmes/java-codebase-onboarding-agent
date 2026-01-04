---
name: dive
description: Deep-dive into a specific module, package, or class
agent: module-archaeologist
---

# /project:dive

Deep-dive into a specific module, package, or class to understand how it works.

## Usage

```
/project:dive auth                    # Dive into auth module
/project:dive com.example.payments    # Dive into package
/project:dive OrderService            # Dive into specific class
/project:dive User --vertical         # Trace entity from API to DB
```

## Arguments

| Argument | Description |
|----------|-------------|
| `<target>` | Module name, package, or class to explore |
| `--vertical` | Trace entity from Controller to Database |
| `--dependencies` | Focus on dependency mapping |
| `--tests` | Focus on test analysis |

## Target Types

### Module Name
```
/project:dive auth
/project:dive payments
/project:dive notifications
```
Explores the entire module directory.

### Package
```
/project:dive com.example.payments
/project:dive com.example.auth.jwt
```
Explores a specific package.

### Class
```
/project:dive OrderService
/project:dive UserController
```
Focuses on a specific class and its relationships.

### Entity with Vertical Trace
```
/project:dive User --vertical
/project:dive Order --vertical
```
Traces the complete stack: Controller → Service → Repository → Entity → Table

## What It Investigates

1. **Package Structure** - What's organized where?
2. **Interfaces** - What's the contract?
3. **Tests** - What's the expected behavior?
4. **Entry Points** - Where does execution start?
5. **Core Classes** - How is it implemented?
6. **Dependencies** - What does it rely on?
7. **Configuration** - How is it configured?

## Output

### Module Deep-Dive
```
🔍 Deep Dive: payments
━━━━━━━━━━━━━━━━━━━━━━

## Purpose
Handles payment processing and integration with Stripe.

## Package Structure
com.example.payments/
├── controller/     # REST endpoints
├── service/        # Business logic
├── repository/     # Data access
├── entity/         # Domain models
├── dto/            # Data transfer
└── client/         # External integrations

## Key Classes
| Class              | Purpose                    |
|--------------------|----------------------------|
| PaymentController  | REST API for payments      |
| PaymentService     | Payment orchestration      |
| StripeClient       | Stripe API integration     |

## API Endpoints
| Method | Path                    | Description      |
|--------|-------------------------|------------------|
| POST   | /api/v1/payments        | Create payment   |
| GET    | /api/v1/payments/{id}   | Get payment      |
| POST   | /api/v1/payments/refund | Process refund   |

## Business Rules
1. Payments must be associated with a valid order
2. Refunds only allowed within 30 days
3. Maximum payment amount: $10,000
...
```

### Vertical Trace
```
🔍 Vertical Slice: User
━━━━━━━━━━━━━━━━━━━━━━━

Controller → Service → Repository → Entity

┌──────────────────┐
│  UserController  │ POST /api/v1/users
│                  │ GET /api/v1/users/{id}
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│   UserService    │ createUser(), findById()
│                  │ validateEmail(), hashPassword()
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│  UserRepository  │ JpaRepository<User, Long>
│                  │ findByEmail()
└────────┬─────────┘
         │
         ▼
┌──────────────────┐
│      User        │ @Entity, @Table(name="users")
│                  │ id, email, password, role
└────────┬─────────┘
         │
         ▼
     [users table]
```

## Generated Documentation

Saves to `docs/architecture/modules/{module-name}.md` using the template.

## Examples

### Explore the auth module
```
/project:dive auth
```

### Trace how orders work end-to-end
```
/project:dive Order --vertical
```

### Understand service dependencies
```
/project:dive PaymentService --dependencies
```

### Analyze test coverage
```
/project:dive auth --tests
```

## Tips

- Start with `--vertical` for entities to see the full picture
- Check tests first - they show expected behavior
- Look at interfaces before implementations
- Note any TODOs or FIXMEs you find
- Track questions that need human answers
