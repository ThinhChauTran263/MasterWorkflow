# USAGE GUIDE — AI Agent Principles System (agent-principles)

> A guide to installing, using, and maintaining the `agent-principles` set (25 domains, 8 Hard Locks `HL-1` → `HL-8`). The corresponding Vietnamese version: `HUONG-DAN-SU-DUNG.md`.

**Contents:** 1. What the System Is & Purpose · 2. Folder Structure · 3. How to Install into a New Project · 4. How to Use the Session-Start Form · 5. How the 8 Hard Locks Work · 6. How to Add a New Domain / Child File · 7. How the Independent Verifier Agent Works · 8. How to Update Principles When New Experts / Standards Are Found · 9. Fixed Tags & the Linter / CI Gate for the Deploy Token

---

## 1. What the System Is & Purpose

`agent-principles` is a set of Markdown files that defines how an AI agent (Claude Code, Cursor, Gemini CLI, Codex…) must work in your project. The system has three layers:

- **Master file `AGENTS.md` / `AGENTS.en.md`:** the routing map of the 25 child files (when to open which file) and the full, highest-authority specification of the 8 Hard Locks.
- **25 domain child files (`01-general.md` → `25-red-team-adversarial.md`):** each file is the engineering standard of one domain, based on techniques of the cited experts/organizations, and includes a self-contained short version of the 8 Hard Locks.
- **8 Hard Locks (`HL-1` → `HL-8`):** mandatory checkpoints, repeated in every principle file.

**Purpose:**
1. **Progressive Disclosure:** the agent reads `AGENTS.md` first, **always loads `01-general.md`**, then opens only the child files relevant to the current phase; when switching phases (code → test, Docker, review, verification) it loads the new phase's file.
2. **Eliminating context bloat:** all 25 domains are not stuffed into every session; only the rules currently in effect are kept, saving tokens and reducing the chance that the agent misses an important rule.
3. **Enforcing expert-backed engineering standards:** each rule is tied to techniques of specific experts/organizations and is checked with real runtime evidence, not self-reported claims.

---

## 2. Folder Structure

```text
agent-principles/
├── HUONG-DAN-SU-DUNG.md            ← Vietnamese usage guide
├── USAGE-GUIDE.md                  ← this guide (English)
├── VN/                             ← 28 files (Vietnamese)
│   ├── AGENTS.md                   ← master: routing table of 25 domains + HL-1..HL-8
│   ├── 01-general.md               ← core laws, always loaded
│   ├── 02-backend.md … 20-distributed-architecture.md
│   ├── 21-mobile-native.md
│   ├── 22-game-development.md
│   ├── 23-embedded-systems.md
│   ├── 24-blockchain-smart-contracts.md
│   ├── 25-red-team-adversarial.md  ← highest child file currently
│   ├── roles-catalog.md            ← catalog of 47 engineering roles
│   └── prompt-template.md          ← Session-Start Form (6-part prompt template)
└── EN/                             ← 27 files (English)
    ├── AGENTS.en.md                ← English master
    ├── 01-general.en.md … 25-red-team-adversarial.en.md   ← 25 child files
    └── roles-catalog.en.md         ← catalog of 47 roles (no separate prompt template)
```

| Component | Count |
| :--- | :---: |
| Child files in `VN/` (`01-general.md` → `25-red-team-adversarial.md`) | 25 |
| Child files in `EN/` (`01-general.en.md` → `25-red-team-adversarial.en.md`) | 25 |
| Total files in `VN/` (25 child + `AGENTS.md` + `roles-catalog.md` + `prompt-template.md`) | 28 |
| Total files in `EN/` (25 child + `AGENTS.en.md` + `roles-catalog.en.md`) | 27 |
| Roles in `roles-catalog.md` / `roles-catalog.en.md` | 47 |

> Note: the top of `roles-catalog.md` still says "Bảng Tra Cứu 20 Miền Nguyên Tắc" (lookup table of 20 domains) from an older version; the current number of domains is **25**.

