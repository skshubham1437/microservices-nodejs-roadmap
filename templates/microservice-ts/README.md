# {{SERVICE_NAME}}

{{SERVICE_DESCRIPTION}}

**Language:** TypeScript  
**Runtime:** Node.js 18+  
**Framework:** Express

## 🚀 Quick Start

### Prerequisites
- Node.js 18+
- TypeScript 5+
- Docker & Docker Compose (optional)
- PostgreSQL (if not using Docker)

### Installation

```bash
# Install dependencies
npm install

# Copy environment variables
cp .env.example .env

# Update .env with your configuration
```

### Running the Service

#### Option 1: Development Mode
```bash
npm run dev
```

#### Option 2: Production Build
```bash
npm run build
npm start
```

#### Option 3: Docker Compose
```bash
docker-compose up
```

The service will be available at `http://localhost:3000`

## 📚 API Documentation

### Health Check
```
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "service": "{{SERVICE_NAME}}",
  "timestamp": "2025-11-26T10:00:00.000Z"
}
```

### API Endpoints

*Add your endpoints here*

## 🧪 Testing

```bash
# Run all tests
npm test

# Run tests in watch mode
npm run test:watch

# Run tests with coverage
npm test -- --coverage

# Type checking
npm run type-check

# Linting
npm run lint
npm run lint:fix
```

## 📁 Project Structure

```
.
├── src/
│   ├── index.ts               # Entry point
│   ├── config/                # Configuration files
│   │   └── database.ts        # Database config
│   ├── controllers/           # Request handlers
│   ├── models/                # Data models/types
│   ├── routes/                # API routes
│   │   └── index.ts
│   ├── services/              # Business logic
│   ├── middleware/            # Express middleware
│   │   ├── errorHandler.ts   # Error handling
│   │   └── validator.ts      # Request validation
│   └── utils/                 # Utility functions
│       └── logger.ts          # Winston logger
├── tests/                     # Test files
│   └── example.test.ts
├── dist/                      # Compiled JavaScript (generated)
├── .env.example              # Environment variables template
├── .eslintrc.js              # ESLint configuration
├── .gitignore                # Git ignore rules
├── Dockerfile                # Docker configuration
├── docker-compose.yml        # Docker Compose configuration
├── jest.config.js            # Jest configuration
├── tsconfig.json             # TypeScript configuration
└── package.json              # Dependencies and scripts
```

## 🔧 Configuration

Key environment variables:

- `PORT`: Server port (default: 3000)
- `NODE_ENV`: Environment (development/production)
- `DB_HOST`: Database host
- `DB_PORT`: Database port
- `DB_NAME`: Database name
- `JWT_SECRET`: JWT secret key

See `.env.example` for all available options.

## 🏗️ Building for Production

```bash
# Build TypeScript to JavaScript
npm run build

# Output will be in dist/ directory
# Run production build
NODE_ENV=production npm start
```

## 🐳 Docker

```bash
# Build Docker image
docker build -t {{SERVICE_NAME}}:latest .

# Run container
docker run -p 3000:3000 --env-file .env {{SERVICE_NAME}}:latest

# Or use Docker Compose
docker-compose up
```

## 🔍 Type Safety

This template uses TypeScript for type safety:

- Full type definitions for Express
- Strict TypeScript compiler settings
- ESLint with TypeScript rules
- Type checking before builds

## 🐛 Debugging

### VS Code

Create `.vscode/launch.json`:
```json
{
  "version": "0.2.0",
  "configurations": [
    {
      "type": "node",
      "request": "launch",
      "name": "Debug TypeScript",
      "runtimeArgs": ["-r", "ts-node/register"],
      "args": ["${workspaceFolder}/src/index.ts"],
      "env": {
        "NODE_ENV": "development"
      }
    }
  ]
}
```

### Command Line
```bash
# Enable debug logs
DEBUG=* npm run dev

# Node inspector
node --inspect -r ts-node/register src/index.ts
```

## 📝 License

MIT
module.exports = {
  parser: '@typescript-eslint/parser',
  parserOptions: {
    project: 'tsconfig.json',
    sourceType: 'module',
    ecmaVersion: 2020,
  },
  plugins: ['@typescript-eslint/eslint-plugin'],
  extends: [
    'eslint:recommended',
    'plugin:@typescript-eslint/recommended',
  ],
  root: true,
  env: {
    node: true,
    jest: true,
  },
  ignorePatterns: ['.eslintrc.js', 'dist', 'node_modules'],
  rules: {
    '@typescript-eslint/interface-name-prefix': 'off',
    '@typescript-eslint/explicit-function-return-type': 'off',
    '@typescript-eslint/explicit-module-boundary-types': 'off',
    '@typescript-eslint/no-explicit-any': 'warn',
    '@typescript-eslint/no-unused-vars': ['warn', { argsIgnorePattern: '^_' }],
    'no-console': ['warn', { allow: ['warn', 'error'] }],
  },
};

