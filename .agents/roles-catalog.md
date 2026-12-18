# Catalog of Software Engineering & IT Roles in Professional Projects

> Compiled from industry taxonomies: Stack Overflow Developer Survey 2025 (salary table by developer role), levels.fyi Title Directory, the Google career ladder (SWE L3–L11, Tech Lead is a role rather than a level, SRE, Engineering Productivity, TPM, Developer Relations) and Amazon job categories (Software Development, Solutions Architecture, Applied Science, Systems/Quality/Security Engineering, Project/Program/Product Management—Technical).
> Each role includes: (1) a one-line description, (2) the corresponding principle domains in the 25-domain system (`01-general` → `25-red-team-adversarial`; routing and loading rules in `AGENTS.md` §4), (3) one concrete example of "doing it well".

## Lookup Table of the 25 Principle Domains
| Code | Domain |
|---|---|
| `01-general` | General principles / engineering thinking |
| `02-backend` | Backend code & architecture |
| `03-test` | Testing & TDD |
| `04-devops` | CI/CD, Pipelines & Infrastructure |
| `05-docker` | Docker & Containers |
| `06-security` | Security by design |
| `07-review` | PR & Code Review standards |
| `08-agent-verification` | Independent verification |
| `09-frontend` | Frontend & UI architecture |
| `10-ui-ux` | UI/UX design & Design System |
| `11-accessibility` | Accessibility (a11y) |
| `12-database` | Database, schema & migration |
| `13-api-design` | API design |
| `14-documentation` | Technical documentation & ADR |
| `15-performance` | Performance & optimization |
| `16-observability` | Observability & SRE |
| `17-mobile` | Cross-platform mobile (React Native/Expo, Flutter, Kotlin Multiplatform) + shared mobile rules |
| `18-data-engineering` | Data engineering |
| `19-ai-ml-integration` | AI/ML integration, RAG & Evals |
| `20-distributed-architecture` | System architecture & distributed systems |
| `21-mobile-native` | Native iOS/Android (Swift/SwiftUI/UIKit, Kotlin/Compose) |
| `22-game-development` | Game development (Unity/Unreal/Godot) |
| `23-embedded-systems` | Embedded systems (firmware/RTOS/microcontrollers) |
| `24-blockchain-smart-contracts` | Blockchain & smart contracts |
| `25-red-team-adversarial` | Red team & adversarial security testing |

## A. Technical Leadership & Management

### 1. Tech Lead
- **Description:** An engineer who leads a team's technical direction: settles design direction, splits work, reviews and unblocks technical bottlenecks, while still writing code directly.
- **Principle domains:** `01-general`, `02-backend`, `07-review`, `14-documentation`
- **Doing it well:** Before the team codes a large feature, writes a plan + short ADR stating the rejected options, splits it into small PRs < 40 lines and reviews each PR within the day.

### 2. Staff / Principal Engineer
- **Description:** A senior engineer with influence across multiple teams, shaping architecture, technical standards and solving ambiguous problems with a large blast radius.
- **Principle domains:** `01-general`, `02-backend`, `07-review`, `14-documentation`, `20-distributed-architecture`
- **Doing it well:** Discovers that 5 teams are each building 5 different retry approaches, writes an RFC + shared library with timeout/backoff/jitter, and measures the drop in cross-service error rate after adoption.

### 3. Engineering Manager
- **Description:** Manages the people and delivery of an engineering team: hiring, people development, priorities, process and team health.
- **Principle domains:** `01-general`, `07-review`, `08-agent-verification`, `16-observability`
- **Doing it well:** Cuts average PR review time from 3 days to under 1 day by setting a small-PR rule and tracking lead time weekly, without increasing the production error rate.

### 4. Technical Program Manager (TPM)
- **Description:** Coordinates technical programs across multiple teams/dependencies: schedule, risks, cross-team dependencies and stakeholder communication.
- **Principle domains:** `01-general`, `07-review`, `14-documentation`, `20-distributed-architecture`
- **Doing it well:** Maps dependencies between 4 teams for a migration, detects early a blocker in the API contract and brings the project back on schedule without cutting tests.

### 5. Product Manager (technical)
- **Description:** Defines user problems, prioritizes the roadmap and writes requirements/acceptance criteria so the engineering team builds the right thing.
- **Principle domains:** `01-general`, `08-agent-verification`, `10-ui-ux`, `14-documentation`
- **Doing it well:** Writes a SPEC with measurable acceptance criteria and a list of edge cases, so that an independent verification agent can check each requirement against the real product.