When installed into a project: `AGENTS.md` goes in the **project root**, the child files go in `.agents/rules/` (the path referenced by the routing table), and checksums are stored in `.agents/locks/principles.sha256`.

---

## 3. How to Install into a New Project

Two ways: **Copy** (an independent copy, recommended to commit into the repo) or **Symlink** (a link to the master set, so the project picks up updates automatically). The examples install the **Vietnamese** set; for English, replace `VN` → `EN`, `AGENTS.md` → `AGENTS.en.md`, and use the `.en.md` files.

### 3.1. Copy — Windows PowerShell
```powershell
cd D:\Projects\VibeGraph
$src = "D:\VibeCodeProject\Nguyentatlamviec\agent-principles\VN"
New-Item -ItemType Directory -Force .agents\rules, .agents\locks | Out-Null
Copy-Item "$src\AGENTS.md" .\AGENTS.md
Copy-Item "$src\[0-9][0-9]-*.md" .agents\rules\
Copy-Item "$src\roles-catalog.md", "$src\prompt-template.md" .agents\
(Get-ChildItem .agents\rules\*.md).Count      # expected: 25
```

### 3.2. Copy — Linux / macOS
```bash
cd ~/Projects/VibeGraph
SRC=/path/to/agent-principles/VN
mkdir -p .agents/rules .agents/locks
cp "$SRC/AGENTS.md" ./AGENTS.md
cp "$SRC"/[0-9][0-9]-*.md .agents/rules/
cp "$SRC/roles-catalog.md" "$SRC/prompt-template.md" .agents/
ls .agents/rules/*.md | wc -l                # expected: 25
```

### 3.3. Symlink — Windows PowerShell
Requires **Developer Mode** enabled, or PowerShell run as Administrator.
```powershell
cd D:\Projects\VibeGraph
$src = "D:\VibeCodeProject\Nguyentatlamviec\agent-principles\VN"
New-Item -ItemType Directory -Force .agents\rules, .agents\locks | Out-Null
New-Item -ItemType SymbolicLink -Path .\AGENTS.md -Target "$src\AGENTS.md"
Get-ChildItem "$src\[0-9][0-9]-*.md" | ForEach-Object {
  New-Item -ItemType SymbolicLink -Path ".agents\rules\$($_.Name)" -Target $_.FullName }
New-Item -ItemType SymbolicLink -Path .agents\prompt-template.md -Target "$src\prompt-template.md"
```

### 3.4. Symlink — Linux / macOS
```bash
cd ~/Projects/VibeGraph
SRC="$(realpath /path/to/agent-principles/VN)"
mkdir -p .agents/rules .agents/locks
ln -s "$SRC/AGENTS.md" ./AGENTS.md
for f in "$SRC"/[0-9][0-9]-*.md; do ln -s "$f" ".agents/rules/$(basename "$f")"; done
ln -s "$SRC/prompt-template.md" .agents/prompt-template.md
ls -l AGENTS.md .agents/rules
```

### 3.5. Wiring AI tools to auto-load `AGENTS.md`
Each tool auto-loads its own instruction file at session start. Create the pointer files below so every tool leads the agent to `AGENTS.md`.

**Claude Code — `CLAUDE.md`** (supports imports with the `@path` syntax):
```markdown
@AGENTS.md

Before editing code: run the HL-4 checksum, output [PRE-FLIGHT CHECK], and follow HL-1 → HL-8.
```

**Gemini CLI — `GEMINI.md`:**
```markdown
Read and follow AGENTS.md (routing table of 25 domains + HL-1 → HL-8) before any change.
Child files are in .agents/rules/. Task form: .agents/prompt-template.md.
```
Or make Gemini CLI load `AGENTS.md` directly via `.gemini/settings.json`:
```json
{ "context": { "fileName": ["AGENTS.md", "GEMINI.md"] } }
```

