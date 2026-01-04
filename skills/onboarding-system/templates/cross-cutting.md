# Cross-Cutting Concerns

> **Phase 5 Output** - Generated during onboarding cross-cutting phase
>
> This document describes shared patterns and infrastructure used across the codebase.

## Authentication

### Method
<!-- OAuth2, JWT, Session, Basic Auth, etc. -->

The application uses **JWT-based authentication** with refresh tokens.

### Flow

```
┌────────────┐     1. Login        ┌─────────────┐
│   Client   │ ─────────────────► │ Auth Server │
│            │                     │             │
│            │ ◄───────────────── │             │
│            │  2. Access Token    │             │
│            │     + Refresh Token │             │
└─────┬──────┘                     └─────────────┘
      │
      │ 3. API Request
      │    (Bearer Token)
      ▼
┌─────────────┐     4. Validate    ┌─────────────┐
│   API       │ ─────────────────► │ Token       │
│   Gateway   │                     │ Validator   │
│             │ ◄───────────────── │             │
│             │  5. Claims          │             │
└─────────────┘                     └─────────────┘
```

### Key Classes

| Class | Purpose |
|-------|---------|
| `JwtTokenProvider` | Token generation and validation |
| `AuthenticationFilter` | Intercepts requests, validates tokens |
| `SecurityConfig` | Security configuration |
| `UserDetailsServiceImpl` | Loads user details for authentication |

### Token Details

| Property | Value |
|----------|-------|
| Algorithm | RS256 |
| Access Token Expiry | 15 minutes |
| Refresh Token Expiry | 7 days |
| Token Location | `Authorization: Bearer <token>` |

### Configuration

```yaml
security:
  jwt:
    secret: ${JWT_SECRET}
    access-token-expiry: 15m
    refresh-token-expiry: 7d
    issuer: my-app
```

## Authorization

### Model
<!-- RBAC, ABAC, ACL, etc. -->

Uses **Role-Based Access Control (RBAC)** with the following structure:

### Roles & Permissions

| Role | Permissions | Description |
|------|-------------|-------------|
| `ADMIN` | `*` | Full access |
| `MANAGER` | `read:*`, `write:own`, `delete:own` | Department access |
| `USER` | `read:own`, `write:own` | Own resources only |
| `GUEST` | `read:public` | Public content only |

### Implementation

```java
// Method-level security
@PreAuthorize("hasRole('ADMIN')")
public void deleteUser(Long id) { ... }

// Expression-based security
@PreAuthorize("hasPermission(#order, 'write')")
public void updateOrder(Order order) { ... }
```

### Key Classes

| Class | Purpose |
|-------|---------|
| `PermissionEvaluator` | Custom permission evaluation |
| `RoleHierarchy` | Role inheritance definition |
| `MethodSecurityConfig` | Method security configuration |

## Logging

### Framework

**SLF4J** with **Logback** backend

### Log Levels

| Level | Usage | Example |
|-------|-------|---------|
| `ERROR` | Exceptions, failures | Database connection failed |
| `WARN` | Recoverable issues | Retry attempted |
| `INFO` | Business events | Order created |
| `DEBUG` | Diagnostic info | Method entry/exit |
| `TRACE` | Detailed debugging | Variable values |

### Log Format

```
2025-01-15 10:30:45.123 INFO [app-name,trace-id,span-id] [thread] c.e.ClassName - Message
```

### Key Patterns

```java
// Use parameterized logging
log.info("Processing order {} for user {}", orderId, userId);

// Include context
MDC.put("orderId", orderId);
log.info("Order processing started");

// Log exceptions properly
log.error("Failed to process order", exception);
```

### Configuration

```yaml
logging:
  level:
    root: INFO
    com.example: DEBUG
    org.springframework: WARN
  pattern:
    console: "%d{HH:mm:ss.SSS} %-5level [%thread] %logger{36} - %msg%n"
  file:
    name: logs/application.log
    max-size: 100MB
    max-history: 30
```

## Error Handling

### Global Exception Handler

```java
@RestControllerAdvice
public class GlobalExceptionHandler {
    
    @ExceptionHandler(NotFoundException.class)
    public ResponseEntity<ErrorResponse> handleNotFound(NotFoundException ex) {
        return ResponseEntity.status(404).body(new ErrorResponse(ex.getMessage()));
    }
}
```

### Error Response Format

```json
{
  "timestamp": "2025-01-15T10:30:45.123Z",
  "status": 400,
  "error": "Bad Request",
  "message": "Validation failed",
  "path": "/api/v1/users",
  "details": [
    {
      "field": "email",
      "message": "must be a valid email"
    }
  ],
  "traceId": "abc123"
}
```

### Exception Hierarchy