## B. Architecture

### 6. Solutions Architect
- **Description:** Designs technical solutions that fit customer/business needs, choosing technologies and integrating systems.
- **Principle domains:** `01-general`, `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`
- **Doing it well:** Delivers an integration architecture for a customer with a data-flow diagram, single points of failure, security requirements and a cost estimate, verified by a PoC that actually runs.

### 7. Cloud Architect
- **Description:** Designs infrastructure and application architecture on the cloud: networking, security, scalability, reliability and cost.
- **Principle domains:** `02-backend`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`
- **Doing it well:** Designs a multi-AZ deployment with least-privilege IAM, autoscaling based on real load measurements, and tests failover to prove the service keeps running when one AZ fails.

### 8. Enterprise Architect
- **Description:** Shapes the organization-wide technology picture: system standardization, integration, data, modernization roadmap and architecture governance.
- **Principle domains:** `02-backend`, `06-security`, `12-database`, `14-documentation`, `20-distributed-architecture`
- **Doing it well:** Maps the company's systems and data flows, identifies duplicate systems, and proposes a phased modernization roadmap with an ADR for each major decision.

## C. Product Development

### 9. Backend Engineer
- **Description:** Builds server-side logic, APIs, business processing and data access.
- **Principle domains:** `02-backend`, `03-test`, `06-security`, `12-database`, `13-api-design`
- **Doing it well:** Builds an order-creation endpoint with an idempotency key, a transaction and tests for 400/401/403/409, while checking that there is no N+1 query.

### 10. Frontend Engineer
- **Description:** Builds user interfaces on the web: components, state, interactions and API integration.
- **Principle domains:** `03-test`, `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`
- **Doing it well:** Completes a page with all 4 states loading/empty/error/success, fully usable by keyboard, with a clean browser console and meeting Core Web Vitals.

### 11. Full-Stack Engineer
- **Description:** Works on both frontend and backend, taking a feature from the interface to the API and database.
- **Principle domains:** `03-test`, `06-security`, `09-frontend`, `12-database`, `13-api-design`
- **Doing it well:** Delivers an end-to-end feature in separate small PRs, with a clear API contract, a backward-compatible migration and an E2E test run on the real app.

### 12. Product Engineer
- **Description:** An engineer closely tied to the product and users, who explores problems, builds and measures the outcomes of features.
- **Principle domains:** `01-general`, `08-agent-verification`, `09-frontend`, `10-ui-ux`, `16-observability`
- **Doing it well:** Ships a new onboarding flow after talking to users, attaches a metric measuring completion rate, and iterates based on data rather than gut feeling.

### 13. Desktop / Enterprise Applications Developer
- **Description:** Builds desktop applications or internal business applications (ERP, CRM, internal tools).
- **Principle domains:** `02-backend`, `03-test`, `06-security`, `10-ui-ux`, `12-database`
- **Doing it well:** Builds an internal tool with role-based permissions checked on the server, working reliably during temporary connection loss and with a tested automated installer/updater.

### 14. Mobile Engineer
- **Description:** Builds Android/iOS/cross-platform apps, focusing on lifecycle, performance and offline experience.
- **Principle domains:** `03-test`, `06-security`, `15-performance`, `17-mobile`, `21-mobile-native`
- **Doing it well:** Runs no I/O on the Main Thread, keeps state correct when the screen rotates or the app is reclaimed by the OS, and the app remains usable offline.

## D. Systems, Hardware & Specialized

### 15. Embedded Systems Engineer
- **Description:** Builds software for resource-constrained embedded devices, communicating with sensors, hardware and real-time protocols.
- **Principle domains:** `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`
- **Doing it well:** Writes a sensor-reading driver with checks on memory limits and response time, runs tests on real hardware and handles power loss mid-operation correctly.

### 16. Firmware Engineer
- **Description:** Writes low-level software that runs directly on microcontrollers/hardware, managing boot, flash memory and firmware updates.
- **Principle domains:** `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`
- **Doing it well:** Implements OTA firmware updates with digital signatures and a safe rollback mechanism, tested by cutting power mid-update.

### 17. Systems / Kernel Engineer
- **Description:** Builds and optimizes operating systems, kernels, runtimes, drivers or low-level infrastructure components.
- **Principle domains:** `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`
- **Doing it well:** Fixes a race condition in the kernel by reproducing the bug with a stress test, using a race detector, and proving the bug is gone after the patch.

### 18. Compiler Engineer
- **Description:** Builds compilers, interpreters, code optimization and language tooling.
- **Principle domains:** `02-backend`, `03-test`, `08-agent-verification`, `15-performance`
- **Doing it well:** Adds an optimization pass and proves with the full language test suite plus before/after benchmarks that the generated code is faster without changing semantics.

### 19. Game Developer
- **Description:** Builds gameplay, game logic, tools and engine integration for games.
- **Principle domains:** `02-backend`, `03-test`, `10-ui-ux`, `15-performance`, `22-game-development`
- **Doing it well:** Keeps frame time stable at 16.6ms on the target device through profiling, and fixes a collision bug reproduced by an automated test scenario.

### 20. Graphics / Shader Engineer
- **Description:** Builds rendering pipelines, shaders, visual effects and GPU optimization.
- **Principle domains:** `02-backend`, `03-test`, `15-performance`
- **Doing it well:** Uses a GPU profiler to find the shader that is the bottleneck, optimizes it and measures frame time before/after on the same hardware, with comparison images to confirm image quality did not drop.

### 21. Blockchain / Smart Contract Engineer
- **Description:** Writes and audits smart contracts, integrates blockchains, manages wallets and on-chain transactions.
- **Principle domains:** `02-backend`, `03-test`, `06-security`, `07-review`, `08-agent-verification`, `24-blockchain-smart-contracts`
- **Doing it well:** Writes tests covering attack scenarios (reentrancy, overflow, access control), runs static analysis and gets an independent audit before deploying a contract that cannot be modified.

## E. Quality, Release & Reliability

### 22. QA Engineer
- **Description:** Tests the product manually and exploratorily, designs test cases, reports and verifies bugs.
- **Principle domains:** `01-general`, `03-test`, `04-devops`, `08-agent-verification`, `11-accessibility`
- **Doing it well:** Builds a test-case matrix from the SPEC covering happy path, edge cases and unauthorized cases, then reports bugs with reproduction steps, expected and actual results.

### 23. SDET (Software Development Engineer in Test)
- **Description:** An engineer who writes automated test code, test frameworks and testing tools in CI.
- **Principle domains:** `03-test`, `07-review`, `08-agent-verification`, `15-performance`
- **Doing it well:** Builds a stable E2E test suite, eliminates flaky tests by waiting on conditions instead of fixed sleeps, and proves that a new test fails on the old code.

### 24. Release Engineer
- **Description:** Manages the release process: versioning, release pipelines, staged rollouts and rollback.
- **Principle domains:** `03-test`, `07-review`, `08-agent-verification`, `14-documentation`, `16-observability`
- **Doing it well:** Performs a canary release that monitors error rate and latency, automatically rolls back when a threshold is exceeded, and writes clear release notes with the rollback method.

### 25. Build Engineer
- **Description:** Builds and maintains build systems, CI, dependency management and build-time optimization.
- **Principle domains:** `03-test`, `06-security`, `07-review`, `15-performance`
- **Doing it well:** Makes the build reproducible, caches correctly to reduce CI time measured before/after, and lets no secret leak into build logs.

### 26. Site Reliability Engineer (SRE)
- **Description:** Ensures the reliability, availability and scalability of production systems through SLOs, automation and toil reduction.
- **Principle domains:** `04-devops`, `15-performance`, `16-observability`, `20-distributed-architecture`
- **Doing it well:** Defines SLOs based on user experience, sets alerts based on error-budget burn rate, and writes a blameless postmortem with preventive actions.

### 27. DevOps Engineer
- **Description:** Connects development and operations: CI/CD, Infrastructure as Code, deployment automation and environments.
- **Principle domains:** `03-test`, `06-security`, `14-documentation`, `16-observability`, `20-distributed-architecture`
- **Doing it well:** Describes all infrastructure as IaC reviewed through PRs, deploys automatically from commit to production, and rebuilds an environment from scratch using only code.

### 28. Platform Engineer
- **Description:** Builds the internal developer platform: self-service, templates, tools and golden paths.
- **Principle domains:** `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `16-observability`
- **Doing it well:** Provides a new-service template with CI, logging, metrics and security built in by default, letting a new team get a service to production in hours instead of weeks.