**Cursor — `.cursor/rules/agent-principles.mdc`:**
```markdown
---
description: Load the agent-principles system
alwaysApply: true
---
Always read AGENTS.md in the project root before editing code, always load .agents/rules/01-general.md,
then open only the child files indicated by the routing table. Follow HL-1 → HL-8.
```

**Hard blocking with hooks (recommended):** auto-loaded files are still only instructions. To actually block, configure the tool's hooks (for example Claude Code `PreToolUse` / `Stop` hooks in `.claude/settings.json`) to run `sha256sum -c .agents/locks/principles.sha256` and refuse file edits / session end when the check fails or the `[PRE-FLIGHT CHECK]` log is missing.

Create the first checksum, then commit:
```bash
sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
git add AGENTS.md CLAUDE.md GEMINI.md .cursor .agents
git commit -m "chore: install agent-principles"
```

---

## 4. How to Use the Session-Start Form to Force the Agent to Load the Right Files

The Session-Start Form is `VN/prompt-template.md` — the **6-Part Prompt Template**: (1) Goal, (2) Mandatory workflow Explore → Test-first → Code → Self-review, (3) Pass/Fail criteria, (4) Evidence to submit, (5) Clues, (6) Constraints & Escape Hatch.

**Steps:**
1. Copy `prompt-template.md`.
2. Fill in **Current phase** and **Principle files to load** using the routing table in `AGENTS.md`.
3. Fill in measurable Pass/Fail criteria, file paths, and the real test command.
4. Send the form as the first message of the session.
5. Check the agent's first reply: it must contain the startup confirmation line and a `[PRE-FLIGHT CHECK]` block listing the correct files. If missing → do not accept any code change.

**Filled-in example (VibeGraph — Java Maven backend):**
```text
## 1. Goal
- Expected result: GET /api/graphs/{id} returns 404 (not 500) when the id does not exist.
- Context: VibeGraph — Java Maven backend.
- Current phase: Code
- Principle files to load: AGENTS.md + .agents/rules/01-general.md + .agents/rules/02-backend.md + .agents/rules/13-api-design.md
## 2. Workflow: PRE-FLIGHT CHECK → Explore → Plan → Test-first (Red) → Code (Green) → Self-review → Close
## 3. Pass/Fail criteria
- [ ] Pass: non-existent id → HTTP 404 with a JSON error body containing an error code.
- [ ] Pass: mvn test fully green, not flaky.
- [ ] Fail: the response for a valid id changes (regression).
## 4. Evidence to submit
- [PRE-FLIGHT CHECK], [CHECKSUM] at session start/before commit, mvn test output (fail first → pass after),
  git diff, rule-by-rule [VIOLATION DETECTOR], [INDEPENDENT VERIFIER VERDICT] = APPROVED.
## 5. Clues
- Files: backend/src/main/java/.../GraphController.java, GraphService.java
- Test command: mvn -q test
## 6. Constraints & Escape Hatch
- Invariant: do not change the contract of other endpoints. Hard Locks: any FAIL → HARD STOP.
```

**Mandatory startup reply the agent must output:**
```text
Confirmed: Read AGENTS.md | Current phase: Code | Loaded: 01-general.md + 02-backend.md + 13-api-design.md.

[PRE-FLIGHT CHECK]
Task: GET /api/graphs/{id} returns 404 when the id does not exist
Principle files read:
- AGENTS.md (SHA-256: <hash>)
- .agents/rules/01-general.md (SHA-256: <hash>)
- .agents/rules/02-backend.md (SHA-256: <hash>)
- .agents/rules/13-api-design.md (SHA-256: <hash>)
Applicable rules:
- AGENTS.md §HL-1..HL-8: Hard Locks
- 01-general.md §Core laws #4: Do not treat "it compiles" as evidence
- 02-backend.md §Core laws #2: Separate domain logic from I/O
- 13-api-design.md §Core laws #<n>: <quote the error-code rule>
Result: READY
```
If the result is `BLOCKED`, or the file list or applicable rules are missing → per `HL-1`, the agent **must not** edit code. (When using the English master, the confirmation line is: `Confirmed: Read AGENTS.en.md | Current phase: <phase name> | Loaded: 01-general.en.md + <child file>.`)

