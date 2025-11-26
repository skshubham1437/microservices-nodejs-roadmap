#!/bin/bash

# Microservices Starter Template Setup Script
# Usage: ./setup-service.sh <service-name> <description> [output-dir]

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Check if service name is provided
if [ -z "$1" ]; then
    print_error "Service name is required"
    echo "Usage: ./setup-service.sh <service-name> <description> [output-dir]"
    exit 1
fi

SERVICE_NAME=$1
SERVICE_DESCRIPTION=${2:-"A microservice"}
OUTPUT_DIR=${3:-"../services/$SERVICE_NAME"}
TEMPLATE_DIR="$(dirname "$0")/microservice"

# Validate service name (kebab-case)
if [[ ! $SERVICE_NAME =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]]; then
    print_error "Service name must be in kebab-case (e.g., user-service)"
    exit 1
fi

# Convert service name to different cases
RESOURCE_NAME=$(echo "$SERVICE_NAME" | sed -r 's/(^|-)([a-z])/\U\2/g' | sed 's/-//g')

print_info "Setting up microservice: $SERVICE_NAME"
print_info "Description: $SERVICE_DESCRIPTION"
print_info "Output directory: $OUTPUT_DIR"

# Check if output directory already exists
if [ -d "$OUTPUT_DIR" ]; then
    print_error "Directory $OUTPUT_DIR already exists"
    read -p "Do you want to overwrite it? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        print_info "Setup cancelled"
        exit 1
    fi
    rm -rf "$OUTPUT_DIR"
fi

# Create output directory
mkdir -p "$OUTPUT_DIR"
print_success "Created output directory"

