# StyleSync — Database Design

**Version:** 0.1  
**Status:** Initial Design

## 1. Purpose

This document describes the initial relational database design for StyleSync.

The database will manage users, stores, fashion products, product variants, wishlist boards, saved items, and product alert subscriptions.

PostgreSQL is the proposed database management system.

## 2. Design Objectives

The database should:

- Support multiple users and personal wishlist boards.
- Allow products to be saved to multiple boards.
- Store retailer and product information separately.
- Support different sizes and colours of the same product.
- Support variant-specific restock subscriptions.
- Maintain data integrity using appropriate constraints.

## 3. Core Entities

### 3.1 User

Stores information about registered StyleSync users.

**Primary Key:** `user_id`

Important attributes: `email`, `password_hash`, `created_at`.

### 3.2 Board

Represents a personal wishlist or inspiration collection.

**Primary Key:** `board_id`

**Foreign Key:** `user_id` references `User`.

### 3.3 Store

Represents a fashion retailer whose products are listed in StyleSync.

**Primary Key:** `store_id`

Important attributes: `name`, `website_url`, `contact_no`, `location`.

### 3.4 Product

Represents a product listing associated with a store.

**Primary Key:** `product_id`

**Foreign Key:** `store_id` references `Store`.

Important attributes: `name`, `product_url`, `image_url`.

### 3.5 ProductVariant

Represents a specific purchasable variation of a product.

**Primary Key:** `variant_id`

**Foreign Key:** `product_id` references `Product`.

Important attributes: `size`, `colour`, `price`, `currency`, `availability_status`.

### 3.6 SavedItem

Represents a product saved to a user's board.

**Primary Key:** `saved_item_id`

**Foreign Keys:**
- `board_id` references `Board`.
- `product_id` references `Product`.

### 3.7 AlertSubscription

Represents a user's subscription to stock updates for a specific product variant.

**Primary Key:** `subscription_id`

**Foreign Keys:**
- `user_id` references `User`.
- `variant_id` references `ProductVariant`.

Important attribute: `enabled`.


## 4. Entity Relationship Diagram

The following ER diagram represents the initial StyleSync database structure.


```mermaid
erDiagram
    APP_USER ||--o{ BOARD : owns
    BOARD ||--o{ SAVED_ITEM : contains
    PRODUCT ||--o{ SAVED_ITEM : referenced_by
    STORE ||--o{ PRODUCT : lists
    PRODUCT ||--o{ PRODUCT_VARIANT : offers
    APP_USER ||--o{ ALERT_SUBSCRIPTION : creates
    PRODUCT_VARIANT ||--o{ ALERT_SUBSCRIPTION : monitored_by
    PRODUCT_VARIANT ||--o{ INVENTORY_OBSERVATION : records
    APP_USER ||--o{ NOTIFICATION : receives
    ALERT_SUBSCRIPTION ||--o{ NOTIFICATION : generates
    INVENTORY_OBSERVATION ||--o{ NOTIFICATION : triggers

    APP_USER {
        bigint user_id PK
        string email UK
        string password_hash
        datetime created_at
    }

    BOARD {
        bigint board_id PK
        bigint user_id FK
        string name
        datetime created_at
    }

    STORE {
        bigint store_id PK
        string name
        string website_url
        string contact_no
        string location
    }

    PRODUCT {
        bigint product_id PK
        bigint store_id FK
        string name
        string product_url
        string image_url
    }

    PRODUCT_VARIANT {
        bigint variant_id PK
        bigint product_id FK
        string size
        string colour
        decimal price
        string currency
        string availability_status
    }

    SAVED_ITEM {
        bigint saved_item_id PK
        bigint board_id FK
        bigint product_id FK
        datetime saved_at
    }

    ALERT_SUBSCRIPTION {
        bigint subscription_id PK
        bigint user_id FK
        bigint variant_id FK
        boolean enabled
    }
    INVENTORY_OBSERVATION{
        bigint observation_id PK
        bigint variant_id FK
        string status
        string source
        string source_event_key UK
        datetime observed_at
    }
     NOTIFICATION {
        bigint notification_id PK
        bigint user_id FK
        bigint subscription_id FK
        bigint observation_id FK
        string message
        boolean is_read
        datetime created_at
    }

```


## 5. Database Relationships

| Relationship | Cardinality |
|---|---|
| User → Board | One-to-many |
| Board → SavedItem | One-to-many |
| Product → SavedItem | One-to-many |
| Store → Product | One-to-many |
| Product → ProductVariant | One-to-many |
| User → AlertSubscription | One-to-many |
| ProductVariant → AlertSubscription | One-to-many |

## 6. Initial Design Decisions

- Product variants are stored separately because sizes and colours can have different prices and availability.
- SavedItem connects boards to products without duplicating retailer information.
- The same product can belong to multiple boards.
- Restock subscriptions are linked to variants instead of only products.
- Private board access will be enforced by backend authorization.

## 7. Planned Database Extensions

The following entities will be designed in later phases:

- StoreMembership
- InventoryObservation
- Notification
- InspirationImage
- SavedStyleSearch
- PriceHistory
- StoreIntegration

Additional fields and constraints will be refined during implementation.

## 8. Open Design Questions

- How should manually saved products from unregistered stores be represented?
- Should saved boards support individual product variants?
- How should products with no size or colour options be represented?
- How should inventory verification timestamps and historical price updates be stored?

**Document Status:** Draft v0.1 — Subject to review.