---

## 5. How the 8 Hard Locks (HL-1 → HL-8) Work in Practice

**Mandatory lock order:** Checksum at session start (`HL-4`) → PRE-FLIGHT CHECK (`HL-1`) → work; after every diff: VIOLATION DETECTOR (`HL-2`) → if any `FAIL`, HARD STOP (`HL-3`) → re-verify Checksum before commit (`HL-4`) → commit only when every rule is `PASS` → Independent Verifier `APPROVED` (`HL-5`) → only then is `git push` allowed. `HL-6`, `HL-7`, `HL-8` apply throughout.

| Lock | Name | When | What the agent must do | Violation leads to |
| :--- | :--- | :--- | :--- | :--- |
| HL-1 | PRE-FLIGHT CHECK | Before any code change | List files read (with SHA-256) + applicable rules | Must not edit code |
| HL-2 | VIOLATION DETECTOR | After every diff | `PASS`/`FAIL` for **each** rule with evidence | Must not continue |
| HL-3 | HARD STOP | When any rule is `FAIL` | Stop, block commit/push/merge, wait for human override | Commit/push/merge blocked |
| HL-4 | Checksum / Hash | Session start + before commit | Record and match SHA-256 of principle files | `MISMATCH` → HARD STOP |
| HL-5 | Independent Verifier | Before `git push` | Independent agent returns `APPROVED`/`REJECTED` | No `APPROVED` → push forbidden |
| HL-6 | NO FAKE CODE / NO HASH CODE | Every committed line | No placeholder, stub, `TODO`, `...`, `---`, repeated characters | `FAIL` → HARD STOP |
| HL-7 | NO GIVING UP | When blocked | Try alternative approaches, report progress | Quitting = violation |
| HL-8 | REAL EVIDENCE ONLY | Every result report | Attach real test output / logs / screenshots | No evidence = `FAIL` |

### HL-1. PRE-FLIGHT CHECK
See the template in Section 4. The block must contain: "Principle files read", "Applicable rules", "Result: READY | BLOCKED".

### HL-2. VIOLATION DETECTOR
```text
[VIOLATION DETECTOR] diff #1 (2 files changed, 14 insertions(+), 3 deletions(-))
- [PASS] 01-general.md §Core laws #4: mvn -q test → Tests run: 42, Failures: 0
- [PASS] 02-backend.md §Core laws #2: GraphService.java:58 throws GraphNotFoundException, controller maps it to 404
- [PASS] 13-api-design.md §Core laws #<n>: GraphControllerNotFoundTest confirms the JSON error body
- [PASS] Quality gates of 02-backend.md: PASS — mvn -q verify shows no warnings
Total: 4/4 PASS — Conclusion: ALL PASS
```
Merging everything into one "all pass" line is forbidden.

### HL-3. HARD STOP
```text
[HARD STOP]
Violated rule: AGENTS.md §HL-6 NO FAKE CODE / NO HASH CODE
Evidence: GraphService.java:71 // TODO handle missing graph
Status: commit=BLOCKED | push=BLOCKED | merge=BLOCKED
Waiting for explicit human override. The agent must not continue on its own.
```
It may continue only when a human replies in the form `OVERRIDE: <rule> — <approver>`; the agent must not grant itself an override and must record the override in its report.

