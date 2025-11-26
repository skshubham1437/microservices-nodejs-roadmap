# 🔒 Microservices Security Guide

> **Goal:** Build secure-by-design microservices following defense-in-depth principles and industry best practices.

---

## 📋 Table of Contents

- [Security Principles](#-security-principles)
- [Authentication & Authorization](#-authentication--authorization)
- [Transport Security](#-transport-security)
- [Secrets Management](#-secrets-management)
- [Input Validation & Sanitization](#-input-validation--sanitization)
- [Dependency & Container Security](#-dependency--container-security)
- [Rate Limiting & DDoS Protection](#-rate-limiting--ddos-protection)
- [Data Protection](#-data-protection)
- [API Security](#-api-security)
- [OWASP Top 10 Mapping](#-owasp-top-10-mapping)
- [Security Policies](#-security-policies)
- [Security Testing](#-security-testing)
- [Incident Response](#-incident-response)
- [Compliance Considerations](#-compliance-considerations)
- [Security Checklist](#-security-checklist)

---

## 🛡️ Security Principles

### Defense in Depth
Layer multiple security controls so failure of one doesn't compromise the entire system.

### Least Privilege
Services should have only the minimum permissions needed to function.

### Zero Trust
Never trust, always verify. Authenticate and authorize every request.

### Fail Securely
When errors occur, fail in a way that doesn't expose sensitive data or create vulnerabilities.

### Security by Design
Security is not an afterthought—build it in from day one.

---

## 🔐 Authentication & Authorization

### OAuth2 & OpenID Connect (OIDC)

**Use Keycloak for centralized identity management:**

```bash
# Start Keycloak locally
docker run -d \
  -p 8080:8080 \
  -e KEYCLOAK_ADMIN=admin \
  -e KEYCLOAK_ADMIN_PASSWORD=admin \
  quay.io/keycloak/keycloak:latest start-dev
```

### JWT Token Structure

**Access Token (short-lived):**
```json
{
  "iss": "https://auth.example.com",
  "sub": "user-123",
  "aud": "api-gateway",
  "exp": 1700000000,
  "iat": 1699999100,
  "scope": "read:orders write:orders",
  "roles": ["customer", "premium"]
}
```

**Refresh Token (long-lived):**
- Stored securely (httpOnly cookie or secure storage)
- Used to obtain new access tokens
- Can be revoked

### Implementation in Node.js

**JWT Verification Middleware:**

```typescript
import jwt from 'jsonwebtoken';
import jwksClient from 'jwks-rsa';

const client = jwksClient({
  jwksUri: 'https://keycloak.example.com/realms/master/protocol/openid-connect/certs',
  cache: true,
  cacheMaxAge: 3600000 // 1 hour
});

const getKey = (header: jwt.JwtHeader, callback: jwt.SigningKeyCallback) => {
  client.getSigningKey(header.kid, (err, key) => {
    if (err) return callback(err);
    const signingKey = key?.getPublicKey();
    callback(null, signingKey);
  });
};

export const authenticateJWT = (req: Request, res: Response, next: NextFunction) => {
  const authHeader = req.headers.authorization;
  
  if (!authHeader || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Missing or invalid authorization header' });
  }

  const token = authHeader.substring(7);

  jwt.verify(token, getKey, { algorithms: ['RS256'] }, (err, decoded) => {
    if (err) {
      return res.status(403).json({ error: 'Invalid or expired token' });
    }
    req.user = decoded;
    next();
  });
};
```

**Role-Based Access Control (RBAC):**

```typescript
export const requireRole = (...allowedRoles: string[]) => {
  return (req: Request, res: Response, next: NextFunction) => {
    const userRoles = req.user?.roles || [];
    
    const hasRole = allowedRoles.some(role => userRoles.includes(role));
    
    if (!hasRole) {
      return res.status(403).json({ 
        error: 'Insufficient permissions',
        required: allowedRoles
      });
    }
    
    next();
  };
};

// Usage
app.get('/admin/users', 
  authenticateJWT, 
  requireRole('admin', 'superadmin'), 
  getUsersHandler
);
```

### Service-to-Service Authentication

**Option 1: Mutual TLS (mTLS)**
- Each service has its own certificate
- Services verify each other's certificates
- Best for high-security requirements

**Option 2: JWT with Service Accounts**
```typescript
// Service generates token for internal calls
const serviceToken = jwt.sign(
  { 
    service: 'order-service',
    scope: 'internal'
  },
  SERVICE_PRIVATE_KEY,
  { 
    algorithm: 'RS256',
    expiresIn: '5m',
    issuer: 'order-service'
  }
);
```

**Option 3: Service Mesh (Istio/Linkerd)**
- Automatic mTLS between services
- Centralized policy management

---

## 🌐 Transport Security

### HTTPS/TLS

**Always use TLS 1.2+ in production:**

```typescript
import https from 'https';
import fs from 'fs';

const options = {
  key: fs.readFileSync('server-key.pem'),
  cert: fs.readFileSync('server-cert.pem'),
  ca: fs.readFileSync('ca-cert.pem'), // Optional: for client cert verification
  minVersion: 'TLSv1.2',
  ciphers: [
    'ECDHE-ECDSA-AES128-GCM-SHA256',
    'ECDHE-RSA-AES128-GCM-SHA256',
    'ECDHE-ECDSA-AES256-GCM-SHA384',
    'ECDHE-RSA-AES256-GCM-SHA384'
  ].join(':')
};

https.createServer(options, app).listen(443);
```

### Security Headers

**Helmet.js for Express:**

```typescript
import helmet from 'helmet';

app.use(helmet({
  contentSecurityPolicy: {
    directives: {
      defaultSrc: ["'self'"],
      styleSrc: ["'self'", "'unsafe-inline'"],
      scriptSrc: ["'self'"],
      imgSrc: ["'self'", 'data:', 'https:'],
    },
  },
  hsts: {
    maxAge: 31536000,
    includeSubDomains: true,
    preload: true
  },
  referrerPolicy: { policy: 'strict-origin-when-cross-origin' },
  noSniff: true,
  xssFilter: true,
  hidePoweredBy: true
}));
```

### CORS Configuration

```typescript
import cors from 'cors';

const corsOptions = {
  origin: (origin: string | undefined, callback: Function) => {
    const allowedOrigins = process.env.ALLOWED_ORIGINS?.split(',') || [];
    if (!origin || allowedOrigins.includes(origin)) {
      callback(null, true);
    } else {
      callback(new Error('Not allowed by CORS'));
    }
  },
  credentials: true,
  maxAge: 86400, // 24 hours
  methods: ['GET', 'POST', 'PUT', 'DELETE', 'PATCH'],
  allowedHeaders: ['Content-Type', 'Authorization']
};

app.use(cors(corsOptions));
```

---

## 🔑 Secrets Management

### Never Commit Secrets

**Add to .gitignore:**
```
.env
.env.local
.env.production
*.pem
*.key
secrets/
config/secrets.json
```

### Environment Variables

**.env (local development only):**
```bash
DATABASE_URL=postgresql://user:pass@localhost:5432/db
JWT_SECRET=your-secret-key
REDIS_URL=redis://localhost:6379
STRIPE_API_KEY=sk_test_...
```

**Load safely:**
```typescript
import dotenv from 'dotenv';
import { z } from 'zod';

dotenv.config();

const envSchema = z.object({
  DATABASE_URL: z.string().url(),
  JWT_SECRET: z.string().min(32),
  REDIS_URL: z.string().url(),
  NODE_ENV: z.enum(['development', 'production', 'test'])
});

export const env = envSchema.parse(process.env);
```

### Kubernetes Secrets

**Create secret:**
```bash
kubectl create secret generic api-secrets \
  --from-literal=jwt-secret=your-secret-key \
  --from-literal=db-password=your-db-password \
  -n production
```

**Use in deployment:**
```yaml
apiVersion: apps/v1
kind: Deployment
metadata:
  name: user-service
spec:
  template:
    spec:
      containers:
      - name: user-service
        image: user-service:v1
        env:
        - name: JWT_SECRET
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: jwt-secret
        - name: DB_PASSWORD
          valueFrom:
            secretKeyRef:
              name: api-secrets
              key: db-password
```

### HashiCorp Vault (Optional)

**For advanced secret management:**

```typescript
import vault from 'node-vault';

const vaultClient = vault({
  apiVersion: 'v1',
  endpoint: process.env.VAULT_ADDR,
  token: process.env.VAULT_TOKEN
});

async function getSecret(path: string) {
  const result = await vaultClient.read(path);
  return result.data;
}

// Usage
const dbCreds = await getSecret('secret/data/database');
```

---

## ✅ Input Validation & Sanitization

### Schema Validation with Zod

```typescript
import { z } from 'zod';

const createUserSchema = z.object({
  email: z.string().email().toLowerCase(),
  password: z.string()
    .min(8, 'Password must be at least 8 characters')
    .regex(/[A-Z]/, 'Password must contain uppercase letter')
    .regex(/[a-z]/, 'Password must contain lowercase letter')
    .regex(/[0-9]/, 'Password must contain number')
    .regex(/[^A-Za-z0-9]/, 'Password must contain special character'),
  name: z.string()
    .min(2)
    .max(100)
    .regex(/^[a-zA-Z\s'-]+$/, 'Invalid name format'),
  age: z.number().int().min(18).max(120).optional(),
  phone: z.string()
    .regex(/^\+?[1-9]\d{1,14}$/, 'Invalid phone number')
    .optional()
});

export const validateCreateUser = (req: Request, res: Response, next: NextFunction) => {
  try {
    req.body = createUserSchema.parse(req.body);
    next();
  } catch (error) {
    if (error instanceof z.ZodError) {
      return res.status(400).json({
        error: 'Validation failed',
        details: error.errors.map(e => ({
          field: e.path.join('.'),
          message: e.message
        }))
      });
    }
    next(error);
  }
};
```

### SQL Injection Prevention

**Always use parameterized queries:**

```typescript
// ❌ VULNERABLE - Never do this
const userId = req.params.id;
const query = `SELECT * FROM users WHERE id = ${userId}`;
await db.query(query);

// ✅ SAFE - Use parameterized queries
const userId = req.params.id;
const query = 'SELECT * FROM users WHERE id = $1';
await db.query(query, [userId]);

// ✅ SAFE - Use ORM
const user = await prisma.user.findUnique({
  where: { id: userId }
});
```

### NoSQL Injection Prevention

```typescript
// ❌ VULNERABLE
const username = req.body.username;
const user = await User.findOne({ username: username });

// ✅ SAFE - Validate and sanitize
const usernameSchema = z.string().regex(/^[a-zA-Z0-9_-]+$/);
const username = usernameSchema.parse(req.body.username);
const user = await User.findOne({ username });
```

### XSS Prevention

```typescript
import sanitizeHtml from 'sanitize-html';

const sanitizeInput = (dirty: string): string => {
  return sanitizeHtml(dirty, {
    allowedTags: [], // Strip all HTML
    allowedAttributes: {}
  });
};

// Usage
const userInput = sanitizeInput(req.body.comment);
```

---

## 📦 Dependency & Container Security

### Dependency Scanning

**package.json scripts:**
```json
{
  "scripts": {
    "audit": "npm audit",
    "audit:fix": "npm audit fix",
    "audit:prod": "npm audit --production",
    "check:outdated": "npm outdated"
  }
}
```

**GitHub Actions CI:**
```yaml
name: Security Scan

on: [push, pull_request]

jobs:
  security:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Run npm audit
        run: npm audit --audit-level=moderate
      
      - name: Run Trivy vulnerability scanner
        uses: aquasecurity/trivy-action@master
        with:
          scan-type: 'fs'
          scan-ref: '.'
          format: 'sarif'
          output: 'trivy-results.sarif'
      
      - name: Upload Trivy results to GitHub Security
        uses: github/codeql-action/upload-sarif@v2
        with:
          sarif_file: 'trivy-results.sarif'
```

### Container Image Security

**Multi-stage Dockerfile with security best practices:**

```dockerfile
# Stage 1: Build
FROM node:18-alpine AS builder

WORKDIR /app

# Copy package files
COPY package*.json ./

# Install dependencies
RUN npm ci --only=production && \
    npm cache clean --force

COPY . .
RUN npm run build

# Stage 2: Production
FROM node:18-alpine

# Create non-root user
RUN addgroup -g 1001 -S nodejs && \
    adduser -S nodejs -u 1001

WORKDIR /app

# Copy only necessary files
COPY --from=builder --chown=nodejs:nodejs /app/dist ./dist
COPY --from=builder --chown=nodejs:nodejs /app/node_modules ./node_modules
COPY --from=builder --chown=nodejs:nodejs /app/package*.json ./

# Switch to non-root user
USER nodejs

# Expose port
EXPOSE 3000

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD node -e "require('http').get('http://localhost:3000/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

CMD ["node", "dist/index.js"]
```

**Scan images:**
```bash
# Trivy
trivy image user-service:v1

# Grype
grype user-service:v1

# Snyk
snyk container test user-service:v1
```

### SBOM Generation

```bash
# Generate Software Bill of Materials with Syft
syft user-service:v1 -o spdx-json > sbom.json

# Store in artifact repository or as GitHub release asset
```

---

## 🚦 Rate Limiting & DDoS Protection

### Express Rate Limit

```typescript
import rateLimit from 'express-rate-limit';
import RedisStore from 'rate-limit-redis';
import Redis from 'ioredis';

const redis = new Redis(process.env.REDIS_URL);

// General API rate limiting
const apiLimiter = rateLimit({
  store: new RedisStore({
    client: redis,
    prefix: 'rl:api:'
  }),
  windowMs: 15 * 60 * 1000, // 15 minutes
  max: 100, // 100 requests per window
  message: 'Too many requests from this IP, please try again later',
  standardHeaders: true,
  legacyHeaders: false,
});

// Strict rate limiting for auth endpoints
const authLimiter = rateLimit({
  store: new RedisStore({
    client: redis,
    prefix: 'rl:auth:'
  }),
  windowMs: 15 * 60 * 1000,
  max: 5, // Only 5 login attempts per 15 minutes
  skipSuccessfulRequests: true,
  message: 'Too many login attempts, please try again later'
});

app.use('/api/', apiLimiter);
app.use('/auth/login', authLimiter);
app.use('/auth/register', authLimiter);
```

### API Gateway Rate Limiting

**Kong/Nginx configuration or use middleware in Node.js gateway.**

### Token Bucket Algorithm

```typescript
class TokenBucket {
  private tokens: number;
  private lastRefill: number;
  
  constructor(
    private capacity: number,
    private refillRate: number // tokens per second
  ) {
    this.tokens = capacity;
    this.lastRefill = Date.now();
  }
  
  tryConsume(tokens: number = 1): boolean {
    this.refill();
    
    if (this.tokens >= tokens) {
      this.tokens -= tokens;
      return true;
    }
    
    return false;
  }
  
  private refill(): void {
    const now = Date.now();
    const timePassed = (now - this.lastRefill) / 1000;
    const tokensToAdd = timePassed * this.refillRate;
    
    this.tokens = Math.min(this.capacity, this.tokens + tokensToAdd);
    this.lastRefill = now;
  }
}
```

---

## 🔐 Data Protection

### Encryption at Rest

**Database-level encryption:**
```typescript
// Using PostgreSQL with pgcrypto
const query = `
  INSERT INTO users (email, ssn_encrypted) 
  VALUES ($1, pgp_sym_encrypt($2, $3))
`;
await db.query(query, [email, ssn, ENCRYPTION_KEY]);
```

**Application-level encryption:**
```typescript
import crypto from 'crypto';

const algorithm = 'aes-256-gcm';

export function encrypt(text: string, key: Buffer): { 
  encrypted: string; 
  iv: string; 
  authTag: string;
} {
  const iv = crypto.randomBytes(16);
  const cipher = crypto.createCipheriv(algorithm, key, iv);
  
  let encrypted = cipher.update(text, 'utf8', 'hex');
  encrypted += cipher.final('hex');
  
  return {
    encrypted,
    iv: iv.toString('hex'),
    authTag: cipher.getAuthTag().toString('hex')
  };
}

export function decrypt(encrypted: string, key: Buffer, iv: string, authTag: string): string {
  const decipher = crypto.createDecipheriv(
    algorithm, 
    key, 
    Buffer.from(iv, 'hex')
  );
  
  decipher.setAuthTag(Buffer.from(authTag, 'hex'));
  
  let decrypted = decipher.update(encrypted, 'hex', 'utf8');
  decrypted += decipher.final('utf8');
  
  return decrypted;
}
```

### PII Handling

**Identify and protect PII:**
- Email, phone, SSN, credit card, address
- Use encryption for storage
- Mask in logs and error messages
- Implement data retention policies
- Support data deletion (GDPR right to erasure)

```typescript
export function maskEmail(email: string): string {
  const [local, domain] = email.split('@');
  const maskedLocal = local.charAt(0) + '***' + local.charAt(local.length - 1);
  return `${maskedLocal}@${domain}`;
}

export function maskCreditCard(card: string): string {
  return '**** **** **** ' + card.slice(-4);
}

// Usage in logs
logger.info({
  action: 'USER_CREATED',
  email: maskEmail(user.email),
  userId: user.id
});
```

### Secure Password Hashing

```typescript
import argon2 from 'argon2';

export async function hashPassword(password: string): Promise<string> {
  return argon2.hash(password, {
    type: argon2.argon2id,
    memoryCost: 65536, // 64 MB
    timeCost: 3,
    parallelism: 4
  });
}

export async function verifyPassword(hash: string, password: string): Promise<boolean> {
  try {
    return await argon2.verify(hash, password);
  } catch (error) {
    return false;
  }
}
```

---

## 🔒 API Security

### API Versioning

```typescript
// URL versioning
app.use('/api/v1', v1Routes);
app.use('/api/v2', v2Routes);

// Header versioning
app.use((req, res, next) => {
  const version = req.headers['api-version'] || 'v1';
  req.apiVersion = version;
  next();
});
```

### Request ID & Correlation

```typescript
import { v4 as uuidv4 } from 'uuid';

app.use((req, res, next) => {
  req.id = req.headers['x-request-id'] || uuidv4();
  res.setHeader('X-Request-ID', req.id);
  next();
});
```

### Error Handling (Security)

```typescript
// ❌ INSECURE - Exposes stack traces
app.use((err, req, res, next) => {
  res.status(500).json({ error: err.message, stack: err.stack });
});

// ✅ SECURE - Generic error messages
app.use((err, req, res, next) => {
  logger.error({
    error: err,
    requestId: req.id,
    userId: req.user?.id
  });
  
  const statusCode = err.statusCode || 500;
  const message = statusCode === 500 
    ? 'Internal server error' 
    : err.message;
  
  res.status(statusCode).json({
    error: message,
    requestId: req.id,
    timestamp: new Date().toISOString()
  });
});
```

---

## 🎯 OWASP Top 10 Mapping

### A01: Broken Access Control

**Mitigation:**
- Implement RBAC (Role-Based Access Control)
- Validate permissions on every request
- Use principle of least privilege
- Deny by default

```typescript
// Check resource ownership
const order = await Order.findById(orderId);
if (order.userId !== req.user.id && !req.user.roles.includes('admin')) {
  throw new ForbiddenError('Cannot access this order');
}
```

### A02: Cryptographic Failures

**Mitigation:**
- Use TLS 1.2+ for all communications
- Encrypt sensitive data at rest
- Use strong algorithms (AES-256, RSA-2048+)
- Proper key management

### A03: Injection

**Mitigation:**
- Parameterized queries (SQL)
- Input validation with schemas
- ORM usage (Prisma, TypeORM)
- Escape user input

### A04: Insecure Design

**Mitigation:**
- Threat modeling during design phase
- Security requirements in user stories
- Review architecture for security flaws
- Implement security patterns

### A05: Security Misconfiguration

**Mitigation:**
- Remove default credentials
- Disable unnecessary features
- Security headers (Helmet.js)
- Regular security updates
- Secure defaults

### A06: Vulnerable Components

**Mitigation:**
- Regular dependency updates
- Automated scanning (npm audit, Snyk, Trivy)
- SBOM generation
- Version pinning

### A07: Authentication Failures

**Mitigation:**
- Multi-factor authentication
- Strong password policies
- Rate limiting on auth endpoints
- Session management
- Token expiration and rotation

### A08: Software and Data Integrity Failures

**Mitigation:**
- Verify package integrity (package-lock.json)
- Code signing
- CI/CD pipeline security
- Verify external dependencies

### A09: Security Logging & Monitoring Failures

**Mitigation:**
- Log all authentication attempts
- Monitor for suspicious patterns
- Centralized logging
- Alerting on security events
- Correlation IDs

```typescript
logger.warn({
  event: 'FAILED_LOGIN_ATTEMPT',
  ip: req.ip,
  username: req.body.username,
  timestamp: new Date().toISOString(),
  requestId: req.id
});
```

### A10: Server-Side Request Forgery (SSRF)

**Mitigation:**
- Validate and sanitize URLs
- Whitelist allowed domains
- Disable redirects
- Use network segmentation

```typescript
const allowedHosts = ['api.trusted.com', 'cdn.trusted.com'];

function validateUrl(url: string): boolean {
  try {
    const parsed = new URL(url);
    return allowedHosts.includes(parsed.hostname);
  } catch {
    return false;
  }
}
```

---

## 📜 Security Policies

### Token Policies

| Token Type | TTL | Storage | Rotation |
|------------|-----|---------|----------|
| Access Token | 15 minutes | Memory/Storage | On expiry |
| Refresh Token | 7 days | httpOnly cookie | On use (optional) |
| API Key | 90 days | Encrypted DB | Manual |
| Service Token | 5 minutes | Memory | Per request |

### Password Policies

- **Minimum length:** 8 characters
- **Complexity:** Uppercase, lowercase, number, special character
- **History:** Cannot reuse last 5 passwords
- **Expiration:** 90 days (configurable)
- **Hashing:** Argon2id or bcrypt (cost factor 12+)

### Key Rotation

| Key Type | Rotation Period | Process |
|----------|----------------|---------|
| JWT Signing Keys | 6 months | Blue-green key rotation |
| Database Encryption Keys | 12 months | Re-encrypt data |
| API Keys | 90 days | Generate new, grace period |
| TLS Certificates | Before expiry | Automated (Let's Encrypt) |

### Data Retention

| Data Type | Retention Period | Deletion Method |
|-----------|------------------|-----------------|
| Logs | 30 days | Automated purge |
| User data | Until account deletion | Hard delete + audit |
| Transaction records | 7 years (compliance) | Archival storage |
| Session data | 24 hours | TTL in Redis |

---

## 🧪 Security Testing

### Static Analysis Security Testing (SAST)

```bash
# ESLint with security rules
npm install --save-dev eslint-plugin-security

# .eslintrc.json
{
  "plugins": ["security"],
  "extends": ["plugin:security/recommended"]
}
```

### Dynamic Application Security Testing (DAST)

```bash
# OWASP ZAP
docker run -t owasp/zap2docker-stable zap-baseline.py \
  -t https://api.example.com \
  -r zap-report.html
```

### Penetration Testing Checklist

- [ ] SQL Injection attempts
- [ ] XSS payload injection
- [ ] Authentication bypass attempts
- [ ] Authorization testing (horizontal/vertical privilege escalation)
- [ ] CSRF token validation
- [ ] Rate limiting effectiveness
- [ ] Session management
- [ ] Sensitive data exposure
- [ ] API endpoint fuzzing
- [ ] Container escape attempts

### Security Test Automation

```typescript
// tests/security/auth.security.test.ts
describe('Authentication Security', () => {
  it('should reject requests without token', async () => {
    const res = await request(app).get('/api/users/me');
    expect(res.status).toBe(401);
  });
  
  it('should reject expired tokens', async () => {
    const expiredToken = generateExpiredToken();
    const res = await request(app)
      .get('/api/users/me')
      .set('Authorization', `Bearer ${expiredToken}`);
    expect(res.status).toBe(403);
  });
  
  it('should prevent SQL injection in login', async () => {
    const res = await request(app)
      .post('/auth/login')
      .send({
        username: "admin' OR '1'='1",
        password: "anything"
      });
    expect(res.status).toBe(401);
  });
  
  it('should rate limit login attempts', async () => {
    const attempts = Array(10).fill(null).map(() =>
      request(app).post('/auth/login').send({
        username: 'test',
        password: 'wrong'
      })
    );
    
    const results = await Promise.all(attempts);
    const tooManyRequests = results.filter(r => r.status === 429);
    expect(tooManyRequests.length).toBeGreaterThan(0);
  });
});
```

---

## 🚨 Incident Response

### Incident Response Plan

#### 1. **Detect**
- Automated alerts (Prometheus/Grafana)
- Log anomaly detection
- User reports
- Third-party disclosure

```typescript
// Alert example
const securityAlert = {
  severity: 'CRITICAL',
  type: 'UNAUTHORIZED_ACCESS_ATTEMPT',
  details: {
    ip: req.ip,
    endpoint: req.path,
    timestamp: new Date().toISOString(),
    userId: req.user?.id
  }
};
await sendAlert(securityAlert);
```

#### 2. **Contain**
- Revoke compromised tokens
- Isolate affected services
- Block malicious IPs
- Disable compromised accounts

```bash
# Emergency: Revoke all tokens for a user
redis-cli DEL user:${userId}:tokens:*

# Block IP in Kubernetes NetworkPolicy
kubectl apply -f network-policy-block.yaml
```

#### 3. **Eradicate**
- Patch vulnerability
- Update dependencies
- Deploy fixed version
- Remove malicious code

```bash
# Emergency patch deployment
npm audit fix
npm test
docker build -t user-service:patch .
kubectl set image deployment/user-service user-service=user-service:patch
```

#### 4. **Recover**
- Restore from clean backups if needed
- Verify system integrity
- Monitor for continued attack
- Communicate with users

#### 5. **Postmortem**
- Blameless incident report
- Root cause analysis
- Preventive measures
- Update runbooks

**Incident Report Template:**
```markdown
## Security Incident Report

**Date:** YYYY-MM-DD
**Severity:** Critical/High/Medium/Low
**Detected by:** Alert system / User report / Security team

### Summary
Brief description of what happened.

### Timeline
- HH:MM - Incident detected
- HH:MM - Containment actions taken
- HH:MM - Issue resolved

### Root Cause
What caused the vulnerability or incident?

### Impact
- Users affected: X
- Data exposed: Yes/No
- Services affected: [list]
- Downtime: X minutes

### Actions Taken
1. Immediate response
2. Long-term fixes
3. Communication plan

### Lessons Learned
What went well, what could be improved.

### Follow-up Actions
- [ ] Update security policies
- [ ] Add monitoring
- [ ] Training for team
- [ ] Documentation updates
```

### Security Contacts

```
Security Team Email: security@example.com
On-Call Rotation: Use PagerDuty/OpsGenie
Bug Bounty: https://bugcrowd.com/your-program
CVE Reporting: security-cve@example.com
```

---

## ⚖️ Compliance Considerations

### GDPR (General Data Protection Regulation)

**Key Requirements:**
- [ ] Data processing consent
- [ ] Right to access (data export)
- [ ] Right to erasure (data deletion)
- [ ] Data breach notification (72 hours)
- [ ] Data Protection Officer (if required)
- [ ] Privacy by design

**Implementation:**
```typescript
// User data export
export async function exportUserData(userId: string) {
  const userData = await User.findById(userId);
  const orders = await Order.find({ userId });
  const profile = await Profile.findOne({ userId });
  
  return {
    personal: userData,
    orders: orders,
    profile: profile,
    exportedAt: new Date().toISOString()
  };
}

// User data deletion
export async function deleteUserData(userId: string) {
  await User.deleteOne({ _id: userId });
  await Order.updateMany({ userId }, { userId: 'DELETED', userEmail: 'deleted@example.com' });
  await Profile.deleteOne({ userId });
  await AuditLog.create({ action: 'USER_DATA_DELETED', userId, timestamp: new Date() });
}
```

### PCI DSS (Payment Card Industry)

If handling credit cards:
- [ ] Never store full PAN (Primary Account Number)
- [ ] Use tokenization (Stripe, PayPal)
- [ ] Log access to cardholder data
- [ ] Regular penetration testing
- [ ] Quarterly vulnerability scans

### HIPAA (Healthcare)

If handling health data:
- [ ] Encrypt PHI (Protected Health Information)
- [ ] Access controls and audit logs
- [ ] Business Associate Agreements
- [ ] Breach notification procedures

### SOC 2

**Type II compliance:**
- [ ] Security policies documented
- [ ] Access controls
- [ ] Incident response plan
- [ ] Regular security training
- [ ] Vendor risk management

---

## ✅ Security Checklist

### Per Service Checklist

#### Authentication & Authorization
- [ ] JWT verification middleware implemented
- [ ] Role-based access control (RBAC) configured
- [ ] Token expiration enforced (15m access, 7d refresh)
- [ ] Service-to-service authentication configured

#### Input Validation
- [ ] All inputs validated with schemas (Zod/Joi)
- [ ] SQL injection prevention (parameterized queries)
- [ ] XSS prevention (sanitization)
- [ ] File upload restrictions (type, size)

#### Secrets Management
- [ ] No secrets in source code
- [ ] Environment variables validated on startup
- [ ] Secrets loaded from K8s Secrets/Vault
- [ ] .env files in .gitignore

#### Dependencies
- [ ] npm audit run and vulnerabilities fixed
- [ ] Automated dependency scanning in CI
- [ ] Regular dependency updates scheduled
- [ ] SBOM generated and stored

#### Container Security
- [ ] Using official base images (node:alpine)
- [ ] Running as non-root user
- [ ] Multi-stage build for small image size
- [ ] Image scanned with Trivy/Grype
- [ ] Health checks configured

#### Transport Security
- [ ] HTTPS/TLS configured (production)
- [ ] Security headers set (Helmet.js)
- [ ] CORS properly configured
- [ ] mTLS for internal services (optional)

#### Rate Limiting
- [ ] General API rate limiting (100/15min)
- [ ] Strict auth endpoint limiting (5/15min)
- [ ] Redis-backed rate limiting for distributed systems

#### Logging & Monitoring
- [ ] Sensitive data excluded from logs (passwords, tokens, PII masked)
- [ ] Security events logged (failed auth, permission denied)
- [ ] Correlation IDs in all logs
- [ ] Alerts configured for security events

#### Data Protection
- [ ] PII encrypted at rest
- [ ] Sensitive data masked in logs
- [ ] Data retention policies implemented
- [ ] Secure password hashing (Argon2/bcrypt)

#### Error Handling
- [ ] Generic error messages (no stack traces in production)
- [ ] Errors logged with context
- [ ] 500 errors don't expose internal details

#### API Security
- [ ] API versioning implemented
- [ ] Request ID tracking
- [ ] Pagination for list endpoints
- [ ] Idempotency for non-GET requests

### Deployment Checklist

- [ ] Kubernetes NetworkPolicies configured
- [ ] Resource limits set (CPU/memory)
- [ ] Liveness and readiness probes configured
- [ ] Service mesh configured (if used)
- [ ] Secrets mounted as volumes (not env vars for sensitive data)
- [ ] Pod Security Policies/Standards enforced

### Pre-Production Checklist

- [ ] Penetration testing completed
- [ ] Security scan passed (SAST/DAST)
- [ ] Dependency vulnerabilities addressed
- [ ] Security review completed
- [ ] Incident response plan documented
- [ ] Monitoring and alerting tested
- [ ] Backup and recovery tested
- [ ] Compliance requirements met

---

## 📚 Additional Resources

### Standards & Frameworks
- [OWASP Top 10](https://owasp.org/www-project-top-ten/)
- [NIST Cybersecurity Framework](https://www.nist.gov/cyberframework)
- [CIS Benchmarks](https://www.cisecurity.org/cis-benchmarks/)

### Tools
- [npm audit](https://docs.npmjs.com/cli/v8/commands/npm-audit) - Dependency vulnerability scanning
- [Snyk](https://snyk.io/) - Security platform
- [Trivy](https://github.com/aquasecurity/trivy) - Container scanning
- [OWASP ZAP](https://www.zaproxy.org/) - Penetration testing
- [SonarQube](https://www.sonarqube.org/) - Code quality and security

### Learning Resources
- [PortSwigger Web Security Academy](https://portswigger.net/web-security)
- [OWASP Cheat Sheet Series](https://cheatsheetseries.owasp.org/)
- [Node.js Security Best Practices](https://nodejs.org/en/docs/guides/security/)

---

## 🔄 Security Review Cycle

**Weekly:**
- Review security logs and alerts
- Check for new vulnerabilities (npm audit)

**Monthly:**
- Update dependencies
- Review access controls
- Security metrics review

**Quarterly:**
- Penetration testing
- Security training for team
- Policy review and updates

**Annually:**
- Full security audit
- Disaster recovery drill
- Compliance assessment

---

**Remember:** Security is not a one-time task but an ongoing process. Stay vigilant, keep learning, and always assume breach.
