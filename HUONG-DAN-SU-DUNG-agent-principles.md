# HƯỚNG DẪN SỬ DỤNG — Hệ thống Nguyên tắc AI Agent (agent-principles)

> Hướng dẫn cài đặt, sử dụng và bảo trì bộ nguyên tắc `agent-principles` (25 miền, 8 cơ chế khóa cứng `HL-1` → `HL-8`). Bản tiếng Anh tương ứng: `USAGE-GUIDE.md`.

**Mục lục:** 1. Hệ thống là gì & Mục đích · 2. Cấu trúc thư mục · 3. Cách cài đặt vào dự án mới · 4. Cách dùng Form khởi động phiên · 5. Cách 8 cơ chế khóa cứng hoạt động · 6. Cách thêm miền / file con mới · 7. Cách Agent Kiểm chứng Độc lập hoạt động · 8. Cách cập nhật nguyên tắc khi có chuyên gia / chuẩn mới · 9. Tag cố định & Cổng Linter / CI cho Deploy Token

---

## 1. Hệ thống là gì & Mục đích

`agent-principles` là bộ file Markdown quy định cách một AI agent (Claude Code, Cursor, Gemini CLI, Codex…) phải làm việc trong dự án. Hệ thống có ba lớp:

- **File gốc `AGENTS.md` / `AGENTS.en.md`:** bản đồ định tuyến 25 file con (khi nào mở file nào) và đặc tả đầy đủ, có thẩm quyền cao nhất của 8 cơ chế khóa cứng.
- **25 file con theo miền (`01-general.md` → `25-red-team-adversarial.md`):** mỗi file là chuẩn kỹ thuật của một miền, dựa trên kỹ thuật của các chuyên gia/tổ chức được trích dẫn, kèm bản rút gọn tự đủ của 8 khóa cứng.
- **8 cơ chế khóa cứng (`HL-1` → `HL-8`):** các chốt kiểm tra bắt buộc, lặp lại trong mọi file nguyên tắc.

**Mục đích:**
1. **Progressive Disclosure (nạp dần theo nhu cầu):** agent đọc `AGENTS.md` trước, **luôn nạp `01-general.md`**, rồi chỉ mở file con liên quan tới pha hiện tại; khi chuyển pha (code → test, Docker, review, kiểm chứng) thì nạp thêm file của pha mới.
2. **Loại bỏ phình ngữ cảnh (context bloat):** không nhồi cả 25 miền vào mỗi phiên; chỉ giữ luật đang áp dụng, tiết kiệm token và giảm việc agent bỏ sót luật quan trọng.
3. **Ép chuẩn kỹ thuật có chuyên gia bảo chứng:** mỗi luật gắn với kỹ thuật của chuyên gia/tổ chức cụ thể và được kiểm tra bằng bằng chứng chạy thật, không dựa vào lời tự nhận.

---

## 2. Cấu trúc thư mục

```text
agent-principles/
├── HUONG-DAN-SU-DUNG.md            ← hướng dẫn này (Tiếng Việt)
├── USAGE-GUIDE.md                  ← bản tiếng Anh
├── VN/                             ← 28 file (Tiếng Việt)
│   ├── AGENTS.md                   ← file gốc: bảng định tuyến 25 miền + HL-1..HL-8
│   ├── 01-general.md               ← luật lõi, luôn nạp
│   ├── 02-backend.md … 20-distributed-architecture.md
│   ├── 21-mobile-native.md
│   ├── 22-game-development.md
│   ├── 23-embedded-systems.md
│   ├── 24-blockchain-smart-contracts.md
│   ├── 25-red-team-adversarial.md  ← file con cao nhất hiện tại
│   ├── roles-catalog.md            ← danh mục 47 vai trò kỹ thuật
│   └── prompt-template.md          ← Form khởi động phiên (mẫu prompt 6 phần)
└── EN/                             ← 27 file (Tiếng Anh)
    ├── AGENTS.en.md                ← file gốc tiếng Anh
    ├── 01-general.en.md … 25-red-team-adversarial.en.md   ← 25 file con
    └── roles-catalog.en.md         ← danh mục 47 vai trò (không có prompt template riêng)
```