### 29. Performance Engineer
- **Description:** Measures, analyzes and improves the performance of systems, applications or clients.
- **Principle domains:** `03-test`, `04-devops`, `12-database`, `15-performance`, `16-observability`
- **Doing it well:** Sets up a reproducible load test, profiles to find the real bottleneck, optimizes and reports p50/p95/p99 before/after on the same environment.

### 30. Chaos Engineer
- **Description:** Proactively injects controlled failures to verify a system's fault tolerance.
- **Principle domains:** `03-test`, `08-agent-verification`, `16-observability`, `20-distributed-architecture`, `25-red-team-adversarial`
- **Doing it well:** Sets a steady-state hypothesis based on metrics, runs an experiment that takes down one instance within a limited scope with an emergency stop plan, and turns the discovered weakness into a verified fix.

### 31. Incident Commander
- **Description:** Leads incident response: coordinates responders, communication, mitigation decisions and drives until resolution.
- **Principle domains:** `04-devops`, `14-documentation`, `16-observability`, `20-distributed-architecture`
- **Doing it well:** During a major incident, assigns clear roles (investigation, communication, note-taking), posts status updates regularly, prioritizes restoring service before finding the root cause, and runs the postmortem.

## F. Security

### 32. Security Engineer / Application Security (AppSec)
- **Description:** Protects applications and systems: threat modeling, security review, penetration testing and vulnerability patching.
- **Principle domains:** `03-test`, `06-security`, `07-review`, `08-agent-verification`, `25-red-team-adversarial`
- **Doing it well:** Threat-models a new feature, adds tests for unauthorized access 401/403 and malicious input, then verifies the fix by reproducing the vulnerability on the old code.

