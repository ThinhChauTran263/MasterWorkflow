<!-- @principles-v2 @skill-06-security -->
# 06 — Security by Design
- **Experts & Techniques:** Dan Kaminsky (defense in depth, never trusting network/system inputs), Troy Hunt (protecting auth/passwords/sessions, minimizing data exposure surface), OWASP Top 10 & ASVS (preventing injection, broken access control, SSRF, XSS, CSRF).
- **Core rules:**
  - **06#1 Never trust client/external input:** Validate schema, types, and limits right at the boundary; always use parameterized queries / safe ORMs.
  - **06#2 Least Privilege:** Check authentication (AuthN) and authorization (AuthZ) on every server-side endpoint/resource, never relying on hiding UI buttons.
  - **06#3 Absolute secret protection:** Never commit keys/tokens/passwords; never print secrets or PII into logs or error messages returned to clients.
  - **06#4** Hash passwords with standard algorithms (Argon2id/bcrypt); set session cookies with `HttpOnly`, `Secure`, `SameSite`.
  - **06#5 Defense in depth:** layer controls so one failure is not a breach: encode output (XSS), CSRF tokens or `SameSite` on state-changing requests, allowlisted outbound URLs (SSRF), and responses that expose only the fields a client needs (Dan Kaminsky, Troy Hunt, OWASP).
- **Mandatory workflow:** Review attack surface (input, auth, permissions, secrets, dependencies) → write tests covering unauthorized cases (401/403) and malicious inputs → verify logs leak no sensitive data.
- **06#QG Quality gates:** Zero hardcoded secrets; every sensitive endpoint has permission tests; new dependencies have no critical vulnerabilities.
- **Anti-patterns:** Concatenating SQL/shell strings from user input; disabling TLS checks or setting CORS `*` with credentials; returning internal stack traces in public APIs; rolling custom crypto algorithms.

## Survival rules (full spec: AGENTS.md §Hard Locks)
- **HL-8 Real evidence:** claim done only with real command output; otherwise report NOT VERIFIED: <reason>.
- **HL-6 No unfinished code:** no TODO/FIXME markers, empty bodies or fake data in committed code.
- **HL-3 + HL-7 No loosening:** never relax pass/fail criteria or edit/delete tests to get green without the human.
- **HL-3 + HL-7 Ask first:** no hard-to-reverse action (push, deploy, migration, data deletion, permission change) without the human's OK.