### HL-4. Checksum / Hash
```bash
mkdir -p .agents/locks && sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256   # session start
sha256sum -c .agents/locks/principles.sha256                                                          # before commit
```
```text
AGENTS.md: OK
.agents/rules/01-general.md: OK
.agents/rules/02-backend.md: OK

[CHECKSUM] before commit
- AGENTS.md: <sha256 at start> | <sha256 before commit> | MATCH
- .agents/rules/02-backend.md: <sha256 at start> | <sha256 before commit> | MATCH
```
Windows has no `sha256sum`: use `Get-FileHash -Algorithm SHA256 AGENTS.md, .agents\rules\*.md` (or Git Bash). The agent must not edit principle files or the hash file to make the hashes match again.

### HL-5. Independent Verifier Agent Contract — see Section 7.

### HL-6. NO FAKE CODE / NO HASH CODE (KHÔNG FAKE CODE / KHÔNG HASH CODE)
Both kinds are forbidden: (1) placeholder text, stub code, `TODO`/`FIXME` markers, ellipsis filler `...`, dummy/sample content; (2) hash-code-style dummy lines like `---` or repeated characters. Every committed line must be real, functional, production-ready code, with no exceptions.
```bash
git diff --cached | grep -nE '^\+.*(TODO|FIXME|\.\.\.|placeholder|stub)'
git diff --cached | grep -nE '^\+\s*-{3,}\s*$'
# No lines printed = no HL-6 violation detected (real tests are still required by HL-8)
```

### HL-7. NO GIVING UP
The agent must not stop midway, stall, or return before the task is done; if blocked, it tries alternative approaches and reports progress:
```text
[PROGRESS] Integration test fails because Docker for testcontainers is missing → tried: (1) H2 in-memory, (2) starting local Docker. Continuing with approach (2).
```
It may halt only after proving a hard blocker outside its control and listing every approach attempted.

### HL-8. REAL EVIDENCE ONLY
- Wrong: `Fixed, all tests pass.`
- Right:
```text
$ mvn -q test
[INFO] Tests run: 42, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```
Valid evidence: real test output, real app execution logs, screenshots, real verification command output. A claim without evidence = `FAIL` → HARD STOP.

---

## 6. How to Add a New Domain / Child File (e.g. file 26-...)

1. **Pick the number and name:** the next number is `26`: `26-<domain-name>.md` (VN) and `26-<domain-name>.en.md` (EN).
2. **Write the VN file using the exact structure of the existing files:**
```markdown
# 26 — <Tên miền>
> **Quan hệ với `<related file>.md`:** <if it overlaps an existing domain, state the boundary>
- **Chuyên gia & Kỹ thuật:** <Expert/organization> (<specific technique>), <...>
- **Luật lõi:**
  1. <verifiable rule>
  2. <...>
- **Quy trình bắt buộc:** <step 1> → <step 2> → <...>
- **Cổng chất lượng:** <measurable pass condition>
- **Anti-pattern:** <common mistakes>

## Cơ chế khóa cứng (Hard Locks)
<copy the short Hard Locks section verbatim from an existing child file, e.g. 25-red-team-adversarial.md,
 then replace the file number/name and the quoted rules with those of file 26>
```
3. **Write the matching EN file** with the same structure: `Experts & Techniques`, `Core laws`, `Mandatory workflow`, `Quality gates`, `Anti-patterns`, `## Hard Locks`. The two versions must be equivalent (parity) and contain all 8 locks; `HL-6` reads `KHÔNG FAKE CODE / KHÔNG HASH CODE` (VN) / `NO FAKE CODE / NO HASH CODE` (EN).
4. **Update both routing tables:** add row `26` to `VN/AGENTS.md` and `EN/AGENTS.en.md`; change "25 Miền" / "25 Domains" to 26.
5. **Sync the master copy** at `D:\VibeCodeProject\Nguyentatlamviec` if you keep a copy there.
6. **Regenerate the checksums** in every project where the system is installed (done by a human or on explicit request):
```bash
sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
sha256sum -c .agents/locks/principles.sha256
```
7. **Check the counts:**
```bash
ls VN/[0-9][0-9]-*.md | wc -l        # expected: 26
ls EN/[0-9][0-9]-*.en.md | wc -l     # expected: 26
grep -L 'HL-8' VN/[0-9]*.md EN/[0-9]*.md   # expected: no file printed
```