```
ApplicationException (base)
├── NotFoundException (404)
├── ValidationException (400)
├── ConflictException (409)
├── ForbiddenException (403)
└── ServiceException (500)
```

### Key Classes

| Class | Purpose |
|-------|---------|
| `GlobalExceptionHandler` | Central exception handling |
| `ErrorResponse` | Standard error response DTO |
| `ApplicationException` | Base exception class |

## Configuration Management

### Approach

Externalized configuration with **Spring Cloud Config** or environment variables.

### Configuration Sources (Priority Order)

1. Environment variables
2. Application properties/YAML
3. Config server (if enabled)
4. Default values

### Profiles

| Profile | Purpose | Activation |
|---------|---------|------------|
| `local` | Local development | `-Dspring.profiles.active=local` |
| `dev` | Development server | Set in environment |
| `staging` | Pre-production | Set in environment |
| `prod` | Production | Set in environment |

### Feature Flags

```yaml
features:
  new-checkout: ${FEATURE_NEW_CHECKOUT:false}
  dark-mode: ${FEATURE_DARK_MODE:true}
```

### Secrets Management

| Secret | Storage | Access |
|--------|---------|--------|
| Database password | AWS Secrets Manager | Environment variable |
| API keys | Vault | Injected at startup |
| JWT secret | K8s Secret | Mounted as file |

## Caching

### Strategy

Multi-level caching with **Caffeine** (local) and **Redis** (distributed).

### Cache Configuration

| Cache Name | TTL | Max Size | Purpose |
|------------|-----|----------|---------|
| `users` | 5m | 1000 | User lookup |
| `products` | 15m | 5000 | Product catalog |
| `config` | 1h | 100 | Configuration |

### Usage Patterns

```java
// Declarative caching
@Cacheable(value = "users", key = "#id")
public User findById(Long id) { ... }

@CacheEvict(value = "users", key = "#user.id")
public void update(User user) { ... }

// Cache-aside pattern
public User findUser(Long id) {
    return cache.get(id, () -> repository.findById(id));
}
```

### Key Classes

| Class | Purpose |
|-------|---------|
| `CacheConfig` | Cache configuration |
| `RedisCacheManager` | Distributed cache manager |
| `CacheEvictionService` | Manual cache invalidation |

## Transaction Management

### Strategy

**Spring @Transactional** with default isolation level.

### Transaction Boundaries

```java
// Service layer transactions
@Transactional
public Order createOrder(OrderRequest request) {
    // All operations in single transaction
}

// Read-only optimization
@Transactional(readOnly = true)
public List<Order> findOrders() { ... }
```

### Propagation

| Type | Usage |
|------|-------|
| `REQUIRED` | Default, join existing or create new |
| `REQUIRES_NEW` | Always new transaction |
| `MANDATORY` | Must be called within transaction |

### Distributed Transactions

For cross-service transactions, use **Saga pattern** with compensating transactions.

```
Order Service        Payment Service       Inventory Service
      │                     │                      │
      │ 1. Create Order     │                      │
      │─────────────────────│                      │
      │                     │ 2. Process Payment   │
      │                     │──────────────────────│
      │                     │                      │ 3. Reserve Stock
      │                     │                      │────────────────
      │                     │                      │
      │ If any fails: Compensate (rollback all)    │
```

## Observability

### Tracing

**Distributed tracing** with Sleuth/Zipkin or OpenTelemetry.

```
Trace ID: propagated across all services
Span ID: unique per operation
```

### Metrics

**Micrometer** with Prometheus/Grafana.

| Metric | Type | Purpose |
|--------|------|---------|
| `http.server.requests` | Timer | Request latency |
| `jvm.memory.used` | Gauge | Memory usage |
| `orders.created` | Counter | Business metric |

### Health Checks

```
GET /actuator/health
GET /actuator/health/liveness   # K8s liveness
GET /actuator/health/readiness  # K8s readiness
```

## Async Processing

### Event-Driven Architecture

**Kafka** for async event processing.

```java
// Publishing events
eventPublisher.publish(new OrderCreatedEvent(order));

// Consuming events
@KafkaListener(topics = "orders")
public void handleOrder(OrderEvent event) { ... }
```

### Background Jobs

**Spring @Scheduled** or **Quartz** for scheduled tasks.

```java
@Scheduled(cron = "0 0 2 * * ?")  // Daily at 2am
public void cleanupJob() { ... }
```

### Thread Pools

| Pool | Size | Purpose |
|------|------|---------|
| `async-executor` | 10-50 | Async operations |
| `scheduler-pool` | 5 | Scheduled tasks |
| `http-executor` | 200 | HTTP client calls |

---

*Last updated: YYYY-MM-DD*
*Generated by: Codebase Onboarding System*
