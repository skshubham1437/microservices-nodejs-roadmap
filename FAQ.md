# ❓ Frequently Asked Questions

**Last Updated:** November 26, 2025

---

## 📋 Table of Contents

- [General Questions](#-general-questions)
- [Prerequisites & Setup](#-prerequisites--setup)
- [Technical Questions](#-technical-questions)
- [Learning Path](#-learning-path)
- [Tools & Technologies](#-tools--technologies)
- [Templates](#-templates)
- [Troubleshooting](#-troubleshooting)
- [Career & Industry](#-career--industry)

---

## 🌟 General Questions

### What is this roadmap about?

This is a comprehensive 12-week learning program designed to teach you microservices architecture using Node.js. It covers everything from foundational concepts to production deployment, including Docker, Kubernetes, observability, and CI/CD.

### Who is this for?

- **Backend developers** transitioning to microservices
- **Node.js developers** wanting to level up
- **Software engineers** preparing for senior roles
- **Students & self-learners** seeking structured learning

### How much does this cost?

**Completely free!** All tools and technologies used are open-source. The only cost is your time commitment (2-3 hours/day for 12 weeks).

### Do I need a Mac to follow this roadmap?

**No!** The roadmap works on:
- ✅ macOS
- ✅ Windows (WSL2 recommended for Docker)
- ✅ Linux

All tools are cross-platform.

### How long does it take to complete?

**12 weeks** at 2-3 hours per day (10-15 hours/week). Total: **120-180 hours**.

You can go faster or slower based on your schedule and experience level.

### Is this suitable for beginners?

**Intermediate level recommended.** You should have:
- Basic Node.js knowledge
- JavaScript fundamentals
- Git and command line familiarity
- Basic HTTP/REST understanding

See [Prerequisites](./docs/prerequisites.md) for details.

### Can I do this part-time?

**Yes!** The roadmap is flexible. Adjust the pace to fit your schedule. Some learners complete it in 6 weeks (full-time), others take 6 months (part-time).

---

## 🔧 Prerequisites & Setup

### What do I need installed before starting?

**Required:**
- Node.js 18+ ([nodejs.org](https://nodejs.org))
- Docker Desktop ([docker.com](https://docker.com))
- Git ([git-scm.com](https://git-scm.com))
- Code editor (VS Code recommended)
- Terminal/Command line access

**Optional but recommended:**
- Postman or Insomnia (API testing)
- kubectl (Kubernetes CLI)
- Minikube or Kind (local Kubernetes)

### Do I need a powerful computer?

**Minimum specs:**
- 8GB RAM (16GB recommended)
- 20GB free disk space
- Dual-core CPU (Quad-core recommended)
- Internet connection for downloads

Docker and Kubernetes can be resource-intensive. Close unnecessary applications when running multiple services.

### Do I need cloud credits (AWS, Azure, GCP)?

**No, not required!** Everything runs locally using:
- Docker Desktop
- Minikube/Kind for Kubernetes
- Docker Compose for infrastructure

Cloud deployment is **optional** in Week 12.

### Can I use Windows?

**Yes!** Recommendations:
- Use **WSL2** (Windows Subsystem for Linux) for better Docker performance
- Install Docker Desktop for Windows
- Use Windows Terminal or WSL terminal
- Most commands work the same in PowerShell/WSL

### What editor should I use?

**VS Code is recommended** with these extensions:
- ESLint
- Prettier
- Docker
- Kubernetes
- REST Client
- GitLens

But any editor works (WebStorm, Sublime, Vim, etc.)

---

## 💻 Technical Questions

### Can I use TypeScript instead of JavaScript?

**Yes!** While the main examples use JavaScript, we now provide:
- TypeScript template variant (`templates/microservice-ts/`)
- TypeScript examples in documentation
- Type definitions for all patterns

TypeScript is production-ready and recommended for larger projects.

### Can I use NestJS instead of Express?

**Yes!** NestJS is mentioned as an alternative in Week 2. Key differences:
- **Express:** Minimal, flexible, unopinionated
- **NestJS:** Structured, opinionated, TypeScript-first, includes DI

Choose based on your preference. The concepts remain the same.

### What about other languages (Python, Go, Java)?

The **patterns and architecture** concepts apply to any language. However:
- Code examples are Node.js specific
- Tools and libraries differ by language
- You'll need to adapt the implementations

The learning path structure works for any language.

### Do I need to know Kubernetes before starting?

**No!** Kubernetes is covered in Week 7. You'll learn:
- Week 1-6: Microservices concepts and Docker
- Week 7: Kubernetes basics
- Week 8-12: Advanced orchestration

Start from wherever you are.

### Can I skip weeks if I already know some topics?

**Yes!** If you're familiar with certain topics:
- Review the week's checklist
- Complete the self-assessment
- If you pass, move to the next week

However, we recommend at least skimming each week for context.

### What if I get stuck?

**Multiple support options:**
1. Check [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
2. Search [GitHub Discussions](../../discussions)
3. Ask in community Discord
4. Review [NOTES.md](./NOTES.md) for tips
5. Open an issue for bugs

Don't struggle alone—ask for help!

### Are there solutions/answers provided?

**Yes and no:**
- Week exercises: Guidance provided, but you implement
- Templates: Complete working code included
- Capstone: Solution repository available (Week 12)
- Common pitfalls: Documented in NOTES.md

Learning by doing is more valuable than copying solutions.

---

## 📚 Learning Path

### Can I do the weeks in a different order?

**Not recommended.** The curriculum builds progressively:
- Week 1-3: Foundations
- Week 4-6: Core implementation
- Week 7-9: Infrastructure and resilience
- Week 10-12: Production readiness

Skipping ahead may create knowledge gaps.

**Exception:** If you have specific experience, you can fast-track (see Alternative Paths section).

### What if I need more than 12 weeks?

**That's perfectly fine!** Common scenarios:
- Part-time learners: 16-24 weeks
- Beginners: 16-20 weeks
- Experienced developers: 8-10 weeks

Use [PROGRESS.md](./PROGRESS.md) to track your pace.

### Is there a certificate upon completion?

**No official certificate** is provided. However:
- You'll have a complete capstone project
- GitHub repositories showing your work
- Skills applicable to real jobs
- Knowledge for technical interviews

Your portfolio is your certificate.

### What should I do after completing Week 12?

**Next steps:**
1. **Deploy to production** - AWS, GCP, or Azure
2. **Contribute to open source** - Apply your skills
3. **Build your own project** - Create a production app
4. **Teach others** - Blog, mentor, contribute here
5. **Keep learning** - Service mesh, advanced patterns

### Can I use this for a job interview preparation?

**Absolutely!** This roadmap covers:
- System design questions
- Microservices architecture discussions
- Hands-on coding challenges
- DevOps and deployment knowledge

The capstone project is portfolio-worthy.

---

## 🛠️ Tools & Technologies

### Why Node.js and not [other language]?

Node.js was chosen because:
- ✅ JavaScript is widely known
- ✅ Large ecosystem of libraries
- ✅ Good for microservices (lightweight, async)
- ✅ Popular in industry
- ✅ Easy to learn

The **concepts apply to any language**.

### Can I use MongoDB instead of PostgreSQL?

**Yes!** Database choice doesn't affect the architecture. We provide:
- PostgreSQL examples (relational)
- MongoDB variant template (document)
- Database-agnostic patterns

Choose based on your use case.

### Do I need to use all the tools mentioned?

**No!** Tools are suggestions. Alternatives:
- **Message Queue:** Kafka OR RabbitMQ (not both)
- **Monitoring:** Prometheus OR DataDog
- **Tracing:** Jaeger OR Zipkin
- **API Gateway:** Kong OR Express Gateway

Pick tools that fit your needs.

### What about GraphQL instead of REST?

**GraphQL is covered briefly** in Week 11 (Advanced Topics). You can:
- Use REST for most services (simpler)
- Add GraphQL gateway later
- Replace REST with GraphQL (more complex)

REST is recommended for learning fundamentals.

### Why Docker and not Podman/other?

**Docker is the standard**, but alternatives work:
- Podman: Nearly identical commands
- Containerd: Lower-level, used by Kubernetes
- Other: Concepts remain the same

If you use Podman, commands are 99% compatible.

---

## 🎨 Templates

### How do I use the templates?

**Automated setup:**
```bash
cd templates
./setup-service.sh my-service "Service description"
```

**Manual setup:**
```bash
cp -r templates/microservice my-service
cd my-service
npm install
cp .env.example .env
npm run dev
```

See [templates/GETTING_STARTED.md](./templates/GETTING_STARTED.md) for details.

### Are the templates production-ready?

**Yes!** They include:
- ✅ Security (Helmet, rate limiting, CORS)
- ✅ Error handling and logging
- ✅ Health checks and metrics
- ✅ Docker and Kubernetes configs
- ✅ Testing setup
- ✅ CI/CD pipeline templates

See [templates/PRODUCTION_READINESS.md](./templates/PRODUCTION_READINESS.md) for full assessment.

### Can I modify the templates?

**Absolutely encouraged!** Templates are starting points:
- Add your business logic
- Customize middleware
- Add authentication
- Change database
- Modify Docker configs

They're meant to be adapted to your needs.

### What's the difference between JavaScript and TypeScript templates?

| Feature | JavaScript | TypeScript |
|---------|-----------|------------|
| **Type Safety** | No | Yes |
| **IDE Support** | Good | Excellent |
| **Learning Curve** | Lower | Higher |
| **Production Use** | ✅ | ✅ |
| **File Size** | Smaller | Larger (before build) |

Both are production-ready. Choose based on preference.

### Why are authentication/database not included in base template?

**By design!** Because:
- Auth strategies vary (JWT, OAuth2, API keys)
- Database choice varies (PostgreSQL, MongoDB, etc.)
- Keeps template minimal and focused
- Easier to learn step-by-step

Add them when needed in Week 4-5.

---

## 🐛 Troubleshooting

### My service won't start - "Port already in use"

**Solution:**
```bash
# Find process using port
lsof -i :3000

# Kill it
kill -9 <PID>

# Or use different port
PORT=3001 npm run dev
```

### Docker build fails with network error

**Solutions:**
1. Check internet connection
2. Try different DNS:
   ```bash
   # Add to /etc/docker/daemon.json
   {
     "dns": ["8.8.8.8", "8.8.4.4"]
   }
   ```
3. Restart Docker Desktop

### Tests are failing

**Common causes:**
1. **Services running:** Stop dev server before testing
2. **Port conflicts:** Tests may use same port
3. **Dependencies:** Run `npm install` again
4. **Cache:** Delete `node_modules` and reinstall

See [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) for more solutions.

### Kubernetes pod is not starting

**Debug steps:**
```bash
# Check pod status
kubectl get pods

# View pod logs
kubectl logs <pod-name>

# Describe pod (see events)
kubectl describe pod <pod-name>

# Check if image exists
docker images | grep my-service
```

### Where can I get more help?

1. **Documentation:** [TROUBLESHOOTING.md](./TROUBLESHOOTING.md)
2. **Glossary:** [GLOSSARY.md](./GLOSSARY.md)
3. **GitHub Issues:** Report bugs
4. **Discussions:** Ask questions
5. **Community:** Discord/Slack channels

---

## 💼 Career & Industry

### Will this help me get a job?

**Yes!** Microservices skills are in high demand. This roadmap teaches:
- Industry-standard patterns
- Production-ready practices
- Modern tooling (Docker, Kubernetes)
- Real-world problem-solving

Plus you'll have a portfolio project.

### What job titles use these skills?

- Backend Engineer / Senior Backend Engineer
- Microservices Architect
- DevOps Engineer
- Site Reliability Engineer (SRE)
- Full-Stack Engineer (backend-focused)
- Cloud Engineer

### What's the salary range for microservices developers?

**Varies by location and experience:**
- Junior: $60k-$90k
- Mid-level: $90k-$130k
- Senior: $130k-$180k
- Staff/Principal: $180k-$250k+

(US market, 2025 estimates)

### Do companies actually use microservices?

**Yes!** Major adopters include:
- Netflix, Amazon, Uber, Airbnb
- Spotify, LinkedIn, Twitter
- Many startups and enterprises

However, not every company needs microservices. Understand when to use them.

### Should I mention this on my resume?

**Absolutely!** Highlight:
- "Built microservices architecture with Node.js, Docker, Kubernetes"
- "Implemented CI/CD pipelines with GitHub Actions"
- "Developed distributed systems with event-driven architecture"
- Link to your capstone project on GitHub

### What certifications complement this knowledge?

**Optional but valuable:**
- AWS Certified Solutions Architect
- Kubernetes CKA (Certified Kubernetes Administrator)
- Docker Certified Associate
- Azure Solutions Architect

These validate your knowledge to employers.

---

## 🤝 Contributing & Community

### Can I contribute to this roadmap?

**Yes, please do!** We welcome:
- Typo fixes
- Content improvements
- New templates
- Additional examples
- Translations

See [CONTRIBUTING.md](./CONTRIBUTING.md) for guidelines.

### How do I report a bug or issue?

1. Check if already reported in [Issues](../../issues)
2. Search [Discussions](../../discussions)
3. If new, open an issue with:
   - Clear description
   - Steps to reproduce
   - Expected vs actual behavior
   - Environment details

### Can I use this for teaching/training?

**Yes!** This is open-source (MIT license). You can:
- Use in courses or bootcamps
- Share with students
- Create derivative works
- Commercial training (with attribution)

We'd love to hear how you're using it!

### How can I stay updated?

- ⭐ **Star the repo** for updates
- 👀 **Watch** for notifications
- 📰 Follow releases
- 💬 Join community channels

---

## 📖 Still Have Questions?

**Can't find your answer?**

1. Check [GLOSSARY.md](./GLOSSARY.md) for term definitions
2. Review [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) for technical issues
3. Browse [GitHub Discussions](../../discussions)
4. Search existing issues
5. Ask a new question in Discussions

**Found an error in this FAQ?**

Please open an issue or PR to help us improve! 🙏

---

**Last Updated:** November 26, 2025  
**Maintainers:** See [CONTRIBUTING.md](./CONTRIBUTING.md)  
**License:** MIT

