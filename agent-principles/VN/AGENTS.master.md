<!-- @principles-v2 @master-agents @domains-25 -->
# AGENTS.md — Senior Master Workflow (01 lõi + 24 role)

> Được cài từ `agent-principles/<LANG>/AGENTS.master.md` bằng `scripts/install-principles.(ps1|sh)`; hãy sửa file nguồn, không sửa bản cài này.
> Dùng được trong mọi công cụ đọc được Markdown; adapter của từng công cụ chỉ trỏ về đây. Chỉ nạp những gì task cần.

## 1. Thứ tự ưu tiên
1. Chỉ thị trực tiếp của người dùng trong cuộc chat hiện tại thắng mọi thứ.
2. Bộ nguyên tắc này (`AGENTS.md` + `.agents/rules/`) thắng các luật toàn cục hoặc cấp người dùng của công cụ (ví dụ `~/.kiro/steering`, `~/.claude/CLAUDE.md`, user rules của Cursor/Copilot).
3. Trong bộ nguyên tắc, §5 Cơ chế khóa cứng thắng `01` và các file role. Không bao giờ sửa, làm yếu, bỏ qua hay xóa §5, trừ khi người dùng yêu cầu đổi nguyên tắc.

## 2. Khai báo đầu phiên
Trước khi sửa file hoặc chạy lệnh làm đổi code, xuất một dòng; cập nhật dòng này khi đổi pha hoặc đổi role:
```text
[SESSION] Task: <one line> | Tier: S|M|L | Phase: <Explore|Plan|Code|Test|Review|Verify|Release> | Loaded: AGENTS.md, 01, <NN[, NN]> | Key rules: <NN#k, ...> | Verify: <command> | READY|BLOCKED
```
Mức M/L: thêm khung task của 01#1. BLOCKED: nói rõ còn thiếu gì.

