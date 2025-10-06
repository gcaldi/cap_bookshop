# Bookshop Data Model Documentation

## Overview
This document describes the complete data model for the bookshop CAP application, including entity definitions, relationships, sample data, and CAP concepts used.

---

## Table of Contents
1. [Architecture](#architecture)
2. [Entities](#entities)
3. [Relationships](#relationships)
4. [CAP Aspects & Annotations](#cap-aspects--annotations)
5. [Sample Data](#sample-data)
6. [Database Persistence](#database-persistence)
7. [Key Concepts Explained](#key-concepts-explained)

---

## Architecture

### Namespace
- **Namespace**: `my.bookshop`
- All entities are organized under this namespace to avoid naming conflicts

### Data Location
- **Schema Definition**: `db/schema.cds`
- **Sample Data**: `db/data/*.csv`
- **Runtime Database**: SQLite (development), can be switched to SAP HANA, PostgreSQL, etc. for production

---

## Entities

### 1. Books
**Purpose**: Main entity representing books in the bookshop catalog

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| `ID` | Integer | Primary key, unique identifier for each book |
| `title` | localized String(111) | Book title, supports multiple languages |
| `descr` | localized String(1111) | Book description, supports multiple languages |
| `author` | Association to Authors | Link to the book's author |
| `genre` | Association to Genres | Link to the book's genre/category |
| `stock` | Integer | Current stock quantity available |
| `price` | Decimal(9,2) | Book price (up to 9 digits, 2 decimal places) |
| `currency` | Currency | Currency code (e.g., USD, EUR, GBP) |

**Aspects Used**:
- `managed` - Automatically adds: `createdAt`, `createdBy`, `modifiedAt`, `modifiedBy`

**Example Record**:
```javascript
{
  ID: 201,
  title: "Wuthering Heights",
  author_ID: 101,
  stock: 12,
  price: 11.11,
  currency_code: "GBP"
}
```

---

### 2. Authors
**Purpose**: Stores information about book authors

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| `ID` | Integer | Primary key, unique identifier for each author |
| `name` | String(111) | Author's full name |
| `dateOfBirth` | Date | Birth date |
| `dateOfDeath` | Date | Death date (null if still alive) |
| `placeOfBirth` | String | Birth location |
| `placeOfDeath` | String | Death location |
| `books` | Association to many Books | Backlink to all books by this author |

**Aspects Used**:
- `managed` - Automatic timestamp tracking

**Example Record**:
```javascript
{
  ID: 101,
  name: "Emily Brontë",
  dateOfBirth: "1818-07-30",
  placeOfBirth: "Thornton, Yorkshire",
  dateOfDeath: "1848-12-19",
  placeOfDeath: "Haworth, Yorkshire"
}
```

---

### 3. Genres
**Purpose**: Hierarchical categorization of books

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| `ID` | Integer | Primary key |
| `name` | String(111) | Genre name |
| `parent` | Association to Genres | Link to parent genre (for hierarchy) |
| `children` | Association to many Genres | All sub-genres |

**Special Features**:
- **Self-referential**: A genre can have a parent genre and child genres
- **Hierarchical structure**: Supports multi-level categorization (e.g., Fiction → Drama)

**Example Hierarchy**:
```
Fiction (1)
├── Drama (2)
├── Poetry (3)
├── Romance (4)
├── Mystery (5)
└── Science Fiction (6)
Non-Fiction (7)
├── Biography (8)
└── History (9)
```

---

### 4. Orders
**Purpose**: Customer orders containing one or more books

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| `ID` | UUID | Primary key (auto-generated) |
| `OrderNo` | String | Human-readable order number |
| `Items` | Composition of many OrderItems | Order line items |
| `total` | Decimal(9,2) | Total order amount (read-only) |
| `currency` | Currency | Currency for the order |

**Aspects Used**:
- `cuid` - Canonical Universal ID (generates UUID automatically)
- `managed` - Automatic timestamp tracking

**Annotations**:
- `@title: 'Order Number'` - UI label for OrderNo field

---

### 5. OrderItems
**Purpose**: Individual line items within an order

**Fields**:
| Field | Type | Description |
|-------|------|-------------|
| `ID` | UUID | Primary key (auto-generated) |
| `parent` | Association to Orders | Link to parent order |
| `book` | Association to Books | The book being ordered |
| `amount` | Integer | Quantity ordered |
| `netAmount` | Decimal(9,2) | Line item total (quantity × price) |

**Aspects Used**:
- `cuid` - Auto-generated UUID

---

## Relationships

### Association vs Composition

#### Associations (References)
**Books → Authors**: A book references one author
```cds
author : Association to Authors;
```
- **Type**: Many-to-One
- **Cascading**: No automatic deletion
- **Usage**: Books reference authors, but deleting a book doesn't delete the author

**Books → Genres**: A book references one genre
```cds
genre : Association to Genres;
```

**Authors → Books**: An author has many books (backlink)
```cds
books : Association to many Books on books.author = $self;
```
- **Type**: One-to-Many
- **On condition**: Links where `books.author` equals the current author (`$self`)

**Genres → Genres**: Self-referential hierarchy
```cds
parent : Association to Genres;
children : Association to many Genres on children.parent = $self;
```

#### Compositions (Ownership)
**Orders → OrderItems**: An order owns its items
```cds
Items : Composition of many OrderItems on Items.parent = $self;
```
- **Type**: One-to-Many composition
- **Cascading**: Deleting an order automatically deletes all its items
- **Deep operations**: Items are created/updated/deleted together with the order

---

## CAP Aspects & Annotations

### Built-in Aspects

#### 1. `managed`
Automatically adds four fields to track data changes:
```cds
entity Books : managed {
  // Automatically adds:
  // createdAt  : Timestamp;
  // createdBy  : String(111);
  // modifiedAt : Timestamp;
  // modifiedBy : String(111);
}
```

#### 2. `cuid`
Automatically adds a UUID primary key:
```cds
entity Orders : cuid {
  // Automatically adds:
  // key ID : UUID;
}
```

#### 3. `Currency`
CAP's built-in type for currency codes (ISO 4217):
```cds
using { Currency } from '@sap/cds/common';

entity Books {
  currency : Currency;  // Resolves to sap.common.Currencies
}
```

### Annotations

#### `localized`
Enables multi-language support:
```cds
title : localized String(111);
```
- Automatically creates language-specific text tables
- Allows storing translations in different languages
- CAP automatically serves the correct language based on user preferences

#### `@readonly`
Prevents field modification via OData:
```cds
total : Decimal(9,2) @readonly;
```
- Calculated server-side
- Cannot be set by clients

#### `@title`
Provides human-readable labels for UI:
```cds
OrderNo : String @title: 'Order Number';
```

---

## Sample Data

### Data Files Location
All sample data is stored in `db/data/` as CSV files following the naming convention:
```
<namespace>-<EntityName>.csv
```

### Authors Data (`my.bookshop-Authors.csv`)
**4 Authors loaded**:

| ID | Name | Birth | Death | Birth Place | Death Place |
|----|------|-------|-------|-------------|-------------|
| 101 | Emily Brontë | 1818-07-30 | 1848-12-19 | Thornton, Yorkshire | Haworth, Yorkshire |
| 107 | Charlotte Brontë | 1816-04-21 | 1855-03-31 | Thornton, Yorkshire | Haworth, Yorkshire |
| 150 | Edgar Allen Poe | 1809-01-19 | 1849-10-07 | Boston, Massachusetts | Baltimore, Maryland |
| 170 | Richard Carpenter | 1929-06-14 | - | King's Lynn, Norfolk | - |

### Books Data (`my.bookshop-Books.csv`)
**5 Books loaded**:

| ID | Title | Author | Stock | Price | Currency |
|----|-------|--------|-------|-------|----------|
| 201 | Wuthering Heights | Emily Brontë (101) | 12 | 11.11 | GBP |
| 207 | Jane Eyre | Charlotte Brontë (107) | 11 | 12.34 | GBP |
| 251 | The Raven | Edgar Allen Poe (150) | 333 | 13.13 | USD |
| 252 | Eleonora | Edgar Allen Poe (150) | 555 | 9.99 | USD |
| 271 | Catweazle | Richard Carpenter (170) | 22 | 15.00 | GBP |

**Foreign Key Notation**:
- `author_ID` in CSV maps to the `author` association in the model
- CAP automatically resolves `_ID` suffix for associations

### Genres Data (`my.bookshop-Genres.csv`)
**9 Genres loaded** in a hierarchical structure:

| ID | Name | Parent |
|----|------|--------|
| 1 | Fiction | - |
| 2 | Drama | Fiction (1) |
| 3 | Poetry | Fiction (1) |
| 4 | Romance | Fiction (1) |
| 5 | Mystery | Fiction (1) |
| 6 | Science Fiction | Fiction (1) |
| 7 | Non-Fiction | - |
| 8 | Biography | Non-Fiction (7) |
| 9 | History | Non-Fiction (7) |

---

## Database Persistence

### SQLite (Development)
- **Driver**: `@cap-js/sqlite` (installed as devDependency)
- **Database File**: `sqlite.db` (created automatically in project root)
- **Deployment**: Automatic when running `cds watch` or `cds serve`
- **Schema Generation**: CAP automatically generates SQL DDL from CDS models
- **Data Loading**: CSV files are automatically imported on deployment

### How It Works

1. **Model Compilation**: 
   - CAP reads `db/schema.cds`
   - Compiles CDS to internal model representation

2. **Database Deployment**:
   ```
   cds deploy --to sqlite
   ```
   - Generates SQL CREATE TABLE statements
   - Creates indexes for foreign keys
   - Creates views for localized entities
   - Loads CSV data using INSERT statements

3. **Automatic Schema Updates**:
   - CAP tracks schema changes
   - Can automatically migrate database on model changes
   - In development, often drops and recreates for simplicity

### Generated SQL Example
For the Books entity, CAP generates something like:
```sql
CREATE TABLE my_bookshop_Books (
  ID INTEGER PRIMARY KEY,
  title NVARCHAR(111),
  descr NVARCHAR(1111),
  author_ID INTEGER,
  genre_ID INTEGER,
  stock INTEGER,
  price DECIMAL(9,2),
  currency_code NVARCHAR(3),
  createdAt TIMESTAMP,
  createdBy NVARCHAR(111),
  modifiedAt TIMESTAMP,
  modifiedBy NVARCHAR(111),
  FOREIGN KEY (author_ID) REFERENCES my_bookshop_Authors(ID),
  FOREIGN KEY (genre_ID) REFERENCES my_bookshop_Genres(ID),
  FOREIGN KEY (currency_code) REFERENCES sap_common_Currencies(code)
);
```

### Production Databases
The same model can be deployed to:
- **SAP HANA** (using `@sap/cds-hana`)
- **PostgreSQL** (using `@cap-js/postgres`)
- **SQL Server** (using custom plugins)

---

## Key Concepts Explained

### 1. Associations
**What**: References between entities (like foreign keys)

**Types**:
- **to-one**: `author : Association to Authors;`
- **to-many**: `books : Association to many Books;`

**In Database**: Stored as foreign key columns (e.g., `author_ID`)

**In CSV**: Use `_ID` suffix for the association name

### 2. Compositions
**What**: Strong parent-child ownership relationships

**Characteristics**:
- Parent owns the children
- Deleting parent deletes children (cascade)
- Children cannot exist without parent
- Deep operations (create/update/delete together)

**Use Case**: Orders and OrderItems - items cannot exist without an order

### 3. Managed Aspects
**What**: Reusable sets of fields automatically added to entities

**Common Aspects**:
- `managed`: Adds audit fields (created/modified timestamps and users)
- `cuid`: Adds UUID primary key
- `temporal`: Adds valid-from/valid-to dates (time-based data)

### 4. Localized Data
**What**: Multi-language text support

**How it Works**:
- CAP creates separate text tables (e.g., `Books_texts`)
- Stores translations with language code
- Automatically joins based on user's language preference

**Example**:
```
Books (main data):
ID | stock | price
201 | 12 | 11.11

Books_texts (translations):
ID | locale | title | descr
201 | en | Wuthering Heights | A tale of...
201 | de | Sturmhöhe | Eine Geschichte...
```

### 5. Currency Handling
**What**: CAP's built-in support for monetary amounts

**Features**:
- Uses ISO 4217 currency codes
- Links to `sap.common.Currencies` code list
- Supports currency conversion (with additional setup)
- Ensures amounts always have associated currency

### 6. Decimal Type
**Format**: `Decimal(precision, scale)`
- **precision**: Total number of digits
- **scale**: Digits after decimal point

**Example**: `Decimal(9,2)`
- Can store: 1234567.89
- Max value: 9,999,999.99
- Always two decimal places

---

## Next Steps

### 1. Run the Application
```bash
cds watch
```
This will:
- Deploy the schema to SQLite
- Load sample data from CSV files
- Start a development server
- Watch for file changes and auto-reload

### 2. Create Services
Create `srv/cat-service.cds` to expose the data via OData:
```cds
using my.bookshop from '../db/schema';

service CatalogService {
  entity Books as projection on bookshop.Books;
  entity Authors as projection on bookshop.Authors;
  entity Genres as projection on bookshop.Genres;
}
```

### 3. Add Business Logic
Create `srv/cat-service.js` for custom handlers:
```javascript
module.exports = function() {
  this.after('READ', 'Books', books => {
    // Add custom logic, calculations, etc.
  });
}
```

### 4. Test via REST API
Once running, access via:
- `http://localhost:4004` - Service overview
- `http://localhost:4004/catalog/Books` - Get all books
- `http://localhost:4004/catalog/Authors` - Get all authors

### 5. Add More Data
Simply edit CSV files or add new ones:
- Changes are reloaded automatically with `cds watch`
- File naming must match: `<namespace>-<EntityName>.csv`

---

## References

- [CAP Documentation](https://cap.cloud.sap/docs/)
- [CDS Language Reference](https://cap.cloud.sap/docs/cds/)
- [Common Types and Aspects](https://cap.cloud.sap/docs/cds/common)
- [Data Modeling Guide](https://cap.cloud.sap/docs/guides/domain-modeling)
- [SQLite Database Support](https://cap.cloud.sap/docs/guides/databases-sqlite)

---

**Created**: October 3, 2025  
**Project**: first (CAP Bookshop)  
**Author**: GitHub Copilot
