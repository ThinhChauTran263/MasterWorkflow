# USAGE GUIDE — agent-principles kit (01 core + 24 roles)

> How to install, use and maintain the principles kit. Vietnamese version: `HUONG-DAN-SU-DUNG-agent-principles.md`. The `agent-workflow/` CI gate suite has its own guide: `HUONG-DAN-SU-DUNG.md`.

**Contents:** 1. What it is · 2. Folder structure · 3. Install and update · 4. Wiring each AI tool · 5. Session declaration and task tiers · 6. Hard Locks in practice · 7. Adding a role file · 8. Independent verifier (tier L) · 9. Updating when experts or standards change · 10. Tags, verify-principle-tags.sh and CI

## 1. What it is

The kit is a set of Markdown rules that tells any AI coding agent (Kiro, Claude Code, Cursor, Gemini CLI, Copilot, Aider, Codex and others that read Markdown) how to work in a project. It is built from what recognized experts and official guides recommend for each field; the sources are named in every file and listed in `AUTHORS.md`.

- **Source of truth:** `agent-principles/EN/` (canonical English) and `agent-principles/VN/` (Vietnamese, translated from English). Edit only these files.
- **Installed copy:** a project gets one language: `AGENTS.md` at its root plus `.agents/`. The root of this repository is the English install; it is generated, never hand-edited.
- **Three layers:** `AGENTS.md` (precedence, session declaration, tiers, routing table, the single full Hard Locks spec), `01-general.md` (core rules, always loaded) and 24 role files (`02`..`25`), each holding one field's expert rules plus 4 survival lines.
- **Why roles:** the agent loads AGENTS.md + 01 + at most 3 role files per phase instead of one huge file, so the rules in force stay short and are not forgotten.

## 2. Folder structure

```text
agent-principles/
├── EN/                      28 files, canonical
│   ├── AGENTS.master.md     installed as AGENTS.md
│   ├── 01-general.md        core rules, always loaded
│   ├── 02-backend.md … 25-red-team-adversarial.md   24 role files
│   ├── prompt-template.md   task prompt template (task frame of 01#1) + 47 role examples
│   └── roles-catalog.md     47 engineering roles mapped to the 25 files
└── VN/                      same 28 file names, translated
scripts/
├── install-principles.sh / .ps1   install, update, check (bash and PowerShell 7)
├── verify-principle-tags.sh       structure gate (tags, IDs, survival blocks, EN/VN parity)
├── check-kit.sh                   every kit check in one command (also the Claude Code Stop hook)
├── test-kit.sh                    self-tests of the installer and the verifier
└── principles-report.py           inventory, load sizes, adapter check
```

Installed copy in a project (copy map):

| Source (`agent-principles/<LANG>/`) | Installed as |
|---|---|
| `AGENTS.master.md` | `AGENTS.md` |
| `01-general.md` … `25-red-team-adversarial.md` (25 files) | `.agents/rules/` |
| `prompt-template.md`, `roles-catalog.md` | `.agents/` |

Tool adapters (optional, `--with-adapters`): `CLAUDE.md`, `GEMINI.md`, `.aider.conf.yml`, `.github/copilot-instructions.md`, `.cursor/rules/` (`core.mdc` + 24 role `.mdc`), `.kiro/steering/` (25 files).

## 3. Install and update

Clone the kit once (for example `D:\Tools\MasterWorkflow` or `~/tools/MasterWorkflow`), then run the installer from the project you want to equip. Pick one language per project: `EN` (default) or `VN`.

PowerShell 7 (Windows, macOS, Linux):
```powershell
cd D:\Projects\MyApp
pwsh -NoProfile -File D:\Tools\MasterWorkflow\scripts\install-principles.ps1 -Lang EN -Target . -WithAdapters
pwsh -NoProfile -File D:\Tools\MasterWorkflow\scripts\install-principles.ps1 -Lang EN -Target . -Check
```

bash (Linux, macOS, Git Bash on Windows):
```bash
cd ~/projects/my-app
bash ~/tools/MasterWorkflow/scripts/install-principles.sh --lang EN --target . --with-adapters
bash ~/tools/MasterWorkflow/scripts/install-principles.sh --lang EN --target . --check
```

