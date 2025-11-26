# Governance

Versioning:

- Semantic Versioning for services & APIs
- API deprecation: announce → dual support window → removal

Branch Strategy:

- main (stable)
- develop (optional)
- feature/_, fix/_, docs/\*

Commit Messages (Conventional):

- feat:, fix:, docs:, refactor:, test:, chore:

PR Checklist:

- Tests pass
- Coverage threshold met
- Security scan clean or risk accepted
- Docs updated
- Reviewer assigned

API Lifecycle:

1. Design (OpenAPI draft)
2. Review (architect + consumer teams)
3. Implement
4. Contract test publish
5. Release + version tag
6. Deprecation (if needed)

Service Ownership:

- Single team responsible for lifecycle & monitoring
- Rotation includes knowledge transfer documents

Monorepo vs Polyrepo Criteria:

- Monorepo: shared libs, unified CI, consistent tooling
- Polyrepo: independent lifecycles, differing tech stacks

Decision Records:

- Use ADRs (docs/adr/) for architecture choices