| Thành phần | Số lượng |
| :--- | :---: |
| File con `VN/` (`01-general.md` → `25-red-team-adversarial.md`) | 25 |
| File con `EN/` (`01-general.en.md` → `25-red-team-adversarial.en.md`) | 25 |
| Tổng file `VN/` (25 con + `AGENTS.md` + `roles-catalog.md` + `prompt-template.md`) | 28 |
| Tổng file `EN/` (25 con + `AGENTS.en.md` + `roles-catalog.en.md`) | 27 |
| Vai trò trong `roles-catalog.md` / `roles-catalog.en.md` | 47 |

> Lưu ý: đầu `roles-catalog.md` còn ghi "Bảng Tra Cứu 20 Miền Nguyên Tắc" từ phiên bản cũ; số miền hiện tại là **25**.

Khi cài vào dự án: `AGENTS.md` đặt ở **gốc dự án**, các file con đặt trong `.agents/rules/` (đúng đường dẫn bảng định tuyến tham chiếu), checksum lưu ở `.agents/locks/principles.sha256`.

---

## 3. Cách cài đặt vào dự án mới

Hai cách: **Copy** (bản sao độc lập, nên commit vào repo) hoặc **Symlink** (liên kết tới bộ gốc, dự án tự nhận cập nhật). Ví dụ cài bản **Tiếng Việt**; với bản tiếng Anh, thay `VN` → `EN`, `AGENTS.md` → `AGENTS.en.md` và dùng các file `.en.md`.

### 3.1. Copy — Windows PowerShell
```powershell
cd D:\Projects\VibeGraph
$src = "D:\VibeCodeProject\Nguyentatlamviec\agent-principles\VN"
New-Item -ItemType Directory -Force .agents\rules, .agents\locks | Out-Null
Copy-Item "$src\AGENTS.md" .\AGENTS.md
Copy-Item "$src\[0-9][0-9]-*.md" .agents\rules\
Copy-Item "$src\roles-catalog.md", "$src\prompt-template.md" .agents\
(Get-ChildItem .agents\rules\*.md).Count      # kỳ vọng: 25
```

### 3.2. Copy — Linux / macOS
```bash
cd ~/Projects/VibeGraph
SRC=/path/to/agent-principles/VN
mkdir -p .agents/rules .agents/locks
cp "$SRC/AGENTS.md" ./AGENTS.md
cp "$SRC"/[0-9][0-9]-*.md .agents/rules/
cp "$SRC/roles-catalog.md" "$SRC/prompt-template.md" .agents/
ls .agents/rules/*.md | wc -l                # kỳ vọng: 25
```

### 3.3. Symlink — Windows PowerShell
Cần bật **Developer Mode** hoặc chạy PowerShell với quyền Administrator.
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

### 3.5. Nối vào công cụ AI để tự nạp `AGENTS.md`
Mỗi công cụ tự nạp file hướng dẫn riêng khi bắt đầu phiên. Tạo các file con trỏ sau để công cụ nào cũng dẫn agent về `AGENTS.md`.

**Claude Code — `CLAUDE.md`** (hỗ trợ import bằng cú pháp `@đường-dẫn`):
```markdown
@AGENTS.md

Trước khi sửa code: chạy checksum HL-4, xuất [PRE-FLIGHT CHECK] và tuân thủ HL-1 → HL-8.
```

**Gemini CLI — `GEMINI.md`:**
```markdown
Đọc và tuân thủ AGENTS.md (bảng định tuyến 25 miền + HL-1 → HL-8) trước mọi thay đổi.
File con nằm trong .agents/rules/. Form giao việc: .agents/prompt-template.md.
```
Hoặc cho Gemini CLI nạp thẳng `AGENTS.md` qua `.gemini/settings.json`:
```json
{ "context": { "fileName": ["AGENTS.md", "GEMINI.md"] } }
```

