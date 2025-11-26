# 🔒 Security Policy

## 🚨 Reporting a Vulnerability

We take security seriously. If you discover a security vulnerability in this roadmap's documentation or example code, please report it responsibly.

### How to Report

**Preferred Method:** Open a [GitHub Security Advisory](../../security/advisories/new)

**Alternative:** Create a private issue or contact via:
- GitHub Discussions (mark as security-related)
- Email: Open an issue and request a private channel

### What to Include

When reporting a vulnerability, please provide:

- **Description:** Clear explanation of the vulnerability
- **Affected Files/Services:** Which parts of the roadmap are impacted
- **Steps to Reproduce:** Detailed steps to demonstrate the issue
- **Potential Impact:** Security implications and severity assessment
- **Suggested Fix:** If you have recommendations (optional)

### What We Protect

This is an **educational repository** containing:
- Documentation and learning materials
- Sample code and configuration examples
- Best practices and architectural patterns

**Note:** This is not production software. However, we want to ensure our examples follow security best practices since learners may adapt them for real projects.

---

## ⏱️ Response Timeline

We aim to respond within these timeframes:

- **Initial Acknowledgment:** Within 48 hours
- **Initial Assessment:** Within 5 business days
- **Fix or Mitigation:** Within 30 days (severity-dependent)

Severity levels:
- **Critical:** Exposes credentials, enables code execution
- **High:** Promotes insecure patterns that could lead to data breaches
- **Medium:** Security anti-patterns in examples
- **Low:** Minor security improvements

---

## 🛡️ Security Best Practices

This roadmap includes comprehensive security guidance:

📖 **See:** [docs/security.md](./docs/security.md) for:
- Authentication & Authorization patterns
- Secrets management
- Container security
- API security
- OWASP Top 10 considerations
- Security testing strategies

---

## 🔍 Scope

### In Scope

- Security vulnerabilities in example code
- Documented practices that violate security principles
- Exposed credentials or secrets in repository
- Insecure configuration examples
- Misleading security guidance

### Out of Scope

- Third-party dependencies (report to their maintainers)
- Theoretical vulnerabilities without practical impact
- Issues already documented as "bad examples" for learning purposes
- General questions about security (use Discussions instead)

---

## 📝 Disclosure Policy

- We will acknowledge your report and work on a fix
- We will credit you (if desired) in the fix disclosure
- Please allow us reasonable time to address the issue before public disclosure
- We will publish security advisories for significant issues

---

## 🙏 Thank You

We appreciate security researchers and community members who help keep this educational resource safe and accurate for learners!

**Contributors who report valid security issues will be acknowledged in:**
- The fix commit/PR
- CHANGELOG.md
- CONTRIBUTORS.md (if available)

---

**For general questions:** Use [GitHub Discussions](../../discussions)  
**For bugs (non-security):** Open a regular [issue](../../issues)
