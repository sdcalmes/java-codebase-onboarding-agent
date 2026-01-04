# Onboarding Journal

> Personal learning log for [Project Name]
>
> **Started**: YYYY-MM-DD
> **Current Phase**: 1

## Quick Reference

### Common Commands

```bash
# Build
mvn clean install

# Run
mvn spring-boot:run -Dspring-boot.run.profiles=local

# Test
mvn test

# Logs
tail -f logs/application.log
```

### Important URLs

| URL | Purpose |
|-----|---------|
| http://localhost:8080 | Application |
| http://localhost:8080/swagger-ui.html | API Docs |
| http://localhost:8080/actuator/health | Health Check |

### Key Files

| File | Purpose |
|------|---------|
| `Application.java` | Main entry point |
| `SecurityConfig.java` | Auth configuration |
| `application.yml` | Configuration |

---

## Key People

| Name | Role | Area | Notes |
|------|------|------|-------|
| | Tech Lead | | |
| | Senior Dev | | |
| | Product | | |

---

## Daily Log

### YYYY-MM-DD (Day 1)

**Focus**: Getting set up

**Accomplished**:
- [ ] Cloned repo
- [ ] Got it building
- [ ] Ran tests
- [ ] Started application

**Learned**:
- 

**Questions**:
- 

**Tomorrow**:
- 

---

### YYYY-MM-DD (Day 2)

**Focus**: Understanding architecture

**Accomplished**:
- 

**Learned**:
- 

**Questions**:
- 

**Tomorrow**:
- 

---

## Questions

### Pending

| # | Question | Asked | Who to Ask |
|---|----------|-------|------------|
| 1 | | | |
| 2 | | | |

### Answered

| # | Question | Answer | Answered By | Date |
|---|----------|--------|-------------|------|
| | | | | |

---

## Code Bookmarks

Important code locations to remember:

### Entry Points

| Location | Description |
|----------|-------------|
| `src/.../Application.java` | Main class |
| `src/.../SecurityConfig.java` | Security setup |

### Business Logic

| Location | Description |
|----------|-------------|
| | |

### Interesting Patterns

| Location | Description |
|----------|-------------|
| | |

---

## Gotchas Discovered

Things that tripped me up or weren't obvious:

1. **[Title]**
   - What happened:
   - Solution:

2. **[Title]**
   - What happened:
   - Solution:

---

## Architecture Decisions I Found

| Decision | Rationale | Location |
|----------|-----------|----------|
| | | |

---

## First PR Notes

### Task

**Ticket**: [JIRA-XXX]
**Description**: 

### Files Changed

| File | Change |
|------|--------|
| | |

### Things I Learned

- 

### Feedback Received

- 

### Merged

- [ ] PR approved
- [ ] Merged to main
- [ ] Deployed to dev

---

## Vocabulary

Terms I learned that are specific to this codebase:

| Term | Meaning |
|------|---------|
| | |

---

## Useful Queries

### Database

```sql
-- Find user by email
SELECT * FROM users WHERE email = 'test@example.com';

-- Recent orders
SELECT * FROM orders ORDER BY created_at DESC LIMIT 10;
```

### Git

```bash
# Find who last modified a file
git log -1 --format="%an" -- path/to/file

# Search for string in history
git log -S "searchterm" --oneline
```

---

## Week Summary

### Week 1

**Phase Completed**: Setup

**Key Accomplishments**:
- 

**Biggest Challenges**:
- 

**Confidence Level**: Low / Medium / High

---

## Resources

### Documentation

- [Confluence Space](link)
- [API Docs](link)
- [Architecture Diagrams](link)

### Repositories

- [Main Repo](link)
- [Frontend](link)
- [Infrastructure](link)

### Tools

- [CI/CD](link)
- [Monitoring](link)
- [Logs](link)

---

*Template from: Codebase Onboarding System*