| Option (bash / pwsh) | Effect |
|---|---|
| `--lang EN\|VN` / `-Lang` | language to install (default EN) |
| `--target DIR` / `-Target` | project root (default `.`) |
| `--check` / `-Check` | writes nothing; prints `CHECK: drift <path>` per differing or stale file, then `CHECK: OK (<n> files, lang=<LANG>)` or `CHECK: DRIFT (<n>)` |
| `--with-adapters` / `-WithAdapters` | also copy the tool adapters; an existing adapter file is kept (`INSTALL: kept existing <path>`) |
| `--force` / `-Force` | overwrite an `AGENTS.md` that is not a kit file, and existing adapters |

Exit codes: `0` ok, `1` drift (check mode), `2` usage error or blocked.

- **Safety:** if the project already has an `AGENTS.md` whose line 1 is not a kit tag (`<!-- @principles-v… @master-agents …`), the installer prints `INSTALL: BLOCKED - … is not a kit file (use --force)` and writes nothing. Move your own notes elsewhere or rerun with `--force`. Old v1 installs had no tag on line 1, so the first upgrade over them also needs `--force`.
- **Update:** pull the kit, run the same install command again, then `--check`. The installer overwrites the installed rule files, removes stale kit files (tagged rule files no longer in the source, old English-suffixed copies, rule-folder catalogs and checksum lock files from v1) and prints `INSTALL: removed <path>` for each.
- **Switch language:** run the installer with the other `--lang`; the 25 file names are the same, so no file is left behind.
- Commit the installed files (`AGENTS.md`, `.agents/rules/`, `.agents/*.md`, adapters) so HL-4 can compare them with the committed state.

## 4. Wiring each AI tool

Adapters hold no rules. Each one only points at `AGENTS.md` and `.agents/rules/`, so every tool reads the same text. `python scripts/principles-report.py check-adapters` (part of `check-kit.sh`) checks that every adapter points at the right file and that Kiro and Cursor patterns equal the routing table.

| Tool | File | How it loads the kit |
|---|---|---|
| Kiro | `.kiro/steering/01-general.md` | `inclusion: always` + `#[[file:.agents/rules/01-general.md]]`; Kiro also reads the root `AGENTS.md` itself |
| Kiro | `.kiro/steering/NN-slug.md` | roles with file patterns: `inclusion: fileMatch` + `fileMatchPattern: [...]`; phase-only roles (07, 08, 15, 16, 19, 20, 25): `inclusion: auto` + `name` + `description` |
| Cursor | `.cursor/rules/core.mdc` | `alwaysApply: true`, mentions `@.agents/rules/01-general.md` and AGENTS.md |
| Cursor | `.cursor/rules/NN-slug.mdc` | `globs:` = the routing patterns (comma-separated); phase-only roles use `description` only, so the agent pulls them in when relevant |
| Claude Code | `CLAUDE.md` | imports `@AGENTS.md` and `@.agents/rules/01-general.md` |
| Gemini CLI | `GEMINI.md` | same two `@` imports |
| GitHub Copilot | `.github/copilot-instructions.md` | 4 lines: follow AGENTS.md, load 01 and the routed roles, task frame, final report |
| Aider | `.aider.conf.yml` | `read:` list with `AGENTS.md` and `.agents/rules/01-general.md` |
| Codex and other AGENTS.md readers | none | read `AGENTS.md` at the root by convention |