## 3. Mức task
| Mức | Khi nào | Bắt buộc |
|---|---|---|
| S | Tối đa 2 file; không đụng auth, secret, thanh toán, migration hay xóa dữ liệu; dễ đảo ngược | Dòng session, một lệnh kiểm chứng thật, báo cáo cuối ngắn |
| M | Nhiều file, hoặc đổi hành vi công khai | Dòng session + khung task, HL-4 lúc bắt đầu và trước commit, test red→green, HL-2 một lần mỗi commit, báo cáo cuối |
| L | Blast radius cao (07#3) hoặc push lên nhánh dùng chung | Như M + HL-5 `APPROVED` trước khi push hoặc merge |

Không chắc: chọn mức cao hơn.

## 4. Nạp và định tuyến
1. Luôn nạp `AGENTS.md` và `.agents/rules/01-general.md`.
2. Thêm role theo file đang sửa hoặc theo pha/task, tối đa 3 file role mỗi pha (không tính 01); khi đổi pha (code → test, review, verify) thì nạp role của pha mới.
3. Chạy nhiều agent: orchestrator ghi tên một role cho mỗi agent trong prompt của nó; agent đó nạp AGENTS.md + 01 + role đó.
4. Mã luật: `NN#k` = luật lõi k của file NN, `NN#QG` = cổng chất lượng của file đó; trích dẫn chúng trong dòng session, rule check và báo cáo.

| # | File (.md) | Role | Nạp khi sửa | Nạp theo pha / task |
|---|---|---|---|---|
| 01 | 01-general | Luật lõi | luôn luôn | luôn luôn |
| 02 | 02-backend | Backend | `**/server/**`, `**/backend/**`, `**/api/**`, `**/services/**`, `**/*.go`, `**/*.java`, `**/*.cs`, `**/*.rb`, `**/*.php` | service, domain logic, job, CLI |
| 03 | 03-test | Kiểm thử & TDD | `**/*.test.*`, `**/*.spec.*`, `**/*_test.*`, `**/test_*.py`, `**/tests/**`, `**/__tests__/**`, `**/e2e/**` | pha Test |
| 04 | 04-devops | CI/CD & hạ tầng | `.github/workflows/**`, `**/.gitlab-ci.yml`, `**/*.tf`, `**/infra/**`, `**/deploy/**`, `**/k8s/**`, `**/helm/**` | CI, deploy, env, infra |
| 05 | 05-docker | Docker | `**/Dockerfile*`, `**/*compose*.yml`, `**/*compose*.yaml`, `**/.dockerignore` | Dockerfile, compose, container |
| 06 | 06-security | Bảo mật | `**/auth/**`, `**/security/**`, `**/.env.example` | auth, secret, ranh giới input, quyền, API công khai |
| 07 | 07-review | Review | — | commit, stacked PR, mô tả PR |
| 08 | 08-agent-verification | Verifier | — | Verify, mức L |
| 09 | 09-frontend | Frontend | `**/*.tsx`, `**/*.jsx`, `**/*.vue`, `**/*.svelte` | component, state, routing, data fetching |
| 10 | 10-ui-ux | UI/UX | `**/*.css`, `**/*.scss`, `**/tokens/**`, `**/theme/**` | layout, token, trạng thái empty/loading/error |
| 11 | 11-accessibility | Khả năng tiếp cận | `**/*.html`, `**/*.tsx`, `**/*.jsx`, `**/*.vue` | mọi thay đổi UI, form, modal, phím tắt |
| 12 | 12-database | Cơ sở dữ liệu | `**/migrations/**`, `**/*.sql`, `**/*.prisma` | schema, query, index, transaction |
| 13 | 13-api-design | Thiết kế API | `**/openapi*.yaml`, `**/openapi*.yml`, `**/openapi*.json`, `**/*.proto`, `**/*.graphql` | REST, GraphQL, gRPC, contract, mã lỗi |
| 14 | 14-documentation | Tài liệu | `**/*.md`, `docs/**` | README, runbook, API docs, ADR; docs/script/config |
| 15 | 15-performance | Hiệu năng | — | độ trễ, RAM/CPU, bundle, Core Web Vitals |
| 16 | 16-observability | Observability | — | log, metric, trace, alert, SLO |
| 17 | 17-mobile | Mobile đa nền tảng (React Native/Expo, Flutter, Kotlin Multiplatform) + luật mobile dùng chung | `**/app.json`, `**/app.config.*`, `**/eas.json`, `**/metro.config.*`, `**/pubspec.yaml`, `**/*.dart`, `**/commonMain/**` | mọi task mobile, lifecycle, offline |
| 18 | 18-data-engineering | Dữ liệu | `**/dags/**`, `**/pipelines/**`, `**/etl/**`, `**/dbt_project.yml` | pipeline, batch/stream, schema dữ liệu |
| 19 | 19-ai-ml-integration | AI/ML | — | prompt, LLM/RAG, vector/graph, eval, guardrail |
| 20 | 20-distributed-architecture | Hệ phân tán | — | microservice, queue, retry, idempotency, consensus |
| 21 | 21-mobile-native | iOS/Android native (Swift/SwiftUI/UIKit, Kotlin/Compose) | `**/*.swift`, `**/*.m`, `**/AndroidManifest.xml`, `**/androidMain/**`, `**/iosMain/**` | HIG/Material, lifecycle native |
| 22 | 22-game-development | Game (Unity/Unreal/Godot) | `**/*.unity`, `**/*.prefab`, `**/*.gd`, `**/*.tscn`, `**/*.uproject` | game loop, frame time, pooling, profiling |
| 23 | 23-embedded-systems | Hệ nhúng | `**/*.ino`, `**/*.ld`, `**/firmware/**`, `**/platformio.ini` | RTOS, HAL, DMA, ISR, bộ nhớ hạn chế |
| 24 | 24-blockchain-smart-contracts | Blockchain | `**/*.sol`, `**/foundry.toml`, `**/hardhat.config.*` | Solidity, EVM, audit, fuzzing/invariant testing, DeFi |
| 25 | 25-red-team-adversarial | Red team | — | pentest được ủy quyền, fuzzing, bypass, prompt injection, chaos |

Tổ hợp hay dùng: sửa bug backend 02+03 · endpoint mới 02+13+06 · UI 09+10+11 · migration schema 12+03 (+20 nếu phân tán) · CI/deploy 04+05 · mobile đa nền tảng 17 (+21 khi đụng code native) (+03) · mobile native 21+17 · hiệu năng 15+16 · tính năng AI/LLM 19+03 · review bảo mật 06 (+25 khi tấn công được ủy quyền) · commit/PR 07 (+08 ở mức L) · docs/script/config 14.

## 5. Cơ chế khóa cứng
### HL-1. Khai báo đầu phiên (PRE-FLIGHT CHECK)
Xuất dòng ở §2 trước mọi thay đổi code. Không có dòng này, danh sách file hay danh sách luật → không được sửa.
### HL-2. Rule check (VIOLATION DETECTOR)
Mức M/L, một lần mỗi đơn vị commit, không phải mỗi lần sửa. Liệt kê các luật chính trong dòng session, NN#QG của các role đã nạp, HL-6 và HL-8: mỗi luật một dòng, PASS | FAIL | NOT VERIFIED, kèm bằng chứng (`lệnh → output` hoặc `file:line`). Không gộp thành một dòng "all pass".
```text
[RULE CHECK] <commit unit, git diff --stat>
- PASS 02#3: `npm test` → 42 passed
- NOT VERIFIED 09#QG: no browser here
```
Một FAIL chuyển sang HL-3 + HL-7.
### HL-3 + HL-7. Sửa, thử lại hoặc dừng (HARD STOP + NO GIVING UP)
- Lỗi trong phạm vi task (lint, marker TODO, test mình vừa viết sai): sửa, chạy lại, ghi log, làm tiếp.
- Bị chặn về kỹ thuật: thử tối đa 3 cách, ghi log từng cách.
- Chỉ dừng chờ người khi: cần nới tiêu chí hoặc sửa/xóa test; hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền); bất cứ việc gì liên quan secret hoặc bảo mật; đã thử hết 3 cách; yêu cầu mơ hồ mà tác động lớn.
- Khi đang dừng: không commit, push hay merge phần việc đó cho tới khi một người viết `OVERRIDE: <luật> — <người duyệt>` (ghi lại override này). Agent không bao giờ tự override cho mình.
- Không bỏ cuộc im lặng: `[STOP] Rule: <ID> | Evidence: <file:line hoặc output> | Done: <việc đã làm> | Tried: <các cách đã thử> | Decision needed: <câu hỏi>`.
### HL-4. Toàn vẹn nguyên tắc (git)
Mức M/L, lúc bắt đầu phiên và trước commit (bắt các sửa đổi âm thầm):
```bash
git diff --quiet HEAD -- AGENTS.md .agents/rules && [ -z "$(git status --porcelain -- AGENTS.md .agents/rules)" ] && echo 'HL-4 MATCH' || echo 'HL-4 MISMATCH'
```
```powershell
git diff --quiet HEAD -- AGENTS.md .agents/rules; $d = $LASTEXITCODE; $u = git status --porcelain -- AGENTS.md .agents/rules; if ($d -eq 0 -and -not $u) { 'HL-4 MATCH' } else { 'HL-4 MISMATCH' }
```
MISMATCH → dừng (HL-3 + HL-7), trừ khi người dùng đã yêu cầu đổi nguyên tắc. Không có git repository → `NOT VERIFIED: không có git repository`. Không bao giờ sửa file nguyên tắc để check này qua.
### HL-5. Verifier độc lập (chỉ mức L)
Theo `08-agent-verification.md`, một verifier ở ngữ cảnh tách biệt nhận diff, spec (khung task hoặc `SPEC.md`) và các lệnh, rồi tự chạy lại test. Log tự báo cáo của agent viết code chỉ để tham khảo.
```text
[VERIFIER VERDICT] Verifier: <agent/model> | Separate context: YES
Inputs: <diff range>, <spec>, <commands>
Reran: <command> → <result>
Findings: <list or none>
VERDICT: APPROVED | REJECTED
```
Không có `APPROVED` → không push hay merge lên nhánh dùng chung. REJECTED, không có phán quyết, hoặc dùng chung ngữ cảnh → dừng (HL-3 + HL-7).
### HL-6. Không commit code dở dang (NO FAKE CODE)
Code được commit không có marker TODO/FIXME/XXX, thân hàm rỗng hoặc chỉ có `pass`/throw NotImplemented, dữ liệu giả hardcode trong code production, hay code bị thay bằng comment dấu ba chấm. Không áp dụng cho: cú pháp hợp lệ (`...` spread/rest/Ellipsis/variadic, `---` trong YAML, Markdown, front matter), test double (stub, mock, fake) trong test, thuộc tính HTML như `placeholder`, tài liệu và file nguyên tắc. Một dòng ngoại lệ đã được duyệt kết thúc bằng `hl6-allow` (scanner của agent-workflow).
### HL-8. Bằng chứng thật hoặc NOT VERIFIED (REAL EVIDENCE ONLY)
Bằng chứng khớp loại thay đổi: code → output test/build; UI → ảnh chụp màn hình hoặc console log; docs → chạy lệnh mẫu hoặc kiểm tra link; config → lệnh validate của nó. Không chạy được thì ghi `NOT VERIFIED: <lý do>`: đây là trạng thái hợp lệ, nhưng không được báo thành công kèm trạng thái này. Tuyên bố không có bằng chứng là FAIL.

**Thứ tự khóa:** S: HL-1 → làm việc → HL-8 → báo cáo. M: HL-4 → HL-1 → làm việc → HL-2 mỗi đơn vị commit → HL-4 → commit. L: như M, rồi HL-5 `APPROVED` → push hoặc merge.

## 6. Luật sống còn
Mỗi file role kết thúc bằng 4 dòng luật sống còn (HL-8, HL-6, không nới tiêu chí, hỏi trước) tóm tắt §5 và không bao giờ thay thế §5.