### 33. DevSecOps Engineer
- **Description:** Integrates security into CI/CD: dependency, secret, container and IaC scanning and security-control automation.
- **Principle domains:** `03-test`, `06-security`, `07-review`, `16-observability`
- **Doing it well:** Adds secret scanning and dependency scanning to the pipeline to block PRs with secrets or critical vulnerabilities, while having a clear exception-handling process.

### 34. Privacy Engineer
- **Description:** Designs and implements personal-data protection measures: data minimization, anonymization, access control and compliance.
- **Principle domains:** `02-backend`, `06-security`, `12-database`, `16-observability`, `18-data-engineering`
- **Doing it well:** Reviews data flows to collect only the necessary PII, masks PII in logs, and builds a user-data deletion mechanism verified by tests.

## G. Data & AI

### 35. Database Administrator (DBA)
- **Description:** Operates databases: setup, backup/restore, performance, security, upgrades and migrations.
- **Principle domains:** `06-security`, `12-database`, `15-performance`, `16-observability`
- **Doing it well:** Successfully rehearses a restore from backup in a test environment, applies migrations using Expand & Contract and monitors slow queries with `EXPLAIN`.

### 36. Data Engineer
- **Description:** Builds data pipelines and infrastructure to collect, transform and deliver reliable data.
- **Principle domains:** `03-test`, `12-database`, `16-observability`, `18-data-engineering`
- **Doing it well:** Writes an idempotent pipeline, reruns it a second time on the same partition with a 100% matching result, and has data-quality checks at the boundaries.

### 37. Analytics Engineer
- **Description:** Turns raw data into clean, tested and documented data models for analytics and BI.
- **Principle domains:** `03-test`, `12-database`, `14-documentation`, `18-data-engineering`
- **Doing it well:** Builds a mart layer with unified metric definitions, uniqueness/not null tests on primary keys and column documentation, so every report uses the same number.

### 38. Data Scientist
- **Description:** Analyzes data, builds statistical/ML models and experiments to answer business questions.
- **Principle domains:** `01-general`, `08-agent-verification`, `15-performance`, `18-data-engineering`, `19-ai-ml-integration`
- **Doing it well:** Designs an A/B test with a hypothesis and sample size fixed in advance, checks input data quality and reports results with confidence intervals and limitations.

### 39. Machine Learning Engineer
- **Description:** Brings ML models to production: training, deployment, serving, monitoring and MLOps.
- **Principle domains:** `03-test`, `15-performance`, `16-observability`, `18-data-engineering`, `19-ai-ml-integration`
- **Doing it well:** Builds a reproducible training pipeline with data/model versioning, evaluates on a fixed eval set before release, and monitors drift after deployment.

