# 🆘 Troubleshooting Guide

**Quick help for common issues you might encounter during your microservices learning journey.**

**Last Updated:** November 26, 2025

---

## 📋 Table of Contents

- [Setup & Installation](#-setup--installation)
- [Node.js & npm Issues](#-nodejs--npm-issues)
- [Docker Issues](#-docker-issues)
- [Kubernetes Issues](#-kubernetes-issues)
- [Database Connection Issues](#-database-connection-issues)
- [Port & Network Issues](#-port--network-issues)
- [Build & Compilation Errors](#-build--compilation-errors)
- [Testing Issues](#-testing-issues)
- [Template Issues](#-template-issues)
- [Runtime Errors](#-runtime-errors)
- [Performance Issues](#-performance-issues)
- [Quick Diagnostic Commands](#-quick-diagnostic-commands)

---

## 🔧 Setup & Installation

### Node.js version error

**Problem:**
```
error: The engine "node" is incompatible with this module
```

**Solution:**
```bash
# Check your Node.js version
node --version

# Should be 18.x or higher
# If not, install/update Node.js:

# Using nvm (recommended)
nvm install 18
nvm use 18

# Or download from nodejs.org
# https://nodejs.org/
```

### npm install fails with permission errors

**Problem:**
```
Error: EACCES: permission denied
```

**Solution (macOS/Linux):**
```bash
# Don't use sudo! Fix npm permissions instead
mkdir ~/.npm-global
npm config set prefix '~/.npm-global'

# Add to ~/.bashrc or ~/.zshrc:
export PATH=~/.npm-global/bin:$PATH

# Reload shell
source ~/.bashrc  # or ~/.zshrc
```

**Solution (Windows):**
```powershell
# Run PowerShell/CMD as Administrator
# Or use WSL2 (recommended)
```

### Git not found

**Problem:**
```
'git' is not recognized as an internal or external command
```

**Solution:**
```bash
# Install Git:
# macOS: brew install git
# Linux: sudo apt install git
# Windows: Download from git-scm.com

# Verify installation
git --version
```

---

## 📦 Node.js & npm Issues

### Module not found errors

**Problem:**
```
Error: Cannot find module 'express'
```

**Solution:**
```bash
# Install dependencies
npm install

# If still failing, clear and reinstall
rm -rf node_modules package-lock.json
npm install

# Check if package.json exists
ls -la package.json
```

### npm scripts not working

**Problem:**
```
npm ERR! missing script: dev
```

**Solution:**
```bash
# Check available scripts
npm run

# Verify package.json has the script
cat package.json | grep "scripts" -A 5

# Common script names:
npm start      # Production
npm run dev    # Development
npm test       # Testing
```

### Nodemon not restarting

**Problem:** Changes not triggering restart

**Solution:**
```bash
# Install nodemon globally
npm install -g nodemon

# Or use npx
npx nodemon src/index.js

# Check nodemon.json config
cat nodemon.json

# Force restart with rs
# Type 'rs' and press Enter in the terminal
```

### Package version conflicts

**Problem:**
```
npm ERR! peer dep missing
```

**Solution:**
```bash
# Update package.json versions
npm update

# Force install (use with caution)
npm install --legacy-peer-deps

# Or use exact versions
npm install express@4.18.2
```

---

## 🐳 Docker Issues

### Docker daemon not running

**Problem:**
```
Cannot connect to the Docker daemon
```

**Solution:**
```bash
# Start Docker Desktop (GUI application)
# Or start docker service:

# macOS: Open Docker Desktop app
# Linux:
sudo systemctl start docker
sudo systemctl enable docker

# Windows: Start Docker Desktop
```

### Docker build fails with network error

**Problem:**
```
ERROR [internal] load metadata
```

**Solution:**
```bash
# Check internet connection
ping google.com

# Configure Docker DNS
# Edit /etc/docker/daemon.json (create if doesn't exist)
{
  "dns": ["8.8.8.8", "8.8.4.4"]
}

# Restart Docker
sudo systemctl restart docker  # Linux
# Or restart Docker Desktop
```

### Port already allocated

**Problem:**
```
Error: bind: address already in use
```

**Solution:**
```bash
# Find process using the port
lsof -i :3000      # macOS/Linux
netstat -ano | findstr :3000  # Windows

# Kill the process
kill -9 <PID>      # macOS/Linux
taskkill /PID <PID> /F  # Windows

# Or change port in docker-compose.yml
ports:
  - "3001:3000"  # host:container
```

### Docker image not found

**Problem:**
```
Error response from daemon: pull access denied
```

**Solution:**
```bash
# Check image name
docker images | grep my-service

# Build image first
docker build -t my-service:latest .

# Or pull from registry
docker pull node:18-alpine

# Check Dockerfile
cat Dockerfile
```

### Docker out of disk space

**Problem:**
```
no space left on device
```

**Solution:**
```bash
# Clean up Docker
docker system prune -a
docker volume prune

# Remove unused images
docker image prune -a

# Check disk space
df -h

# Remove specific images
docker rmi <image-id>
```

### Container immediately exits

**Problem:** Container starts then stops

**Solution:**
```bash
# Check logs
docker logs <container-name>

# Check with interactive mode
docker run -it my-service sh

# Verify CMD/ENTRYPOINT in Dockerfile
docker inspect <container-name>

# Common causes:
# - Application crashes
# - Missing environment variables
# - Wrong startup command
```

---

## ☸️ Kubernetes Issues

### kubectl command not found

**Problem:**
```
kubectl: command not found
```

**Solution:**
```bash
# Install kubectl
# macOS:
brew install kubectl

# Linux:
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
sudo install -o root -g root -m 0755 kubectl /usr/local/bin/kubectl

# Windows:
# Download from kubernetes.io

# Verify
kubectl version --client
```

### Minikube won't start

**Problem:**
```
X Exiting due to HOST_DEL: Failed to start host
```

**Solution:**
```bash
# Delete and restart
minikube delete
minikube start

# Specify driver explicitly
minikube start --driver=docker
# or
minikube start --driver=virtualbox

# Check status
minikube status

# Increase resources
minikube start --memory=4096 --cpus=2
```

### Pod stuck in Pending state

**Problem:** Pod won't start

**Solution:**
```bash
# Describe pod to see events
kubectl describe pod <pod-name>

# Common causes and solutions:

# 1. Insufficient resources
kubectl top nodes
# Solution: Reduce resource requests or add nodes

# 2. Image pull error
kubectl get events | grep <pod-name>
# Solution: Check image name and registry access

# 3. Volume mount issues
kubectl get pvc
# Solution: Check PersistentVolumeClaim status
```

### Pod keeps restarting (CrashLoopBackOff)

**Problem:**
```
CrashLoopBackOff
```

**Solution:**
```bash
# Check logs
kubectl logs <pod-name>
kubectl logs <pod-name> --previous  # Previous container

# Check events
kubectl describe pod <pod-name>

# Common causes:
# - Application crashes on startup
# - Failed health checks
# - Missing environment variables
# - Database connection failures

# Debug interactively
kubectl exec -it <pod-name> -- sh
```

### Service not accessible

**Problem:** Can't reach service

**Solution:**
```bash
# Check service
kubectl get svc

# Check endpoints
kubectl get endpoints <service-name>

# Port forward for testing
kubectl port-forward svc/<service-name> 8080:80

# Check selector matches pods
kubectl get pods --show-labels
kubectl describe svc <service-name>

# Test from within cluster
kubectl run test --rm -it --image=busybox -- sh
wget -O- http://<service-name>:80
```

### ImagePullBackOff error

**Problem:**
```
ErrImagePull or ImagePullBackOff
```

**Solution:**
```bash
# Check image name
kubectl describe pod <pod-name> | grep Image

# Verify image exists
docker images | grep <image-name>

# For Minikube, use local images:
eval $(minikube docker-env)
docker build -t my-service:latest .

# Set imagePullPolicy
# In deployment.yaml:
imagePullPolicy: IfNotPresent  # or Never for local

# Check image pull secrets
kubectl get secrets
```

---

## 🗄️ Database Connection Issues

### Can't connect to PostgreSQL

**Problem:**
```
Error: connect ECONNREFUSED 127.0.0.1:5432
```

**Solution:**
```bash
# Check if PostgreSQL is running
docker ps | grep postgres

# Start PostgreSQL container
docker-compose up -d postgres

# Check connection details in .env
cat .env | grep DB_

# Test connection
psql -h localhost -U postgres -d mydb

# Common issues:
# - Wrong host (use 'postgres' in Docker network, not localhost)
# - Wrong port
# - Database doesn't exist
# - Wrong credentials
```

### Database migrations fail

**Problem:**
```
Error: relation does not exist
```

**Solution:**
```bash
# Run migrations
npx sequelize-cli db:migrate

# Check migration status
npx sequelize-cli db:migrate:status

# Reset database (WARNING: deletes data)
npx sequelize-cli db:migrate:undo:all
npx sequelize-cli db:migrate

# Create database if doesn't exist
npx sequelize-cli db:create
```

### MongoDB connection timeout

**Problem:**
```
MongoServerSelectionError: connect ETIMEDOUT
```

**Solution:**
```bash
# Check MongoDB is running
docker ps | grep mongo

# Start MongoDB
docker-compose up -d mongodb

# Check connection string
echo $MONGODB_URI

# Test connection
mongosh "mongodb://localhost:27017/mydb"

# Common issues:
# - Wrong host/port
# - MongoDB not ready (wait a few seconds)
# - Network issues
```

### Redis connection refused

**Problem:**
```
Error: Redis connection to localhost:6379 failed
```

**Solution:**
```bash
# Check Redis is running
docker ps | grep redis

# Start Redis
docker-compose up -d redis

# Test connection
redis-cli ping
# Should return: PONG

# Check .env configuration
cat .env | grep REDIS
```

---

## 🌐 Port & Network Issues

### Port already in use

**Problem:**
```
Error: listen EADDRINUSE: address already in use :::3000
```

**Solution:**
```bash
# Find process using port
# macOS/Linux:
lsof -i :3000
# Windows:
netstat -ano | findstr :3000

# Kill process
# macOS/Linux:
kill -9 <PID>
# Windows:
taskkill /PID <PID> /F

# Or use different port
PORT=3001 npm run dev

# Change port in .env
PORT=3001
```

### Cannot reach service from browser

**Problem:** Localhost not responding

**Solution:**
```bash
# Check service is running
curl http://localhost:3000/health

# Check if bound to correct interface
# Should be 0.0.0.0 not 127.0.0.1

# Check firewall
# macOS: System Preferences → Security → Firewall
# Windows: Windows Defender Firewall
# Linux: sudo ufw status

# Test with different address
curl http://127.0.0.1:3000/health
curl http://0.0.0.0:3000/health
```

### CORS errors in browser

**Problem:**
```
Access to fetch has been blocked by CORS policy
```

**Solution:**
```javascript
// Update CORS configuration in src/index.js
app.use(cors({
  origin: ['http://localhost:3000', 'http://localhost:3001'],
  credentials: true,
}));

// Or allow all (development only!)
app.use(cors());

// Check .env
CORS_ORIGIN=http://localhost:3000
```

---

## 🔨 Build & Compilation Errors

### ESLint errors

**Problem:**
```
Error: 'variable' is defined but never used
```

**Solution:**
```bash
# Auto-fix issues
npm run lint:fix

# Disable rule temporarily
/* eslint-disable no-unused-vars */
const unused = 'value';
/* eslint-enable no-unused-vars */

# Update .eslintrc.js
rules: {
  'no-unused-vars': 'warn', // Change to warning
}
```

### TypeScript compilation errors

**Problem:**
```
error TS2304: Cannot find name 'Request'
```

**Solution:**
```bash
# Install type definitions
npm install --save-dev @types/node @types/express

# Check tsconfig.json
{
  "compilerOptions": {
    "types": ["node", "express", "jest"]
  }
}

# Clean and rebuild
rm -rf dist
npm run build
```

### Babel/Webpack errors

**Problem:** Build configuration issues

**Solution:**
```bash
# Clear cache
rm -rf node_modules/.cache

# Reinstall dependencies
rm -rf node_modules package-lock.json
npm install

# Check babel.config.js or webpack.config.js exists
```

---

## 🧪 Testing Issues

### Tests failing

**Problem:**
```
FAIL tests/example.test.js
```

**Solution:**
```bash
# Run tests with verbose output
npm test -- --verbose

# Run specific test
npm test -- tests/example.test.js

# Update snapshots (if using)
npm test -- -u

# Check if service is running (should be stopped)
# Stop dev server before running tests

# Clear Jest cache
npx jest --clearCache
```

### Test timeout errors

**Problem:**
```
Timeout - Async callback was not invoked
```

**Solution:**
```javascript
// Increase timeout in test
jest.setTimeout(10000); // 10 seconds

// Or per test
it('async test', async () => {
  // test code
}, 10000); // timeout in ms

// Check jest.config.js
module.exports = {
  testTimeout: 10000,
};
```

### Mock not working

**Problem:** Mock isn't being used

**Solution:**
```javascript
// Clear mocks between tests
beforeEach(() => {
  jest.clearAllMocks();
});

// Check mock implementation
const mockFn = jest.fn(() => 'mocked value');
expect(mockFn).toHaveBeenCalled();

// Manual mock in __mocks__ folder
// __mocks__/module-name.js
```

---

## 🎨 Template Issues

### Setup script fails

**Problem:**
```bash
./setup-service.sh: permission denied
```

**Solution:**
```bash
# Make script executable
chmod +x templates/setup-service.sh

# Run script
./templates/setup-service.sh my-service "Description"

# If still failing, check shell
bash templates/setup-service.sh my-service "Description"
```

### Placeholders not replaced

**Problem:** Still see {{SERVICE_NAME}}

**Solution:**
```bash
# Check sed version (macOS vs Linux differ)
sed --version

# Manual replacement
find . -type f -exec sed -i 's/{{SERVICE_NAME}}/my-service/g' {} +

# Or use setup script which handles this
```

### Template dependencies fail to install

**Problem:**
```
npm ERR! peer dep missing
```

**Solution:**
```bash
# Use latest Node.js LTS
nvm use 18

# Clear npm cache
npm cache clean --force

# Delete and reinstall
rm -rf node_modules package-lock.json
npm install

# Use legacy peer deps if needed
npm install --legacy-peer-deps
```

---

## ⚠️ Runtime Errors

### Application crashes immediately

**Problem:** Service exits right after starting

**Solution:**
```bash
# Check logs
cat logs/combined.log
cat logs/error.log

# Run with debugging
DEBUG=* npm run dev

# Check for uncaught exceptions
# Add to src/index.js if missing:
process.on('uncaughtException', (err) => {
  console.error('Uncaught Exception:', err);
  process.exit(1);
});
```

### Memory leaks

**Problem:** Application becomes slow over time

**Solution:**
```bash
# Monitor memory
node --inspect src/index.js
# Open chrome://inspect

# Check for:
# - Event listeners not removed
# - Database connections not closed
# - Timers not cleared
# - Large objects in memory

# Use clinic.js for profiling
npx clinic doctor -- node src/index.js
```

### Rate limiting blocking requests

**Problem:**
```
429 Too Many Requests
```

**Solution:**
```javascript
// Adjust rate limit in src/index.js
const limiter = rateLimit({
  windowMs: 15 * 60 * 1000,
  max: 1000, // Increase limit
});

// Or disable in development
if (process.env.NODE_ENV !== 'production') {
  // Don't use rate limiter
}

// Check .env
RATE_LIMIT_MAX_REQUESTS=1000
```

---

## ⚡ Performance Issues

### Slow response times

**Problem:** API responding slowly

**Solution:**
```bash
# Profile with clinic.js
npx clinic flame -- node src/index.js

# Check database queries
# - Add indexes
# - Optimize N+1 queries
# - Use connection pooling

# Enable compression (should be enabled)
# Check src/index.js has:
app.use(compression());

# Add caching (Redis)
npm install redis
```

### High CPU usage

**Problem:** CPU at 100%

**Solution:**
```bash
# Profile CPU
node --prof src/index.js
# Generate load
# Stop and analyze
node --prof-process isolate-*.log > processed.txt

# Common causes:
# - Infinite loops
# - Blocking operations
# - Too many concurrent requests
# - No rate limiting
```

---

## 🔍 Quick Diagnostic Commands

### System Check
```bash
# Node.js version
node --version

# npm version
npm --version

# Docker version
docker --version

# Kubernetes version
kubectl version --client

# Check running services
docker ps

# Check disk space
df -h

# Check memory
free -h  # Linux
top      # macOS/Linux
```

### Service Health Check
```bash
# HTTP health check
curl http://localhost:3000/health

# Check logs
tail -f logs/combined.log

# Check environment
cat .env

# List npm scripts
npm run

# Check dependencies
npm list --depth=0
```

### Docker Diagnostics
```bash
# Container logs
docker logs <container-name> --tail 100

# Container stats
docker stats

# Inspect container
docker inspect <container-name>

# List networks
docker network ls

# List volumes
docker volume ls
```

### Kubernetes Diagnostics
```bash
# Cluster info
kubectl cluster-info

# All resources
kubectl get all

# Pod logs
kubectl logs <pod-name> -f

# Pod shell
kubectl exec -it <pod-name> -- sh

# Events
kubectl get events --sort-by='.lastTimestamp'
```

---

## 🆘 Still Stuck?

If you can't find a solution here:

1. **Check FAQ:** [FAQ.md](./FAQ.md)
2. **Check Glossary:** [GLOSSARY.md](./GLOSSARY.md)
3. **Search Issues:** [GitHub Issues](../../issues)
4. **Ask Question:** [GitHub Discussions](../../discussions)
5. **Community:** Discord/Slack channels

**When asking for help, include:**
- Operating system and version
- Node.js version (`node --version`)
- Error message (full stack trace)
- What you've already tried
- Relevant code snippets

---

**Last Updated:** November 26, 2025  
**Contribute:** Found a solution not listed? Please submit a PR!  
**License:** MIT

