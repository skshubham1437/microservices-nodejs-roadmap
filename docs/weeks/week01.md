# Week 1 – Microservices Foundations

**🎯 Goal:** Understand the microservices mindset and architecture fundamentals

**⏱️ Time:** 10-15 hours (2-3 hours/day)  
**📊 Difficulty:** ⭐⭐ (Beginner-friendly, mostly conceptual)

---

## 📚 Overview

This week focuses on building strong mental models before writing any code. You'll learn:
- The philosophy behind microservices architecture
- When (and when NOT) to use microservices
- Domain-Driven Design (DDD) fundamentals
- Key architectural patterns
- How to decompose a system into services

**Important:** Don't rush to code! This week is about understanding the "why" before the "how".

---

## 📅 Daily Breakdown

### Day 1 – Introduction & Mental Models (2-3 hours)

**Learning Objectives:**
- Understand microservices vs monolith trade-offs
- Recognize when microservices are appropriate
- Learn the key characteristics of microservices

**Activities:**

📖 **Read:** (45 min)
- [Martin Fowler - Microservices](https://martinfowler.com/articles/microservices.html)
- [Microservices Prerequisites](https://martinfowler.com/bliki/MicroservicePrerequisites.html)

🎥 **Watch:** (15 min)
- [Microservices Explained in 7 minutes](https://www.youtube.com/watch?v=CZ3wIuvmHeM)
- [Monolith vs Microservices](https://www.youtube.com/watch?v=GBTdnfD6s5Q) (optional)

✍️ **Task:** (60 min)
Write a 1-2 page comparison document covering:
- Microservices advantages and disadvantages
- Monolith advantages and disadvantages
- When to choose each approach
- 3 examples of systems and which architecture fits best

💡 **Key Insight:** Microservices solve organizational and scaling challenges but introduce complexity. They're not always the right choice!

---

### Day 2 – Key Concepts & Trade-offs (2-3 hours)

**Learning Objectives:**
- Understand distributed systems fundamentals
- Learn CAP theorem and its implications
- Grasp consistency models

**Activities:**

📖 **Read:** (60 min)
- [Monolith to Microservices](https://www.nginx.com/blog/refactoring-a-monolith-into-microservices/)
- [CAP Theorem](https://www.ibm.com/topics/cap-theorem)
- [Eventual Consistency](https://en.wikipedia.org/wiki/Eventual_consistency)

✍️ **Exercise:** (60 min)
Identify 3 systems that should NOT use microservices and explain why:
- Example: A simple blog with <1000 users
- Consider: Team size, complexity, deployment frequency

📝 **Reflection:** (30 min)
Answer these questions in your notes:
- What problems do microservices solve?
- What new problems do they introduce?
- What organizational prerequisites are needed?

⚠️ **Common Pitfall:** Don't start with microservices for greenfield projects. Build a well-structured monolith first, then extract services as needed.

---

### Day 3 – Domain-Driven Design & Bounded Contexts (2-3 hours)

**Learning Objectives:**
- Understand DDD fundamentals
- Learn to identify bounded contexts
- Practice context mapping

**Activities:**

📖 **Read:** (60 min)
- [Bounded Context (Martin Fowler)](https://martinfowler.com/bliki/BoundedContext.html)
- [DDD and Microservices](https://microservices.io/patterns/decomposition/decompose-by-subdomain.html)
- [Strategic Design with DDD](https://vaadin.com/blog/ddd-part-1-strategic-domain-driven-design)

🎯 **Task 1:** Choose a domain (30 min)
Pick one of these or choose your own:
- E-commerce platform
- Library management system
- Healthcare appointment system
- Food delivery platform
- Social media platform

🎯 **Task 2:** Identify bounded contexts (45 min)
For your chosen domain, identify 4-6 bounded contexts:
- What are the core business capabilities?
- What natural boundaries exist?
- Which teams would own which contexts?

Example for e-commerce:
- Product Catalog
- Shopping Cart
- Order Management
- Payment Processing
- Inventory Management
- Customer Management

🎯 **Task 3:** Draw context map (30 min)
Create a visual diagram showing:
- Each bounded context as a box
- Relationships between contexts
- Integration patterns (shared kernel, customer-supplier, etc.)

**Tool Suggestions:**
- Draw.io / diagrams.net (free)
- Lucidchart
- Miro
- Even pen and paper!

---

### Day 4 – Microservices Patterns Survey (2-3 hours)

**Learning Objectives:**
- Learn essential microservices patterns
- Understand when to apply each pattern
- Build pattern vocabulary

**Activities:**

📖 **Read:** (90 min)
Visit [microservices.io patterns](https://microservices.io/patterns/index.html) and study:

**Decomposition Patterns:**
- Decompose by business capability
- Decompose by subdomain
- Strangler Fig pattern

**Communication Patterns:**
- API Gateway
- Service Mesh
- Messaging

**Data Patterns:**
- Database per service
- Saga pattern
- CQRS
- Event Sourcing

**Resilience Patterns:**
- Circuit Breaker
- Retry
- Timeout
- Bulkhead

✍️ **Exercise:** (60 min)
For each of these 4 patterns, write:
1. What problem does it solve?
2. When would you use it?
3. A real-world example scenario

**Patterns to document:**
- API Gateway
- Circuit Breaker
- Saga
- Strangler Fig

Example format:
```
Pattern: API Gateway
Problem: Clients need to call multiple microservices, leading to chattiness
When to use: Always, as the single entry point for external clients
Example: Mobile app calls one API Gateway instead of 10 different services
```

---

### Day 5 – Architecture Draft (3-4 hours)

**Learning Objectives:**
- Apply week's learnings to design an architecture
- Practice service decomposition
- Create architectural documentation

**Activities:**

🎯 **Task 1:** High-level architecture (60 min)
Create a system architecture diagram including:
- External clients (web, mobile, admin)
- API Gateway
- 5-7 microservices (based on your bounded contexts from Day 3)
- Key infrastructure (databases, message brokers)
- External services (payment providers, email, etc.)

🎯 **Task 2:** Service definitions (90 min)
For each service, document:
- **Name:** User Service
- **Responsibility:** Manage user accounts, profiles, and authentication
- **Bounded Context:** User Management
- **Database:** PostgreSQL
- **Key APIs:** 
  - POST /users (register)
  - GET /users/{id} (get profile)
  - PUT /users/{id} (update profile)
- **Events Published:** UserCreated, UserUpdated
- **Events Consumed:** None

🎯 **Task 3:** Communication mapping (30 min)
Draw or list all service-to-service communications:
- Which services call which?
- Synchronous (REST/gRPC) or asynchronous (events)?
- Why did you choose each approach?

🎯 **Task 4:** Business capabilities alignment (30 min)
Map each service to business capabilities:
- What business value does it provide?
- Who are the stakeholders?
- What metrics would indicate success?

---

## ⚠️ Common Pitfalls

**❌ Too Many Services Too Early**
- Start with 5-7 services, not 20+
- Each service should have clear responsibility
- Prefer larger services initially, split later if needed

**❌ Skipping DDD**
- Don't decompose based on technical layers
- Use business domains and bounded contexts
- Talk to domain experts if possible

**❌ Not Documenting Decisions**
- Write down WHY you made choices
- Document trade-offs considered
- Future you will thank present you!

**❌ Ignoring Team Structure**
- Services should align with team boundaries (Conway's Law)
- Consider who will own and maintain each service

---

## 📦 Week 1 Deliverables

Create a folder structure for your work:
```
week-01-foundations/
├── README.md (overview of your work)
├── microservices-vs-monolith.md
├── bounded-context-map.png (or .pdf)
├── architecture-diagram.png (or .pdf)
├── service-definitions.md
└── patterns-reference.md
```

### Required Deliverables:

✅ **Architecture Diagram** (C4 Context + Container levels)
- Shows all major components
- Clearly labeled with purpose
- Communication flows indicated

✅ **Bounded Context Map**
- 4-6 bounded contexts identified
- Relationships shown
- Integration patterns noted

✅ **Comparison Document**
- Microservices vs Monolith analysis
- Trade-offs documented
- Real-world examples included

✅ **Service Definitions**
- 5-7 services defined
- Responsibilities clear
- API endpoints outlined
- Data stores identified

---

## 📚 Additional Resources

**Books:**
- "Domain-Driven Design" by Eric Evans (Chapter 1-3)
- "Building Microservices" by Sam Newman (Chapter 1-2)

**Articles:**
- [Microservice Trade-Offs](https://martinfowler.com/articles/microservice-trade-offs.html)
- [Conway's Law](https://martinfowler.com/bliki/ConwaysLaw.html)
- [Don't Start with Microservices](https://martinfowler.com/articles/dont-start-monolith.html)

**Videos:**
- [GOTO 2014 - Microservices by Martin Fowler](https://www.youtube.com/watch?v=wgdBVIX9ifA)
- [Domain-Driven Design Crash Course](https://www.youtube.com/watch?v=pMuiVlnGqjk)

---

## ✅ Self-Assessment

Before moving to Week 2, you should be able to:

- [ ] Explain the difference between microservices and monoliths
- [ ] List 5 advantages and 5 disadvantages of microservices
- [ ] Identify when NOT to use microservices
- [ ] Define what a bounded context is
- [ ] Decompose a system into 5-7 services based on business capabilities
- [ ] Explain the API Gateway pattern
- [ ] Describe the Circuit Breaker pattern
- [ ] Understand the Saga pattern at a high level
- [ ] Create an architecture diagram with proper notation
- [ ] Document architectural decisions and trade-offs

---

## 🎯 Next Week Preview

**Week 2: API Design & Decomposition**
- OpenAPI/Swagger specifications
- RESTful API design principles
- Building your first service (User Service)
- API versioning strategies

**Preparation:**
- Review HTTP methods and status codes
- Familiarize yourself with JSON Schema
- Install Node.js and Postman if not already done

---

## 💬 Discussion Questions

Reflect on these or discuss in [GitHub Discussions](../../../discussions):

1. What surprised you most about microservices this week?
2. What concerns do you have about adopting microservices?
3. How would you convince a team to NOT use microservices for a small project?
4. What bounded contexts did you identify in your domain?
5. What was the hardest part of creating your architecture?

---

**🎉 Congratulations on completing Week 1!**

You've built a solid foundation in microservices concepts. Next week, we'll start building actual services!

👉 **[Continue to Week 2: API Design & Decomposition](./week02.md)**

---

**Last Updated:** November 2025