### 40. Applied Scientist / Research Scientist
- **Description:** Researches and develops new algorithms/models, experiments with ideas and turns results into applications.
- **Principle domains:** `08-agent-verification`, `14-documentation`, `15-performance`, `19-ai-ml-integration`
- **Doing it well:** Compares a new method against a baseline on a public benchmark, reports multiple runs with their spread, and publishes code/settings so others can reproduce it.

### 41. Applied AI / Prompt Engineer
- **Description:** Builds LLM-based applications: prompts, RAG/GraphRAG, tool calling, guardrails and quality evaluation.
- **Principle domains:** `06-security`, `08-agent-verification`, `15-performance`, `19-ai-ml-integration`
- **Doing it well:** Maintains a fixed eval set including edge and adversarial cases, changes only one variable at a time, checks output through a schema validator and treats document content as data rather than instructions.

## H. Documentation, Community, Design & IT Operations

### 42. Technical Writer
- **Description:** Writes technical documentation: guides, API references, tutorials and architecture docs for users and developers.
- **Principle domains:** `08-agent-verification`, `11-accessibility`, `13-api-design`, `14-documentation`
- **Doing it well:** Reruns every sample command in the quickstart on a clean machine, clearly separates tutorial/how-to/reference, and updates docs as soon as the API changes.

### 43. DevRel / Developer Advocate
- **Description:** Connects the company with the developer community: content, demos, product feedback and improving the developer experience.
- **Principle domains:** `10-ui-ux`, `13-api-design`, `14-documentation`
- **Doing it well:** Builds a sample app with the company's API, records every friction point during integration and turns them into concrete issues for the product team.

### 44. Forward Deployed Engineer
- **Description:** An engineer who works directly with customers to integrate, customize and deploy the product into the customer's systems.
- **Principle domains:** `01-general`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`
- **Doing it well:** Integrates the product into the customer's system with authentication and least privilege, hands over operations documentation, and feeds recurring needs back into shared product features.

### 45. UX / Design Engineer
- **Description:** Combines design and engineering: builds prototypes, design systems, components and highly polished interactions.
- **Principle domains:** `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`
- **Doing it well:** Builds design-system components with all states default/hover/focus/disabled/loading/error, meeting WCAG AA contrast and reusing tokens instead of one-off values.

### 46. Network Engineer
- **Description:** Designs, deploys and operates networks: routing, firewalls, load balancing, VPN and network monitoring.
- **Principle domains:** `04-devops`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`
- **Doing it well:** Configures a segmented network with least-privilege firewall rules stored as code, tests link failover and monitors latency/packet loss.

### 47. IT Support / Systems Administrator
- **Description:** Supports users, manages devices, accounts, access rights, servers and internal services.
- **Principle domains:** `04-devops`, `06-security`, `14-documentation`, `16-observability`
- **Doing it well:** Handles tickets following a runbook that records the root cause, grants access by least privilege and revokes it as soon as an employee leaves, while patching systems on schedule.

## Related Roles Found in the Taxonomies (not given separate entries)
- **MLOps Engineer** — operates the ML model lifecycle; see Machine Learning Engineer (`16-observability`, `18-data-engineering`, `19-ai-ml-integration`).
- **Data / Business Analyst, BI Engineer** — data analysis and reporting; see Analytics Engineer (`12-database`, `18-data-engineering`).
- **Support Engineer / Analyst** — technical support for customers; close to IT Support (`04-devops`, `14-documentation`).
- **Developer Productivity / Engineering Productivity (Google EngProd), Tools Engineer** — tools and productivity for engineers; see Build Engineer and Platform Engineer.
- **Distributed Systems Engineer, Infrastructure Engineer, Cloud Engineer** — see SRE, Platform Engineer and Cloud Architect.
- **Cloud Security Engineer, Security Software Engineer, Cryptography Engineer** — see Security Engineer / AppSec and DevSecOps Engineer.
- **Test Automation Architect, Systems Test Engineer** — see SDET and QA Engineer.
- **Tech Lead Manager (TLM)** — combines Tech Lead and Engineering Manager.
- **VR / AR Software Engineer, Multimedia Developer, HPC Engineer** — specialized; share domains with Game Developer, Graphics Engineer and Performance Engineer.