**Cursor — `.cursor/rules/agent-principles.mdc`:**
```markdown
---
description: Nạp hệ nguyên tắc agent-principles
alwaysApply: true
---
Luôn đọc AGENTS.md ở gốc dự án trước khi sửa code, luôn nạp .agents/rules/01-general.md,
sau đó chỉ mở file con theo bảng định tuyến. Tuân thủ HL-1 → HL-8.
```

**Chặn cứng bằng hook (khuyến nghị):** file tự nạp vẫn chỉ là chỉ dẫn. Để chặn thật, cấu hình hook của công cụ (ví dụ hook `PreToolUse` / `Stop` của Claude Code trong `.claude/settings.json`) chạy `sha256sum -c .agents/locks/principles.sha256` và từ chối sửa file / kết thúc phiên khi kiểm tra thất bại hoặc thiếu log `[PRE-FLIGHT CHECK]`.

Tạo checksum đầu tiên rồi commit:
```bash
sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
git add AGENTS.md CLAUDE.md GEMINI.md .cursor .agents
git commit -m "chore: install agent-principles"
```

---

## 4. Cách dùng Form khởi động phiên để ép Agent nạp đúng file

Form khởi động phiên là `VN/prompt-template.md` — **Mẫu Prompt 6 Phần**: (1) Mục tiêu, (2) Quy trình bắt buộc Explore → Test-first → Code → Self-review, (3) Tiêu chí Đậu/Rớt, (4) Bằng chứng cần nộp, (5) Manh mối, (6) Ràng buộc & Escape Hatch.

**Các bước:**
1. Sao chép `prompt-template.md`.
2. Điền **Pha hiện tại** và **File nguyên tắc cần nạp** theo bảng định tuyến trong `AGENTS.md`.
3. Điền tiêu chí Đậu/Rớt đo được, đường dẫn file và lệnh test thật.
4. Gửi form làm tin nhắn đầu tiên của phiên.
5. Kiểm tra phản hồi đầu tiên: phải có dòng xác nhận đầu phiên và khối `[PRE-FLIGHT CHECK]` đúng file. Thiếu → không chấp nhận thay đổi code.

**Ví dụ đã điền (VibeGraph — backend Java Maven):**
```text
## 1. Mục tiêu
- Kết quả cần đạt: GET /api/graphs/{id} trả 404 (không phải 500) khi id không tồn tại.
- Bối cảnh: VibeGraph — backend Java Maven.
- Pha hiện tại: Code
- File nguyên tắc cần nạp: AGENTS.md + .agents/rules/01-general.md + .agents/rules/02-backend.md + .agents/rules/13-api-design.md
## 2. Quy trình: PRE-FLIGHT CHECK → Explore → Plan → Test-first (Red) → Code (Green) → Self-review → Chốt
## 3. Tiêu chí Đậu/Rớt
- [ ] Đậu: id không tồn tại → HTTP 404 kèm body lỗi JSON có mã lỗi.
- [ ] Đậu: mvn test xanh toàn bộ, không flaky.
- [ ] Rớt: response của id hợp lệ bị thay đổi (regression).
## 4. Bằng chứng cần nộp
- [PRE-FLIGHT CHECK], [CHECKSUM] đầu phiên/trước commit, output mvn test (fail trước → pass sau),
  git diff, [VIOLATION DETECTOR] từng luật, [INDEPENDENT VERIFIER VERDICT] = APPROVED.
## 5. Manh mối
- File: backend/src/main/java/.../GraphController.java, GraphService.java
- Lệnh test: mvn -q test
## 6. Ràng buộc & Escape Hatch
- Bất biến: không đổi contract của endpoint khác. Hard Locks: có FAIL → HARD STOP.
```

