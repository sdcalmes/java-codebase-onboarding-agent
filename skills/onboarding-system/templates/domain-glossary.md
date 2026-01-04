# Domain Glossary

> **Phase 3 Output** - Generated during onboarding domain phase
>
> This document captures the business domain, entities, and vocabulary.

## Business Context

<!-- Brief description of the business domain -->

This system operates in the **[industry/domain]** space, handling [core business processes].

**Key Business Capabilities**:
- [Capability 1]
- [Capability 2]
- [Capability 3]

## Core Entities

| Entity | Description | Key Attributes |
|--------|-------------|----------------|
| `User` | System users (customers, admins) | id, email, role, status |
| `Order` | Customer orders | id, userId, items, status, total |
| `Product` | Items that can be ordered | id, name, price, category |
| `Payment` | Payment transactions | id, orderId, amount, status, method |
| `Address` | Shipping/billing addresses | id, userId, street, city, country |

## Entity Relationships

```
┌──────────────┐       ┌──────────────┐       ┌──────────────┐
│     User     │       │    Order     │       │   Product    │
│              │       │              │       │              │
│  id          │◄──────│  userId      │       │  id          │
│  email       │   1:N │  status      │       │  name        │
│  role        │       │  total       │       │  price       │
│  status      │       │              │       │              │
└──────────────┘       └───────┬──────┘       └──────▲───────┘
       │                       │                     │
       │                       │ 1:N                 │
       │ 1:N                   ▼                     │
       │               ┌──────────────┐              │
       │               │  OrderItem   │              │
       │               │              │──────────────┘
       │               │  orderId     │         N:1
       │               │  productId   │
       │               │  quantity    │
       │               │  price       │
       │               └──────────────┘
       │
       │ 1:N           ┌──────────────┐
       └──────────────►│   Address    │
                       │              │
                       │  userId      │
                       │  type        │
                       │  street      │
                       └──────────────┘
```

## Status Enums & Transitions

### User Status

```
┌───────────┐    verify    ┌───────────┐
│  PENDING  │─────────────►│  ACTIVE   │
└───────────┘              └─────┬─────┘
                                 │
                                 │ suspend
                                 ▼
                           ┌───────────┐
                           │ SUSPENDED │
                           └─────┬─────┘
                                 │
                                 │ delete
                                 ▼
                           ┌───────────┐
                           │  DELETED  │
                           └───────────┘
```

| Status | Description | Can Transition To |
|--------|-------------|-------------------|
| `PENDING` | Awaiting email verification | ACTIVE |
| `ACTIVE` | Normal active user | SUSPENDED, DELETED |
| `SUSPENDED` | Temporarily disabled | ACTIVE, DELETED |
| `DELETED` | Soft deleted | - |

### Order Status

```
┌─────────┐    pay    ┌─────────┐   ship   ┌─────────┐  deliver  ┌───────────┐
│ PENDING │─────────►│  PAID   │─────────►│ SHIPPED │──────────►│ DELIVERED │
└────┬────┘          └────┬────┘          └─────────┘           └───────────┘
     │                    │
     │ cancel             │ refund
     ▼                    ▼
┌───────────┐        ┌──────────┐
│ CANCELLED │        │ REFUNDED │
└───────────┘        └──────────┘
```

| Status | Description | Next States |
|--------|-------------|-------------|
| `PENDING` | Order created, awaiting payment | PAID, CANCELLED |
| `PAID` | Payment received | SHIPPED, REFUNDED |
| `SHIPPED` | Order dispatched | DELIVERED |
| `DELIVERED` | Order received by customer | - |
| `CANCELLED` | Order cancelled | - |
| `REFUNDED` | Payment refunded | - |

### Payment Status

| Status | Description | Trigger |
|--------|-------------|---------|
| `PENDING` | Payment initiated | Order checkout |
| `PROCESSING` | Payment being processed | Gateway response |
| `COMPLETED` | Payment successful | Gateway callback |
| `FAILED` | Payment failed | Gateway error |
| `REFUNDED` | Payment refunded | Admin action |

## Business Rules

### Order Rules

1. **Minimum Order Value**: Orders must be at least $10
2. **Maximum Items**: No more than 100 items per order
3. **Stock Check**: Items must be in stock at checkout
4. **Price Lock**: Prices are locked at order creation time
5. **Cancellation Window**: Orders can be cancelled within 1 hour

### User Rules

1. **Email Uniqueness**: Email addresses must be unique
2. **Password Strength**: Minimum 8 characters, 1 number, 1 special char
3. **Session Duration**: Sessions expire after 24 hours
4. **Failed Logins**: Account locked after 5 failed attempts

### Payment Rules

1. **Currency**: All amounts in USD
2. **Retry Policy**: Failed payments retried up to 3 times
3. **Refund Window**: Refunds allowed within 30 days
4. **Partial Refunds**: Supported for individual items

## Term Glossary

| Term | Definition |
|------|------------|
| **SKU** | Stock Keeping Unit - unique product identifier |
| **Cart** | Temporary collection of items before order |
| **Checkout** | Process of converting cart to order |
| **Fulfillment** | Process of picking, packing, shipping |
| **Gateway** | External payment processor |
| **Webhook** | Callback from external service |

## Acronyms

| Acronym | Meaning |
|---------|---------|
| **PII** | Personally Identifiable Information |
| **SLA** | Service Level Agreement |
| **TPS** | Transactions Per Second |
| **GDPR** | General Data Protection Regulation |
| **PCI-DSS** | Payment Card Industry Data Security Standard |

## Domain Events

| Event | Trigger | Handlers |
|-------|---------|----------|
| `UserRegistered` | New user signs up | Send welcome email, Init preferences |
| `OrderCreated` | Checkout completed | Reserve inventory, Start payment |
| `PaymentCompleted` | Payment succeeds | Update order, Start fulfillment |
| `OrderShipped` | Order dispatched | Send tracking email, Update status |
| `OrderDelivered` | Delivery confirmed | Request review, Update metrics |

## Aggregate Boundaries

| Aggregate | Root Entity | Children |
|-----------|-------------|----------|
| **User** | User | Addresses, Preferences, Sessions |
| **Order** | Order | OrderItems, StatusHistory |
| **Product** | Product | Variants, Inventory |
| **Payment** | Payment | PaymentAttempts, Refunds |

## Common Queries

| Query | Use Case | Performance Notes |
|-------|----------|-------------------|
| Orders by user | Order history | Indexed on userId |
| Active products | Product listing | Cached for 5 min |
| Pending orders | Admin dashboard | Consider pagination |
| Revenue by day | Analytics | Materialized view |

---

*Last updated: YYYY-MM-DD*
*Generated by: Codebase Onboarding System*
