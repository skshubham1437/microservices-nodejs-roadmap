# Week 2 – API Design & Decomposition

**🎯 Goal:** Master API-first design and service boundary definition

**⏱️ Time:** 10-15 hours (2-3 hours/day)  
**📊 Difficulty:** ⭐⭐⭐ (Hands-on coding begins)

---

## 📚 Overview

This week, you'll transition from theory to practice by:
- Designing APIs using OpenAPI/Swagger specification
- Understanding RESTful principles and best practices
- Building your first microservice (User Service)
- Learning API versioning strategies
- Implementing proper error handling and validation

**Note:** We'll use Node.js and Express/NestJS. Choose the framework you're most comfortable with.

---

## 📅 Daily Breakdown

### Day 1 – OpenAPI/Swagger Fundamentals (2-3 hours)

**Learning Objectives:**
- Understand API-first design approach
- Learn OpenAPI 3.0 specification
- Create API documentation before code

**Activities:**

📖 **Read:** (45 min)
- [OpenAPI Specification](https://swagger.io/specification/)
- [API-First Design](https://swagger.io/resources/articles/adopting-an-api-first-approach/)
- [REST API Best Practices](https://stackoverflow.blog/2020/03/02/best-practices-for-rest-api-design/)

🎯 **Task 1:** Install tools (15 min)
```bash
# Global Swagger editor (optional)
npm install -g swagger-cli

# Or use online editor: https://editor.swagger.io/
```

🎯 **Task 2:** Create User Service API spec (90 min)

Create `user-service-api.yaml`:
```yaml
openapi: 3.0.0
info:
  title: User Service API
  description: User management microservice
  version: 1.0.0
  contact:
    name: Your Name
    email: your.email@example.com

servers:
  - url: http://localhost:3000/api/v1
    description: Local development

paths:
  /users:
    post:
      summary: Register a new user
      tags:
        - Users
      requestBody:
        required: true
        content:
          application/json:
            schema:
              $ref: '#/components/schemas/UserCreate'
      responses:
        '201':
          description: User created successfully
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/User'
        '400':
          description: Invalid input
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/Error'
    get:
      summary: List all users
      tags:
        - Users
      parameters:
        - in: query
          name: page
          schema:
            type: integer
            default: 1
        - in: query
          name: limit
          schema:
            type: integer
            default: 10
      responses:
        '200':
          description: List of users
          content:
            application/json:
              schema:
                type: object
                properties:
                  data:
                    type: array
                    items:
                      $ref: '#/components/schemas/User'
                  meta:
                    $ref: '#/components/schemas/PaginationMeta'

  /users/{id}:
    get:
      summary: Get user by ID
      tags:
        - Users
      parameters:
        - in: path
          name: id
          required: true
          schema:
            type: string
            format: uuid
      responses:
        '200':
          description: User details
          content:
            application/json:
              schema:
                $ref: '#/components/schemas/User'
        '404':
          description: User not found

components:
  schemas:
    UserCreate:
      type: object
      required:
        - email
        - password
        - firstName
        - lastName
      properties:
        email:
          type: string
          format: email
        password:
          type: string
          minLength: 8
        firstName:
          type: string
        lastName:
          type: string
    
    User:
      type: object
      properties:
        id:
          type: string
          format: uuid
        email:
          type: string
          format: email
        firstName:
          type: string
        lastName:
          type: string
        createdAt:
          type: string
          format: date-time
        updatedAt:
          type: string
          format: date-time
    
    Error:
      type: object
      properties:
        error:
          type: string
        message:
          type: string
        details:
          type: array
          items:
            type: string
    
    PaginationMeta:
      type: object
      properties:
        page:
          type: integer
        limit:
          type: integer
        total:
          type: integer
```

✍️ **Exercise:**
- Add PUT /users/{id} endpoint
- Add DELETE /users/{id} endpoint
- Validate your spec at [editor.swagger.io](https://editor.swagger.io/)

---

### Day 2 – RESTful API Principles (2-3 hours)

**Learning Objectives:**
- Master REST principles
- Learn proper HTTP status codes
- Understand idempotency and safety

**Activities:**

📖 **Read:** (60 min)
- [REST API Tutorial](https://restfulapi.net/)
- [HTTP Status Codes](https://httpstatuses.com/)
- [REST API Naming Conventions](https://restfulapi.net/resource-naming/)

✍️ **Study these principles:** (60 min)

**Resource-Based URLs:**
```
✅ Good:
GET    /users          - List users
GET    /users/123      - Get user
POST   /users          - Create user
PUT    /users/123      - Update user (full)
PATCH  /users/123      - Update user (partial)
DELETE /users/123      - Delete user

❌ Bad:
GET    /getUsers
POST   /createUser
GET    /user/delete/123
```

**HTTP Status Codes:**
- 200 OK - Success
- 201 Created - Resource created
- 204 No Content - Success, no body
- 400 Bad Request - Invalid input
- 401 Unauthorized - Not authenticated
- 403 Forbidden - Not authorized
- 404 Not Found - Resource doesn't exist
- 409 Conflict - Duplicate resource
- 422 Unprocessable Entity - Validation failed
- 500 Internal Server Error - Server error

**Versioning Strategies:**
```
1. URL versioning: /api/v1/users
2. Header versioning: Accept: application/vnd.api+json;version=1
3. Query parameter: /api/users?version=1

Recommendation: URL versioning for simplicity
```

🎯 **Task:** Design APIs for Product Service (60 min)
Create OpenAPI spec for:
- CRUD operations for products
- Search products by name/category
- Filter by price range
- Pagination support

---

### Day 3 – Build User Service Implementation (3-4 hours)

**Learning Objectives:**
- Implement API specification in Node.js
- Set up Express/NestJS project
- Integrate Swagger UI

**Activities:**

🎯 **Task 1:** Project setup (30 min)

**Option A: Express + TypeScript**
```bash
mkdir user-service
cd user-service
npm init -y
npm install express cors helmet morgan
npm install --save-dev typescript @types/express @types/node ts-node nodemon
npm install swagger-ui-express yamljs

# Create tsconfig.json
npx tsc --init
```

**Option B: NestJS** (Recommended for larger projects)
```bash
npm i -g @nestjs/cli
nest new user-service
cd user-service
npm install @nestjs/swagger swagger-ui-express
```

🎯 **Task 2:** Implement User Service (150 min)

**Express Example Structure:**
```
user-service/
├── src/
│   ├── index.ts
│   ├── app.ts
│   ├── routes/
│   │   └── user.routes.ts
│   ├── controllers/
│   │   └── user.controller.ts
│   ├── services/
│   │   └── user.service.ts
│   ├── models/
│   │   └── user.model.ts
│   ├── middleware/
│   │   ├── errorHandler.ts
│   │   └── validation.ts
│   └── utils/
│       └── logger.ts
├── openapi.yaml
├── package.json
└── tsconfig.json
```

**Key files to implement:**

`src/index.ts`:
```typescript
import app from './app';

const PORT = process.env.PORT || 3000;

app.listen(PORT, () => {
  console.log(`User Service running on port ${PORT}`);
  console.log(`Swagger UI: http://localhost:${PORT}/api-docs`);
});
```

`src/app.ts`:
```typescript
import express from 'express';
import cors from 'cors';
import helmet from 'helmet';
import swaggerUi from 'swagger-ui-express';
import YAML from 'yamljs';
import userRoutes from './routes/user.routes';
import { errorHandler } from './middleware/errorHandler';

const app = express();
const swaggerDocument = YAML.load('./openapi.yaml');

// Middleware
app.use(helmet());
app.use(cors());
app.use(express.json());

// Swagger documentation
app.use('/api-docs', swaggerUi.serve, swaggerUi.setup(swaggerDocument));

// Routes
app.use('/api/v1/users', userRoutes);

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'healthy', timestamp: new Date().toISOString() });
});

// Error handling
app.use(errorHandler);

export default app;
```

**Continue implementation with:**
- Controller layer (handle HTTP requests)
- Service layer (business logic)
- In-memory data store (for now, database in Week 4)
- Input validation
- Error handling

🎯 **Task 3:** Test with Postman/Insomnia (30 min)
- Import OpenAPI spec
- Test all endpoints
- Verify error responses
- Check validation

---

### Day 4 – Error Handling & Validation (2-3 hours)

**Learning Objectives:**
- Implement robust error handling
- Add input validation
- Return consistent error responses

**Activities:**

🎯 **Task 1:** Implement error middleware (60 min)

`src/middleware/errorHandler.ts`:
```typescript
import { Request, Response, NextFunction } from 'express';

export class AppError extends Error {
  statusCode: number;
  isOperational: boolean;

  constructor(message: string, statusCode: number) {
    super(message);
    this.statusCode = statusCode;
    this.isOperational = true;
    Error.captureStackTrace(this, this.constructor);
  }
}

export const errorHandler = (
  err: Error | AppError,
  req: Request,
  res: Response,
  next: NextFunction
) => {
  if (err instanceof AppError) {
    return res.status(err.statusCode).json({
      error: err.message,
      statusCode: err.statusCode,
      timestamp: new Date().toISOString(),
      path: req.path,
    });
  }

  // Unexpected errors
  console.error('ERROR:', err);
  res.status(500).json({
    error: 'Internal server error',
    statusCode: 500,
    timestamp: new Date().toISOString(),
    path: req.path,
  });
};
```

🎯 **Task 2:** Add validation (90 min)

Install validation library:
```bash
npm install joi
npm install --save-dev @types/joi
```

Create validation schemas:
```typescript
import Joi from 'joi';

export const userCreateSchema = Joi.object({
  email: Joi.string().email().required(),
  password: Joi.string().min(8).required(),
  firstName: Joi.string().required(),
  lastName: Joi.string().required(),
});

export const userUpdateSchema = Joi.object({
  email: Joi.string().email(),
  firstName: Joi.string(),
  lastName: Joi.string(),
}).min(1);
```

Validation middleware:
```typescript
export const validate = (schema: Joi.ObjectSchema) => {
  return (req: Request, res: Response, next: NextFunction) => {
    const { error } = schema.validate(req.body);
    if (error) {
      const details = error.details.map(d => d.message);
      return res.status(400).json({
        error: 'Validation failed',
        details,
      });
    }
    next();
  };
};
```

---

### Day 5 – API Versioning & Documentation (2-3 hours)

**Learning Objectives:**
- Implement API versioning
- Document all endpoints
- Create API usage guide

**Activities:**

🎯 **Task 1:** Implement versioning (60 min)

Create v1 and v2 structure:
```
src/
├── routes/
│   ├── v1/
│   │   └── user.routes.ts
│   └── v2/
│       └── user.routes.ts
```

In `app.ts`:
```typescript
import userRoutesV1 from './routes/v1/user.routes';
import userRoutesV2 from './routes/v2/user.routes';

app.use('/api/v1/users', userRoutesV1);
app.use('/api/v2/users', userRoutesV2);
```

🎯 **Task 2:** Create comprehensive README (90 min)

`user-service/README.md`:
```markdown
# User Service

User management microservice with authentication support.

## Features
- User registration and management
- CRUD operations
- Input validation
- Error handling
- API documentation with Swagger

## Tech Stack
- Node.js + TypeScript
- Express.js
- Swagger/OpenAPI

## Getting Started

### Prerequisites
- Node.js 18+
- npm or yarn

### Installation
\`\`\`bash
npm install
\`\`\`

### Running Locally
\`\`\`bash
npm run dev
\`\`\`

### API Documentation
Visit: http://localhost:3000/api-docs

## API Endpoints

### Create User
\`\`\`
POST /api/v1/users
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "securepass123",
  "firstName": "John",
  "lastName": "Doe"
}
\`\`\`

[Continue with all endpoints...]
```

🎯 **Task 3:** Create Postman collection (30 min)
- Export collection with all requests
- Add environment variables
- Include test scripts

---

## ⚠️ Common Pitfalls

**❌ Not Designing APIs First**
- Code first leads to inconsistent APIs
- Design, review, then implement

**❌ Chatty APIs**
- Too many round trips
- Use batch endpoints or aggregation

**❌ Exposing Internal Structure**
- Don't expose database schemas directly
- Use DTOs (Data Transfer Objects)

**❌ Ignoring Versioning**
- Plan for API evolution from day 1
- Breaking changes need new versions

**❌ Poor Error Messages**
- Vague errors frustrate consumers
- Provide actionable error messages

---

## 📦 Week 2 Deliverables

✅ **OpenAPI Specification**
- Complete user-service-api.yaml
- Validated and documented
- Includes error responses

✅ **Working User Service**
- All CRUD endpoints implemented
- Input validation working
- Error handling comprehensive
- Swagger UI accessible

✅ **Service Documentation**
- README with setup instructions
- API usage examples
- Architecture decisions documented

✅ **Postman Collection**
- All endpoints tested
- Environment configured
- Request examples included

---

## 📚 Additional Resources

**Tools:**
- [Swagger Editor](https://editor.swagger.io/)
- [Postman](https://www.postman.com/)
- [Insomnia](https://insomnia.rest/)

**Articles:**
- [Microsoft REST API Guidelines](https://github.com/microsoft/api-guidelines)
- [Google API Design Guide](https://cloud.google.com/apis/design)
- [Zalando RESTful API Guidelines](https://opensource.zalando.com/restful-api-guidelines/)

---

## ✅ Self-Assessment

Before Week 3:

- [ ] Can create OpenAPI 3.0 specifications
- [ ] Understand REST principles and constraints
- [ ] Know when to use each HTTP method
- [ ] Can implement proper error handling
- [ ] Understand API versioning strategies
- [ ] Can validate input effectively
- [ ] Have working User Service with Swagger UI
- [ ] Can test APIs with Postman/Insomnia

---

## 🎯 Next Week Preview

**Week 3: REST, gRPC & Message Brokers**
- Service-to-service communication
- gRPC with Protocol Buffers
- RabbitMQ and Kafka
- Sync vs async patterns

---

👉 **[Continue to Week 3: Communication Patterns](./week03.md)**

Day 1 – API Principles

- Read Google API Design Guide
- Resource modeling exercises

Day 2 – OpenAPI & Versioning

- Write Swagger for 3 services
- Apply versioning (/v1/users)

Day 3 – User Service

- Implement CRUD (Express/NestJS)
- Add Swagger docs

Day 4 – Product Service

- Pagination, filtering, sorting

Day 5 – Contract Testing

- Learn Pact
- Consumer-driven contract Order → Product

Deliverables:

- OpenAPI specs (user.yaml, product.yaml, order.yaml)
- Pact contracts in contracts/ folder
- Versioning strategy doc