**Phản hồi đầu phiên agent bắt buộc xuất:**
```text
Xác nhận: Đã đọc AGENTS.md | Pha hiện tại: Code | Đã nạp: 01-general.md + 02-backend.md + 13-api-design.md.

[PRE-FLIGHT CHECK]
Task: GET /api/graphs/{id} trả 404 khi id không tồn tại
File nguyên tắc đã đọc:
- AGENTS.md (SHA-256: <hash>)
- .agents/rules/01-general.md (SHA-256: <hash>)
- .agents/rules/02-backend.md (SHA-256: <hash>)
- .agents/rules/13-api-design.md (SHA-256: <hash>)
Luật áp dụng:
- AGENTS.md §HL-1..HL-8: Cơ chế khóa cứng
- 01-general.md §Luật lõi #4: Không coi "compile qua" là bằng chứng
- 02-backend.md §Luật lõi #2: Tách domain logic khỏi I/O
- 13-api-design.md §Luật lõi #<n>: <trích luật về mã lỗi>
Kết quả: READY
```
Nếu kết quả là `BLOCKED`, thiếu danh sách file hoặc thiếu luật áp dụng → theo `HL-1`, agent **không được** sửa code.

---

## 5. Cách 8 cơ chế khóa cứng (HL-1 → HL-8) hoạt động thực tế

**Thứ tự khóa bắt buộc:** Checksum đầu phiên (`HL-4`) → PRE-FLIGHT CHECK (`HL-1`) → làm việc; sau mỗi diff: VIOLATION DETECTOR (`HL-2`) → nếu có `FAIL` thì HARD STOP (`HL-3`) → xác minh lại Checksum trước commit (`HL-4`) → commit chỉ khi mọi luật `PASS` → Independent Verifier `APPROVED` (`HL-5`) → mới được `git push`. `HL-6`, `HL-7`, `HL-8` áp dụng xuyên suốt.

| Khóa | Tên | Khi nào | Agent phải làm gì | Vi phạm dẫn tới |
| :--- | :--- | :--- | :--- | :--- |
| HL-1 | PRE-FLIGHT CHECK | Trước mọi thay đổi code | Liệt kê file đã đọc (kèm SHA-256) + luật áp dụng | Không được sửa code |
| HL-2 | VIOLATION DETECTOR | Sau mỗi diff | `PASS`/`FAIL` cho **từng** luật kèm bằng chứng | Cấm tiếp tục |
| HL-3 | HARD STOP | Khi có luật `FAIL` | Dừng, chặn commit/push/merge, chờ human override | Commit/push/merge bị chặn |
| HL-4 | Checksum / Hash | Đầu phiên + trước commit | Ghi và so khớp SHA-256 file nguyên tắc | `MISMATCH` → HARD STOP |
| HL-5 | Independent Verifier | Trước `git push` | Agent độc lập trả `APPROVED`/`REJECTED` | Không `APPROVED` → cấm push |
| HL-6 | KHÔNG FAKE CODE / KHÔNG HASH CODE | Mọi dòng commit | Không placeholder, stub, `TODO`, `...`, `---`, ký tự lặp | `FAIL` → HARD STOP |
| HL-7 | NO GIVING UP | Khi gặp điểm chặn | Thử hướng thay thế, báo tiến độ | Bỏ cuộc = vi phạm |
| HL-8 | REAL EVIDENCE ONLY | Mọi báo cáo kết quả | Kèm output test / log / ảnh chụp thật | Thiếu bằng chứng = `FAIL` |

### HL-1. PRE-FLIGHT CHECK
Xem mẫu ở Mục 4. Khối phải có đủ: "File nguyên tắc đã đọc", "Luật áp dụng", "Kết quả: READY | BLOCKED".

