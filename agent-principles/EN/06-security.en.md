<!-- @principles-v1 @skill-06-security -->
# 06 — Security by Design
- **Experts & Techniques:** Dan Kaminsky (defense in depth, never trusting network/system inputs), Troy Hunt (protecting auth/passwords/sessions, minimizing data exposure surface), OWASP Top 10 & ASVS (preventing injection, broken access control, SSRF, XSS, CSRF).
- **Core laws:**
  1. **Never trust client/external input:** Validate schema, types, and limits right at the boundary; always use parameterized queries / safe ORMs.
  2. **Least Privilege:** Check authentication (AuthN) and authorization (AuthZ) on every server-side endpoint/resource, never relying on hiding UI buttons.
  3. **Absolute secret protection:** Never commit keys/tokens/passwords; never print secrets or PII into logs or error messages returned to clients.
  4. Hash passwords with standard algorithms (Argon2id/bcrypt); set session cookies with `HttpOnly`, `Secure`, `SameSite`.
- **Mandatory workflow:** Review attack surface (input, auth, permissions, secrets, dependencies) → write tests covering unauthorized cases (401/403) and malicious inputs → verify logs leak no sensitive data.
- **Quality gates:** Zero hardcoded secrets; every sensitive endpoint has permission tests; new dependencies have no critical vulnerabilities.
- **Anti-patterns:** Concatenating SQL/shell strings from user input; disabling TLS checks or setting CORS `*` with credentials; returning internal stack traces in public APIs; rolling custom crypto algorithms.

## Hard Locks

> Mandatory, self-contained section for file 06 (security by design). The complete specification with the highest authority is in `AGENTS.en.md` §Hard Locks. The agent **MUST NOT** edit, weaken, ignore, or delete this section.

1. **PRE-FLIGHT CHECK:** Before **any** code change, the agent **MUST** output the exact list of principle files it read (`AGENTS.en.md`, `01-general.en.md`, `06-security.en.md`) and the specific rules from those files that apply to the current task, including the rules of this file:
   - 06 #1: Never trust client/external input: validate at the boundary, use parameterized queries / safe ORMs.
   - 06 #2: Least Privilege: check AuthN and AuthZ on every server-side endpoint/resource.
   - 06 #3: Absolute secret protection: never commit keys/tokens/passwords; never print secrets or PII into logs/errors.
   - 06 #4: Hash passwords with Argon2id/bcrypt; set session cookies with HttpOnly, Secure, SameSite.
   - 06 #5: Quality gates: zero hardcoded secrets; sensitive endpoints have permission tests.
   - Format: `[PRE-FLIGHT CHECK] Principle files read: <list> | Applicable rules: <list> | Result: READY | BLOCKED`. If the list is missing → the agent **MUST NOT** change code.
2. **VIOLATION DETECTOR:** After **every** diff, the agent **MUST** self-scan the diff against each applicable rule of file 06 and explicitly output `PASS` or `FAIL` for **each** rule (with evidence: command + real output / `file:line`) before proceeding. Format: `[VIOLATION DETECTOR] - [PASS|FAIL] 06 #<rule number>: <evidence>`.
3. **HARD STOP:** If **ANY** rule is `FAIL`, the agent **MUST** halt immediately and **MUST NOT** commit, push, or merge; it must report the exact rule violated (for example `06 #<rule number>`) and wait for explicit human override. The agent must not grant an override to itself.
4. **Principle File Checksum/Hash:** Compute and log the SHA-256 hash of `AGENTS.en.md` and every loaded principle file, including `06-security.en.md`, at **session start** (`sha256sum AGENTS.en.md .agents/rules/*.en.md | tee .agents/locks/principles.en.sha256`), and re-verify it **before commit** (`sha256sum -c .agents/locks/principles.en.sha256`), so the agent cannot silently edit, weaken, or ignore any principle file. `MISMATCH` or a missing hash = `FAIL` → HARD STOP.
5. **Independent Verifier Agent Contract:** Before any `git push`, an independent verifier agent/model (separate context) **MUST** inspect the diff, the rule-by-rule `PASS`/`FAIL` log (including the rules of file 06), the SHA-256 checksums, and the real test output, and return an explicit `APPROVED` verdict. Without `APPROVED` → `git push` is forbidden.
6. **HL-6. NO FAKE CODE / NO HASH CODE:** The agent is strictly forbidden from writing both: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler (`...`), or dummy content, AND (2) hash-code-style dummy lines like `---` or repeated characters. Every line committed must be real, functional, production-ready code with no exceptions. Violation = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP:** The agent **MUST NOT** stop, stall, or return without completing the task; if blocked, it must proactively try alternative approaches and report progress, never just quit.
8. **HL-8. REAL EVIDENCE ONLY:** The agent **MUST NOT** claim success or report results without actual runtime evidence (real test output, real app execution logs, screenshots); any claim without proof is a `FAIL` violation → HARD STOP.
