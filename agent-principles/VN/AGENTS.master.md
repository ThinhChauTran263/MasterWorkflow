<!-- @principles-v1 @master-agents @domains-25 -->
# AGENTS.md — Bản Đồ Nguyên Tắc Vận Hành AI Agent (25 Miền)

> **Phạm vi áp dụng:** Thả vào thư mục gốc của **mọi dự án**. Đọc file này đầu tiên để giữ cửa sổ ngữ cảnh gọn.
> **Xác nhận bắt buộc đầu phiên:** Trước khi sửa file hoặc chạy lệnh đổi code, xuất đúng dòng:
> `Xác nhận: Đã đọc AGENTS.md | Pha hiện tại: <tên pha> | Đã nạp: 01-general.md + <file con>.`

## Quy trình nạp nguyên tắc (Progressive Disclosure)
1. Đọc `AGENTS.md` đầu tiên, sau đó **luôn nạp `.agents/rules/01-general.md`**.
2. Xác định pha/miền công việc hiện tại và **chỉ mở các file con liên quan** trong bảng dưới đây.
3. Khi chuyển pha (ví dụ từ code sang test, Docker, review hay kiểm chứng), nạp thêm file con của pha mới.

## Bảng định tuyến 25 file con (`.agents/rules/`)

| # | File con | Miền phụ trách | Khi nào bắt buộc mở |
| :-: | :--- | :--- | :--- |
| 01 | `01-general.md` | Luật lõi vận hành | **Luôn mở đầu mọi phiên** |
| 02 | `02-backend.md` | Code & Kiến trúc Backend | Viết/sửa service, domain logic, job, CLI |
| 03 | `03-test.md` | Kiểm thử & TDD | Viết/sửa unit, integration, E2E test |
| 04 | `04-devops.md` | CI/CD, Pipeline & Hạ tầng | Sửa CI workflow, deploy, env, infra |
| 05 | `05-docker.md` | Docker & Container | Viết/sửa Dockerfile, compose, container |
| 06 | `06-security.md` | Bảo mật theo thiết kế | Auth, secret, input boundary, quyền, API công khai |
| 07 | `07-review.md` | PR & Code Review | Tạo commit, chia stacked PR, viết mô tả PR |
| 08 | `08-agent-verification.md` | Agent kiểm chứng độc lập | Chạy subagent/model khác duyệt kết quả trước chốt |
| 09 | `09-frontend.md` | Frontend & Kiến trúc UI | Component, state, routing, data fetching |
| 10 | `10-ui-ux.md` | Thiết kế UI/UX & Design System | Layout, token, trạng thái empty/loading/error |
| 11 | `11-accessibility.md` | Khả năng tiếp cận (a11y) | Mọi thay đổi UI, form, modal, phím tắt |
| 12 | `12-database.md` | Cơ sở dữ liệu & Migration | Schema, query, index, transaction, migration |
| 13 | `13-api-design.md` | Thiết kế API | REST, GraphQL, gRPC, schema contract, error code |
| 14 | `14-documentation.md` | Tài liệu kỹ thuật & ADR | README, runbook, API docs, ADR kiến trúc |
| 15 | `15-performance.md` | Hiệu năng & Tối ưu hóa | Tối ưu độ trễ, RAM/CPU, bundle, Core Web Vitals |
| 16 | `16-observability.md` | Logging, Metrics, Tracing & SRE | Log có cấu trúc, metric, trace, alert, SLO |
| 17 | `17-mobile.md` | Phát triển Mobile (Android/iOS) | App Android/iOS/cross-platform, lifecycle, offline |
| 18 | `18-data-engineering.md` | Kỹ thuật dữ liệu (ETL/Pipeline) | Data pipeline, batch/stream, schema dữ liệu |
| 19 | `19-ai-ml-integration.md` | Tích hợp AI/ML, RAG & Evals | Prompt, LLM/RAG, vector/graph, eval, guardrail |
| 20 | `20-distributed-architecture.md` | Kiến trúc hệ phân tán | Microservice, queue, retry, idempotency, consensus |
| 21 | `21-mobile-native.md` | Phát triển Mobile Native (iOS/Android) | App iOS (Swift/SwiftUI/UIKit), Android (Kotlin/Compose), HIG/Material, lifecycle |
| 22 | `22-game-development.md` | Phát triển Game (Unity/Unreal/Godot) | Gameplay, game loop, frame time, object pooling, profiling engine |
| 23 | `23-embedded-systems.md` | Hệ thống nhúng (Firmware/RTOS/Vi điều khiển) | Firmware, RTOS, HAL, DMA, ngắt/ISR, bộ nhớ hạn chế |
| 24 | `24-blockchain-smart-contracts.md` | Blockchain & Smart Contract | Solidity, EVM, kiểm toán bảo mật, formal verification, an toàn DeFi |
| 25 | `25-red-team-adversarial.md` | Red Team & Kiểm thử bảo mật đối kháng | Red team, penetration test, fuzzing, bypass, prompt injection, chaos/fault injection |

## Cơ chế khóa cứng (Hard Locks)

> **Bắt buộc cho mọi phiên và mọi file nguyên tắc:** 8 cơ chế khóa cứng dưới đây là đặc tả chuẩn, có thẩm quyền cao nhất. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này. Mỗi file con `01`..`25` cũng chứa bản rút gọn tự đủ của 8 cơ chế này; nếu có khác biệt, bản trong `AGENTS.md` được ưu tiên.