### HL-2. VIOLATION DETECTOR
```text
[VIOLATION DETECTOR] diff #1 (2 files changed, 14 insertions(+), 3 deletions(-))
- [PASS] 01-general.md §Luật lõi #4: mvn -q test → Tests run: 42, Failures: 0
- [PASS] 02-backend.md §Luật lõi #2: GraphService.java:58 ném GraphNotFoundException, controller ánh xạ sang 404
- [PASS] 13-api-design.md §Luật lõi #<n>: GraphControllerNotFoundTest xác nhận body lỗi JSON
- [PASS] Cổng chất lượng của 02-backend.md: PASS — mvn -q verify không có warning
Tổng: 4/4 PASS — Kết luận: ALL PASS
```
Cấm gộp thành một dòng "all pass".

### HL-3. HARD STOP
```text
[HARD STOP]
Luật vi phạm: AGENTS.md §HL-6 KHÔNG FAKE CODE / KHÔNG HASH CODE
Bằng chứng: GraphService.java:71 // TODO handle missing graph
Trạng thái: commit=BLOCKED | push=BLOCKED | merge=BLOCKED
Đang chờ human override tường minh. Agent không được tự tiếp tục.
```
Chỉ tiếp tục khi con người trả lời dạng `OVERRIDE: <luật> — <người phê duyệt>`; agent không được tự cấp override và phải ghi override vào báo cáo.

### HL-4. Checksum / Hash
```bash
mkdir -p .agents/locks && sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256   # đầu phiên
sha256sum -c .agents/locks/principles.sha256                                                          # trước commit
```
```text
AGENTS.md: OK
.agents/rules/01-general.md: OK
.agents/rules/02-backend.md: OK

[CHECKSUM] trước commit
- AGENTS.md: <sha256 đầu phiên> | <sha256 trước commit> | MATCH
- .agents/rules/02-backend.md: <sha256 đầu phiên> | <sha256 trước commit> | MATCH
```
Windows không có `sha256sum`: dùng `Get-FileHash -Algorithm SHA256 AGENTS.md, .agents\rules\*.md` (hoặc Git Bash). Agent không được sửa file nguyên tắc hay file hash để làm hash khớp lại.

### HL-5. Independent Verifier Agent Contract — xem Mục 7.

### HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE)
Cấm cả hai dạng: (1) placeholder, stub, `TODO`/`FIXME`, dấu ba chấm `...`, nội dung giả/mẫu; (2) dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp. Mọi dòng commit phải là code thật, chạy được, đạt chuẩn production, không ngoại lệ.
```bash
git diff --cached | grep -nE '^\+.*(TODO|FIXME|\.\.\.|placeholder|stub)'
git diff --cached | grep -nE '^\+\s*-{3,}\s*$'
# Không in dòng nào = không phát hiện vi phạm HL-6 (vẫn cần test thật theo HL-8)
```

### HL-7. NO GIVING UP (Cấm bỏ cuộc)
Không dừng giữa chừng, đứng im hay trả lượt khi chưa xong; bị chặn thì thử hướng thay thế và báo tiến độ:
```text
[TIẾN ĐỘ] Integration test lỗi vì thiếu Docker cho testcontainers → đã thử: (1) H2 in-memory, (2) khởi động Docker local. Đang tiếp tục với hướng (2).
```
Chỉ được dừng khi chứng minh chạm giới hạn cứng ngoài tầm kiểm soát và liệt kê toàn bộ hướng đã thử.

### HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật)
- Sai: `Đã sửa xong, tất cả test đều pass.`
- Đúng:
```text
$ mvn -q test
[INFO] Tests run: 42, Failures: 0, Errors: 0, Skipped: 0
[INFO] BUILD SUCCESS
```
Bằng chứng hợp lệ: output test thật, log chạy ứng dụng thật, ảnh chụp màn hình, output lệnh kiểm chứng thật. Tuyên bố thiếu bằng chứng = `FAIL` → HARD STOP.

---

## 6. Cách thêm một miền / file con mới (ví dụ file 26-...)

