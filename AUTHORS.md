# Authors, Experts & Methodologies

Factual attribution for the files of this repository (`agent-principles/EN` and `VN` domains `01`–`25`, `agent-workflow/`, `scripts/`, `.github/`, `.agents/`, and root guides). The first survey covered the kit before the rewrite (baseline commit `f2fdb39`); §1a was added with the domain 17 rewrite.

- **57** individual experts directly named in `agent-principles` (`01`–`25`): 54 in §1 and 3 in §1a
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
| 42 | **Paul Hudson** | Creator of *Hacking with Swift*; Swift/iOS author | Idiomatic Swift/iOS, lean declarative UI, safe lifecycle management | `17-mobile` (more domain 17 sources: §1a) |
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

### 1a. Domain 17 sources: cross-platform mobile (React Native/Expo, Flutter, Kotlin Multiplatform)

Researched for the 17 rewrite (shared mobile rules 17#1-17#6, framework rules 17#7-17#12). Each page was read on 2026-12-18; ideas are paraphrased. Jake Wharton (#41) and Paul Hudson (#42) stay the original 17 experts. Experts 55a-55c are individuals named in `17-mobile`.

| # | Source (author / team) | URL | Idea used | Rule(s) |
|---|---|---|---|---|
| 55a | **Andrea Bizzotto** (Code with Andrea; Flutter educator) | https://codewithandrea.com/articles/flutter-app-architecture-riverpod-introduction/ | Four-layer Flutter architecture (data, domain, application, presentation) with clear contracts; controllers handle data/loading/error states | 17#9 |
| 55b | **Remi Rousselet** (author of Riverpod and provider), via Code with Andrea | https://codewithandrea.com/articles/flutter-app-architecture-riverpod-introduction/ | Riverpod reactive caching and dependency injection | 17#9 |
| 55c | **Felix Angelov** (author of the bloc library) | https://bloclibrary.dev/architecture/ | Presentation / business logic / data layers; a bloc never listens to another bloc, it gets data from events and injected repositories | 17#9, 17 anti-patterns |
| R1 | React Native core team (Meta), Performance Overview | https://reactnative.dev/docs/performance | 16.67 ms frame budget; JS thread vs UI thread; profile in release builds; strip `console.*`; native-driver animations; FlashList for large lists | 17#1, 17#7, 17#QG |
| R2 | React Native core team, Optimizing FlatList Configuration | https://reactnative.dev/docs/optimizing-flatlist-configuration | `keyExtractor`, light memoized items, `renderItem` in `useCallback`, `getItemLayout`, thumbnails, window tuning | 17#7 |
| R3 | React Native core team, Security | https://reactnative.dev/docs/security | No secret keys in the bundle (server proxy); AsyncStorage is unencrypted; Keychain / Keystore via expo-secure-store or react-native-keychain; no tokens in deep links; OAuth2 + PKCE; no tokens/PII in crash reports | 17#4 |
| R4 | React Native core team, About the New Architecture | https://reactnative.dev/architecture/landing-page | Synchronous layout in `useLayoutEffect`, concurrent features, automatic batching | 17#8 |
| R5 | Expo team, SecureStore | https://docs.expo.dev/versions/latest/sdk/securestore/ | Encrypted key-value storage; handle native errors for large values; configured through a config plugin | 17#4 |
| R6 | Expo team, Continuous Native Generation | https://docs.expo.dev/workflow/continuous-native-generation/ | Native projects generated by Prebuild from app config and config plugins; maintain only the customization definitions | 17#8 |
| R7 | Expo team, EAS Update runtime versions | https://docs.expo.dev/eas-update/runtime-versions/ | `runtimeVersion` ties an update to a build's native layer; new native code needs a new build; `fingerprint` policy; gradual rollout and rollback | 17#8, 17#QG |
| R8 | Callstack, The Ultimate Guide to React Native Optimization | https://www.callstack.com/ebooks/the-ultimate-guide-to-react-native-optimization | Measure first: profile JS and native work, startup (cold/warm/hot), memory leaks, bundle size; TTI and FPS as user-facing metrics | 17#7, 17#QG |
| R9 | Shopify, FlashList | https://shopify.github.io/flash-list/docs/ | FlatList replacement built for the New Architecture, no blank cells | 17#7 |
| R10 | Software Mansion, React Native Reanimated | https://docs.swmansion.com/react-native-reanimated/docs/fundamentals/glossary | Shared values synchronized between JS and UI threads; animations on the UI thread | 17#7 |
| F1 | Flutter team (Google), Architecture recommendations | https://docs.flutter.dev/app-architecture/recommendations | UI and data layers, repository pattern, MVVM, no logic in widgets, unidirectional data flow, immutable models, dependency injection, commands | 17#6, 17#9 |
| F2 | Flutter team, Guide to app architecture | https://docs.flutter.dev/app-architecture/guide | Repositories as single source of truth that never know each other; stateless services, one per data source | 17#6, 17#9 |
| F3 | Flutter team, Offline-first support | https://docs.flutter.dev/app-architecture/design-patterns/offline-first | Repository merges local and remote data independent of connectivity and is the only place data changes | 17#2, 17#6 |
| F4 | Flutter team, Performance best practices | https://docs.flutter.dev/perf/best-practices | Cheap `build()`, local `setState`, lazy list builders, no `Opacity`/clipping in animations, no intrinsic passes, no `operator ==` on widgets | 17#10 |
| F5 | Flutter team, Flutter performance profiling | https://docs.flutter.dev/perf/ui-performance | Profile mode on a physical device, slowest supported device; ~16 ms per frame | 17#10, 17#QG |
| F6 | Flutter team, Concurrency and isolates | https://docs.flutter.dev/perf/isolates | Move work longer than a frame gap to a helper isolate | 17#10 |
| F7 | Flutter team, Testing Flutter apps | https://docs.flutter.dev/testing/overview | Many unit and widget tests plus integration tests; patrol for native dialogs | 17#10 |
| K1 | JetBrains Kotlin team, Recommended KMP project structure | https://kotlinlang.org/docs/multiplatform/multiplatform-project-recommended-structure.html | Entry points in separate modules; separate shared logic from shared UI when an app uses native UI | 17#11 |
| K2 | JetBrains Kotlin team, Expected and actual declarations | https://kotlinlang.org/docs/multiplatform/multiplatform-expect-actual.html | Interfaces + DI for platform APIs; expect/actual classes are Beta and not recommended where an interface works | 17#11 |
| K3 | JetBrains Kotlin team, Test your multiplatform app | https://kotlinlang.org/docs/multiplatform/multiplatform-run-tests.html | `commonTest` with `kotlin.test`; `allTests` runs every target; platform tests for platform code | 17#12, 17#QG |
| K4 | JetBrains Kotlin team, Interoperability with Swift/Objective-C | https://kotlinlang.org/docs/native-objc-interop.html | `suspend` exported as completion handlers (async experimental); undeclared exceptions without `@Throws` terminate the app | 17#12 |
| K5 | JetBrains Kotlin team, Swift export (docs) and "Swift Export Goes Beta" (blog) | https://kotlinlang.org/docs/native-swift-export.html , https://blog.jetbrains.com/kotlin/2026/12/swift-export-goes-beta/ | Kotlin exposed directly to Swift: suspend as async, flows as AsyncSequence | 17#12 |
| K6 | JetBrains Kotlin team, Kotlin Multiplatform starter guide | https://kotlinlang.org/docs/multiplatform/shipathon-starter-guide.html | Less interop is better; Compose Multiplatform for the bulk of shared UI | 17#11 |
| K7 | Google Android team, Kotlin Multiplatform | https://developer.android.com/kotlin/multiplatform | KMP officially supported by Google for sharing business logic between Android and iOS; Compose Multiplatform shares UI | 17#11 |
| K8 | Touchlab, SKIE | https://skie.touchlab.co/intro , https://skie.touchlab.co/features/ | Compiler plugin: suspend functions and Flows usable from Swift, exhaustive Swift enums for sealed classes | 17#12 |
| K9 | kotlin-swift-interopedia (svtk), Suspend functions | https://github.com/svtk/kotlin-swift-interopedia/blob/main/docs/coroutines/Suspend%20functions.md | SKIE and KMP-NativeCoroutines add Swift interop with cancellation support | 17#12 |
| S1 | Google Android team, Make apps more accessible | https://developer.android.com/guide/topics/ui/accessibility/apps | 48dp × 48dp touch targets; text contrast 4.5:1 (3:1 for large text) | 17#5 |
| S2 | Apple HIG 44 pt minimum, as cited on Apple Developer Forums | https://developer.apple.com/forums/thread/687200 | 44×44pt minimum tappable area | 17#5, 21#1 |
| S3 | Google Android architecture team, Guide to app architecture | https://developer.android.com/topic/architecture | No state in Activities; persistent data models; single source of truth; UDF | 17#2, 17#6, 21#2 |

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
| **Apple HIG Authors** | Human Interface Guidelines (navigation, Dynamic Type, 44×44pt touch targets, VoiceOver); shared rule 17#5, pointer from 21#1 | `21-mobile-native`, `17-mobile` |
| **Google Android Architecture Team** | Guide to App Architecture (UI → Domain → Data layers, UDF, ViewModel, Repository SSOT); shared rule 17#6, pointer from 21#2 | `21-mobile-native`, `17-mobile` |
| **React Native core team, Expo, Callstack, Shopify, Software Mansion, Flutter team, JetBrains Kotlin team, Google Android KMP team, Touchlab** | Cross-platform mobile rules 17#1-17#12 (sources with URLs in §1a) | `17-mobile` |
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

Across `agent-principles/`, `agent-workflow/`, `scripts/`, `.github/`, `.agents/`, and root guides, the following components have **no external author cited anywhere in the repository**:

- **Hard Locks `HL-1`–`HL-8`** (single spec in `agent-principles/<LANG>/AGENTS.master.md` §5, installed as `AGENTS.md`; survival lines in `01`–`25`; `scripts/verify-principle-tags.sh`, `scripts/check-kit.sh`, `.github/workflows/agent-quality-gates.yml`): Session declaration (PRE-FLIGHT CHECK), Rule check (VIOLATION DETECTOR), Fix, retry or stop (HARD STOP + NO GIVING UP), Principle integrity via git, Independent verifier (tier L), No unfinished code committed (NO FAKE CODE), Real evidence or NOT VERIFIED (REAL EVIDENCE ONLY).
- **Principle Kit Checks & CI Gate** (`scripts/verify-principle-tags.sh`, `scripts/check-kit.sh`, `scripts/test-kit.sh`, `scripts/principles-report.py`, `scripts/install-principles.sh`/`.ps1`, `.github/workflows/agent-quality-gates.yml`): `@principles-v2` tag, survival block, rule ID and EN/VN parity checks, installer `--check`, adapter and mapping checks, and the HL-6 diff scan.
- **Workflow Gate Wrappers & Exit-Code Contract** (`agent-workflow/commands/*.sh`, `agent-workflow/checks/*.sh`, `agent-workflow/.github/workflows/master-gate.yml`): `0`/`1`/`2` exit-code contract and built-in self-test harness (`checks/test.sh`).
- **Role Catalog & Prompt Template** (`roles-catalog.md`, `prompt-template.md` in each language set): 47 IT role definitions and prompt examples.

*Search note: `.agents/rules/` is the installed copy of `agent-principles/EN` and cites no additional authors beyond the entries above.*