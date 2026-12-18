# Authors, Experts & Methodologies

Comprehensive factual attribution compiled from **all 205 files** under `D:\VibeCodeProject\Nguyentatlamviec\` (`agent-principles/VN` & `EN` domains `01`–`25`, `agent-workflow/`, `nguyentatlamviec/`, `scripts/`, `.github/`, `.agents/`, and root guides). No `.git` repository exists in this folder, so no commit history was available.

- **54** individual experts directly named in `agent-principles` (`01`–`25`)
- **9** additional methodology authors traceable via cited books/standards in `agent-workflow` (explicitly marked)
- **14** cited organizations, engineering teams, and standards (no individual author named)
- **4** internal/toolkit components with **no external cited author**

---

## 1. Directly Named Experts (`agent-principles` Domains `01`–`25`)

| # | Author / Expert | Real Credential / Affiliation | Incorporated Principle / Component | Source File(s) |
|---|---|---|---|---|
| 1 | **Lauren Tan** | Staff/Senior Software Engineer (Meta, Netflix, Vercel) | 5-part framework, 99% comment ban, delusional prompts, prove empirically, Overnight Contract, `show-me-your-work`, cross-model review, `prove-it-works` | `01-general`, `08-agent-verification` |
| 2 | **Andrej Karpathy** | AI researcher; co-founder of OpenAI; former Director of AI at Tesla; founder of Eureka Labs | Declarative goals, context engineering | `01-general` |
| 3 | **Simon Willison** | Co-creator of Django; creator of Datasette | "First run the tests", execute-before-trusting, agentic manual testing & running the real app | `01-general`, `08-agent-verification` |
| 4 | **John Ousterhout** | Professor of Computer Science, Stanford University; creator of Tcl; author of *A Philosophy of Software Design* | Deep Modules (simple interface hiding complex logic) | `02-backend` |
| 5 | **Martin Fowler** | Chief Scientist at ThoughtWorks; author of *Refactoring* | Disciplined refactoring, separating domain logic from infrastructure, Test Pyramid, Sociable vs. Solitary tests; ThoughtWorks evolutionary fitness functions | `02-backend`, `03-test`, `agent-workflow` |
| 6 | **Armin Ronacher** | Creator of Flask & Jinja; former Principal Architect at Sentry | "Write Simple Code", permission checks at call site, fail fast never hang | `02-backend` |
| 7 | **Kent Beck** | Creator of Extreme Programming (XP) & TDD; Agile Manifesto co-author; author of *Tidy First?* | Canon TDD (Red→Green→Refactor), Tidy First, ban on deleting tests to pass, separating `structural` vs. `behavioral` commits | `03-test`, `07-review` |
| 8 | **Gerard Meszaros** | Software engineer; author of *xUnit Test Patterns* | Arrange–Act–Assert, distinct roles for stub / mock / fake | `03-test` |
| 9 | **Lisa Crispin** | Agile testing specialist; co-author of *Agile Testing* | Agile Testing Quadrants, continuous functional & non-functional testing | `03-test` |
| 10 | **David Heinemeier Hansson (DHH)** | Creator of Ruby on Rails; co-founder & CTO of 37signals | Simple, self-reliant infrastructure; avoiding unnecessary complexity | `04-devops` |
| 11 | **Gene Kim** | DevOps researcher; co-author of *The Phoenix Project*, *The DevOps Handbook*, *Accelerate* | Continuous Delivery, repeatable deployment pipelines, fast feedback | `04-devops` |
| 12 | **Jez Humble** | Co-author of *Continuous Delivery* & *Accelerate*; co-founder of DORA | Continuous Delivery, repeatable deployment pipelines, fast feedback | `04-devops` |
| 13 | **Mitchell Hashimoto** | Co-founder of HashiCorp (creator of Vagrant, Terraform, Ghostty) | Harness Engineering: permanently blocking recurring agent mistakes via scripts/CI | `04-devops` |
| 14 | **Bret Fisher** | Docker Captain; container & DevOps educator | Lean production-ready containers, PID 1 shutdown signals | `05-docker` |
| 15 | **Kelsey Hightower** | Former Principal Engineer at Google Cloud; Kubernetes advocate | Stateless immutable artifacts, externalized configuration | `05-docker` |
| 16 | **Dan Kaminsky** | Security researcher (1979–2021); discoverer of 2008 DNS flaw; co-founder of White Ops | Defense in depth, never trusting network/system inputs | `06-security` |
| 17 | **Troy Hunt** | Security researcher; Microsoft Regional Director; creator of Have I Been Pwned | Protecting auth/passwords/sessions, minimizing data exposure surface | `06-security` |
| 18 | **Gergely Orosz** | Author of *The Pragmatic Engineer*; former Engineering Manager at Uber | Smaller PRs to relieve review bottlenecks, blast-radius-tiered review | `07-review` |
| 19 | **Addy Osmani** | Engineering Leader at Google (Chrome); author of *Learning JavaScript Design Patterns* | 100% ownership of AI-written code; Web Performance & Core Web Vitals (LCP, INP, CLS), cutting unused JS, critical path optimization | `07-review`, `15-performance` |
| 20 | **Boris Cherny** | Creator of Claude Code at Anthropic; former Principal Engineer at Meta | Lock Plan first, run `code-simplifier` / review before PR | `07-review` |
| 21 | **Thorsten Ball** | Software engineer (Sourcegraph / Amp); author of *Writing an Interpreter in Go* | "Irrefutable proof", "this is not evidence" verification standard | `08-agent-verification` |
| 22 | **Evan You** | Creator of Vue.js and Vite | Clean, explicit reactivity; Composition / reusable logic extraction in Vue | `09-frontend` |
| 23 | **Rich Harris** | Creator of Svelte and Rollup; Principal Software Engineer at Vercel | Shipping less unnecessary JavaScript, favoring web platform standards | `09-frontend` |
| 24 | **Dan Abramov** | Co-creator of Redux; former React Core Team (Meta); engineer at Bluesky | One-way data flow, single source of truth for state, avoiding unnecessary effects | `09-frontend` |
| 25 | **Don Norman** | Co-founder of Nielsen Norman Group; author of *The Design of Everyday Things* | Discoverability (affordances, signifiers, immediate feedback) | `10-ui-ux` |
| 26 | **Steve Schoger** | Designer at Tailwind Labs; co-author of *Refactoring UI* | Visual hierarchy via size/weight/color, intentional whitespace, minimal borders | `10-ui-ux` |
| 27 | **Adam Wathan** | Creator of Tailwind CSS; co-author of *Refactoring UI* | *Refactoring UI* visual hierarchy, whitespace, and layout principles | `10-ui-ux` |
| 28 | **Jakob Nielsen** | Co-founder of Nielsen Norman Group; usability pioneer | 10 Usability Heuristics (clear system status, preventing errors over reporting them) | `10-ui-ux` |
| 29 | **Heydon Pickering** | Accessibility specialist; author of *Inclusive Components* | Semantic HTML first, resilient component structure | `11-accessibility` |
| 30 | **Sara Soueidan** | Independent UI & accessibility engineer | WCAG-compliant ARIA, keyboard focus management, real-world contrast | `11-accessibility` |
| 31 | **Martin Kleppmann** | Associate Professor (TU Munich / Cambridge); author of *Designing Data-Intensive Applications* | Data integrity, transactions, isolation, access modeling | `12-database` |
| 32 | **Markus Winand** | SQL & indexing specialist; author of *SQL Performance Explained* / *Use The Index, Luke!* | Composite index column order, reading `EXPLAIN` plans | `12-database` |
| 33 | **Roy Fielding** | Computer scientist; HTTP/1.1 co-author; creator of REST | Consistent resource-oriented REST & HTTP semantics | `13-api-design` |
| 34 | **Phil Sturgeon** | API architect; author of *Build APIs You Won't Hate* | Contract-first APIs, non-breaking versioning, standardized errors (RFC 9457) | `13-api-design` |
| 35 | **Lee Byron** | Co-creator of GraphQL; Executive Director of the GraphQL Foundation | Non-breaking GraphQL schema evolution, strict typing | `13-api-design` |
| 36 | **Daniele Procida** | Director of Engineering at Canonical; creator of Diátaxis | Diátaxis documentation framework (Tutorial, How-to, Reference, Explanation) | `14-documentation` |
| 37 | **Michael Nygard** | Software architect; author of *Release It!*; originator of ADRs | Concise Architecture Decision Records (*Context → Decision → Consequences*) | `14-documentation` |
| 38 | **Brendan Gregg** | Performance engineer (Netflix, Intel); author of *Systems Performance*; inventor of Flame Graphs | USE method (Utilization, Saturation, Errors), flame graphs, measure before guessing | `15-performance` |
| 39 | **Charity Majors** | Co-founder & CTO of Honeycomb; co-author of *Observability Engineering* | Context-rich structured events, high-cardinality debugging | `16-observability` |
| 40 | **Betsy Beyer** | Lead editor of *Site Reliability Engineering* (Google SRE Book) | 4 Golden Signals (Latency, Traffic, Errors, Saturation), SLOs, Error Budgets, safe deployment/rollback gates | `16-observability`, `agent-workflow` |
| 41 | **Jake Wharton** | Android & Kotlin engineer (Square, Google, Cash App) | Idiomatic Android/Kotlin, coroutines & structured concurrency, strict thread/memory discipline, leak prevention | `17-mobile`, `21-mobile-native` |
| 42 | **Paul Hudson** | Creator of *Hacking with Swift*; Swift/iOS author | Idiomatic Swift/iOS, lean declarative UI, safe lifecycle management | `17-mobile` |
| 43 | **Joe Reis** | Co-author of *Fundamentals of Data Engineering*; CEO of Ternary Data | Data lifecycle management, data contracts, evolutionary data architecture | `18-data-engineering` |
| 44 | **Matt Housley** | Co-author of *Fundamentals of Data Engineering*; CTO of Ternary Data | Data lifecycle management, data contracts, evolutionary data architecture | `18-data-engineering` |
| 45 | **Maxime Beauchemin** | Creator of Apache Airflow & Apache Superset; co-founder & CEO of Preset | Functional Data Engineering: pure, idempotent pipelines, immutable partitions | `18-data-engineering` |
| 46 | **Chip Huyen** | AI engineer; former Stanford lecturer; author of *AI Engineering* | AI lifecycle evaluation, quality–latency–cost trade-offs, guardrails | `19-ai-ml-integration` |
| 47 | **Hamel Husain** | Machine learning engineer & LLM evaluation specialist | Error-analysis-driven LLM evals, repeatable verification datasets | `19-ai-ml-integration` |
| 48 | **Eugene Yan** | Principal Applied Scientist at Amazon | Error-analysis-driven LLM evals, repeatable verification datasets | `19-ai-ml-integration` |
| 49 | **Gregor Hohpe** | Enterprise architect; co-author of *Enterprise Integration Patterns* | Async messaging, message queues, dead-letter queues, idempotent receivers | `20-distributed-architecture` |
| 50 | **Sam Newman** | Independent consultant; author of *Building Microservices* | Tight domain boundaries, splitting services only on real need, independent deployment | `20-distributed-architecture` |
| 51 | **Casey Muratori** | Software & game engine engineer (Molly Rocket, RAD Game Tools, *Handmade Hero*) | Data-oriented design, hardware/cache-aware performance measurement, avoiding over-abstraction | `22-game-development` |
| 52 | **Elecia White** | Embedded systems consultant; author of *Making Embedded Systems* | Layered firmware (drivers/HAL), datasheet discipline, state machines, real-hardware testing | `23-embedded-systems` |
| 53 | **Jack Ganssle** | Embedded systems author & lecturer (*The Firmware Handbook*, *The Embedded Muse*) | Reliable firmware (watchdogs, short ISRs, stack overflow prevention) and fault injection testing | `23-embedded-systems`, `25-red-team-adversarial` |
| 54 | **Dan Guido** | Co-founder & CEO of Trail of Bits | Systematic attacker thinking, risk-based auditing, threat-model-driven red teaming with reproducible PoCs | `24-blockchain-smart-contracts`, `25-red-team-adversarial` |

---

## 2. Additional Authors Traceable via Cited Methodologies in `agent-workflow`

The files in `agent-workflow/` cite the books/methodologies below by organization or title rather than individual author name. The primary authors of those cited works are:

| # | Author(s) | Real Credential / Affiliation | Cited Methodology & Component in `agent-workflow` |
|---|---|---|---|
| 55–57 | **Chris Jones, Jennifer Petoff & Niall Richard Murphy** | Co-editors (with Betsy Beyer) of *Site Reliability Engineering* (Google) | **Google SRE Book** — deployment gate (`commands/deploy-gate.sh`) and rollback procedure (`ROLLBACK.md`) |
| 58–59 | **Rebecca Parsons & Neal Ford** | CTO Emerita / Director at ThoughtWorks; co-authors of *Building Evolutionary Architectures* | **ThoughtWorks Technology Radar / Fitness Functions** — automated architecture & CI quality gates (`AGENTS.md`, `commands/ci-check.sh`) |
| 60–61 | **Michael Howard & Steve Lipner** | Microsoft Security Engineering leaders; co-authors of *The Security Development Lifecycle* | **Microsoft SDL** — static security scanning and `sdl-allow` suppression workflow (`checks/security-scan.sh`) |
| 62 | **Gerard J. Holzmann** | Former JPL Fellow; Director of NASA/JPL Laboratory for Reliable Software | **NASA/JPL Power of 10** — bounded-change, strict static check discipline (`AGENTS.md`, `checks/lint.sh`) |
| 63 | **Yaron Minsky** | Head of Technology at Jane Street | **Jane Street strictness** — strict static typing / fail-closed type-checking (`checks/type-check.sh`) |

---

## 3. Cited Organizations, Teams & Standards (No Individual Author Named)

| Organization / Standard | Incorporated Principle / Component | Source File(s) |
|---|---|---|
| **Anthropic** | Explore–Plan–Code, `<investigate_before_answering>`, fresh `/code-review` subagent without shared history (*"skip style"*) | `01-general`, `08-agent-verification` |
| **OpenAI** | `<persistence>`, `<output_contract>`, `<completeness_contract>` | `01-general` |
| **Docker Official Best Practices** | Multi-stage builds, layer caching, `.dockerignore` | `05-docker` |
| **OWASP (Top 10, ASVS, WSTG)** | Injection/XSS/CSRF/SSRF/access-control defense & web red-team testing checklists | `06-security`, `25-red-team-adversarial` |
| **Apple HIG Authors** | Human Interface Guidelines (navigation, Dynamic Type, 44×44pt touch targets, VoiceOver) | `21-mobile-native` |
| **Google Android Architecture Team** | Guide to App Architecture (UI → Domain → Data layers, UDF, ViewModel, Repository SSOT) | `21-mobile-native` |
| **Unity Performance Team** | Unity Profiler, Frame/Memory Debugger, GC allocation reduction, object pooling, SRP Batcher | `22-game-development` |
| **Epic Games (Unreal Docs)** | Gameplay Framework, Unreal Insights, stat commands, LOD & Nanite/Lumen budgets | `22-game-development` |
| **ARM Official Guides** | Cortex-M NVIC & interrupt priorities, CMSIS, memory map, MPU, low-power modes | `23-embedded-systems` |
| **Trail of Bits** | Slither, Echidna fuzzing, smart-contract audit checklists, property testing & bypass hunting | `24-blockchain-smart-contracts`, `25-red-team-adversarial` |
| **OpenZeppelin** | Audited contract libraries (`Ownable`, `AccessControl`, `ReentrancyGuard`, ERC-20/721, CEI) | `24-blockchain-smart-contracts` |
| **MITRE ATT&CK** | Attack tactic/technique classification for red-team scenario planning | `25-red-team-adversarial` |
| **Netflix Chaos Engineering / Discord & Netflix CI** | Steady-state hypotheses, bounded fault injection with emergency stop; fast CI gate patterns | `25-red-team-adversarial`, `agent-workflow` |
| **Vercel / Turborepo / Tauri** | Monorepo & desktop build/CI workflow conventions | `agent-workflow` |

---

## 4. Components Without an External Cited Author

After inspecting all 205 files across `agent-principles/`, `agent-workflow/`, `nguyentatlamviec/`, `scripts/`, `.github/`, `.agents/`, and root guides, the following components have **no external author cited anywhere in the repository**:

- **Hard Locks `HL-1`–`HL-8`** (`AGENTS.md`, `AGENTS.en.md`, `01`–`25`, `scripts/verify-principle-tags.sh`, `.github/workflows/agent-quality-gates.yml`): PRE-FLIGHT CHECK, VIOLATION DETECTOR, HARD STOP, Principle File SHA-256 Checksum, Independent Verifier Contract, NO FAKE CODE / NO HASH CODE, NO GIVING UP, REAL EVIDENCE ONLY.
- **Principle Tag Linter & CI Gate** (`scripts/verify-principle-tags.sh`, `.github/workflows/agent-quality-gates.yml`): `@principles-v1` tag verification, HL-4 checksum check, and HL-6 diff scan.
- **Workflow Gate Wrappers & Exit-Code Contract** (`agent-workflow/commands/*.sh`, `agent-workflow/checks/*.sh`, `.github/workflows/master-gate.yml`): `0`/`1`/`2` exit-code contract and built-in self-test harness (`checks/test.sh`).
- **Role Catalog & 6-Part Prompt Template** (`roles-catalog*.md`, `prompt-template*.md`): 47 IT role definitions and bilingual prompt examples.

*Exhaustive search note: `nguyentatlamviec/` (legacy folder) and `.agents/rules/` contain earlier/mirrored copies of the same 25 domains with no additional cited authors beyond the entries above.*