1. **Chọn số và tên:** số kế tiếp là `26`: `26-<ten-mien>.md` (VN) và `26-<ten-mien>.en.md` (EN).
2. **Viết file VN theo đúng cấu trúc các file hiện có:**
```markdown
# 26 — <Tên miền>
> **Quan hệ với `<file liên quan>.md`:** <nếu chồng lấn miền có sẵn, nêu rõ ranh giới>
- **Chuyên gia & Kỹ thuật:** <Chuyên gia/tổ chức> (<kỹ thuật cụ thể>), <...>
- **Luật lõi:**
  1. <luật kiểm chứng được>
  2. <...>
- **Quy trình bắt buộc:** <bước 1> → <bước 2> → <...>
- **Cổng chất lượng:** <điều kiện đậu đo được>
- **Anti-pattern:** <các lỗi thường gặp>

## Cơ chế khóa cứng (Hard Locks)
<chép nguyên mục Hard Locks rút gọn từ một file con hiện có, ví dụ 25-red-team-adversarial.md,
 rồi thay số/tên file và các luật trích dẫn bằng luật của file 26>
```
3. **Viết bản EN tương ứng** cùng cấu trúc: `Experts & Techniques`, `Core laws`, `Mandatory workflow`, `Quality gates`, `Anti-patterns`, `## Hard Locks`. Hai bản phải tương đương (parity) và đủ 8 khóa; `HL-6` ghi `KHÔNG FAKE CODE / KHÔNG HASH CODE` (VN) / `NO FAKE CODE / NO HASH CODE` (EN).
4. **Cập nhật cả hai bảng định tuyến:** thêm dòng `26` vào `VN/AGENTS.md` và `EN/AGENTS.en.md`; sửa "25 Miền" / "25 Domains" thành 26.
5. **Đồng bộ bản gốc** tại `D:\VibeCodeProject\Nguyentatlamviec` nếu bạn giữ bản sao ở đó.
6. **Tạo lại checksum** trong từng dự án đã cài (do con người làm hoặc yêu cầu tường minh):
```bash
sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
sha256sum -c .agents/locks/principles.sha256
```
7. **Kiểm tra số lượng:**
```bash
ls VN/[0-9][0-9]-*.md | wc -l        # kỳ vọng: 26
ls EN/[0-9][0-9]-*.en.md | wc -l     # kỳ vọng: 26
grep -L 'HL-8' VN/[0-9]*.md EN/[0-9]*.md   # kỳ vọng: không in file nào
```

---

## 7. Cách Agent Kiểm chứng Độc lập (HL-5) hoạt động

Independent Verifier là một agent hoặc model **khác**, chạy trong **cửa sổ ngữ cảnh tách biệt** với agent viết code, để người viết không tự chấm bài của mình. Quy tắc chi tiết nằm trong `08-agent-verification.md`.

1. Agent viết code hoàn tất: mọi luật `PASS`, checksum `MATCH`, đã commit nhưng **chưa push**.
2. Khởi chạy verifier trong phiên/subagent mới; **không** chuyển lịch sử hội thoại của agent viết code.
3. Giao đúng các đầu vào bắt buộc:
   - `git diff` và `git status`
   - log `[PRE-FLIGHT CHECK]`
   - log `[VIOLATION DETECTOR]` từng luật
   - log `[CHECKSUM]` đầu phiên và trước commit
   - output test/lệnh chạy thật
4. Verifier tự đọc diff, tự chạy lại test nếu cần, đối chiếu từng luật (gồm `HL-6` và `HL-8`).
5. Verifier trả phán quyết theo mẫu bắt buộc:
```text
[INDEPENDENT VERIFIER VERDICT]
Verifier: <tên agent/model> | Ngữ cảnh tách biệt: YES | NO
Diff đã kiểm tra: YES | NO
Luật: ALL PASS | CÒN FAIL (<liệt kê>)
Checksum: MATCH | MISMATCH
Test thật: <lệnh + output tóm tắt>
VERDICT: APPROVED | REJECTED
```
6. **Chỉ khi `VERDICT: APPROVED`** mới được `git push`. `REJECTED`, thiếu phán quyết, hoặc verifier dùng chung ngữ cảnh với agent viết code → HARD STOP; sửa lỗi rồi gửi kiểm chứng lại.

