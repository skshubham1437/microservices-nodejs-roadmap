# 📋 Prerequisites

> **Goal:** Ensure you have the foundational knowledge and tools needed to succeed in this 12-week roadmap.

---

## 🎯 Required Knowledge

Before starting Week 1, you should be comfortable with:

### ✅ JavaScript/TypeScript Fundamentals

- [ ] Variables, data types, and operators
- [ ] Functions (including arrow functions and callbacks)
- [ ] Arrays and objects
- [ ] Promises, async/await
- [ ] ES6+ features (destructuring, spread operator, template literals)
- [ ] Basic TypeScript syntax (types, interfaces, generics)

**Resources:**
- [MDN JavaScript Guide](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Guide)
- [TypeScript Handbook](https://www.typescriptlang.org/docs/handbook/intro.html)
- [JavaScript.info](https://javascript.info/)

### ✅ Node.js Basics

- [ ] Understanding of Node.js runtime and event loop
- [ ] NPM/Yarn package management
- [ ] Creating and running Node.js applications
- [ ] Basic Express.js or NestJS knowledge (helpful but not required)
- [ ] Environment variables and configuration
- [ ] File system operations

**Resources:**
- [Node.js Official Docs](https://nodejs.org/en/docs/)
- [Node.js Best Practices](https://github.com/goldbergyoni/nodebestpractices)

### ✅ Git & GitHub

- [ ] Basic Git commands (clone, add, commit, push, pull)
- [ ] Branching and merging
- [ ] Creating and managing repositories
- [ ] Pull requests and code reviews
- [ ] Basic understanding of Git workflows

**Resources:**
- [Pro Git Book](https://git-scm.com/book/en/v2)
- [GitHub Skills](https://skills.github.com/)

### ✅ Command Line Proficiency

- [ ] Navigating directories (cd, ls, pwd)
- [ ] File operations (cp, mv, rm, mkdir)
- [ ] Text manipulation (cat, grep, less)
- [ ] Process management (ps, kill)
- [ ] Basic shell scripting
- [ ] Environment variables

**Resources:**
- [Command Line Crash Course](https://developer.mozilla.org/en-US/docs/Learn/Tools_and_testing/Understanding_client-side_tools/Command_line)
- [The Linux Command Line](http://linuxcommand.org/tlcl.php)

### ✅ Database Basics

- [ ] SQL fundamentals (SELECT, INSERT, UPDATE, DELETE)
- [ ] Basic joins and relationships
- [ ] Database design concepts
- [ ] Understanding of NoSQL databases (MongoDB helpful)
- [ ] ACID properties

**Resources:**
- [SQL Tutorial](https://www.sqltutorial.org/)
- [PostgreSQL Tutorial](https://www.postgresqltutorial.com/)

### ✅ HTTP/REST API Concepts

- [ ] HTTP methods (GET, POST, PUT, DELETE, PATCH)
- [ ] HTTP status codes (2xx, 4xx, 5xx)
- [ ] Request/response structure
- [ ] Headers and authentication
- [ ] RESTful API design principles
- [ ] JSON data format

**Resources:**
- [REST API Tutorial](https://restfulapi.net/)
- [MDN HTTP Guide](https://developer.mozilla.org/en-US/docs/Web/HTTP)

---

## 💡 Optional but Helpful

These topics aren't required but will make your learning journey easier:

- **Cloud Platforms:** Basic familiarity with AWS, Azure, or GCP
- **Linux Fundamentals:** Understanding Linux file systems and permissions
- **Docker Awareness:** Basic concepts of containers and images
- **Networking Basics:** TCP/IP, DNS, load balancing concepts
- **CI/CD Concepts:** Basic understanding of automated pipelines
- **Agile/Scrum:** Experience with agile development practices

---

## 🛠️ Required Software

### Core Development Tools

#### 1. Node.js (v18 or higher)

**Installation:**
- **macOS:** `brew install node` or [Download](https://nodejs.org/)
- **Windows:** [Download installer](https://nodejs.org/)
- **Linux:** Use your package manager or [NodeSource](https://github.com/nodesource/distributions)

**Verify installation:**
```bash
node --version  # Should show v18.x.x or higher
npm --version   # Should show 9.x.x or higher
```

#### 2. Docker Desktop

**Why:** Essential for containerizing services and running infrastructure (databases, message brokers)

**Installation:**
- **macOS:** [Download Docker Desktop](https://www.docker.com/products/docker-desktop/)
- **Windows:** [Download Docker Desktop](https://www.docker.com/products/docker-desktop/)
- **Linux:** [Install Docker Engine](https://docs.docker.com/engine/install/)

**Verify installation:**
```bash
docker --version
docker compose version
```

**Post-install:** Ensure Docker Desktop is running and allocate at least 4GB RAM

#### 3. Visual Studio Code

**Why:** Best IDE for Node.js development with extensive extension support

**Installation:** [Download VS Code](https://code.visualstudio.com/)

**Required Extensions:**
- ESLint (code quality)
- Prettier (code formatting)
- Docker (container management)
- REST Client or Thunder Client (API testing)
- GitLens (Git supercharged)

**Recommended Extensions:**
- Kubernetes (YAML support and cluster management)
- YAML (syntax highlighting)
- markdownlint (documentation)
- Error Lens (inline errors)

#### 4. Git

**Installation:**
- **macOS:** `brew install git` or [Download](https://git-scm.com/)
- **Windows:** [Download installer](https://git-scm.com/)
- **Linux:** `sudo apt-get install git` (Debian/Ubuntu)

**Verify installation:**
```bash
git --version  # Should show 2.x.x or higher
```

**Configuration:**
```bash
git config --global user.name "Your Name"
git config --global user.email "your.email@example.com"
```

#### 5. API Testing Tool

Choose one:
- **Postman:** [Download](https://www.postman.com/downloads/)
- **Insomnia:** [Download](https://insomnia.rest/download)
- **HTTPie:** [Install](https://httpie.io/) (CLI tool)

---

## 📚 Optional Tools

These tools will be introduced during the roadmap but can be installed now:

- **kubectl:** Kubernetes command-line tool
- **Minikube or Kind:** Local Kubernetes cluster
- **Helm:** Kubernetes package manager
- **k6:** Load testing tool
- **jq:** JSON processor for command line

---

## ✅ Self-Assessment Checklist

Before starting Week 1, ensure you can:

### Knowledge Check

- [ ] Write a simple Express.js API with multiple routes
- [ ] Use async/await to handle asynchronous operations
- [ ] Create and manage Git branches
- [ ] Write basic SQL queries (SELECT with WHERE and JOIN)
- [ ] Explain the difference between REST and other API styles
- [ ] Understand what a microservice is (high-level concept)

### Environment Check

- [ ] Node.js and npm are installed and working
- [ ] Docker Desktop is installed and running
- [ ] Can run `docker run hello-world` successfully
- [ ] VS Code is installed with recommended extensions
- [ ] Git is configured with your name and email
- [ ] API testing tool is installed and functional

### Practical Check

Try this quick exercise:

1. Create a simple Express API with 2 endpoints
2. Commit the code to a new Git repository
3. Create a Dockerfile for the application
4. Build and run the Docker container
5. Test the API using Postman/Insomnia

If you can do this comfortably, you're ready to start!

---

## 🚨 Not Ready Yet?

**Don't worry!** Spend 1-2 weeks building foundational skills:

### Week 1 Prep: JavaScript/Node.js
- Complete a Node.js crash course
- Build a simple REST API project
- Practice with promises and async/await

### Week 2 Prep: Tools & Environment
- Learn Git fundamentals
- Practice Docker basics
- Set up your development environment
- Complete command line tutorials

### Recommended Courses
- **FreeCodeCamp:** JavaScript Algorithms and Data Structures
- **Node.js Complete Guide** (Udemy/Pluralsight)
- **Docker for Beginners** (YouTube/Docker docs)

---

## 📖 Additional Pre-Reading

Before Week 1, consider reading:

1. **"The Twelve-Factor App"** - [12factor.net](https://12factor.net/)
2. **"What are Microservices?"** - [Martin Fowler](https://martinfowler.com/articles/microservices.html)
3. **"API Design Best Practices"** - [Microsoft REST API Guidelines](https://github.com/microsoft/api-guidelines)

---

## ✨ You're Ready!

Once you've checked off the required items above, you're ready to begin your microservices journey!

👉 **Next Step:** [Start Week 1 - Microservices Foundations](./weeks/week01.md)

---

**Questions about prerequisites?** Open a [discussion](../../discussions) and we'll help you get started!