- A Cursor `@file` mention tells the agent where to read; Cursor does not inline the file, so the agent opens it with its tools ([Cursor rules docs](https://cursor.com/docs/context/rules); on 2026-12-18 that URL redirected to https://docs.grok.com/build/agents-window/rules, where the `.mdc` format, `globs` and `@file` behaviour were read).
- Kiro steering format: [kiro.dev/docs/steering](https://kiro.dev/docs/steering/).
- **Claude Code Stop hook:** this repository's `.claude/settings.json` runs `bash scripts/check-kit.sh --claude-stop-hook`. When a check fails it writes the failures to stderr and exits 2, which keeps Claude working and shows it the reason; when the hook input has `"stop_hook_active": true` it exits 0 so Claude is never blocked in a loop ([Claude Code hooks](https://code.claude.com/docs/en/hooks)). The hook is not copied into projects, because `check-kit.sh` checks the kit itself; in a project, point a Stop hook at your own test command with the same `stop_hook_active` guard.

## 5. Session declaration and task tiers

Before editing files the agent outputs one line (AGENTS.md §2, HL-1) and updates it when the phase or roles change:
```text
[SESSION] Task: <one line> | Tier: S|M|L | Phase: <Explore|Plan|Code|Test|Review|Verify|Release> | Loaded: AGENTS.md, 01, <NN[, NN]> | Key rules: <NN#k, ...> | Verify: <command> | READY|BLOCKED
```

| Tier | When | Required |
|---|---|---|
| S | at most 2 files; no auth, secrets, payments, migrations or data deletion; easy to reverse | session line, one real verification command, short final report |
| M | several files, or a public behaviour change | S + task frame (01#1), HL-4 at start and before commit, red→green tests, HL-2 once per commit, final report |
| L | high blast radius (07#3) or a push to a shared branch | M + HL-5 verifier `APPROVED` before push or merge |

Not sure: pick the higher tier. One example per tier:
```text
[SESSION] Task: fix typo in README install command | Tier: S | Phase: Code | Loaded: AGENTS.md, 01, 14 | Key rules: 14#1, 14#QG | Verify: run the fixed command | READY
[SESSION] Task: GET /api/graphs/{id} returns 404 for unknown id | Tier: M | Phase: Code | Loaded: AGENTS.md, 01, 02, 13 | Key rules: 01#4, 02#2, 13#QG | Verify: mvn -q test | READY
[SESSION] Task: add OAuth login and push to main | Tier: L | Phase: Code | Loaded: AGENTS.md, 01, 02, 06 | Key rules: 06#1, 06#QG, 02#QG | Verify: npm test && npm run e2e | READY
```

Tier M/L tasks also carry the task frame of 01#1 (Goal, Pass/fail criteria, Evidence to deliver, Constraints with context and clues). `.agents/prompt-template.md` is a ready-to-fill version with 47 role examples; `SPEC.md` uses the same headings. Every task ends with the final report of 01: Done, Evidence (command + real output), Not done and risks, Decisions needed.

Routing: always AGENTS.md + 01; add role files by edited file patterns or by phase (AGENTS.md §4 table), at most 3 per phase, and load the new phase's roles when moving from code to test, review or verify. Common combinations are listed under the table (for example new endpoint 02+13+06, UI 09+10+11). In multi-agent runs the orchestrator names one role per agent.

## 6. Hard Locks in practice

The full spec exists once, in `AGENTS.md` §5. Role files only carry 4 survival lines that point back to it. Precedence: a direct user instruction in chat wins over everything; the kit wins over global or user-level tool rules.

- **HL-1 Session declaration:** the §2 line before any code change; no line → no edit.
- **HL-2 Rule check:** tiers M/L, once per commit unit (not per edit): one line per key rule, NN#QG of loaded roles, HL-6 and HL-8, each PASS, FAIL or NOT VERIFIED with evidence. No single "all pass" line.
```text
[RULE CHECK] fix 404 for unknown graph id (2 files changed, 14 insertions(+), 3 deletions(-))
- PASS 02#2: GraphService.java:58 throws GraphNotFoundException, mapped to 404
- PASS 13#QG: `mvn -q test` → Tests run: 42, Failures: 0
- PASS HL-6: no unfinished code in the diff
- NOT VERIFIED HL-8 UI: no browser here
```
- **HL-3 + HL-7 Fix, retry or stop:** in-scope failures (lint, a marker, a test you just wrote wrong) are fixed and rerun without stopping. When technically blocked, try at most 3 approaches and log each. Stop for the human only when: loosening criteria or editing/deleting tests is needed; a hard-to-reverse action (push, deploy, migration, data deletion, permission change); anything involving secrets or security; all 3 approaches are exhausted; an ambiguous request with high impact. While stopped nothing is committed, pushed or merged until a human writes `OVERRIDE: <rule> — <person>`; the agent never overrides itself. No silent abandonment:
```text
[STOP] Rule: HL-3 + HL-7 | Evidence: migration 0042 drops column users.legacy_id | Done: code + tests green | Tried: 1) expand-contract, 2) backfill job, 3) view alias | Decision needed: OK to drop the column in production?
```
- **HL-4 Principle integrity (git):** tiers M/L, at session start and before commit, compare the installed principle files with the committed state:
```bash
git diff --quiet HEAD -- AGENTS.md .agents/rules && [ -z "$(git status --porcelain -- AGENTS.md .agents/rules)" ] && echo 'HL-4 MATCH' || echo 'HL-4 MISMATCH'
```
```powershell
git diff --quiet HEAD -- AGENTS.md .agents/rules; $d = $LASTEXITCODE; $u = git status --porcelain -- AGENTS.md .agents/rules; if ($d -eq 0 -and -not $u) { 'HL-4 MATCH' } else { 'HL-4 MISMATCH' }
```
  MISMATCH → stop unless the user asked for a principle change. No git repository → `NOT VERIFIED: no git repository`. Never edit principle files to pass the check. `install-principles --check` additionally proves the installed copy equals the kit source.
- **HL-5 Independent verifier:** tier L only; see section 8.
- **HL-6 No unfinished code committed:** no TODO/FIXME/XXX markers, empty bodies or bodies that only `pass`/throw NotImplemented, hardcoded fake data in production code, or code replaced by an ellipsis comment. Not covered: valid syntax (`...` spread/rest/Ellipsis/variadic, `---` in YAML, Markdown and front matter), test doubles (stub, mock, fake) in tests, HTML attributes such as `placeholder`, docs and rule files. A reviewed exception line ends with `hl6-allow`. The CI diff scan (section 10) applies exactly these rules to added lines of code files.
- **HL-8 Real evidence or NOT VERIFIED:** evidence matches the change (code → test/build output; UI → screenshot or console log; docs → run the sample commands or check the links; config → its validate command). If it cannot run, write `NOT VERIFIED: <reason>`: a valid state, but no success may be claimed with it.

Lock order — S: HL-1 → work → HL-8 → report. M: HL-4 → HL-1 → work → HL-2 per commit unit → HL-4 → commit. L: M, then HL-5 `APPROVED` → push or merge.

## 7. Adding a role file

Example: a new field `26-<slug>`. Write the English file first, then translate it.

1. Create `agent-principles/EN/26-<slug>.md` with this shape:
```markdown
<!-- @principles-v2 @skill-26-<slug> -->
# 26 — <Title>
> **Relation to `NN-other.md`:** <boundary, if the field overlaps another role>
- **Experts & Techniques:** <Expert or organization> (<technique, with the concrete idea>), <...>
- **Core rules:**
  - **26#1 <Title>:** <verifiable rule>
  - **26#2** <verifiable rule>
- **Mandatory workflow:** <step> → <step> → <real verification>
- **26#QG Quality gates:** <measurable pass condition>
- **Anti-patterns:** <common mistakes>

## Survival rules (full spec: AGENTS.md §Hard Locks)
<copy the 4 survival lines unchanged from any existing role file>
```
   Rule IDs: `NN#k` for core rules, `NN#QG` for quality gates; a file only uses its own NN in bold IDs. Never add a Hard Locks section to a role file.
2. Translate it to `agent-principles/VN/26-<slug>.md`: same line count, same rule-ID tokens, VN labels (`Chuyên gia & Kỹ thuật`, `Luật lõi`, `Quy trình bắt buộc`, `26#QG Cổng chất lượng`, `Anti-pattern`) and the VN survival heading `## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)`.
3. Add row 26 to the routing table in both `AGENTS.master.md` files (file patterns in backticks, or `—` for a phase-only role), and change `@domains-25` in their line-1 tag and `EXPECTED_DOMAINS` in `scripts/verify-principle-tags.sh` to 26.
4. Add the adapters `.kiro/steering/26-<slug>.md` and `.cursor/rules/26-<slug>.mdc` with the same front matter shape as an existing role (patterns copied exactly from the new row).
5. Reinstall the root and run the checks:
```bash
bash scripts/install-principles.sh --lang EN --target .
bash scripts/check-kit.sh && bash scripts/test-kit.sh
```

## 8. Independent verifier (tier L)

`08-agent-verification.md` defines the verifier; HL-5 applies it at tier L before a push or merge to a shared branch.

1. The coding agent finishes: rule check without FAIL, HL-4 MATCH, work committed, not pushed.
2. Start a fresh session or a different model family; do not pass the coding conversation.
3. Give it the diff (`git diff <base>..HEAD`), the spec (task frame or `SPEC.md`) and the commands to run.
4. The verifier reads the real files, compares every requirement with the diff, checks that tests were not weakened or overfitted, reruns the tests itself and exercises the changed feature in the running app. The coding agent's own logs are reference only.
5. Verdict format:
```text
[VERIFIER VERDICT] Verifier: <agent/model> | Separate context: YES
Inputs: <diff range>, <spec>, <commands>
Reran: <command> → <result>
Findings: <list or none>
VERDICT: APPROVED | REJECTED
```
6. Only `APPROVED` allows the push or merge. REJECTED, no verdict or a shared context → stop (HL-3 + HL-7), fix, and verify again.

## 9. Updating when experts or standards change

1. Check the primary source (official docs, the book, the author's own post); record the URL and the concrete idea in `AUTHORS.md`.
2. Pick the role file (or add one, section 7). Add the name to the Experts line and turn the actionable idea into a core rule `NN#k` (new IDs go after the existing ones; never renumber), a quality gate or an anti-pattern. Do not delete an existing expert idea without the owner's approval.
3. Edit English first, then translate the same lines into VN so the rule IDs stay equal.
4. Run `bash scripts/check-kit.sh` (tags, parity, root install, adapters) and `bash scripts/test-kit.sh`.
5. Reinstall the root (`install-principles.sh --lang EN --target .`) and every project that uses the kit (`--check` shows which ones drift).
6. Commit the source and the reinstalled root in one commit, with the source URL in the message.

## 10. Tags, verify-principle-tags.sh and CI

Line 1 of every principle file is a fixed HTML comment (invisible when rendered):

| File | Line 1 |
|---|---|
| `AGENTS.master.md` / installed `AGENTS.md` | `<!-- @principles-v2 @master-agents @domains-25 -->` |
| role file `NN-slug.md` | `<!-- @principles-v2 @skill-NN-slug -->` (slug = file name without `.md`) |

`bash scripts/verify-principle-tags.sh [DIR]` accepts the kit root (`agent-principles`), one language dir, or a project root with an install. It checks the tags, that the master holds the single Hard Locks spec (HL-1..HL-8), that each of the 25 role files has its survival block, `**NN#1` and `**NN#QG` and no copied Hard Locks section, and, for the kit root, that EN and VN have the same file names and the same rule IDs. It prints `TAG-GATE: PASS` (exit 0) or `TAG-GATE FAIL: …` lines and `TAG-GATE: REJECTED` (exit 1).

`bash scripts/check-kit.sh` runs, with one PASS/FAIL line each: verify-principle-tags on `agent-principles` and on the root install, `install-principles.sh --lang EN --target . --check --with-adapters`, `bash -n` on every tracked script, PyYAML on every tracked YAML file, `principles-report.py check-adapters`, and `principles-report.py check-mapping --rev f2fdb39 docs/principles-mapping.md` (the before/after mapping of every old item; prints `NOT VERIFIED` when the baseline commit is not in the clone). `bash scripts/test-kit.sh` runs the installer cases (bash and pwsh) and the verifier negative cases and ends with `KIT-TEST: PASS (n/n)`.

CI (`.github/workflows/agent-quality-gates.yml`), all actions pinned to a commit SHA:
- **quality-gates:** PR size warning above 40 changed lines, `bash scripts/test-kit.sh`, `bash agent-workflow/commands/test-runner.sh agent-workflow`.
- **principle-tag-gate:** `bash scripts/check-kit.sh`, then the HL-6 diff scan: added lines of code files only (java kt kts scala ts tsx js jsx mjs cjs vue py go rs c h cc cpp hpp cs rb php swift sh bash sql gradle), markers TODO/FIXME/XXX only after a comment token, NotImplementedError/NotImplementedException/`unimplemented!`/`todo!`, comment-only ellipsis lines; lines ending in `hl6-allow` are skipped.
- **deploy:** runs only after both jobs pass and outside pull requests; it re-runs `bash scripts/verify-principle-tags.sh .` before the deploy token is exposed.

Local pre-commit hook for the kit repository:
```bash
printf '#!/usr/bin/env bash\nexec bash scripts/check-kit.sh\n' > .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
```