---

## 8. Cách cập nhật nguyên tắc khi tìm thấy chuyên gia / chuẩn mới

1. **Xác minh nguồn gốc (primary source):** mở trang chính thức của chuyên gia/tổ chức (tài liệu chuẩn, sách, bài viết gốc); ghi URL và đóng góp cụ thể. Không thêm chuyên gia chỉ dựa trên tóm tắt bên thứ ba.
2. **Chọn miền phù hợp** trong `01`–`25` (hoặc tạo miền mới theo Mục 6).
3. **Cập nhật bản VN:** thêm vào dòng `Chuyên gia & Kỹ thuật`; nếu cần, bổ sung luật lõi, cổng chất lượng, anti-pattern liên quan.
4. **Cập nhật bản EN tương ứng** với nội dung tương đương.
5. **Không sửa mục Hard Locks** trừ khi bạn yêu cầu tường minh; nếu sửa, phải đồng bộ `AGENTS.md`, `AGENTS.en.md` và mọi file con.
6. **Tạo lại checksum** (`HL-4` cấm agent tự sửa file hash, nên việc này do con người làm hoặc yêu cầu tường minh):
```bash
sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256
```
7. **Chạy kiểm tra hồi quy nhanh** từ thư mục `agent-principles/`:
```bash
ls VN/*.md | wc -l                                   # kỳ vọng: 28
ls EN/*.md | wc -l                                   # kỳ vọng: 27
for p in 'PRE-FLIGHT CHECK' 'VIOLATION DETECTOR' 'HARD STOP' 'SHA-256' 'APPROVED' 'HL-6' 'HL-7' 'HL-8'; do
  printf "%s VN:%s EN:%s\n" "$p" "$(grep -l "$p" VN/[0-9]*.md VN/AGENTS.md | wc -l)" \
                                  "$(grep -l "$p" EN/[0-9]*.md EN/AGENTS.en.md | wc -l)"
done                                                 # kỳ vọng: mỗi dòng VN:26 EN:26
grep -l 'NO FAKE CODE / NO HASH CODE' VN/*.md EN/*.md | wc -l   # kỳ vọng: 52
diff <(ls VN | sed 's/\.md$//' | grep -v prompt-template | sort) \
     <(ls EN | sed 's/\.en\.md$//; s/\.md$//' | sort)   # kỳ vọng: không có khác biệt
```
   (Các file con ghi khóa `HL-1` → `HL-5` bằng tên, ví dụ "PRE-FLIGHT CHECK", nên vòng lặp trên dò theo tên.)
8. **Commit thay đổi nguyên tắc** kèm nguồn đã xác minh, rồi để Independent Verifier duyệt như mọi thay đổi khác.


---

## 9. Tag cố định (Fixed Tags) & Cổng Linter / CI cho Deploy Token

Mỗi file nguyên tắc mang một **tag cố định** ở **dòng 1**, dưới dạng HTML comment (không hiển thị khi render Markdown, nhưng linter và CI đọc được). Linter và CI dùng các tag này để xác minh bộ nguyên tắc còn nguyên vẹn, đúng phiên bản trước khi cho phép commit, build hoặc deploy.

### 9.1. Định dạng tag cố định

| File | Tag bắt buộc ở dòng 1 |
|---|---|
| `VN/AGENTS.md`, `EN/AGENTS.en.md` (master) | `<!-- @principles-v1 @master-agents @domains-25 -->` |
| File con `NN-<slug>.md` (VN) và `NN-<slug>.en.md` (EN), `01`–`25` | `<!-- @principles-v1 @skill-NN-<slug> -->` |

