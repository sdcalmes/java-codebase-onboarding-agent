# Architecture Overview

> **Phase 2 Output** - Generated during onboarding cartography phase
>
> This document provides a high-level view of the system architecture.

## System Purpose

<!-- One paragraph describing what this system does and why it exists -->

**[Project Name]** is a [type of system] that [main purpose]. It serves [target users/systems] by providing [key capabilities].

Key business functions:
- [Function 1]
- [Function 2]
- [Function 3]

## High-Level Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Clients                                  │
│              (Web App, Mobile App, External APIs)                │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                      API Gateway / Load Balancer                 │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                     [Application Name]                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐              │
│  │   Module A  │  │   Module B  │  │   Module C  │              │
│  │             │  │             │  │             │              │
│  └─────────────┘  └─────────────┘  └─────────────┘              │
└─────────────────────────────────────────────────────────────────┘
                              │
           ┌──────────────────┼──────────────────┐
           ▼                  ▼                  ▼
    ┌────────────┐    ┌────────────┐    ┌────────────┐
    │ PostgreSQL │    │   Redis    │    │   Kafka    │
    │            │    │  (Cache)   │    │  (Events)  │
    └────────────┘    └────────────┘    └────────────┘
```

## Technology Stack

| Layer | Technology | Version | Purpose |
|-------|------------|---------|---------|
| **Language** | Java | 17 | Primary language |
| **Framework** | Spring Boot | 3.x | Application framework |
| **Build** | Maven | 3.8+ | Build & dependency management |
| **Database** | PostgreSQL | 15 | Primary data store |
| **Cache** | Redis | 7 | Caching & sessions |
| **Messaging** | Kafka | 3.x | Event streaming |
| **Search** | Elasticsearch | 8 | Full-text search |
| **API Docs** | OpenAPI/Swagger | 3.0 | API documentation |

### Key Libraries

| Library | Purpose |
|---------|---------|
| Hibernate | ORM |
| Lombok | Boilerplate reduction |
| MapStruct | DTO mapping |
| Flyway | Database migrations |
| Spring Security | Authentication/Authorization |

## Module Map

| Module | Purpose | Key Classes |
|--------|---------|-------------|
| `core` | Shared utilities, base classes | `BaseEntity`, `ApiResponse` |
| `auth` | Authentication & authorization | `AuthService`, `JwtProvider` |
| `users` | User management | `UserService`, `UserController` |
| `orders` | Order processing | `OrderService`, `OrderController` |
| `payments` | Payment processing | `PaymentService`, `PaymentGateway` |
| `notifications` | Email, SMS, push | `NotificationService` |

### Module Dependencies

```
                    ┌──────────┐
                    │   core   │
                    └────┬─────┘
                         │
         ┌───────────────┼───────────────┐
         ▼               ▼               ▼
    ┌─────────┐    ┌──────────┐    ┌────────────┐
    │  auth   │    │  users   │    │notifications│
    └────┬────┘    └────┬─────┘    └────────────┘
         │              │                 ▲
         │    ┌─────────┴─────────┐       │
         │    ▼                   ▼       │
         │ ┌─────────┐      ┌──────────┐  │
         └►│ orders  │─────►│ payments │──┘
           └─────────┘      └──────────┘
```

## Entry Points

### REST Controllers

| Endpoint Base | Controller | Purpose |
|---------------|------------|---------|
| `/api/v1/users` | `UserController` | User CRUD operations |
| `/api/v1/orders` | `OrderController` | Order management |
| `/api/v1/payments` | `PaymentController` | Payment processing |
| `/api/v1/auth` | `AuthController` | Login, logout, refresh |
| `/actuator` | Spring Actuator | Health, metrics |

### Scheduled Jobs

| Job | Schedule | Purpose |
|-----|----------|---------|
| `OrderCleanupJob` | Daily 2am | Archive old orders |
| `ReportGenerationJob` | Weekly | Generate reports |
| `SyncJob` | Every 5 min | Sync with external system |

### Event Consumers

| Topic/Queue | Handler | Purpose |
|-------------|---------|---------|
| `order.created` | `OrderEventHandler` | Process new orders |
| `payment.completed` | `PaymentEventHandler` | Handle payment callbacks |
| `user.registered` | `WelcomeEmailHandler` | Send welcome emails |

### Main Application

- **Entry Point**: `com.example.Application`
- **Type**: Spring Boot Application
- **Profiles**: `local`, `dev`, `staging`, `prod`

## External Integrations

| System | Purpose | Protocol | Notes |
|--------|---------|----------|-------|
| Stripe | Payment processing | REST API | Async webhooks |
| SendGrid | Email delivery | REST API | |
| Twilio | SMS notifications | REST API | |
| Auth0 | Identity provider | OAuth2/OIDC | Optional |
| AWS S3 | File storage | AWS SDK | |

## Configuration

### Profiles

| Profile | Purpose | Config File |
|---------|---------|-------------|
| `local` | Local development | `application-local.yml` |
| `dev` | Development environment | `application-dev.yml` |
| `staging` | Staging/QA | `application-staging.yml` |
| `prod` | Production | `application-prod.yml` |

### Key Configuration Areas

- **Database**: `spring.datasource.*`
- **Redis**: `spring.redis.*`
- **Kafka**: `spring.kafka.*`
- **Security**: `app.security.*`
- **Feature Flags**: `app.features.*`

## Architecture Patterns

| Pattern | Where Used | Notes |
|---------|------------|-------|
| **Layered Architecture** | Everywhere | Controller → Service → Repository |
| **Domain-Driven Design** | Core domain | Entities, Value Objects, Aggregates |
| **Event Sourcing** | Order module | Order state changes |
| **CQRS** | Reporting | Separate read models |
| **Saga Pattern** | Payments | Distributed transactions |

## Key Decisions

| Decision | Rationale |
|----------|-----------|
| Monolith vs Microservices | Started as monolith for simplicity, may extract later |
| PostgreSQL | ACID compliance, JSON support |
| Kafka over RabbitMQ | Higher throughput, event replay capability |

## Recommended Exploration Order

1. **Start here**: `Application.java` - Entry point
2. **Authentication**: `auth` module - Understand security first
3. **Core Domain**: `orders` module - Main business logic
4. **Integration**: `payments` module - External integration patterns
5. **Infrastructure**: `notifications` - Event handling patterns

---

*Last updated: YYYY-MM-DD*
*Generated by: Codebase Onboarding System*