### HL-1. PRE-FLIGHT CHECK (Kiểm tra trước khi chạy)
Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc và các luật cụ thể từ những file đó áp dụng cho task hiện tại.
Định dạng xuất bắt buộc:
```text
[PRE-FLIGHT CHECK]
Task: <mô tả ngắn task hiện tại>
File nguyên tắc đã đọc:
- AGENTS.md (SHA-256: <hash>)
- .agents/rules/01-general.md (SHA-256: <hash>)
- .agents/rules/<file con liên quan>.md (SHA-256: <hash>)
Luật áp dụng:
- AGENTS.md §HL-1..HL-8: Cơ chế khóa cứng
- 01-general.md §Luật lõi #<n>: <trích luật>
- <file con>.md §Luật lõi #<n>: <trích luật>
Kết quả: READY | BLOCKED
```
Nếu thiếu danh sách file hoặc danh sách luật áp dụng → **KHÔNG ĐƯỢC** sửa code.

### HL-2. VIOLATION DETECTOR (Bộ phát hiện vi phạm)
Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng) trước khi tiếp tục.
Định dạng xuất bắt buộc:
```text
[VIOLATION DETECTOR] diff #<n> (<git diff --stat rút gọn>)
- [PASS] <file> §<luật>: <bằng chứng: lệnh + output thật / file:line>
- [FAIL] <file> §<luật>: <bằng chứng vi phạm: file:line + nội dung>
- [...] Cổng chất lượng của <file con>: PASS | FAIL — <bằng chứng>
Tổng: <số PASS>/<tổng số luật> PASS — Kết luận: ALL PASS | VIOLATION
```
Cấm gộp thành một dòng "all pass"; cấm tiếp tục khi chưa xuất kết quả cho từng luật.

### HL-3. HARD STOP (Dừng cứng)
Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm và chờ con người override tường minh.
Định dạng xuất bắt buộc:
```text
[HARD STOP]
Luật vi phạm: <file> §<luật>
Bằng chứng: <file:line / output>
Trạng thái: commit=BLOCKED | push=BLOCKED | merge=BLOCKED
Đang chờ human override tường minh. Agent không được tự tiếp tục.
```
Chỉ khi con người trả lời override tường minh (ví dụ `OVERRIDE: <luật> — <người phê duyệt>`) agent mới được tiếp tục, và phải ghi override đó vào báo cáo. Agent không được tự cấp override cho chính mình.

### HL-4. Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash)
Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp ngay **đầu phiên**, rồi xác minh lại **trước khi commit**, để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào.
Lệnh đầu phiên (ghi kết quả vào `.agents/locks/principles.sha256`):
```bash
mkdir -p .agents/locks && sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
```
Lệnh xác minh trước commit:
```bash
sha256sum -c .agents/locks/principles.sha256
```
Định dạng log bắt buộc:
```text
[CHECKSUM] đầu phiên | trước commit
- AGENTS.md: <sha256 đầu phiên> | <sha256 trước commit> | MATCH | MISMATCH
- .agents/rules/01-general.md: <sha256 đầu phiên> | <sha256 trước commit> | MATCH | MISMATCH
- .agents/rules/<file con đã nạp>.md: <sha256 đầu phiên> | <sha256 trước commit> | MATCH | MISMATCH
```
Bất kỳ `MISMATCH` hoặc thiếu hash nào = `FAIL` → HARD STOP. Agent **KHÔNG ĐƯỢC** sửa file nguyên tắc hay file hash trong phiên để làm cho hash khớp lại, trừ khi con người yêu cầu sửa nguyên tắc một cách tường minh.

### HL-5. Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract)
Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật, các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`.
Đầu vào bắt buộc giao cho verifier:
- `git diff` và `git status`
- log `[PRE-FLIGHT CHECK]`
- log `[VIOLATION DETECTOR]` từng luật
- log `[CHECKSUM]` đầu phiên và trước commit
- output test/lệnh chạy thật
Phán quyết bắt buộc:
```text
[INDEPENDENT VERIFIER VERDICT]
Verifier: <tên agent/model> | Ngữ cảnh tách biệt: YES | NO
Diff đã kiểm tra: YES | NO
Luật: ALL PASS | CÒN FAIL (<liệt kê>)
Checksum: MATCH | MISMATCH
Test thật: <lệnh + output tóm tắt>
VERDICT: APPROVED | REJECTED
```
Không có `APPROVED` tường minh → cấm `git push`. `REJECTED`, thiếu phán quyết hoặc verifier dùng chung ngữ cảnh với agent viết code → HARD STOP.

### HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE)
Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.

### HL-7. NO GIVING UP (Cấm bỏ cuộc)
Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im, hay trả lượt khi chưa hoàn thành task; nếu gặp điểm chặn phải chủ động thử các hướng tiếp cận thay thế khác và báo cáo tiến độ rõ ràng, tuyệt đối không tự ý bỏ cuộc. Chỉ được dừng khi đã chứng minh chạm giới hạn cứng ngoài tầm kiểm soát và báo rõ toàn bộ hướng đã thử.

### HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật)
Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả nếu không có bằng chứng chạy thật ở runtime (output test thật, log chạy ứng dụng thật, ảnh chụp màn hình hoặc lệnh kiểm chứng thực tế); mọi tuyên bố thiếu bằng chứng đều là vi phạm `FAIL` → HARD STOP.

**Thứ tự khóa bắt buộc:** Checksum đầu phiên (HL-4) → PRE-FLIGHT CHECK (HL-1) → làm việc; sau mỗi diff: VIOLATION DETECTOR (HL-2) → nếu có `FAIL` thì HARD STOP (HL-3) → xác minh lại Checksum trước commit (HL-4) → commit chỉ khi mọi luật `PASS` → Independent Verifier `APPROVED` (HL-5) → mới được `git push`.