# Copy template files
print_info "Copying template files..."
cp -r "$TEMPLATE_DIR"/* "$OUTPUT_DIR/"
cp "$TEMPLATE_DIR"/.gitignore "$OUTPUT_DIR/"
cp "$TEMPLATE_DIR"/.env.example "$OUTPUT_DIR/"
cp "$TEMPLATE_DIR"/.eslintrc.js "$OUTPUT_DIR/"
print_success "Template files copied"

# Replace placeholders in files
print_info "Replacing placeholders..."

# Function to replace placeholders in a file
replace_in_file() {
    local file=$1
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # macOS
        sed -i '' "s/{{SERVICE_NAME}}/$SERVICE_NAME/g" "$file"
        sed -i '' "s/{{SERVICE_DESCRIPTION}}/$SERVICE_DESCRIPTION/g" "$file"
        sed -i '' "s/{{RESOURCE_NAME}}/$RESOURCE_NAME/g" "$file"
    else
        # Linux
        sed -i "s/{{SERVICE_NAME}}/$SERVICE_NAME/g" "$file"
        sed -i "s/{{SERVICE_DESCRIPTION}}/$SERVICE_DESCRIPTION/g" "$file"
        sed -i "s/{{RESOURCE_NAME}}/$RESOURCE_NAME/g" "$file"
    fi
}

# Find and replace in all files
find "$OUTPUT_DIR" -type f -exec grep -l "{{SERVICE_NAME}}\|{{SERVICE_DESCRIPTION}}\|{{RESOURCE_NAME}}" {} \; | while read -r file; do
    replace_in_file "$file"
done

print_success "Placeholders replaced"

# Create additional directories
mkdir -p "$OUTPUT_DIR/logs"
mkdir -p "$OUTPUT_DIR/src/controllers"
mkdir -p "$OUTPUT_DIR/src/models"
mkdir -p "$OUTPUT_DIR/src/services"

print_success "Created additional directories"

# Initialize git repository
cd "$OUTPUT_DIR"
if [ ! -d ".git" ]; then
    git init
    print_success "Initialized git repository"
fi

# Install dependencies (optional)
read -p "Do you want to install npm dependencies now? (y/N) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    print_info "Installing npm dependencies..."
    npm install
    print_success "Dependencies installed"
fi

# Create initial git commit (optional)
if [ -d ".git" ]; then
    read -p "Do you want to create an initial git commit? (y/N) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        git add .
        git commit -m "Initial commit: $SERVICE_NAME setup from template"
        print_success "Initial commit created"
    fi
fi

# Print success message and next steps
echo ""
print_success "Service setup complete!"
echo ""
echo "Next steps:"
echo "  1. cd $OUTPUT_DIR"
echo "  2. cp .env.example .env"
echo "  3. Edit .env with your configuration"
echo "  4. npm run dev"
echo ""
echo "Optional:"
echo "  - Update README.md with service-specific documentation"
echo "  - Add your business logic in src/services/"
echo "  - Define routes in src/routes/"
echo "  - Add database models in src/models/"
echo ""
print_info "Happy coding! 🚀"
# Microservices Starter Templates

This directory contains production-ready templates for quickly scaffolding microservices in the Node.js ecosystem.

## 📁 Template Structure

```
templates/
├── microservice/           # Complete microservice template
├── api-spec-template.yaml # OpenAPI 3.0 specification template
├── kubernetes-deployment.yaml # K8s deployment manifest
├── github-actions-ci.yaml # CI/CD pipeline template
└── setup-service.sh       # Automated setup script
```

## 🚀 Quick Start

### Option 1: Manual Setup

1. Copy the microservice template:
```bash
cp -r templates/microservice my-new-service
cd my-new-service
```

2. Replace placeholders:
   - `{{SERVICE_NAME}}` - Your service name (e.g., user-service)
   - `{{SERVICE_DESCRIPTION}}` - Brief description
   - `{{RESOURCE_NAME}}` - Primary resource (e.g., User)

3. Install dependencies:
```bash
npm install
```

4. Configure environment:
```bash
cp .env.example .env
# Edit .env with your configuration
```

5. Run the service:
```bash
npm run dev
```

### Option 2: Automated Setup (Recommended)

Use the setup script to create a new service:

```bash
./templates/setup-service.sh my-new-service "My Service Description"
```

This will:
- Copy the template
- Replace all placeholders
- Initialize git repository
- Install dependencies
- Create initial commit

## 📦 What's Included

### Core Service Template
- **Express.js server** with production-ready middleware
- **Health check endpoint** for container orchestration
- **Structured logging** using Winston
- **Error handling middleware** with custom error classes
- **Request validation** using Joi
- **Environment configuration** with dotenv
- **Docker support** with multi-stage builds
- **Docker Compose** for local development
- **Testing setup** with Jest and Supertest

### API Specification Template
- **OpenAPI 3.0** compliant specification
- **CRUD operations** for a resource
- **Pagination support**
- **Error responses** standardized
- **JWT authentication** schema
- **Reusable components** and schemas

### Kubernetes Template
- **Deployment** with 3 replicas
- **Service** for internal communication
- **Horizontal Pod Autoscaler** (HPA)
- **Resource limits** and requests
- **Liveness and readiness probes**
- **Secret management** for sensitive data

### CI/CD Template
- **Automated testing** on push/PR
- **Docker image building** and pushing
- **Kubernetes deployment** on main branch
- **Code coverage** reporting
- **Semantic versioning** support

## 🔧 Customization Guide

### Adding Database Support

#### PostgreSQL
```bash
npm install pg pg-hstore sequelize
```

Update `src/config/database.js` with Sequelize configuration.

#### MongoDB
```bash
npm install mongoose
```

Create `src/config/mongodb.js` for connection setup.

### Adding Authentication

```bash
npm install jsonwebtoken bcrypt
```

Create middleware in `src/middleware/auth.js`:
```javascript
const jwt = require('jsonwebtoken');

const authenticate = (req, res, next) => {
  const token = req.headers.authorization?.split(' ')[1];

  if (!token) {
    return res.status(401).json({ error: 'No token provided' });
  }

  try {
    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    req.user = decoded;
    next();
  } catch (err) {
    res.status(401).json({ error: 'Invalid token' });
  }
};

module.exports = authenticate;
```

### Adding Message Queue Support

#### RabbitMQ
```bash
npm install amqplib
```

#### Kafka
```bash
npm install kafkajs
```

Create `src/utils/messageQueue.js` for queue operations.

### Adding Caching

#### Redis
```bash
npm install redis
```

Create `src/config/redis.js`:
```javascript
const redis = require('redis');
const client = redis.createClient({
  url: process.env.REDIS_URL
});

client.on('error', (err) => console.error('Redis error:', err));

module.exports = client;
```

## 📋 Best Practices

### Project Structure
```
src/
├── config/         # Configuration files (DB, Redis, etc.)
├── controllers/    # Request handlers (thin layer)
├── services/       # Business logic (thick layer)
├── models/         # Data models/schemas
├── routes/         # API route definitions
├── middleware/     # Custom middleware
├── utils/          # Utility functions
└── index.js        # Application entry point
```

### Environment Variables
- Never commit `.env` files
- Use `.env.example` as template
- Document all required variables
- Use different configs for dev/staging/prod

### Error Handling
- Use custom error classes
- Always return consistent error format
- Log errors with context
- Don't expose internal errors in production

### Testing
- Write unit tests for services
- Write integration tests for APIs
- Aim for >80% code coverage
- Mock external dependencies

### Docker
- Use multi-stage builds for smaller images
- Don't run as root user
- Use .dockerignore to exclude files
- Include health checks

### Kubernetes
- Set resource limits and requests
- Use liveness and readiness probes
- Configure HPA for auto-scaling
- Use ConfigMaps for non-sensitive config
- Use Secrets for sensitive data

## 🔍 Template Variables Reference

| Variable | Description | Example |
|----------|-------------|---------|
| `{{SERVICE_NAME}}` | Service name (kebab-case) | `user-service` |
| `{{SERVICE_DESCRIPTION}}` | Brief service description | `Manages user accounts` |
| `{{RESOURCE_NAME}}` | Primary resource (PascalCase) | `User` |
| `{{HTTP_METHOD}}` | HTTP method | `GET`, `POST`, `PUT`, `DELETE` |
| `{{ENDPOINT_PATH}}` | API endpoint path | `/api/users` |
| `{{DOCKER_IMAGE}}` | Docker image name | `myorg/user-service` |
| `{{VERSION}}` | Version tag | `1.0.0`, `latest` |

## 🛠️ Scripts Reference

### Development
```bash
npm run dev          # Start with nodemon (auto-reload)
npm start            # Start production server
npm test             # Run tests once
npm run test:watch   # Run tests in watch mode
npm run lint         # Check code style
npm run lint:fix     # Fix code style issues
```

### Docker
```bash
docker build -t my-service .
docker run -p 3000:3000 my-service
docker-compose up
docker-compose up -d  # Run in background
docker-compose down
```

### Kubernetes
```bash
kubectl apply -f k8s/deployment.yaml
kubectl get pods
kubectl logs <pod-name>
kubectl describe pod <pod-name>
kubectl port-forward <pod-name> 3000:3000
```

## 📚 Additional Resources

- [Express.js Best Practices](https://expressjs.com/en/advanced/best-practice-performance.html)
- [Node.js Docker Best Practices](https://github.com/nodejs/docker-node/blob/main/docs/BestPractices.md)
- [Twelve-Factor App](https://12factor.net/)
- [OpenAPI Specification](https://swagger.io/specification/)
- [Kubernetes Best Practices](https://kubernetes.io/docs/concepts/configuration/overview/)

## 🆘 Troubleshooting

### Port Already in Use
```bash
# Find process using port 3000
lsof -i :3000
# Kill the process
kill -9 <PID>
```

### Docker Issues
```bash
# Remove all stopped containers
docker container prune
# Remove all unused images
docker image prune -a
# Clear all Docker cache
docker system prune -a
```

### Database Connection Issues
- Check if database is running
- Verify connection credentials in `.env`
- Ensure database exists
- Check network connectivity

## 🤝 Contributing

When adding new templates:
1. Follow the existing structure
2. Use placeholder variables
3. Include documentation
4. Add to this README
5. Test the template thoroughly

## 📝 License

MIT

