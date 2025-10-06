# Testing Documentation

## Overview
This document provides comprehensive information about testing the CAP bookshop application, including API testing, test file structure, testing workflows, and best practices.

---

## Table of Contents
1. [Testing Approach](#testing-approach)
2. [API Testing File](#api-testing-file)
3. [Setting Up Testing Environment](#setting-up-testing-environment)
4. [Test Categories](#test-categories)
5. [Running Tests](#running-tests)
6. [Test Examples](#test-examples)
7. [Validation Tests](#validation-tests)
8. [Workflow Tests](#workflow-tests)
9. [Understanding Responses](#understanding-responses)
10. [Troubleshooting](#troubleshooting)
11. [Advanced Testing](#advanced-testing)
12. [Best Practices](#best-practices)

---

## Testing Approach

### Why Test?
- ✅ Verify API functionality
- ✅ Ensure business logic works correctly
- ✅ Validate error handling
- ✅ Document API usage
- ✅ Catch regressions early

### Testing Layers

```
┌─────────────────────────────────┐
│     Manual API Testing          │  ← test-api.http
│  (REST Client, Postman, cURL)   │
├─────────────────────────────────┤
│   Integration Tests (Jest)      │  ← Future: test/*.test.js
├─────────────────────────────────┤
│   Unit Tests (Business Logic)   │  ← Future: srv/*.test.js
└─────────────────────────────────┘
```

**Current Focus**: Manual API testing with REST Client

**Future**: Automated unit and integration tests

---

## API Testing File

### File: `test-api.http`

**Location**: Project root

**Purpose**: Manual API testing using VS Code REST Client extension

**Format**: HTTP request definitions with variables

**Size**: 70+ test cases covering all endpoints

---

### File Structure

```http
### Section Header
@variable = value

### Test Name
METHOD {{baseUrl}}/endpoint
Header: value

{
  "body": "data"
}
```

---

### Variables Defined

```http
@baseUrl = http://localhost:4004/catalog
@contentType = application/json
```

**Usage**:
- `{{baseUrl}}` - References the base URL
- `{{contentType}}` - References content type
- Change once, applies to all tests

**Customization**:
```http
# For different environments
@baseUrl = https://my-app.cfapps.eu10.hana.ondemand.com/catalog
```

---

## Setting Up Testing Environment

### Prerequisites

#### 1. Install REST Client Extension
**VS Code Extension**: REST Client by Huachao Mao

**Installation**:
1. Press `Ctrl+Shift+X` (Windows) or `Cmd+Shift+X` (Mac)
2. Search for "REST Client"
3. Click "Install" on "REST Client" by Huachao Mao
4. Reload VS Code if needed

**Alternative**: Install from marketplace
```
https://marketplace.visualstudio.com/items?itemName=humao.rest-client
```

#### 2. Start CAP Server
```bash
cds watch
```

**What it does**:
- Starts development server on `http://localhost:4004`
- Deploys database schema to SQLite
- Loads sample data from CSV files
- Watches for file changes
- Auto-reloads on changes

**Verify Server**:
Open browser: `http://localhost:4004`

You should see the CAP welcome page with service links.

---

### REST Client Features

#### Send Request
- Click "Send Request" link above each `###` section
- Or: Right-click → "Send Request"
- Keyboard: `Ctrl+Alt+R` (Windows) or `Cmd+Alt+R` (Mac)

#### View Response
- Opens in split pane
- Shows status code, headers, body
- Syntax highlighting for JSON

#### Request History
- Access via "Request History" panel
- Repeat previous requests
- Compare responses

#### Environment Variables
- Define at file or workspace level
- Switch between environments
- Sensitive data protection

---

## Test Categories

### 1. Service Discovery (3 tests)

**Purpose**: Explore available services and metadata

```http
### Get Service Document
GET {{baseUrl}}/../

### Get Service Metadata
GET {{baseUrl}}/$metadata

### Get CatalogService Root
GET {{baseUrl}}
```

**When to Use**:
- First time exploring the API
- Checking available entity sets
- Understanding data model
- Generating client code

---

### 2. Books CRUD Operations (6 tests)

**Purpose**: Test Create, Read, Update, Delete for Books

#### List All Books
```http
GET {{baseUrl}}/Books
Accept: {{contentType}}
```

**Response**: Array of all books with virtual `availability` field

#### Get Single Book
```http
GET {{baseUrl}}/Books(201)
Accept: {{contentType}}
```

**Response**: Single book object

#### Get Book with Author (Expand)
```http
GET {{baseUrl}}/Books(201)?$expand=author
Accept: {{contentType}}
```

**Response**: Book with nested author object

#### Create New Book
```http
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 999,
  "title": "The Great Gatsby",
  "author_ID": 150,
  "stock": 25,
  "price": 14.99,
  "currency_code": "USD"
}
```

**Response**: HTTP 201 Created with new book

**Validations Applied**:
- Stock must be >= 0
- Price must be > 0

#### Update Book
```http
PATCH {{baseUrl}}/Books(999)
Content-Type: {{contentType}}

{
  "stock": 30,
  "price": 16.99
}
```

**Response**: HTTP 200 OK with updated book

**Note**: Partial update - only provided fields change

#### Delete Book
```http
DELETE {{baseUrl}}/Books(999)
```

**Response**: HTTP 204 No Content

---

### 3. OData Query Options (12 tests)

**Purpose**: Test filtering, sorting, pagination, field selection

#### Filter Examples

**Stock greater than 10**:
```http
GET {{baseUrl}}/Books?$filter=stock gt 10
```

**Price range (10-15)**:
```http
GET {{baseUrl}}/Books?$filter=price ge 10 and price le 15
```

**Specific currency**:
```http
GET {{baseUrl}}/Books?$filter=currency_code eq 'GBP'
```

**Available books only**:
```http
GET {{baseUrl}}/Books?$filter=stock gt 0
```

**Filter Operators**:
| Operator | Meaning | Example |
|----------|---------|---------|
| `eq` | Equals | `currency_code eq 'USD'` |
| `ne` | Not equals | `stock ne 0` |
| `gt` | Greater than | `price gt 10` |
| `ge` | Greater or equal | `stock ge 5` |
| `lt` | Less than | `price lt 20` |
| `le` | Less or equal | `stock le 100` |
| `and` | Logical AND | `stock gt 0 and price lt 15` |
| `or` | Logical OR | `currency_code eq 'USD' or currency_code eq 'GBP'` |

#### Sort Examples

**Ascending price**:
```http
GET {{baseUrl}}/Books?$orderby=price
```

**Descending price**:
```http
GET {{baseUrl}}/Books?$orderby=price desc
```

**Multiple fields**:
```http
GET {{baseUrl}}/Books?$orderby=currency_code,price desc
```

#### Pagination Examples

**First 3 books**:
```http
GET {{baseUrl}}/Books?$top=3
```

**Skip first 2, get next 3**:
```http
GET {{baseUrl}}/Books?$skip=2&$top=3
```

**Use Case**: Implement page 3 (items 21-30)
```http
GET {{baseUrl}}/Books?$skip=20&$top=10
```

#### Field Selection

**Only specific fields**:
```http
GET {{baseUrl}}/Books?$select=ID,title,price,stock
```

**Benefits**:
- Reduced payload size
- Faster response times
- Only needed data

#### Counting

**Count with results**:
```http
GET {{baseUrl}}/Books?$count=true
```

**Response includes**: `@odata.count` property

**Count only**:
```http
GET {{baseUrl}}/Books/$count
```

**Response**: Single number

#### Complex Combined Query
```http
GET {{baseUrl}}/Books?
  $filter=stock gt 0&
  $orderby=price desc&
  $select=title,price,stock&
  $expand=author&
  $top=5&
  $count=true
```

**What it does**: Top 5 most expensive available books with author details and total count

---

### 4. Authors CRUD Operations (6 tests)

**Purpose**: Test author management and book relationships

#### Get All Authors
```http
GET {{baseUrl}}/Authors
```

#### Get Author with Books
```http
GET {{baseUrl}}/Authors(101)?$expand=books
```

**Response**: Author with array of their books

#### Nested Expand
```http
GET {{baseUrl}}/Authors(101)?$expand=books($expand=genre)
```

**Response**: Author → Books → Genres (3 levels deep)

#### Create/Update/Delete
Similar to Books, supports full CRUD operations

---

### 5. Genres CRUD Operations (6 tests)

**Purpose**: Test hierarchical genre structure

#### Get Genre with Children
```http
GET {{baseUrl}}/Genres(1)?$expand=children
```

**Response**: Parent genre with all child genres

#### Get Genre with Parent and Children
```http
GET {{baseUrl}}/Genres(2)?$expand=parent,children
```

**Response**: Complete hierarchy context

**Use Case**: Breadcrumb navigation in UI

---

### 6. Orders CRUD Operations (4 tests)

**Purpose**: Test order creation and composition

#### Get Orders with Items
```http
GET {{baseUrl}}/Orders?$expand=Items
```

**Response**: Orders with embedded order items (composition)

#### Deep Expand
```http
GET {{baseUrl}}/Orders?$expand=Items($expand=book)
```

**Response**: Orders → Items → Books (full details)

---

### 7. Custom Actions (4 tests)

**Purpose**: Test business operations

#### Submit Order (Success)
```http
POST {{baseUrl}}/submitOrder
Content-Type: {{contentType}}

{
  "book": 201,
  "quantity": 2
}
```

**Response**: HTTP 201 with created order

**Side Effects**:
- Order created with line items
- Book stock decremented
- Order total calculated

#### Submit Order (Insufficient Stock)
```http
POST {{baseUrl}}/submitOrder
Content-Type: {{contentType}}

{
  "book": 201,
  "quantity": 1000
}
```

**Response**: HTTP 400 Bad Request

**Error Message**: "Not enough stock. Available: X"

#### Submit Order (Book Not Found)
```http
POST {{baseUrl}}/submitOrder
Content-Type: {{contentType}}

{
  "book": 99999,
  "quantity": 1
}
```

**Response**: HTTP 404 Not Found

**Error Message**: "Book with ID 99999 not found"

---

### 8. Custom Functions (2 tests)

**Purpose**: Test read-only operations

#### Get Books In Stock
```http
GET {{baseUrl}}/getBooksInStock()
```

**Response**: Array of books where `stock > 0`

**Use Case**: Show only available items in catalog

#### Get Total Inventory Value
```http
GET {{baseUrl}}/getTotalValue()
```

**Response**: Single decimal number

**Calculation**: `SUM(price × stock)` for all books

**Use Case**: Dashboard KPI, inventory reporting

---

### 9. Validation Tests (3 tests)

**Purpose**: Verify error handling and input validation

#### Negative Stock (Should Fail)
```http
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 888,
  "title": "Invalid Book",
  "stock": -5,
  "price": 10.00,
  "currency_code": "USD"
}
```

**Expected**: HTTP 400 Bad Request

**Error Message**: "Stock cannot be negative"

#### Zero Price (Should Fail)
```http
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 888,
  "title": "Invalid Book",
  "stock": 10,
  "price": 0,
  "currency_code": "USD"
}
```

**Expected**: HTTP 400 Bad Request

**Error Message**: "Price must be greater than zero"

#### Negative Price (Should Fail)
```http
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 888,
  "title": "Invalid Book",
  "stock": 10,
  "price": -5.00,
  "currency_code": "USD"
}
```

**Expected**: HTTP 400 Bad Request

---

### 10. Advanced Queries (5 tests)

**Purpose**: Complex search and filtering scenarios

#### Search with Contains
```http
GET {{baseUrl}}/Books?$filter=contains(title,'Jane')
```

**Response**: Books with "Jane" in title

#### Case-Insensitive Search
```http
GET {{baseUrl}}/Books?$filter=contains(tolower(title),'the')
```

**Response**: Books with "the" in title (any case)

#### Filter by Author
```http
GET {{baseUrl}}/Books?$filter=author_ID eq 150
```

**Response**: All books by Edgar Allan Poe

#### Date Filter
```http
GET {{baseUrl}}/Authors?$filter=dateOfBirth gt 1800-01-01
```

**Response**: Authors born after 1800

---

### 11. Batch Operations (1 test)

**Purpose**: Multiple requests in single HTTP call

```http
POST {{baseUrl}}/$batch
Content-Type: multipart/mixed; boundary=batch_boundary

--batch_boundary
Content-Type: application/http

GET Books(201) HTTP/1.1
Accept: application/json

--batch_boundary
Content-Type: application/http

GET Authors(101) HTTP/1.1
Accept: application/json

--batch_boundary--
```

**Benefits**:
- Reduces HTTP overhead
- Atomic operations
- Better performance for multiple requests

---

### 12. Workflow Tests (1 complete workflow)

**Purpose**: Test complete business scenarios

```http
### Step 1: Create Test Book
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 777,
  "title": "Workflow Test Book",
  "stock": 5,
  "price": 9.99,
  "currency_code": "USD"
}

### Step 2: Verify Creation
GET {{baseUrl}}/Books(777)

### Step 3: Submit Order
POST {{baseUrl}}/submitOrder
Content-Type: {{contentType}}

{
  "book": 777,
  "quantity": 2
}

### Step 4: Verify Stock Decremented
GET {{baseUrl}}/Books(777)?$select=title,stock

### Step 5: Cleanup
DELETE {{baseUrl}}/Books(777)
```

**Scenario**: Complete order lifecycle with verification

---

## Running Tests

### Method 1: VS Code REST Client (Recommended)

#### Step-by-Step:
1. **Start Server**: Run `cds watch` in terminal
2. **Open File**: `test-api.http`
3. **Click**: "Send Request" above any test
4. **View**: Response in split pane
5. **Verify**: Status code and response data

#### Keyboard Shortcuts:
- `Ctrl+Alt+R` - Send request
- `Ctrl+Alt+H` - View request history
- `Ctrl+Alt+C` - Cancel request

---

### Method 2: cURL (Command Line)

#### Basic GET:
```bash
curl http://localhost:4004/catalog/Books
```

#### GET with Query:
```bash
curl "http://localhost:4004/catalog/Books?$filter=stock gt 0"
```

#### POST (Create):
```bash
curl -X POST http://localhost:4004/catalog/Books \
  -H "Content-Type: application/json" \
  -d '{
    "ID": 999,
    "title": "Test Book",
    "stock": 5,
    "price": 9.99,
    "currency_code": "USD"
  }'
```

#### PATCH (Update):
```bash
curl -X PATCH http://localhost:4004/catalog/Books(999) \
  -H "Content-Type: application/json" \
  -d '{"stock": 10}'
```

#### DELETE:
```bash
curl -X DELETE http://localhost:4004/catalog/Books(999)
```

---

### Method 3: Browser (Read Operations Only)

#### Open in Browser:
```
http://localhost:4004/catalog/Books
http://localhost:4004/catalog/Books(201)
http://localhost:4004/catalog/Books?$filter=stock gt 0
```

**Limitations**: Only GET requests, no POST/PATCH/DELETE

**Use Case**: Quick data inspection, sharing URLs

---

### Method 4: Postman

#### Setup:
1. Create new collection: "CAP Bookshop"
2. Add environment variable: `baseUrl = http://localhost:4004/catalog`
3. Import requests from `test-api.http` (manual)

#### Benefits:
- Collection organization
- Environment management
- Automated test scripts
- Team collaboration
- Mock servers

---

## Test Examples

### Example 1: Testing CRUD Flow

```http
### 1. Create Book
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 888,
  "title": "Test Book",
  "stock": 10,
  "price": 15.99,
  "currency_code": "EUR"
}

### 2. Read Book
GET {{baseUrl}}/Books(888)

### 3. Update Book
PATCH {{baseUrl}}/Books(888)
Content-Type: {{contentType}}

{
  "stock": 15
}

### 4. Delete Book
DELETE {{baseUrl}}/Books(888)

### 5. Verify Deletion (Should Return 404)
GET {{baseUrl}}/Books(888)
```

**Expected Results**:
- Step 1: HTTP 201 Created
- Step 2: HTTP 200 OK with book data
- Step 3: HTTP 200 OK with updated data
- Step 4: HTTP 204 No Content
- Step 5: HTTP 404 Not Found

---

### Example 2: Testing Business Logic

```http
### 1. Check Current Stock
GET {{baseUrl}}/Books(201)?$select=title,stock

### 2. Submit Order (Reduces Stock)
POST {{baseUrl}}/submitOrder
Content-Type: {{contentType}}

{
  "book": 201,
  "quantity": 3
}

### 3. Verify Stock Reduced
GET {{baseUrl}}/Books(201)?$select=title,stock

### 4. Try to Order More Than Available (Should Fail)
POST {{baseUrl}}/submitOrder
Content-Type: {{contentType}}

{
  "book": 201,
  "quantity": 1000
}
```

**What to Check**:
- Stock value changes correctly
- Order total calculated properly
- Error handling for insufficient stock
- Order items created correctly

---

### Example 3: Testing Queries

```http
### Test 1: Simple Filter
GET {{baseUrl}}/Books?$filter=stock gt 0

### Test 2: Combined Conditions
GET {{baseUrl}}/Books?$filter=stock gt 0 and price lt 15

### Test 3: With Sorting
GET {{baseUrl}}/Books?$filter=stock gt 0&$orderby=price desc

### Test 4: With Pagination
GET {{baseUrl}}/Books?$filter=stock gt 0&$orderby=price&$top=3

### Test 5: With Field Selection
GET {{baseUrl}}/Books?$filter=stock gt 0&$select=title,price,stock

### Test 6: With Expand
GET {{baseUrl}}/Books?$filter=stock gt 0&$expand=author&$select=title,author
```

**Verify**:
- Correct filtering logic
- Proper sorting order
- Pagination works
- Only requested fields returned
- Associations expanded correctly

---

## Understanding Responses

### Success Responses

#### GET (List)
```json
{
  "@odata.context": "$metadata#Books",
  "value": [
    {
      "ID": 201,
      "title": "Wuthering Heights",
      "stock": 12,
      "price": 11.11,
      "availability": "In Stock"
    }
  ]
}
```

#### GET (Single)
```json
{
  "@odata.context": "$metadata#Books/$entity",
  "ID": 201,
  "title": "Wuthering Heights",
  "stock": 12,
  "price": 11.11
}
```

#### POST (Create)
**Status**: HTTP 201 Created

**Headers**: `Location: /catalog/Books(999)`

**Body**: Created entity

#### PATCH (Update)
**Status**: HTTP 200 OK

**Body**: Updated entity

#### DELETE
**Status**: HTTP 204 No Content

**Body**: Empty

---

### Error Responses

#### Validation Error (HTTP 400)
```json
{
  "error": {
    "code": "400",
    "message": "Stock cannot be negative",
    "target": "stock"
  }
}
```

#### Not Found (HTTP 404)
```json
{
  "error": {
    "code": "404",
    "message": "Book with ID 99999 not found"
  }
}
```

#### Server Error (HTTP 500)
```json
{
  "error": {
    "code": "500",
    "message": "Internal server error",
    "details": [...]
  }
}
```

---

## Troubleshooting

### Common Issues

#### 1. Connection Refused
**Error**: `ECONNREFUSED`

**Cause**: CAP server not running

**Solution**: Run `cds watch` in terminal

---

#### 2. 404 Not Found (Service)
**Error**: Cannot GET /catalog

**Cause**: Wrong base URL or service not deployed

**Solution**:
- Check server is running at `http://localhost:4004`
- Verify service name: `/catalog` not `/Catalog`
- Check `srv/cat-service.cds` exists

---

#### 3. 404 Not Found (Entity)
**Error**: Entity not found

**Cause**: Invalid ID or entity doesn't exist

**Solution**:
- Verify entity ID exists: GET `/catalog/Books` first
- Check ID type matches (Integer vs UUID)
- Ensure data was loaded from CSV

---

#### 4. 400 Bad Request (Validation)
**Error**: Validation error message

**Cause**: Business logic validation failed

**Solution**:
- Check error message for specific issue
- Review validation rules in `srv/cat-service.js`
- Ensure required fields provided
- Verify data types match

---

#### 5. 500 Internal Server Error
**Error**: Unexpected error

**Cause**: Server-side issue

**Solution**:
- Check CAP server console for error details
- Look for stack trace
- Verify database connection
- Check for syntax errors in service files

---

### Debugging Tips

#### 1. Check Server Logs
CAP server console shows:
- All HTTP requests
- Database queries
- Error stack traces
- Custom console.log statements

#### 2. Use Metadata Endpoint
```http
GET {{baseUrl}}/$metadata
```
Shows complete data model and available operations

#### 3. Test Incrementally
- Start with simple GET requests
- Add filters one at a time
- Test each operation separately
- Verify data after modifications

#### 4. Use Browser DevTools
- Network tab: See actual requests
- Console: Run fetch() commands
- Application tab: Check cookies/storage

#### 5. Compare with Working Examples
- Use provided test cases as reference
- Check documentation in SERVICES.md
- Review sample data in CSV files

---

## Advanced Testing

### Request Chaining (REST Client)

```http
### Step 1: Create and capture response
# @name createBook
POST {{baseUrl}}/Books
Content-Type: {{contentType}}

{
  "ID": 888,
  "title": "Chained Test"
}

### Step 2: Use response from step 1
@bookId = {{createBook.response.body.ID}}

GET {{baseUrl}}/Books({{bookId}})
```

---

### Environment Switching

**File**: `.vscode/settings.json`

```json
{
  "rest-client.environmentVariables": {
    "local": {
      "baseUrl": "http://localhost:4004/catalog"
    },
    "dev": {
      "baseUrl": "https://dev-server.com/catalog"
    },
    "prod": {
      "baseUrl": "https://prod-server.com/catalog"
    }
  }
}
```

**Switch**: Click environment name in status bar

---

### Performance Testing

```http
### Load Test: Get all books (measure response time)
GET {{baseUrl}}/Books

### Complex Query Performance
GET {{baseUrl}}/Books?$expand=author($expand=books)&$top=100

### Batch Performance
POST {{baseUrl}}/$batch
[... multiple requests ...]
```

**Monitor**:
- Response time in REST Client
- Server logs for query execution time
- Database performance metrics

---

## Best Practices

### 1. Organize Tests
- ✅ Group related tests together
- ✅ Use clear, descriptive names
- ✅ Add comments for complex scenarios
- ✅ Separate test data from production

### 2. Test Data Management
- ✅ Use unique IDs for test entities (e.g., 777, 888, 999)
- ✅ Clean up after tests (DELETE created entities)
- ✅ Don't modify sample data (IDs 1-500)
- ✅ Reset database between test runs if needed

### 3. Verify Everything
- ✅ Check HTTP status codes
- ✅ Validate response data structure
- ✅ Verify side effects (stock changes, etc.)
- ✅ Test error scenarios

### 4. Document Edge Cases
- ✅ Boundary values (0, max, negative)
- ✅ Invalid inputs
- ✅ Missing required fields
- ✅ Concurrent operations

### 5. Keep Tests Maintainable
- ✅ Use variables for repeated values
- ✅ Comment complex requests
- ✅ Keep tests independent
- ✅ Update tests when APIs change

---

## Next Steps

### 1. Automated Testing
Create `test/api.test.js`:
```javascript
const cds = require('@sap/cds/lib');
const { GET, POST } = cds.test(__dirname + '/..');

describe('CatalogService', () => {
  it('should return all books', async () => {
    const { data } = await GET `/catalog/Books`;
    expect(data.value).toBeDefined();
    expect(data.value.length).toBeGreaterThan(0);
  });
  
  it('should create a book', async () => {
    const { data } = await POST (`/catalog/Books`, {
      ID: 999,
      title: "Test Book",
      stock: 5,
      price: 9.99,
      currency_code: "USD"
    });
    expect(data.ID).toBe(999);
  });
});
```

### 2. Add Authentication Tests
When auth is implemented:
```http
### Login and get token
# @name login
POST {{authUrl}}/login
{
  "username": "admin",
  "password": "secret"
}

### Use token in requests
@token = {{login.response.body.token}}

GET {{baseUrl}}/Books
Authorization: Bearer {{token}}
```

### 3. CI/CD Integration
```yaml
# .github/workflows/test.yml
name: API Tests
on: [push]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      - run: npm install
      - run: npm test
```

### 4. Load Testing
Use tools like:
- **Apache JMeter**
- **k6**
- **Artillery**

### 5. Contract Testing
- Define API contracts
- Generate tests from OpenAPI spec
- Validate responses against schema

---

## Resources

### Tools
- [REST Client Extension](https://marketplace.visualstudio.com/items?itemName=humao.rest-client)
- [Postman](https://www.postman.com/)
- [Insomnia](https://insomnia.rest/)
- [HTTPie](https://httpie.io/)

### Documentation
- [OData Protocol](https://www.odata.org/documentation/)
- [CAP Testing Guide](https://cap.cloud.sap/docs/node.js/cds-test)
- [Jest Testing Framework](https://jestjs.io/)

### CAP Testing
- [CAP Test Tools](https://cap.cloud.sap/docs/node.js/cds-test)
- [CAP Best Practices](https://cap.cloud.sap/docs/guides/best-practices)

---

## Summary

### Test Coverage
- ✅ **70+ manual test cases** in `test-api.http`
- ✅ **All CRUD operations** for all entities
- ✅ **All query options** ($filter, $orderby, etc.)
- ✅ **Custom actions and functions**
- ✅ **Validation and error handling**
- ✅ **Complex workflows**

### Tools Setup
- ✅ **REST Client extension** for VS Code
- ✅ **Variables** for easy configuration
- ✅ **Organized sections** for navigation
- ✅ **Clear documentation** in TEST.md

### Ready to Test
1. Start server: `cds watch`
2. Open: `test-api.http`
3. Click: "Send Request"
4. Verify: Response matches expectations

---

**Created**: October 3, 2025  
**Project**: first (CAP Bookshop)  
**File**: test-api.http  
**Test Cases**: 70+  
**Coverage**: Complete API surface
