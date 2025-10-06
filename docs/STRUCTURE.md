# Project Structure Documentation

## Overview
This document provides a comprehensive guide to the structure of the CAP (Cloud Application Programming) bookshop project, explaining the purpose of each folder, file, and configuration.

---

## Table of Contents
1. [Project Root](#project-root)
2. [Folder Structure](#folder-structure)
3. [Configuration Files](#configuration-files)
4. [Database Layer (db/)](#database-layer-db)
5. [Service Layer (srv/)](#service-layer-srv)
6. [Application Layer (app/)](#application-layer-app)
7. [Documentation (docs/)](#documentation-docs)
8. [CAP Project Conventions](#cap-project-conventions)
9. [Build and Runtime Artifacts](#build-and-runtime-artifacts)

---

## Project Root

```
first/
├── app/                    # UI applications (Fiori, custom UIs)
├── db/                     # Database models and data
├── docs/                   # Project documentation
├── srv/                    # Service definitions and implementations
├── node_modules/           # NPM dependencies (auto-generated)
├── eslint.config.mjs       # ESLint configuration
├── package.json            # Project metadata and dependencies
└── README.md               # Getting started guide
```

---

## Folder Structure

### `/app` - Application Layer
**Purpose**: Contains UI applications and frontend code

**Status**: Currently empty

**Typical Contents**:
- Fiori Elements applications
- Custom SAPUI5/Fiori applications
- HTML5 applications
- Vue.js/React frontends (with custom setup)

**Future Structure**:
```
app/
├── fiori/                  # SAP Fiori applications
│   ├── books/              # Books management app
│   └── orders/             # Orders management app
├── html5/                  # Custom HTML5 apps
└── manifest.json           # App descriptor files
```

**When to Use**:
- Building user interfaces for the services
- Creating Fiori Elements apps for CRUD operations
- Adding custom frontends

---

### `/db` - Database Layer
**Purpose**: Contains data models, schemas, and initial data

**Current Structure**:
```
db/
├── data/                           # Sample/initial data (CSV files)
│   ├── my.bookshop-Authors.csv    # Authors seed data
│   ├── my.bookshop-Books.csv      # Books seed data
│   └── my.bookshop-Genres.csv     # Genres seed data
└── schema.cds                      # Data model definitions
```

**File Types**:

#### 1. **CDS Files** (`.cds`)
- Define entities, types, and relationships
- Written in Core Data Services (CDS) language
- Compiled to SQL for database deployment

**Example - `schema.cds`**:
```cds
namespace my.bookshop;

entity Books {
  key ID : Integer;
  title  : String(111);
  author : Association to Authors;
}
```

#### 2. **CSV Files** (`.csv`)
- Initial data loaded during deployment
- Semicolon-separated values (`;`)
- First row contains column headers
- Column names map to entity fields

**Naming Convention**: `<namespace>-<EntityName>.csv`

**Example - `my.bookshop-Books.csv`**:
```csv
ID;title;author_ID;stock;price;currency_code
201;Wuthering Heights;101;12;11.11;GBP
```

**Additional Files** (possible):
```
db/
├── data/                   # Seed data
├── schema.cds              # Main schema
├── extensions.cds          # Schema extensions
├── annotations.cds         # UI annotations
└── constraints.cds         # Additional constraints
```

---

### `/srv` - Service Layer
**Purpose**: Service definitions and business logic implementation

**Status**: Currently empty

**Typical Structure**:
```
srv/
├── cat-service.cds         # Catalog service definition (CDS)
├── cat-service.js          # Catalog service implementation (JavaScript)
├── admin-service.cds       # Admin service definition
├── admin-service.js        # Admin service implementation
└── external/               # External service definitions
    └── API_BUSINESS_PARTNER.cds
```

**File Types**:

#### 1. **Service Definition Files** (`.cds`)
Define OData services exposing entities

**Example - `cat-service.cds`**:
```cds
using my.bookshop from '../db/schema';

service CatalogService {
  entity Books as projection on bookshop.Books;
  entity Authors as projection on bookshop.Authors;
  
  // Custom actions
  action submitOrder(book: Books:ID, quantity: Integer);
}
```

#### 2. **Implementation Files** (`.js`)
Custom business logic and event handlers

**Example - `cat-service.js`**:
```javascript
module.exports = function() {
  // Before READ event
  this.before('READ', 'Books', async (req) => {
    // Add custom logic
  });
  
  // After READ event
  this.after('READ', 'Books', (books) => {
    // Transform data
  });
  
  // Action implementation
  this.on('submitOrder', async (req) => {
    // Handle action
  });
}
```

**What Goes Here**:
- OData service definitions
- Custom actions and functions
- Event handlers (before/after/on)
- Business validations
- Authorization checks
- Data transformations
- Integration with external services

---

### `/docs` - Documentation
**Purpose**: Project documentation and guides

**Current Structure**:
```
docs/
├── DATA_MODEL.md           # Complete data model documentation
└── STRUCTURE.md            # This file - project structure guide
```

**Recommended Structure**:
```
docs/
├── DATA_MODEL.md           # Data model reference
├── STRUCTURE.md            # Project structure guide
├── API.md                  # API documentation
├── DEVELOPMENT.md          # Development guide
├── DEPLOYMENT.md           # Deployment instructions
├── TESTING.md              # Testing guide
└── diagrams/               # Architecture diagrams
    ├── ER-diagram.png      # Entity-relationship diagram
    └── architecture.png    # System architecture
```

**Best Practices**:
- Keep documentation up-to-date with code changes
- Use Markdown for easy readability
- Include diagrams for complex concepts
- Document API endpoints and parameters
- Provide examples and use cases

---

## Configuration Files

### `package.json`
**Purpose**: NPM package configuration and project metadata

**Current Content**:
```json
{
  "name": "first",
  "version": "1.0.0",
  "description": "A simple CAP project.",
  "dependencies": {
    "@sap/cds": "^9",
    "express": "^4"
  },
  "devDependencies": {
    "@cap-js/sqlite": "^2"
  },
  "scripts": {
    "start": "cds-serve"
  },
  "private": true
}
```

**Key Sections**:

#### Dependencies
- **`@sap/cds`**: Core CAP framework
- **`express`**: Web server framework

#### Dev Dependencies
- **`@cap-js/sqlite`**: SQLite database adapter for development

#### Scripts
- **`start`**: Run the application
- Can add more: `test`, `build`, `deploy`, etc.

**Extended Configuration** (can be added):
```json
{
  "cds": {
    "requires": {
      "db": {
        "kind": "sqlite",
        "credentials": {
          "database": "sqlite.db"
        }
      }
    },
    "hana": {
      "deploy-format": "hdbtable"
    }
  }
}
```

---

### `eslint.config.mjs`
**Purpose**: JavaScript/Node.js code linting configuration

**Current Content**:
```javascript
import cds from '@sap/cds/eslint.config.mjs'
export default [ ...cds.recommended ]
```

**What It Does**:
- Enforces coding standards
- Catches common errors
- Ensures consistent code style
- Uses CAP's recommended rules

**Customization** (example):
```javascript
import cds from '@sap/cds/eslint.config.mjs'

export default [
  ...cds.recommended,
  {
    rules: {
      'no-console': 'warn',
      'quotes': ['error', 'single'],
      'semi': ['error', 'always']
    }
  }
]
```

---

### `README.md`
**Purpose**: Quick start guide and project overview

**Standard CAP Template Content**:
- Project description
- Folder structure overview
- Quick start instructions
- Links to CAP documentation

**Should Include**:
- Prerequisites
- Installation steps
- Running the application
- Development workflow
- Testing instructions
- Deployment guide

---

## CAP Project Conventions

### Naming Conventions

#### Files
- **CDS files**: `kebab-case.cds` (e.g., `cat-service.cds`)
- **JS files**: `kebab-case.js` (e.g., `cat-service.js`)
- **CSV files**: `<namespace>-<Entity>.csv`

#### Code
- **Namespaces**: `lowercase.dot.separated` (e.g., `my.bookshop`)
- **Entities**: `PascalCase` (e.g., `Books`, `OrderItems`)
- **Fields**: `camelCase` (e.g., `dateOfBirth`, `OrderNo`)
- **Services**: `PascalCase` + `Service` suffix (e.g., `CatalogService`)

### Folder Conventions

#### Standard Layout
```
project/
├── app/        # UI layer (optional)
├── db/         # Database layer (required)
├── srv/        # Service layer (required)
├── test/       # Tests (recommended)
└── docs/       # Documentation (recommended)
```

#### Multi-Module Projects
```
project/
├── packages/
│   ├── core/
│   │   ├── db/
│   │   └── srv/
│   ├── admin/
│   │   ├── db/
│   │   └── srv/
│   └── portal/
│       └── app/
└── package.json
```

---

## Build and Runtime Artifacts

### Generated During Development

#### `/node_modules`
- NPM dependencies
- Generated by `npm install`
- **Never commit to git** (listed in `.gitignore`)

#### `/gen`
- Generated source code
- Created during build/deployment
- Contains compiled CDS models

#### SQLite Database
- **`sqlite.db`**: Development database file
- Created automatically by `cds watch` or `cds deploy`
- Contains deployed schema and data
- **Do not commit** (add to `.gitignore`)

### Typical `.gitignore` Content
```gitignore
# Node.js
node_modules/
npm-debug.log

# CAP
gen/
sqlite.db
*.db

# IDE
.vscode/
.idea/
*.swp

# OS
.DS_Store
Thumbs.db
```

---

## Development Workflow

### 1. Initial Setup
```bash
npm install                 # Install dependencies
```

### 2. Development
```bash
cds watch                   # Start dev server with auto-reload
```
- Watches for file changes
- Auto-deploys database
- Reloads services
- Opens browser at `http://localhost:4004`

### 3. Database Management
```bash
cds deploy --to sqlite      # Deploy schema to SQLite
cds deploy --to hana        # Deploy to SAP HANA
```

### 4. Testing
```bash
npm test                    # Run tests
cds serve --in-memory       # Serve with in-memory database
```

### 5. Building
```bash
cds build                   # Build for production
cds build --for hana        # Build for SAP HANA
```

### 6. Deployment
```bash
cf push                     # Deploy to Cloud Foundry
npm start                   # Start production server
```

---

## File Organization Best Practices

### 1. Separation of Concerns
- **Data models** → `db/`
- **Business logic** → `srv/`
- **UI code** → `app/`
- **Tests** → `test/`
- **Documentation** → `docs/`

### 2. Modular Structure
```
db/
├── schema/                 # Split by domain
│   ├── common.cds
│   ├── sales.cds
│   └── inventory.cds
└── data/                   # Organized data
    ├── master/
    └── transactional/
```

### 3. Clear Naming
- Use descriptive names
- Follow CAP conventions
- Be consistent across the project

### 4. Documentation
- Document complex business logic
- Add JSDoc comments to functions
- Keep README files updated
- Maintain changelog

---

## Environment-Specific Configuration

### Development (`default-env.json`)
```json
{
  "VCAP_SERVICES": {
    "hana": [{
      "credentials": {
        "host": "localhost",
        "port": "30015"
      }
    }]
  }
}
```

### Production (Cloud Foundry - `manifest.yml`)
```yaml
applications:
  - name: bookshop
    path: gen/srv
    memory: 256M
    buildpack: nodejs_buildpack
    services:
      - bookshop-db
      - bookshop-auth
```

---

## Key Directories Summary

| Directory | Purpose | Required | Committed |
|-----------|---------|----------|-----------|
| `app/` | UI applications | No | Yes |
| `db/` | Data models & data | Yes | Yes |
| `srv/` | Services & logic | Yes | Yes |
| `test/` | Unit & integration tests | Recommended | Yes |
| `docs/` | Documentation | Recommended | Yes |
| `node_modules/` | NPM packages | Auto | No |
| `gen/` | Generated code | Auto | No |

---

## Additional Resources

### CAP Documentation
- [Project Layout](https://cap.cloud.sap/docs/get-started/projects)
- [Best Practices](https://cap.cloud.sap/docs/guides/best-practices)
- [Domain Modeling](https://cap.cloud.sap/docs/guides/domain-modeling)

### Tools
- **CDS CLI**: `cds help` - Command-line interface
- **VS Code Extension**: SAP CDS Language Support
- **Browser**: `http://localhost:4004` - Service index page

---

## Next Steps

1. **Create Services**: Add service definitions in `srv/`
2. **Add Business Logic**: Implement handlers in `.js` files
3. **Build UI**: Create Fiori apps in `app/`
4. **Write Tests**: Add unit tests in `test/`
5. **Deploy**: Package and deploy to cloud

---

**Created**: October 3, 2025  
**Project**: first (CAP Bookshop)  
**Version**: 1.0.0  
**Framework**: SAP Cloud Application Programming Model (CAP)
