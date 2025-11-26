# Week 5 – Authentication, Authorization & API Gateway

**🎯 Goal:** Secure your microservices ecosystem with modern authentication and authorization

**⏱️ Time:** 12-18 hours (2-4 hours/day)  
**📊 Difficulty:** ⭐⭐⭐⭐ (Security is critical - take your time!)

---

## 📚 Overview

This week focuses on securing your microservices:

- OAuth2 and OpenID Connect (OIDC) fundamentals
- Keycloak as Identity Provider (IdP)
- JWT token validation and management
- API Gateway patterns and implementation
- Service-to-service authentication
- Role-Based Access Control (RBAC)

**⚠️ Important:** Security is not optional. These patterns are essential for production systems!

---

## 📅 Daily Breakdown

### Day 1 – OAuth2 & OpenID Connect Fundamentals (2-3 hours)

**Learning Objectives:**

- Understand OAuth2 flows
- Learn OpenID Connect layer
- Differentiate access tokens vs refresh tokens
- Understand JWT structure

**Activities:**

📖 **Read:** (60 min)

- [OAuth2 Simplified](https://aaronparecki.com/oauth-2-simplified/)
- [OpenID Connect Explained](https://connect2id.com/learn/openid-connect)
- [JWT Introduction](https://jwt.io/introduction)
- [OAuth2 vs OpenID Connect](https://oauth.net/articles/authentication/)

🎯 **Task 1:** Understand OAuth2 Flows (45 min)

**Authorization Code Flow (Most common for web apps):**

```
User → Client App → Authorization Server → User logs in
→ Auth Code returned → Client exchanges code for tokens
→ Access Token + Refresh Token
```

**Client Credentials Flow (Service-to-service):**

```
Service A → Auth Server (with client ID + secret)
→ Access Token (no user context)
```

**Key Terms:**

- **Resource Owner:** User
- **Client:** Your application
- **Authorization Server:** Keycloak, Auth0, etc.
- **Resource Server:** Your API/microservice
- **Access Token:** Short-lived token for API access
- **Refresh Token:** Long-lived token to get new access tokens
- **ID Token:** Contains user identity info (OIDC)

🎯 **Task 2:** Decode JWT Tokens (30 min)

Visit [jwt.io](https://jwt.io/) and decode this sample JWT:

```
eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJzdWIiOiIxMjM0NTY3ODkwIiwibmFtZSI6IkpvaG4gRG9lIiwiaWF0IjoxNTE2MjM5MDIyLCJleHAiOjE1MTYyNDI2MjIsInJvbGVzIjpbInVzZXIiLCJhZG1pbiJdfQ.SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c
```

**JWT Structure:**

```json
// Header
{
  "alg": "HS256",
  "typ": "JWT"
}

// Payload
{
  "sub": "1234567890",
  "name": "John Doe",
  "iat": 1516239022,
  "exp": 1516242622,
  "roles": ["user", "admin"]
}

// Signature (HMAC SHA256)
```

**Key Claims:**

- `sub`: Subject (user ID)
- `iat`: Issued at (timestamp)
- `exp`: Expiration time
- `iss`: Issuer (auth server)
- `aud`: Audience (intended recipient)

✍️ **Exercise:** (30 min)
Create a document answering:

1. Why can't you store sensitive data in JWTs?
2. What's the difference between access and refresh tokens?
3. Why does OAuth2 use authorization code instead of returning tokens directly?
4. When would you use Client Credentials flow vs Authorization Code flow?

💡 **Key Insight:** JWTs are signed, not encrypted. Anyone can read them, but only the issuer can create valid ones!

---

### Day 2 – Keycloak Setup & Configuration (3-4 hours)

**Learning Objectives:**

- Install and configure Keycloak
- Create realms, clients, and users
- Configure OAuth2 flows
- Test authentication flow

**Activities:**

📖 **Read:** (30 min)

- [Keycloak Documentation](https://www.keycloak.org/docs/latest/server_admin/)
- [Keycloak Concepts](https://www.keycloak.org/docs/latest/server_admin/#core-concepts-and-terms)

🎯 **Task 1:** Install Keycloak (30 min)

**Docker Compose:**

```yaml
# docker-compose.yml
version: "3.8"

services:
  keycloak:
    image: quay.io/keycloak/keycloak:23.0
    container_name: keycloak
    environment:
      KEYCLOAK_ADMIN: admin
      KEYCLOAK_ADMIN_PASSWORD: admin123
      KC_DB: postgres
      KC_DB_URL: jdbc:postgresql://postgres:5432/keycloak
      KC_DB_USERNAME: keycloak
      KC_DB_PASSWORD: keycloak123
      KC_HOSTNAME: localhost
      KC_HTTP_ENABLED: "true"
    ports:
      - "8080:8080"
    command: start-dev
    depends_on:
      - postgres

  postgres:
    image: postgres:15-alpine
    container_name: keycloak-db
    environment:
      POSTGRES_DB: keycloak
      POSTGRES_USER: keycloak
      POSTGRES_PASSWORD: keycloak123
    volumes:
      - keycloak-db:/var/lib/postgresql/data

volumes:
  keycloak-db:
```

```bash
docker-compose up -d keycloak
# Access: http://localhost:8080
# Login: admin / admin123
```

🎯 **Task 2:** Configure Realm and Clients (60 min)

**Step 1: Create Realm**

1. Login to Keycloak Admin Console
2. Click dropdown (top-left) → Create Realm
3. Name: `microservices`
4. Enable: `User registration`, `Forgot password`

**Step 2: Create Client (Frontend App)**

1. Clients → Create Client
   - **Client ID:** `web-app`
   - **Client Type:** OpenID Connect
   - **Client authentication:** OFF (public client)
   - **Standard flow:** Enabled
   - **Direct access grants:** Disabled
2. Settings tab:
   - **Valid redirect URIs:** `http://localhost:3000/*`
   - **Web origins:** `http://localhost:3000`
   - **Root URL:** `http://localhost:3000`

**Step 3: Create Client (Backend API)**

1. Clients → Create Client

   - **Client ID:** `backend-api`
   - **Client authentication:** ON (confidential)
   - **Service accounts roles:** Enabled
   - **Authorization:** Enabled

2. Credentials tab → Copy **Client Secret**

**Step 4: Create Client (Service-to-Service)**

1. Clients → Create Client
   - **Client ID:** `order-service`
   - **Client authentication:** ON
   - **Service accounts roles:** Enabled
   - **Client Credentials Grant:** Enabled

🎯 **Task 3:** Create Users and Roles (45 min)

**Create Roles:**

1. Realm Roles → Create Role
   - `user` (basic user)
   - `admin` (administrator)
   - `order-manager` (can manage orders)

**Create Users:**

1. Users → Add User
   - **Username:** `john.doe`
   - **Email:** `john@example.com`
   - **Email verified:** ON
2. Credentials tab:

   - Set password: `password123`
   - Temporary: OFF

3. Role Mappings tab:

   - Assign roles: `user`, `order-manager`

4. Repeat for admin user:
   - **Username:** `admin`
   - **Roles:** `user`, `admin`

🎯 **Task 4:** Test Authentication Flow (45 min)

Create simple test client:

```bash
mkdir keycloak-test
cd keycloak-test
npm init -y
npm install express express-session openid-client dotenv
```

**Test app:**

```typescript
// test-auth.ts
import express from "express";
import session from "express-session";
import { Issuer, generators } from "openid-client";

const app = express();

app.use(
  session({
    secret: "test-secret-change-in-production",
    resave: false,
    saveUninitialized: true,
  })
);

let client: any;

// Initialize OpenID client
(async () => {
  const keycloakIssuer = await Issuer.discover(
    "http://localhost:8080/realms/microservices"
  );

  client = new keycloakIssuer.Client({
    client_id: "web-app",
    redirect_uris: ["http://localhost:3000/callback"],
    response_types: ["code"],
  });
})();

// Login route
app.get("/login", (req, res) => {
  const code_verifier = generators.codeVerifier();
  const code_challenge = generators.codeChallenge(code_verifier);

  (req.session as any).code_verifier = code_verifier;

  const authUrl = client.authorizationUrl({
    scope: "openid email profile",
    code_challenge,
    code_challenge_method: "S256",
  });

  res.redirect(authUrl);
});

// Callback route
app.get("/callback", async (req, res) => {
  try {
    const params = client.callbackParams(req);
    const tokenSet = await client.callback(
      "http://localhost:3000/callback",
      params,
      {
        code_verifier: (req.session as any).code_verifier,
      }
    );

    (req.session as any).tokenSet = tokenSet;

    // Decode ID token
    const claims = tokenSet.claims();

    res.json({
      message: "Authentication successful!",
      user: {
        id: claims.sub,
        name: claims.name,
        email: claims.email,
      },
      tokens: {
        access_token: tokenSet.access_token,
        id_token: tokenSet.id_token,
        expires_in: tokenSet.expires_in,
      },
    });
  } catch (error) {
    res.status(500).json({ error: "Authentication failed" });
  }
});

// Protected route
app.get("/profile", async (req, res) => {
  const tokenSet = (req.session as any).tokenSet;

  if (!tokenSet) {
    return res.status(401).json({ error: "Not authenticated" });
  }

  // Get user info
  const userinfo = await client.userinfo(tokenSet.access_token);

  res.json({
    user: userinfo,
  });
});

// Logout
app.get("/logout", (req, res) => {
  const tokenSet = (req.session as any).tokenSet;

  req.session.destroy(() => {
    const logoutUrl = client.endSessionUrl({
      id_token_hint: tokenSet?.id_token,
    });
    res.redirect(logoutUrl);
  });
});

app.listen(3000, () => {
  console.log("Test app running on http://localhost:3000");
  console.log("Try: http://localhost:3000/login");
});
```

**Test the flow:**

1. Visit `http://localhost:3000/login`
2. Login with `john.doe` / `password123`
3. Should redirect to callback with tokens
4. Visit `/profile` to see user info

📝 **Document your setup:**
Create `keycloak-config.md`:

```markdown
# Keycloak Configuration

## Realm: microservices

### Clients

1. **web-app** (Public Client)

   - For frontend applications
   - Authorization Code Flow with PKCE
   - No client secret needed

2. **backend-api** (Confidential Client)

   - For API authentication
   - Client Secret: [store in .env]
   - Token introspection enabled

3. **order-service** (Service Account)
   - For service-to-service auth
   - Client Credentials flow
   - No user context

### Roles

- `user`: Basic authenticated user
- `admin`: System administrator
- `order-manager`: Can create/manage orders

### Token Settings

- Access Token Lifespan: 5 minutes
- Refresh Token Lifespan: 30 minutes
- SSO Session Idle: 30 minutes
- SSO Session Max: 10 hours
```

---

### Day 3 – API Gateway Implementation (3-4 hours)

**Learning Objectives:**

- Understand API Gateway pattern
- Implement JWT validation
- Add rate limiting
- Configure routing and load balancing

**Activities:**

📖 **Read:** (30 min)

- [API Gateway Pattern](https://microservices.io/patterns/apigateway.html)
- [Kong Gateway Docs](https://docs.konghq.com/)
- [Express Gateway](https://www.express-gateway.io/)

🎯 **Task 1:** Choose and Setup API Gateway (45 min)

**Option A: Kong Gateway (Recommended for production)**

```yaml
# docker-compose.yml (add to existing)
services:
  kong-database:
    image: postgres:15-alpine
    environment:
      POSTGRES_DB: kong
      POSTGRES_USER: kong
      POSTGRES_PASSWORD: kong123
    volumes:
      - kong-db:/var/lib/postgresql/data

  kong-bootstrap:
    image: kong:3.5
    command: kong migrations bootstrap
    environment:
      KONG_DATABASE: postgres
      KONG_PG_HOST: kong-database
      KONG_PG_USER: kong
      KONG_PG_PASSWORD: kong123
    depends_on:
      - kong-database

  kong:
    image: kong:3.5
    environment:
      KONG_DATABASE: postgres
      KONG_PG_HOST: kong-database
      KONG_PG_USER: kong
      KONG_PG_PASSWORD: kong123
      KONG_PROXY_ACCESS_LOG: /dev/stdout
      KONG_ADMIN_ACCESS_LOG: /dev/stdout
      KONG_PROXY_ERROR_LOG: /dev/stderr
      KONG_ADMIN_ERROR_LOG: /dev/stderr
      KONG_ADMIN_LISTEN: 0.0.0.0:8001
    ports:
      - "8000:8000" # Proxy
      - "8443:8443" # Proxy SSL
      - "8001:8001" # Admin API
    depends_on:
      - kong-database
      - kong-bootstrap

volumes:
  kong-db:
```

**Option B: Custom Express Gateway (Lightweight)**

```bash
mkdir api-gateway
cd api-gateway
npm init -y
npm install express express-jwt jwks-rsa express-rate-limit helmet cors morgan
npm install --save-dev typescript @types/express @types/node ts-node
```

🎯 **Task 2:** Implement Custom API Gateway (90 min)

```typescript
// src/gateway.ts
import express from "express";
import { expressjwt } from "express-jwt";
import jwksRsa from "jwks-rsa";
import rateLimit from "express-rate-limit";
import helmet from "helmet";
import cors from "cors";
import morgan from "morgan";
import { createProxyMiddleware } from "http-proxy-middleware";

const app = express();

// Security middleware
app.use(helmet());
app.use(
  cors({
    origin: process.env.ALLOWED_ORIGINS?.split(",") || [
      "http://localhost:3000",
    ],
    credentials: true,
  })
);
app.use(morgan("combined"));

// Rate limiting
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // Limit each IP to 100 requests per windowMs
  message: "Too many requests from this IP",
});

app.use("/api/", limiter);

// JWT validation middleware
const jwtCheck = expressjwt({
  secret: jwksRsa.expressJwtSecret({
    cache: true,
    rateLimit: true,
    jwksRequestsPerMinute: 5,
    jwksUri:
      "http://localhost:8080/realms/microservices/protocol/openid-connect/certs",
  }) as any,
  audience: "backend-api",
  issuer: "http://localhost:8080/realms/microservices",
  algorithms: ["RS256"],
});

// Health check (no auth)
app.get("/health", (req, res) => {
  res.json({ status: "healthy", timestamp: new Date().toISOString() });
});

// Public routes (no authentication)
app.use(
  "/api/v1/public",
  createProxyMiddleware({
    target: "http://localhost:3001",
    changeOrigin: true,
    pathRewrite: {
      "^/api/v1/public": "/api/v1",
    },
  })
);

// Protected routes (require authentication)
app.use(
  "/api/v1/users",
  jwtCheck,
  createProxyMiddleware({
    target: "http://localhost:3000",
    changeOrigin: true,
    onProxyReq: (proxyReq, req: any) => {
      // Forward user info to service
      if (req.auth) {
        proxyReq.setHeader("X-User-Id", req.auth.sub);
        proxyReq.setHeader("X-User-Email", req.auth.email || "");
        proxyReq.setHeader(
          "X-User-Roles",
          JSON.stringify(req.auth.roles || [])
        );
      }
    },
  })
);

app.use(
  "/api/v1/orders",
  jwtCheck,
  requireRole("user"),
  createProxyMiddleware({
    target: "http://localhost:3001",
    changeOrigin: true,
  })
);

app.use(
  "/api/v1/admin",
  jwtCheck,
  requireRole("admin"),
  createProxyMiddleware({
    target: "http://localhost:3002",
    changeOrigin: true,
  })
);

// Role-based authorization middleware
function requireRole(role: string) {
  return (req: any, res: any, next: any) => {
    const roles = req.auth?.realm_access?.roles || [];

    if (!roles.includes(role)) {
      return res.status(403).json({
        error: "Forbidden",
        message: `Required role: ${role}`,
      });
    }

    next();
  };
}

// Error handling
app.use((err: any, req: any, res: any, next: any) => {
  if (err.name === "UnauthorizedError") {
    return res.status(401).json({
      error: "Unauthorized",
      message: "Invalid or missing token",
    });
  }

  console.error("Gateway error:", err);
  res.status(500).json({
    error: "Internal server error",
  });
});

const PORT = process.env.PORT || 8000;
app.listen(PORT, () => {
  console.log(`API Gateway running on port ${PORT}`);
});
```

🎯 **Task 3:** Configure Routes and Plugins (45 min)

Create routing configuration:

```typescript
// src/config/routes.ts
export interface RouteConfig {
  path: string;
  target: string;
  auth: boolean;
  roles?: string[];
  rateLimit?: {
    windowMs: number;
    max: number;
  };
}

export const routes: RouteConfig[] = [
  {
    path: "/api/v1/users",
    target: "http://user-service:3000",
    auth: true,
  },
  {
    path: "/api/v1/products",
    target: "http://product-service:3001",
    auth: false, // Public catalog
  },
  {
    path: "/api/v1/orders",
    target: "http://order-service:3002",
    auth: true,
    roles: ["user"],
  },
  {
    path: "/api/v1/admin",
    target: "http://admin-service:3003",
    auth: true,
    roles: ["admin"],
    rateLimit: {
      windowMs: 60 * 1000,
      max: 10,
    },
  },
];
```

**Gateway features to implement:**

- ✅ JWT validation
- ✅ Rate limiting
- ✅ Role-based authorization
- ✅ Request/response logging
- ✅ CORS handling
- ✅ Service routing
- ✅ Load balancing (if multiple instances)

📝 **Create documentation:**
`docs/api-gateway.md`:

```markdown
# API Gateway Configuration

## Endpoints

### Public Routes (No Auth)

- `GET /api/v1/products` - List products
- `GET /api/v1/products/:id` - Get product

### Protected Routes (Auth Required)

- `GET /api/v1/users/me` - Get current user
- `POST /api/v1/orders` - Create order
- `GET /api/v1/orders` - List user orders

### Admin Routes (Admin Role Required)

- `GET /api/v1/admin/users` - List all users
- `DELETE /api/v1/admin/users/:id` - Delete user

## Authentication

All protected routes require JWT Bearer token:
```

Authorization: Bearer <access_token>

```

## Rate Limiting

- Default: 100 requests per 15 minutes per IP
- Admin routes: 10 requests per minute
- Public routes: 1000 requests per hour

## Error Codes

- 401: Missing or invalid token
- 403: Insufficient permissions
- 429: Rate limit exceeded
- 502: Service unavailable
```

---

### Day 4 – Service-to-Service Authentication (2-3 hours)

**Learning Objectives:**

- Implement service-to-service auth
- Use client credentials flow
- Validate tokens in services
- Handle token refresh

**Activities:**

📖 **Read:** (30 min)

- [Service-to-Service Auth](https://www.keycloak.org/docs/latest/securing_apps/#_service_accounts)
- [Client Credentials Flow](https://oauth.net/2/grant-types/client-credentials/)

🎯 **Task 1:** Create Auth Service Client (60 min)

```typescript
// src/auth/keycloak-client.ts
import axios from "axios";

interface TokenResponse {
  access_token: string;
  expires_in: number;
  refresh_expires_in: number;
  token_type: string;
}

export class KeycloakClient {
  private accessToken?: string;
  private expiresAt?: number;

  constructor(
    private keycloakUrl: string,
    private realm: string,
    private clientId: string,
    private clientSecret: string
  ) {}

  async getAccessToken(): Promise<string> {
    // Return cached token if still valid
    if (this.accessToken && this.expiresAt && Date.now() < this.expiresAt) {
      return this.accessToken;
    }

    // Get new token
    const tokenUrl = `${this.keycloakUrl}/realms/${this.realm}/protocol/openid-connect/token`;

    const response = await axios.post<TokenResponse>(
      tokenUrl,
      new URLSearchParams({
        grant_type: "client_credentials",
        client_id: this.clientId,
        client_secret: this.clientSecret,
      }),
      {
        headers: {
          "Content-Type": "application/x-www-form-urlencoded",
        },
      }
    );

    this.accessToken = response.data.access_token;
    // Set expiration with 30-second buffer
    this.expiresAt = Date.now() + (response.data.expires_in - 30) * 1000;

    return this.accessToken;
  }

  async callService(url: string, options: any = {}) {
    const token = await this.getAccessToken();

    return axios({
      ...options,
      url,
      headers: {
        ...options.headers,
        Authorization: `Bearer ${token}`,
      },
    });
  }
}

// Usage example
const keycloakClient = new KeycloakClient(
  process.env.KEYCLOAK_URL!,
  process.env.KEYCLOAK_REALM!,
  process.env.CLIENT_ID!,
  process.env.CLIENT_SECRET!
);

// Call another service
const response = await keycloakClient.callService(
  "http://user-service:3000/api/v1/users/123",
  { method: "GET" }
);
```

🎯 **Task 2:** Add JWT Validation to Services (60 min)

```typescript
// src/middleware/auth.middleware.ts
import { Request, Response, NextFunction } from "express";
import jwt from "jsonwebtoken";
import jwksClient from "jwks-rsa";

const client = jwksClient({
  jwksUri: `${process.env.KEYCLOAK_URL}/realms/${process.env.KEYCLOAK_REALM}/protocol/openid-connect/certs`,
  cache: true,
  rateLimit: true,
});

function getKey(header: any, callback: any) {
  client.getSigningKey(header.kid, (err, key) => {
    if (err) {
      callback(err);
    } else {
      const signingKey = key?.getPublicKey();
      callback(null, signingKey);
    }
  });
}

export const authenticate = (
  req: Request,
  res: Response,
  next: NextFunction
) => {
  const authHeader = req.headers.authorization;

  if (!authHeader || !authHeader.startsWith("Bearer ")) {
    return res
      .status(401)
      .json({ error: "Missing or invalid authorization header" });
  }

  const token = authHeader.substring(7);

  jwt.verify(
    token,
    getKey,
    {
      audience: process.env.CLIENT_ID,
      issuer: `${process.env.KEYCLOAK_URL}/realms/${process.env.KEYCLOAK_REALM}`,
      algorithms: ["RS256"],
    },
    (err, decoded) => {
      if (err) {
        return res
          .status(401)
          .json({ error: "Invalid token", details: err.message });
      }

      (req as any).user = decoded;
      next();
    }
  );
};

export const requireRole = (role: string) => {
  return (req: Request, res: Response, next: NextFunction) => {
    const user = (req as any).user;
    const roles = user?.realm_access?.roles || [];

    if (!roles.includes(role)) {
      return res.status(403).json({
        error: "Forbidden",
        message: `Required role: ${role}`,
      });
    }

    next();
  };
};

// Apply to routes
app.get("/api/v1/orders", authenticate, async (req, res) => {
  const user = (req as any).user;
  // Get orders for user
  const orders = await getOrdersForUser(user.sub);
  res.json(orders);
});

app.delete(
  "/api/v1/admin/users/:id",
  authenticate,
  requireRole("admin"),
  async (req, res) => {
    // Admin-only route
    await deleteUser(req.params.id);
    res.status(204).send();
  }
);
```

🎯 **Task 3:** Implement Token Introspection (30 min)

For opaque tokens or additional validation:

```typescript
// src/auth/token-introspection.ts
import axios from "axios";

export async function introspectToken(token: string): Promise<any> {
  const introspectionUrl = `${process.env.KEYCLOAK_URL}/realms/${process.env.KEYCLOAK_REALM}/protocol/openid-connect/token/introspect`;

  const response = await axios.post(
    introspectionUrl,
    new URLSearchParams({
      token,
      client_id: process.env.CLIENT_ID!,
      client_secret: process.env.CLIENT_SECRET!,
    }),
    {
      headers: {
        "Content-Type": "application/x-www-form-urlencoded",
      },
    }
  );

  if (!response.data.active) {
    throw new Error("Token is not active");
  }

  return response.data;
}
```

---

### Day 5 – Mutual TLS (mTLS) & Security Best Practices (2-3 hours)

**Learning Objectives:**

- Understand mTLS for service-to-service security
- Implement security headers
- Configure secrets management
- Document security policies

**Activities:**

📖 **Read:** (30 min)

- [Mutual TLS](https://www.cloudflare.com/learning/access-management/what-is-mutual-tls/)
- [OWASP API Security](https://owasp.org/www-project-api-security/)

🎯 **Task 1:** Generate Certificates for mTLS (60 min)

```bash
# Create certificate authority
mkdir certs && cd certs

# Generate CA private key
openssl genrsa -out ca-key.pem 4096

# Generate CA certificate
openssl req -new -x509 -days 365 -key ca-key.pem -out ca-cert.pem \
  -subj "/CN=Microservices CA"

# Generate service certificate (order-service)
openssl genrsa -out order-service-key.pem 4096

openssl req -new -key order-service-key.pem -out order-service.csr \
  -subj "/CN=order-service"

openssl x509 -req -days 365 -in order-service.csr \
  -CA ca-cert.pem -CAkey ca-key.pem -CAcreateserial \
  -out order-service-cert.pem

# Repeat for other services
```

**Configure Node.js service with mTLS:**

```typescript
// src/server-mtls.ts
import https from "https";
import fs from "fs";
import express from "express";

const app = express();

const options = {
  key: fs.readFileSync("./certs/order-service-key.pem"),
  cert: fs.readFileSync("./certs/order-service-cert.pem"),
  ca: fs.readFileSync("./certs/ca-cert.pem"),
  requestCert: true,
  rejectUnauthorized: true,
};

https.createServer(options, app).listen(3443, () => {
  console.log("Server with mTLS running on port 3443");
});

// Make mTLS request
import axios from "axios";

const httpsAgent = new https.Agent({
  cert: fs.readFileSync("./certs/payment-service-cert.pem"),
  key: fs.readFileSync("./certs/payment-service-key.pem"),
  ca: fs.readFileSync("./certs/ca-cert.pem"),
});

const response = await axios.get("https://order-service:3443/api/orders", {
  httpsAgent,
});
```

🎯 **Task 2:** Security Best Practices Implementation (60 min)

```typescript
// src/middleware/security.ts
import helmet from "helmet";
import hpp from "hpp";
import mongoSanitize from "express-mongo-sanitize";
import { rateLimit } from "express-rate-limit";

export function applySecurityMiddleware(app: express.Application) {
  // Helmet - Security headers
  app.use(
    helmet({
      contentSecurityPolicy: {
        directives: {
          defaultSrc: ["'self'"],
          styleSrc: ["'self'", "'unsafe-inline'"],
        },
      },
      hsts: {
        maxAge: 31536000,
        includeSubDomains: true,
        preload: true,
      },
    })
  );

  // Prevent HTTP Parameter Pollution
  app.use(hpp());

  // Data sanitization against NoSQL injection
  app.use(mongoSanitize());

  // Rate limiting
  const limiter = rateLimit({
    windowMs: 15 * 60 * 1000,
    max: 100,
    standardHeaders: true,
    legacyHeaders: false,
  });
  app.use("/api/", limiter);

  // Request size limiting
  app.use(express.json({ limit: "10kb" }));
}
```

🎯 **Task 3:** Secrets Management (30 min)

**Create `.env.example`:**

```bash
# Keycloak Configuration
KEYCLOAK_URL=http://localhost:8080
KEYCLOAK_REALM=microservices
CLIENT_ID=order-service
CLIENT_SECRET=<your-client-secret>

# Database
DB_HOST=localhost
DB_PORT=5432
DB_NAME=orderdb
DB_USER=orderservice
DB_PASSWORD=<db-password>

# JWT
JWT_SECRET=<strong-secret-key>

# API Gateway
GATEWAY_URL=http://localhost:8000
```

**Never commit secrets! Use:**

- Docker secrets (Swarm)
- Kubernetes secrets
- HashiCorp Vault
- AWS Secrets Manager
- Azure Key Vault

📝 **Create Security Documentation:**

`docs/security-policy.md`:

```markdown
# Security Policy

## Authentication & Authorization

### Token Management

- Access tokens: 5-minute lifetime
- Refresh tokens: 30-minute lifetime
- Tokens must be stored securely (httpOnly cookies or secure storage)
- Never log tokens

### Password Policy

- Minimum 8 characters
- Must include: uppercase, lowercase, number, special character
- Password history: 5 previous passwords
- Max login attempts: 5 (then lock for 15 minutes)

## API Security

### Rate Limiting

- Anonymous: 10 requests/minute
- Authenticated: 100 requests/minute
- Admin: 1000 requests/minute

### Request Validation

- Maximum request size: 10KB
- Input sanitization required
- SQL/NoSQL injection prevention

### Headers

- HSTS enabled (1 year)
- Content Security Policy enforced
- X-Frame-Options: DENY
- X-Content-Type-Options: nosniff

## Service-to-Service Security

### Options

1. **JWT Tokens** (Client Credentials)

   - For external services
   - Token rotation every 5 minutes

2. **mTLS** (Mutual TLS)

   - For internal services in production
   - Certificate rotation: 90 days

3. **API Keys** (Legacy)
   - Only for backward compatibility
   - Deprecate by Q2 2026

## Secrets Management

### Storage

- Use Kubernetes Secrets in production
- Use Vault for sensitive data
- Never commit secrets to Git

### Rotation

- Database passwords: 90 days
- Client secrets: 180 days
- TLS certificates: 90 days
- JWT signing keys: 180 days

## Compliance

- GDPR compliant
- SOC 2 Type II
- PCI DSS (for payment service)

## Incident Response

1. Detect: Monitoring alerts
2. Contain: Revoke compromised tokens
3. Investigate: Check audit logs
4. Remediate: Patch vulnerabilities
5. Review: Update security policies
```

---

## 📝 Week 5 Checkpoint Quiz

Test your understanding:

### Questions

1. **What's the difference between OAuth2 and OpenID Connect?**
   <details>
   <summary>Answer</summary>
   OAuth2 is for authorization (API access), OpenID Connect adds authentication (identity) on top of OAuth2.
   </details>

2. **Why should access tokens have short lifetimes?**
   <details>
   <summary>Answer</summary>
   To minimize damage if tokens are compromised. Use refresh tokens to get new access tokens.
   </details>

3. **What flow should you use for service-to-service communication?**
   <details>
   <summary>Answer</summary>
   Client Credentials flow - no user context needed.
   </details>

4. **Where should you validate JWT tokens?**
   <details>
   <summary>Answer</summary>
   At the API Gateway for external requests, and also at each service for defense in depth.
   </details>

5. **What's the purpose of an API Gateway?**
   <details>
   <summary>Answer</summary>
   Single entry point, authentication, rate limiting, routing, protocol translation, request aggregation.
   </details>

6. **How do you securely pass user context between services?**
   <details>
   <summary>Answer</summary>
   Via JWT tokens or custom headers (X-User-Id) set by the API Gateway.
   </details>

7. **What's the difference between authentication and authorization?**
   <details>
   <summary>Answer</summary>
   Authentication: Who you are (login). Authorization: What you can do (permissions).
   </details>

8. **Why use mTLS over JWT for internal services?**
   <details>
   <summary>Answer</summary>
   mTLS provides network-level security and doesn't require token management for every request.
   </details>

---

## ⚠️ Common Pitfalls

**❌ Storing Secrets in Code**

- Use environment variables or secret managers
- Never commit credentials to Git

**❌ Long-Lived Access Tokens**

- Keep access tokens short (5-15 minutes)
- Use refresh tokens for longevity

**❌ Not Validating Tokens Properly**

- Always verify signature
- Check expiration, issuer, and audience claims

**❌ Trusting the API Gateway Only**

- Services should also validate tokens (defense in depth)

**❌ Not Implementing Rate Limiting**

- Prevent abuse and DDoS attacks
- Apply per-user and per-IP limits

**❌ Exposing Internal Services**

- Only API Gateway should be publicly accessible
- Use private networks for internal communication

**❌ Logging Sensitive Data**

- Never log tokens, passwords, or PII
- Use correlation IDs for debugging

---

## 📦 Week 5 Deliverables

```
week-05-security/
├── keycloak/
│   └── docker-compose.yml
├── api-gateway/
│   ├── src/
│   │   ├── gateway.ts
│   │   ├── middleware/
│   │   │   ├── auth.ts
│   │   │   └── rate-limit.ts
│   │   └── config/
│   │       └── routes.ts
│   └── package.json
├── auth-client/
│   └── keycloak-client.ts
├── certs/
│   ├── ca-cert.pem
│   └── service-certs/
└── docs/
    ├── keycloak-config.md
    ├── api-gateway.md
    ├── security-policy.md
    └── auth-flows.md
```

### Required Deliverables:

✅ **Keycloak Configuration**

- Running Keycloak instance
- Realm with clients configured
- Users and roles created
- Documented configuration

✅ **API Gateway**

- JWT validation working
- Rate limiting implemented
- Route configuration
- Role-based authorization

✅ **Service Authentication**

- Client credentials flow implemented
- Token validation in services
- Service-to-service auth working

✅ **Security Documentation**

- Security policy documented
- Authentication flows diagrammed
- Token management strategy
- Secrets management plan

✅ **Testing**

- Authentication flow tested
- Authorization rules verified
- Rate limiting validated

---

## 📚 Additional Resources

**OAuth2 & OIDC:**

- [OAuth2 RFC](https://datatracker.ietf.org/doc/html/rfc6749)
- [OpenID Connect Specs](https://openid.net/connect/)
- [OAuth2 Playground](https://www.oauth.com/playground/)

**Keycloak:**

- [Keycloak Documentation](https://www.keycloak.org/documentation)
- [Securing Applications](https://www.keycloak.org/docs/latest/securing_apps/)

**API Gateway:**

- [Kong Gateway](https://docs.konghq.com/)
- [API Gateway Pattern](https://microservices.io/patterns/apigateway.html)

**Security:**

- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [JWT Best Practices](https://curity.io/resources/learn/jwt-best-practices/)

---

## ✅ Self-Assessment

Before Week 6:

- [ ] Understand OAuth2 flows and when to use each
- [ ] Can configure Keycloak realm and clients
- [ ] Know how to validate JWT tokens
- [ ] Can implement API Gateway with routing
- [ ] Understand rate limiting strategies
- [ ] Can implement RBAC (Role-Based Access Control)
- [ ] Know service-to-service authentication patterns
- [ ] Understand mTLS concepts
- [ ] Have working security implementation
- [ ] Can explain authentication vs authorization

---

## 🎯 Next Week Preview

**Week 6: Docker & Containerization**

- Multi-stage Docker builds
- Image optimization
- Docker Compose for local development
- Container registry setup
- Security best practices for containers

**Preparation:**

- Ensure Docker is installed
- Review Dockerfile basics
- Understand container vs VM concepts

---

## 💬 Discussion Questions

1. How would you handle token revocation?
2. What's your strategy for API versioning with the gateway?
3. How do you secure WebSocket connections?
4. When would you choose mTLS over JWT?
5. How do you handle cross-origin requests (CORS)?

---

**🎉 Congratulations on completing Week 5!**

You've secured your microservices with modern authentication and authorization!

👉 **[Continue to Week 6: Docker & Containerization](./week06.md)**

**Last Updated:** November 2025