Ví dụ: `01-general.md` và `01-general.en.md` đều có `<!-- @principles-v1 @skill-01-general -->`; `25-red-team-adversarial.md` và `25-red-team-adversarial.en.md` đều có `<!-- @principles-v1 @skill-25-red-team-adversarial -->`.

Ý nghĩa từng thành phần:
- `@principles-v1`: phiên bản của bộ nguyên tắc; đổi khi định dạng tag hoặc bộ nguyên tắc thay đổi lớn.
- `@master-agents`: đánh dấu file master chứa bảng định tuyến.
- `@domains-25`: số miền hiện có; khi thêm miền mới phải tăng số này trong cả hai file master.
- `@skill-NN-<slug>`: định danh miền, phải khớp chính xác tên file (không tính đuôi `.md` / `.en.md`).

Tổng cộng **52 file** mang tag: 2 master + 25 file con VN + 25 file con EN.

### 9.2. Linter `scripts/verify-principle-tags.sh` (chạy local & `pre-commit`)

Script bash kiểm tra:
1. `AGENTS.md` (và `AGENTS.en.md` nếu có) có đúng `<!-- @principles-v1 @master-agents @domains-25 -->` ở dòng 1.
2. Mọi file con `01`–`25` có đúng `<!-- @principles-v1 @skill-NN-<slug> -->` khớp tên file ở dòng 1, và đủ cả 25 miền.

Script tự nhận diện hai kiểu thư mục: thư mục dự án (có `AGENTS.md` + `.agents/rules/`) hoặc thư mục `agent-principles/` (có `VN/` + `EN/`). Thoát `0` chỉ khi **tất cả** tag khớp; nếu thiếu hoặc sai tag, in lỗi rõ ràng ra `stderr` và thoát `1`.

```bash
bash scripts/verify-principle-tags.sh .                      # trong thư mục dự án
bash scripts/verify-principle-tags.sh /duong/dan/agent-principles   # trong bộ nguồn
```

Gắn vào Git `pre-commit` để chặn commit khi tag thiếu hoặc sai:
```bash
cat > .git/hooks/pre-commit <<'HOOK'
#!/usr/bin/env bash
bash scripts/verify-principle-tags.sh . || { echo "Commit bị chặn: tag nguyên tắc thiếu hoặc sai."; exit 1; }
HOOK
chmod +x .git/hooks/pre-commit
```

### 9.3. CI `agent-quality-gates.yml` chặn build / deploy

Workflow `.github/workflows/agent-quality-gates.yml` có job **`principle-tag-gate`** chạy:
- `bash scripts/verify-principle-tags.sh .` (tag cố định),
- `sha256sum -c .agents/locks/principles.sha256` khi có lockfile (`HL-4`),
- quét diff tìm vi phạm `HL-6` (NO FAKE CODE / NO HASH CODE).

Job **`deploy`** khai báo `needs: [principle-tag-gate, quality-gates]` và kiểm tra lại tag một lần nữa trước khi đọc `secrets.DEPLOY_TOKEN`. Vì vậy nếu bất kỳ tag nào thiếu hoặc sai, `principle-tag-gate` thất bại, job `deploy` bị bỏ qua và deploy token không bao giờ được dùng — build/deploy bị từ chối. Job `deploy` chỉ chạy trên `push` vào `main`/`master` hoặc `workflow_dispatch`, không chạy trên pull request.

### 9.4. Khi thêm hoặc sửa miền
1. Thêm tag đúng định dạng ở dòng 1 của file mới (cả VN và EN).
2. Nếu tổng số miền thay đổi, cập nhật `@domains-NN` trong cả hai file master và `EXPECTED_DOMAINS` trong `scripts/verify-principle-tags.sh`.
3. Chạy lại linter; tạo lại checksum `HL-4` (xem Mục 8) rồi mới commit.
