# Module: [Module Name]

> **Phase 4 Output** - Generated during onboarding module exploration
>
> Deep-dive documentation for the [module name] module.

## Purpose

<!-- One sentence describing what this module does -->

The **[Module Name]** module is responsible for [primary responsibility].

## Package Structure

```
com.example.modulename/
├── controller/          # REST endpoints
│   └── ModuleController.java
├── service/             # Business logic
│   ├── ModuleService.java
│   └── ModuleServiceImpl.java
├── repository/          # Data access
│   └── ModuleRepository.java
├── entity/              # Domain entities
│   └── Module.java
├── dto/                 # Data transfer objects
│   ├── ModuleRequest.java
│   └── ModuleResponse.java
├── mapper/              # Entity-DTO mapping
│   └── ModuleMapper.java
├── exception/           # Module-specific exceptions
│   └── ModuleNotFoundException.java
└── config/              # Module configuration
    └── ModuleConfig.java
```

## Key Classes

| Class | Type | Purpose |
|-------|------|---------|
| `ModuleController` | Controller | REST API endpoints |
| `ModuleService` | Interface | Service contract |
| `ModuleServiceImpl` | Service | Business logic implementation |
| `ModuleRepository` | Repository | Database operations |
| `Module` | Entity | Domain model |
| `ModuleMapper` | Mapper | DTO conversions |

## API Endpoints

| Method | Endpoint | Description | Auth |
|--------|----------|-------------|------|
| `GET` | `/api/v1/modules` | List all modules | User |
| `GET` | `/api/v1/modules/{id}` | Get module by ID | User |
| `POST` | `/api/v1/modules` | Create new module | Admin |
| `PUT` | `/api/v1/modules/{id}` | Update module | Admin |
| `DELETE` | `/api/v1/modules/{id}` | Delete module | Admin |

### Request/Response Examples

**Create Module Request**:
```json
{
  "name": "Example",
  "description": "An example module",
  "active": true
}
```

**Module Response**:
```json
{
  "id": 123,
  "name": "Example",
  "description": "An example module",
  "active": true,
  "createdAt": "2025-01-15T10:30:00Z",
  "updatedAt": "2025-01-15T10:30:00Z"
}
```

## Data Flow

```
┌──────────────────┐
│    Controller    │  ← HTTP Request
│   (validation)   │
└────────┬─────────┘
         │ DTO
         ▼
┌──────────────────┐
│     Service      │  ← Business logic
│  (orchestration) │
└────────┬─────────┘
         │ Entity
         ▼
┌──────────────────┐
│   Repository     │  ← Data access
│   (persistence)  │
└────────┬─────────┘
         │ SQL
         ▼
┌──────────────────┐
│    Database      │
└──────────────────┘
```

## Dependencies

### Uses (outbound)
| Dependency | Purpose | Notes |
|------------|---------|-------|
| `UserService` | Get user context | Injected |
| `NotificationService` | Send notifications | Async calls |
| `CacheService` | Caching | Redis backend |

### Used By (inbound)
| Consumer | Purpose |
|----------|---------|
| `OrderService` | References module data |
| `ReportService` | Aggregates module stats |

## Business Rules

1. **Rule 1**: [Description of business rule]
2. **Rule 2**: [Description of business rule]
3. **Rule 3**: [Description of business rule]

### Validation Rules

| Field | Rule | Error Message |
|-------|------|---------------|
| `name` | Required, 3-100 chars | "Name must be between 3 and 100 characters" |
| `email` | Valid email format | "Invalid email format" |
| `status` | Must be valid enum | "Invalid status value" |

## Configuration

### Application Properties

```yaml
# Module-specific configuration
module:
  feature:
    enabled: true
    timeout: 30s
    retry-attempts: 3
  cache:
    ttl: 5m
```

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `MODULE_FEATURE_ENABLED` | Enable feature flag | `true` |
| `MODULE_CACHE_TTL` | Cache time-to-live | `5m` |

## Error Handling

| Exception | HTTP Status | When |
|-----------|-------------|------|
| `ModuleNotFoundException` | 404 | Module not found by ID |
| `ModuleValidationException` | 400 | Invalid input data |
| `ModuleConflictException` | 409 | Duplicate entry |
| `ModuleAccessDeniedException` | 403 | Insufficient permissions |

## Testing

### Unit Tests
- `ModuleServiceTest` - Service layer tests
- `ModuleMapperTest` - Mapper tests

### Integration Tests
- `ModuleControllerIT` - API endpoint tests
- `ModuleRepositoryIT` - Database tests

### Test Data
```java
// Test fixtures in ModuleTestData.java
Module.builder()
    .name("Test Module")
    .active(true)
    .build();
```

## Events

### Published Events
| Event | When | Payload |
|-------|------|---------|
| `ModuleCreated` | After creation | `{id, name}` |
| `ModuleUpdated` | After update | `{id, changes}` |
| `ModuleDeleted` | After deletion | `{id}` |

### Consumed Events
| Event | Source | Handler |
|-------|--------|---------|
| `UserDeleted` | User module | Cleanup references |

## Performance Considerations

- **Caching**: Module list cached for 5 minutes
- **Pagination**: List endpoint uses cursor-based pagination
- **Indexing**: Index on `name` and `status` columns
- **N+1**: Avoid by using `@EntityGraph` for relationships

## Known Issues / Tech Debt

- [ ] **TODO**: Add bulk update endpoint
- [ ] **FIXME**: Cache invalidation not working for updates
- [ ] **TECH DEBT**: Legacy status values still supported

## Questions

<!-- Questions that came up during exploration -->

- [ ] Why is the soft delete implemented this way?
- [ ] Who should be notified on status change?
- [ ] What's the SLA for this endpoint?

## Related Documentation

- [API Specification](link-to-swagger)
- [Database Schema](link-to-schema)
- [Architecture Decision Record](link-to-adr)

---

*Last updated: YYYY-MM-DD*
*Generated by: Codebase Onboarding System*