---

## 7. How the Independent Verifier Agent (HL-5) Works

The Independent Verifier is a **different** agent or model, running in a **context window isolated** from the coding agent, so the author does not grade its own work. Detailed rules are in `08-agent-verification.md`.

1. The coding agent finishes: every rule `PASS`, checksum `MATCH`, committed but **not pushed**.
2. Start the verifier in a new session/subagent; do **not** pass along the coding agent's conversation history.
3. Hand the verifier exactly the mandatory inputs:
   - `git diff` and `git status`
   - the `[PRE-FLIGHT CHECK]` log
   - the rule-by-rule `[VIOLATION DETECTOR]` log
   - the `[CHECKSUM]` log at session start and before commit
   - the real test/command output
4. The verifier reads the diff itself, re-runs tests if needed, and checks each rule (including `HL-6` and `HL-8`).
5. The verifier returns its verdict in the mandatory format:
```text
[INDEPENDENT VERIFIER VERDICT]
Verifier: <agent/model name> | Separate context: YES | NO
Diff inspected: YES | NO
Rules: ALL PASS | FAIL REMAINS (<list>)
Checksum: MATCH | MISMATCH
Real tests: <command + output summary>
VERDICT: APPROVED | REJECTED
```
6. **Only when `VERDICT: APPROVED`** is `git push` allowed. `REJECTED`, a missing verdict, or a verifier sharing context with the coding agent → HARD STOP; fix and resubmit for verification.

---

## 8. How to Update Principles When New Experts or Standards Are Found

1. **Verify the primary source:** open the official page of the expert/organization (standard document, book, original article); record the URL and the specific contribution. Do not add an expert based only on third-party summaries.
2. **Choose the right domain** among `01`–`25` (or create a new domain per Section 6).
3. **Update the VN version:** add to the `Chuyên gia & Kỹ thuật` line; if needed, add related core laws, quality gates, anti-patterns.
4. **Update the matching EN version** with equivalent content.
5. **Do not edit the Hard Locks section** unless you explicitly request it; if edited, keep `AGENTS.md`, `AGENTS.en.md`, and every child file in sync.
6. **Regenerate the checksums** (`HL-4` forbids the agent from editing the hash file itself, so a human does this or explicitly requests it):
```bash
sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
```
7. **Run a quick regression check** from the `agent-principles/` folder:
```bash
ls VN/*.md | wc -l                                   # expected: 28
ls EN/*.md | wc -l                                   # expected: 27
for p in 'PRE-FLIGHT CHECK' 'VIOLATION DETECTOR' 'HARD STOP' 'SHA-256' 'APPROVED' 'HL-6' 'HL-7' 'HL-8'; do
  printf "%s VN:%s EN:%s\n" "$p" "$(grep -l "$p" VN/[0-9]*.md VN/AGENTS.md | wc -l)" \
                                  "$(grep -l "$p" EN/[0-9]*.md EN/AGENTS.en.md | wc -l)"
done                                                 # expected: every line VN:26 EN:26
grep -l 'NO FAKE CODE / NO HASH CODE' VN/*.md EN/*.md | wc -l   # expected: 52
diff <(ls VN | sed 's/\.md$//' | grep -v prompt-template | sort) \
     <(ls EN | sed 's/\.en\.md$//; s/\.md$//' | sort)   # expected: no differences
```
   (Child files name locks `HL-1` → `HL-5` by name, e.g. "PRE-FLIGHT CHECK", so the loop above searches by name.)
8. **Commit the principle change** with the verified source, then have the Independent Verifier review it like any other change.


---

## 9. Fixed Tags & the Linter / CI Gate for the Deploy Token

Every principle file carries a **fixed tag** on **line 1**, written as an HTML comment (not shown when Markdown is rendered, but readable by the linter and CI). The linter and CI use these tags to verify that the principle set is intact and on the right version before allowing a commit, build, or deploy.

### 9.1. Fixed tag format

| File | Required tag on line 1 |
|---|---|
| `VN/AGENTS.md`, `EN/AGENTS.en.md` (master) | `<!-- @principles-v1 @master-agents @domains-25 -->` |
| Child files `NN-<slug>.md` (VN) and `NN-<slug>.en.md` (EN), `01`–`25` | `<!-- @principles-v1 @skill-NN-<slug> -->` |

Example: `01-general.md` and `01-general.en.md` both carry `<!-- @principles-v1 @skill-01-general -->`; `25-red-team-adversarial.md` and `25-red-team-adversarial.en.md` both carry `<!-- @principles-v1 @skill-25-red-team-adversarial -->`.

What each part means:
- `@principles-v1`: version of the principle set; change it when the tag format or the set changes substantially.
- `@master-agents`: marks the master file that holds the routing table.
- `@domains-25`: current number of domains; when a new domain is added, increase this number in both master files.
- `@skill-NN-<slug>`: domain identifier, which must exactly match the file name (without the `.md` / `.en.md` extension).

In total **52 files** carry a tag: 2 masters + 25 VN child files + 25 EN child files.

### 9.2. The linter `scripts/verify-principle-tags.sh` (local & `pre-commit`)

The bash script checks:
1. `AGENTS.md` (and `AGENTS.en.md` if present) has exactly `<!-- @principles-v1 @master-agents @domains-25 -->` on line 1.
2. Every child file `01`–`25` has exactly `<!-- @principles-v1 @skill-NN-<slug> -->` matching its file name on line 1, and all 25 domains exist.

The script auto-detects two folder layouts: a project folder (with `AGENTS.md` + `.agents/rules/`) or the `agent-principles/` folder (with `VN/` + `EN/`). It exits `0` only when **all** tags match; on any missing or mismatched tag it prints a clear error to `stderr` and exits `1`.

```bash
bash scripts/verify-principle-tags.sh .                      # inside a project folder
bash scripts/verify-principle-tags.sh /path/to/agent-principles   # inside the source set
```

Wire it into Git `pre-commit` to block commits when a tag is missing or wrong:
```bash
cat > .git/hooks/pre-commit <<'HOOK'
#!/usr/bin/env bash
bash scripts/verify-principle-tags.sh . || { echo "Commit blocked: principle tag missing or mismatched."; exit 1; }
HOOK
chmod +x .git/hooks/pre-commit
```

### 9.3. CI `agent-quality-gates.yml` gates builds / deploys

The workflow `.github/workflows/agent-quality-gates.yml` has a **`principle-tag-gate`** job that runs:
- `bash scripts/verify-principle-tags.sh .` (fixed tags),
- `sha256sum -c .agents/locks/principles.sha256` when the lockfile exists (`HL-4`),
- a diff scan for `HL-6` violations (NO FAKE CODE / NO HASH CODE).

The **`deploy`** job declares `needs: [principle-tag-gate, quality-gates]` and re-checks the tags once more before reading `secrets.DEPLOY_TOKEN`. So if any tag is missing or mismatched, `principle-tag-gate` fails, the `deploy` job is skipped, and the deploy token is never used — the build/deploy is rejected. The `deploy` job runs only on `push` to `main`/`master` or on `workflow_dispatch`, not on pull requests.

### 9.4. When adding or editing a domain
1. Add the correctly formatted tag on line 1 of the new file (both VN and EN).
2. If the total number of domains changes, update `@domains-NN` in both master files and `EXPECTED_DOMAINS` in `scripts/verify-principle-tags.sh`.
3. Re-run the linter; regenerate the `HL-4` checksums (see Section 8), then commit.
