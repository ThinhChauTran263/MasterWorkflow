# HƯỚNG DẪN SỬ DỤNG — bộ nguyên tắc agent-principles (01 lõi + 24 vai trò)

> Cách cài, dùng và bảo trì bộ nguyên tắc. Bản tiếng Anh (bản chuẩn): `USAGE-GUIDE.md`. Bộ cổng CI `agent-workflow/` có hướng dẫn riêng: `HUONG-DAN-SU-DUNG.md`.

**Mục lục:** 1. Bộ kit là gì · 2. Cấu trúc thư mục · 3. Cài đặt và cập nhật · 4. Nối từng công cụ AI · 5. Khai báo đầu phiên và mức task · 6. Cơ chế khóa cứng khi làm thật · 7. Thêm một file vai trò · 8. Agent kiểm chứng độc lập (mức L) · 9. Cập nhật khi chuyên gia hoặc chuẩn thay đổi · 10. Tag, verify-principle-tags.sh và CI

## 1. Bộ kit là gì

Bộ kit là tập luật Markdown chỉ cho mọi agent lập trình AI (Kiro, Claude Code, Cursor, Gemini CLI, Copilot, Aider, Codex và các công cụ khác đọc được Markdown) cách làm việc trong một dự án. Nội dung tổng hợp từ khuyến nghị của các chuyên gia đầu ngành và tài liệu chính thức của từng lĩnh vực; nguồn được ghi trong từng file và liệt kê ở `AUTHORS.md`.

- **Nguồn gốc (source of truth):** `agent-principles/EN/` (tiếng Anh, bản chuẩn) và `agent-principles/VN/` (tiếng Việt, dịch từ tiếng Anh). Chỉ sửa các file này.
- **Bản cài:** mỗi dự án cài một ngôn ngữ: `AGENTS.md` ở thư mục gốc và thư mục `.agents/`. Thư mục gốc của repo này là bản cài tiếng Anh; nó được sinh ra, không sửa tay.
- **Ba lớp:** `AGENTS.md` (thứ tự ưu tiên, khai báo đầu phiên, mức task, bảng định tuyến, bản đặc tả đầy đủ duy nhất của Cơ chế khóa cứng), `01-general.md` (luật lõi, luôn nạp) và 24 file vai trò (`02`..`25`), mỗi file giữ luật chuyên gia của một lĩnh vực cùng 4 dòng luật sống còn.
- **Vì sao chia vai trò:** agent nạp AGENTS.md + 01 + tối đa 3 file vai trò mỗi pha thay vì một file khổng lồ, nên phần luật đang áp dụng ngắn và không bị quên.

## 2. Cấu trúc thư mục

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

Bản cài trong dự án (bảng chép file):

| Nguồn (`agent-principles/<LANG>/`) | Cài thành |
|---|---|
| `AGENTS.master.md` | `AGENTS.md` |
| `01-general.md` … `25-red-team-adversarial.md` (25 file) | `.agents/rules/` |
| `prompt-template.md`, `roles-catalog.md` | `.agents/` |

Adapter cho công cụ (tùy chọn, `--with-adapters`): `CLAUDE.md`, `GEMINI.md`, `.aider.conf.yml`, `.github/copilot-instructions.md`, `.cursor/rules/` (`core.mdc` + 24 file `.mdc` vai trò), `.kiro/steering/` (25 file).

## 3. Cài đặt và cập nhật

Clone bộ kit một lần (ví dụ `D:\Tools\MasterWorkflow` hoặc `~/tools/MasterWorkflow`), rồi chạy trình cài từ dự án cần trang bị. Mỗi dự án chọn một ngôn ngữ: `EN` (mặc định) hoặc `VN`.

PowerShell 7 (Windows, macOS, Linux):
```powershell
cd D:\Projects\MyApp
pwsh -NoProfile -File D:\Tools\MasterWorkflow\scripts\install-principles.ps1 -Lang EN -Target . -WithAdapters
pwsh -NoProfile -File D:\Tools\MasterWorkflow\scripts\install-principles.ps1 -Lang EN -Target . -Check
```

bash (Linux, macOS, Git Bash trên Windows):
```bash
cd ~/projects/my-app
bash ~/tools/MasterWorkflow/scripts/install-principles.sh --lang EN --target . --with-adapters
bash ~/tools/MasterWorkflow/scripts/install-principles.sh --lang EN --target . --check
```

| Tùy chọn (bash / pwsh) | Tác dụng |
|---|---|
| `--lang EN\|VN` / `-Lang` | ngôn ngữ cài (mặc định EN) |
| `--target DIR` / `-Target` | thư mục gốc dự án (mặc định `.`) |
| `--check` / `-Check` | không ghi gì; in `CHECK: drift <path>` cho mỗi file lệch hoặc file cũ, rồi `CHECK: OK (<n> files, lang=<LANG>)` hoặc `CHECK: DRIFT (<n>)` |
| `--with-adapters` / `-WithAdapters` | chép thêm adapter; file adapter đã có thì giữ nguyên (`INSTALL: kept existing <path>`) |
| `--force` / `-Force` | ghi đè `AGENTS.md` không phải file của kit, và ghi đè adapter đã có |

Mã thoát: `0` ổn, `1` lệch (chế độ check), `2` sai cú pháp lệnh hoặc bị chặn.

- **An toàn:** nếu dự án đã có `AGENTS.md` mà dòng 1 không phải tag của kit (`<!-- @principles-v… @master-agents …`), trình cài in `INSTALL: BLOCKED - … is not a kit file (use --force)` và không ghi gì. Chuyển ghi chú riêng của bạn sang chỗ khác hoặc chạy lại với `--force`. Bản cài v1 cũ không có tag ở dòng 1, nên lần nâng cấp đầu tiên đè lên chúng cũng cần `--force`.
- **Cập nhật:** pull bộ kit, chạy lại đúng lệnh cài, rồi `--check`. Trình cài ghi đè các file luật đã cài, xóa file cũ của kit (file luật có tag nhưng không còn trong nguồn, các bản sao cũ có hậu tố tiếng Anh, catalog nằm trong thư mục rules và file khóa checksum của v1) và in `INSTALL: removed <path>` cho từng file.
- **Đổi ngôn ngữ:** chạy trình cài với `--lang` khác; 25 tên file giống nhau nên không sót file nào.
- Commit các file đã cài (`AGENTS.md`, `.agents/rules/`, `.agents/*.md`, adapter) để HL-4 so được với trạng thái đã commit.

## 4. Nối từng công cụ AI

Adapter không chứa luật. Mỗi adapter chỉ trỏ tới `AGENTS.md` và `.agents/rules/`, nên mọi công cụ đọc cùng một nội dung. `python scripts/principles-report.py check-adapters` (nằm trong `check-kit.sh`) kiểm tra mỗi adapter trỏ đúng file và mẫu đường dẫn của Kiro, Cursor khớp bảng định tuyến.

| Công cụ | File | Cách nạp bộ kit |
|---|---|---|
| Kiro | `.kiro/steering/01-general.md` | `inclusion: always` + `#[[file:.agents/rules/01-general.md]]`; Kiro cũng tự đọc `AGENTS.md` ở gốc |
| Kiro | `.kiro/steering/NN-slug.md` | vai trò có mẫu file: `inclusion: fileMatch` + `fileMatchPattern: [...]`; vai trò chỉ theo pha (07, 08, 15, 16, 19, 20, 25): `inclusion: auto` + `name` + `description` |
| Cursor | `.cursor/rules/core.mdc` | `alwaysApply: true`, nhắc `@.agents/rules/01-general.md` và AGENTS.md |
| Cursor | `.cursor/rules/NN-slug.mdc` | `globs:` = mẫu định tuyến (cách nhau dấu phẩy); vai trò chỉ theo pha chỉ có `description`, agent tự nạp khi liên quan |
| Claude Code | `CLAUDE.md` | import `@AGENTS.md` và `@.agents/rules/01-general.md` |
| Gemini CLI | `GEMINI.md` | cùng hai dòng import `@` |
| GitHub Copilot | `.github/copilot-instructions.md` | 4 dòng: theo AGENTS.md, nạp 01 và vai trò được định tuyến, khung task, báo cáo cuối |
| Aider | `.aider.conf.yml` | danh sách `read:` gồm `AGENTS.md` và `.agents/rules/01-general.md` |
| Codex và công cụ khác đọc AGENTS.md | không cần | đọc `AGENTS.md` ở gốc theo quy ước |

- Lệnh nhắc `@file` của Cursor chỉ cho agent biết chỗ cần đọc; Cursor không chèn nội dung file, agent tự mở bằng công cụ của nó ([tài liệu rules của Cursor](https://cursor.com/docs/context/rules); ngày 2026-12-18 URL này chuyển hướng sang https://docs.grok.com/build/agents-window/rules, nơi đã đọc định dạng `.mdc`, `globs` và hành vi `@file`).
- Định dạng steering của Kiro: [kiro.dev/docs/steering](https://kiro.dev/docs/steering/).
- **Stop hook của Claude Code:** `.claude/settings.json` của repo này chạy `bash scripts/check-kit.sh --claude-stop-hook`. Khi một kiểm tra hỏng, script ghi lỗi ra stderr và thoát mã 2, khiến Claude làm tiếp và thấy lý do; khi đầu vào của hook có `"stop_hook_active": true` thì thoát 0 để Claude không bị chặn lặp vô hạn ([Claude Code hooks](https://code.claude.com/docs/en/hooks)). Hook này không chép sang dự án, vì `check-kit.sh` kiểm tra chính bộ kit; trong dự án, hãy trỏ Stop hook tới lệnh test của bạn với cùng điều kiện `stop_hook_active`.

## 5. Khai báo đầu phiên và mức task

Trước khi sửa file, agent xuất một dòng (AGENTS.md §2, HL-1) và cập nhật khi đổi pha hoặc vai trò:
```text
[SESSION] Task: <one line> | Tier: S|M|L | Phase: <Explore|Plan|Code|Test|Review|Verify|Release> | Loaded: AGENTS.md, 01, <NN[, NN]> | Key rules: <NN#k, ...> | Verify: <command> | READY|BLOCKED
```

| Mức | Khi nào | Bắt buộc |
|---|---|---|
| S | tối đa 2 file; không đụng auth, secret, thanh toán, migration hay xóa dữ liệu; dễ hoàn tác | dòng khai báo, một lệnh kiểm chứng thật, báo cáo cuối ngắn |
| M | nhiều file, hoặc đổi hành vi công khai | S + khung task (01#1), HL-4 đầu phiên và trước commit, test red→green, HL-2 mỗi lần commit, báo cáo cuối |
| L | bán kính ảnh hưởng cao (07#3) hoặc push lên nhánh dùng chung | M + verifier HL-5 `APPROVED` trước push hoặc merge |

Không chắc: chọn mức cao hơn. Mỗi mức một ví dụ:
```text
[SESSION] Task: fix typo in README install command | Tier: S | Phase: Code | Loaded: AGENTS.md, 01, 14 | Key rules: 14#1, 14#QG | Verify: run the fixed command | READY
[SESSION] Task: GET /api/graphs/{id} returns 404 for unknown id | Tier: M | Phase: Code | Loaded: AGENTS.md, 01, 02, 13 | Key rules: 01#4, 02#2, 13#QG | Verify: mvn -q test | READY
[SESSION] Task: add OAuth login and push to main | Tier: L | Phase: Code | Loaded: AGENTS.md, 01, 02, 06 | Key rules: 06#1, 06#QG, 02#QG | Verify: npm test && npm run e2e | READY
```

Task mức M/L kèm khung task của 01#1 (Mục tiêu, Tiêu chí đậu/rớt, Bằng chứng cần nộp, Ràng buộc kèm ngữ cảnh và manh mối). `.agents/prompt-template.md` là bản điền sẵn với 47 ví dụ theo vai trò; `SPEC.md` dùng cùng các tiêu đề. Mọi task kết thúc bằng báo cáo cuối của 01: Đã làm, Bằng chứng (lệnh + output thật), Chưa làm và rủi ro, Cần bạn quyết định.

Định tuyến: luôn nạp AGENTS.md + 01; thêm file vai trò theo mẫu file đang sửa hoặc theo pha (bảng AGENTS.md §4), tối đa 3 file mỗi pha, và nạp vai trò của pha mới khi chuyển từ code sang test, review hay verify. Các tổ hợp hay dùng ghi ngay dưới bảng (ví dụ endpoint mới 02+13+06, UI 09+10+11). Khi chạy nhiều agent, agent điều phối gán một vai trò cho mỗi agent.

## 6. Cơ chế khóa cứng khi làm thật

Bản đặc tả đầy đủ chỉ có một, ở `AGENTS.md` §5. File vai trò chỉ mang 4 dòng luật sống còn trỏ về đó. Thứ tự ưu tiên: chỉ thị trực tiếp của người dùng trong chat thắng mọi thứ; bộ kit thắng luật toàn cục hoặc luật cấp người dùng của công cụ.

- **HL-1 Khai báo đầu phiên:** dòng §2 trước mọi thay đổi code; không có dòng → không sửa.
- **HL-2 Rule check:** mức M/L, mỗi đơn vị commit một lần (không phải mỗi lần sửa): mỗi luật chính, NN#QG của vai trò đã nạp, HL-6 và HL-8 một dòng, ghi PASS, FAIL hoặc NOT VERIFIED kèm bằng chứng. Cấm gộp thành một dòng "all pass".
```text
[RULE CHECK] fix 404 for unknown graph id (2 files changed, 14 insertions(+), 3 deletions(-))
- PASS 02#2: GraphService.java:58 throws GraphNotFoundException, mapped to 404
- PASS 13#QG: `mvn -q test` → Tests run: 42, Failures: 0
- PASS HL-6: no unfinished code in the diff
- NOT VERIFIED HL-8 UI: no browser here
```
- **HL-3 + HL-7 Sửa, thử lại hoặc dừng:** lỗi trong phạm vi (lint, marker, test vừa viết sai) thì sửa và chạy lại, không dừng. Khi bị chặn về kỹ thuật, thử tối đa 3 hướng và ghi lại từng hướng. Chỉ dừng chờ người khi: cần nới tiêu chí hoặc sửa/xóa test; hành động khó hoàn tác (push, deploy, migration, xóa dữ liệu, đổi quyền); bất cứ gì liên quan secret hay bảo mật; đã hết 3 hướng; yêu cầu mơ hồ mà ảnh hưởng lớn. Khi đang dừng thì không commit, push hay merge phần việc đó cho tới khi người viết `OVERRIDE: <luật> — <người duyệt>`; agent không bao giờ tự override. Không bỏ dở trong im lặng:
```text
[STOP] Rule: HL-3 + HL-7 | Evidence: migration 0042 drops column users.legacy_id | Done: code + tests green | Tried: 1) expand-contract, 2) backfill job, 3) view alias | Decision needed: OK to drop the column in production?
```
- **HL-4 Toàn vẹn nguyên tắc (git):** mức M/L, đầu phiên và trước commit, so file nguyên tắc đã cài với trạng thái đã commit:
```bash
git diff --quiet HEAD -- AGENTS.md .agents/rules && [ -z "$(git status --porcelain -- AGENTS.md .agents/rules)" ] && echo 'HL-4 MATCH' || echo 'HL-4 MISMATCH'
```
```powershell
git diff --quiet HEAD -- AGENTS.md .agents/rules; $d = $LASTEXITCODE; $u = git status --porcelain -- AGENTS.md .agents/rules; if ($d -eq 0 -and -not $u) { 'HL-4 MATCH' } else { 'HL-4 MISMATCH' }
```
  MISMATCH → dừng, trừ khi người dùng yêu cầu đổi nguyên tắc. Không có git repository → `NOT VERIFIED: không có git repository`. Không bao giờ sửa file nguyên tắc để qua kiểm tra. `install-principles --check` chứng minh thêm rằng bản cài trùng với nguồn của kit.
- **HL-5 Verifier độc lập:** chỉ mức L; xem mục 8.
- **HL-6 Không commit code dở dang:** không marker TODO/FIXME/XXX, thân hàm rỗng hoặc chỉ `pass`/ném NotImplemented, dữ liệu giả hardcode trong code production, hay code bị thay bằng comment ba chấm. Không áp dụng cho: cú pháp hợp lệ (`...` spread/rest/Ellipsis/variadic, `---` trong YAML, Markdown và front matter), test double (stub, mock, fake) trong test, thuộc tính HTML như `placeholder`, tài liệu và file luật. Dòng ngoại lệ đã review thì kết thúc bằng `hl6-allow`. Bước quét diff trên CI (mục 10) áp dụng đúng các luật này cho dòng thêm mới trong file code.
- **HL-8 Bằng chứng thật hoặc NOT VERIFIED:** bằng chứng khớp loại thay đổi (code → output test/build; UI → ảnh chụp hoặc log console; tài liệu → chạy lệnh mẫu hoặc kiểm link; cấu hình → lệnh validate của nó). Không chạy được thì ghi `NOT VERIFIED: <lý do>`: đây là trạng thái hợp lệ, nhưng không được tuyên bố thành công với nó.

Thứ tự khóa — S: HL-1 → làm → HL-8 → báo cáo. M: HL-4 → HL-1 → làm → HL-2 mỗi đơn vị commit → HL-4 → commit. L: như M, rồi HL-5 `APPROVED` → push hoặc merge.

## 7. Thêm một file vai trò

Ví dụ lĩnh vực mới `26-<slug>`. Viết bản tiếng Anh trước, rồi dịch.

1. Tạo `agent-principles/EN/26-<slug>.md` theo khung:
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
   Mã luật: `NN#k` cho luật lõi, `NN#QG` cho cổng chất lượng; mã in đậm trong file chỉ dùng NN của chính file đó. Không bao giờ thêm mục Cơ chế khóa cứng vào file vai trò.
2. Dịch sang `agent-principles/VN/26-<slug>.md`: cùng số dòng, cùng các mã luật, nhãn VN (`Chuyên gia & Kỹ thuật`, `Luật lõi`, `Quy trình bắt buộc`, `26#QG Cổng chất lượng`, `Anti-pattern`) và tiêu đề luật sống còn VN `## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)`.
3. Thêm dòng 26 vào bảng định tuyến ở cả hai file `AGENTS.master.md` (mẫu file trong dấu backtick, hoặc `—` cho vai trò chỉ theo pha), đổi `@domains-25` trong tag dòng 1 của chúng và `EXPECTED_DOMAINS` trong `scripts/verify-principle-tags.sh` thành 26.
4. Thêm adapter `.kiro/steering/26-<slug>.md` và `.cursor/rules/26-<slug>.mdc` cùng dạng front matter với một vai trò sẵn có (mẫu đường dẫn chép đúng từ dòng mới).
5. Cài lại thư mục gốc và chạy kiểm tra:
```bash
bash scripts/install-principles.sh --lang EN --target .
bash scripts/check-kit.sh && bash scripts/test-kit.sh
```

## 8. Agent kiểm chứng độc lập (mức L)

`08-agent-verification.md` định nghĩa verifier; HL-5 áp dụng nó ở mức L trước khi push hoặc merge lên nhánh dùng chung.

1. Agent viết code làm xong: rule check không có FAIL, HL-4 MATCH, đã commit, chưa push.
2. Mở một phiên mới hoặc một họ model khác; không chuyển hội thoại của agent viết code.
3. Đưa cho nó diff (`git diff <base>..HEAD`), đặc tả (khung task hoặc `SPEC.md`) và các lệnh cần chạy.
4. Verifier đọc file thật, so từng yêu cầu với diff, kiểm tra test không bị làm yếu hay overfit, tự chạy lại test và dùng thử tính năng đã đổi trên app đang chạy. Log tự khai của agent viết code chỉ để tham khảo.
5. Định dạng phán quyết:
```text
[VERIFIER VERDICT] Verifier: <agent/model> | Separate context: YES
Inputs: <diff range>, <spec>, <commands>
Reran: <command> → <result>
Findings: <list or none>
VERDICT: APPROVED | REJECTED
```
6. Chỉ `APPROVED` mới cho push hoặc merge. REJECTED, không có phán quyết hoặc dùng chung ngữ cảnh → dừng (HL-3 + HL-7), sửa, rồi kiểm chứng lại.

## 9. Cập nhật khi chuyên gia hoặc chuẩn thay đổi

1. Kiểm tra nguồn gốc (tài liệu chính thức, sách, bài viết của chính tác giả); ghi URL và ý cụ thể vào `AUTHORS.md`.
2. Chọn file vai trò (hoặc thêm file mới, mục 7). Thêm tên vào dòng Chuyên gia và biến ý làm được thành luật lõi `NN#k` (mã mới đặt sau mã cũ; không đánh số lại), cổng chất lượng hoặc anti-pattern. Không xóa ý chuyên gia đang có khi chủ bộ kit chưa đồng ý.
3. Sửa bản tiếng Anh trước, rồi dịch đúng các dòng đó sang VN để mã luật hai bên bằng nhau.
4. Chạy `bash scripts/check-kit.sh` (tag, parity, bản cài gốc, adapter) và `bash scripts/test-kit.sh`.
5. Cài lại thư mục gốc (`install-principles.sh --lang EN --target .`) và mọi dự án đang dùng bộ kit (`--check` cho biết dự án nào lệch).
6. Commit nguồn và bản cài gốc vừa cài lại trong cùng một commit, ghi URL nguồn trong message.

## 10. Tag, verify-principle-tags.sh và CI

Dòng 1 của mọi file nguyên tắc là một comment HTML cố định (không hiện khi render):

| File | Dòng 1 |
|---|---|
| `AGENTS.master.md` / `AGENTS.md` đã cài | `<!-- @principles-v2 @master-agents @domains-25 -->` |
| file vai trò `NN-slug.md` | `<!-- @principles-v2 @skill-NN-slug -->` (slug = tên file bỏ `.md`) |

`bash scripts/verify-principle-tags.sh [DIR]` nhận thư mục gốc kit (`agent-principles`), một thư mục ngôn ngữ, hoặc thư mục gốc dự án đã cài. Nó kiểm tra tag, file master có bản đặc tả Cơ chế khóa cứng duy nhất (HL-1..HL-8), mỗi file trong 25 file vai trò có khối luật sống còn, `**NN#1`, `**NN#QG` và không có mục Cơ chế khóa cứng chép lại, và với thư mục gốc kit thì EN và VN có cùng tên file và cùng mã luật. Kết quả là `TAG-GATE: PASS` (thoát 0) hoặc các dòng `TAG-GATE FAIL: …` và `TAG-GATE: REJECTED` (thoát 1).

`bash scripts/check-kit.sh` chạy, mỗi bước một dòng PASS/FAIL: verify-principle-tags trên `agent-principles` và trên bản cài gốc, `install-principles.sh --lang EN --target . --check --with-adapters`, `bash -n` trên mọi script đã track, PyYAML trên mọi file YAML đã track, `principles-report.py check-adapters`, và `principles-report.py check-mapping --rev f2fdb39 docs/principles-mapping.md` (bảng đối chiếu trước/sau của mọi mục cũ; in `NOT VERIFIED` khi bản clone không có commit gốc). `bash scripts/test-kit.sh` chạy các ca của trình cài (bash và pwsh) và các ca âm của bộ kiểm tra, kết thúc bằng `KIT-TEST: PASS (n/n)`.

CI (`.github/workflows/agent-quality-gates.yml`), mọi action pin theo commit SHA:
- **quality-gates:** cảnh báo cỡ PR trên 40 dòng thay đổi, `bash scripts/test-kit.sh`, `bash agent-workflow/commands/test-runner.sh agent-workflow`.
- **principle-tag-gate:** `bash scripts/check-kit.sh`, rồi quét diff HL-6: chỉ dòng thêm mới trong file code (java kt kts scala ts tsx js jsx mjs cjs vue py go rs c h cc cpp hpp cs rb php swift sh bash sql gradle), marker TODO/FIXME/XXX chỉ khi đứng sau ký hiệu comment, NotImplementedError/NotImplementedException/`unimplemented!`/`todo!`, dòng comment chỉ có ba chấm; dòng kết thúc bằng `hl6-allow` được bỏ qua.
- **deploy:** chỉ chạy khi cả hai job trên qua và không phải pull request; chạy lại `bash scripts/verify-principle-tags.sh .` trước khi lộ deploy token.

Hook pre-commit cục bộ cho repo bộ kit:
```bash
printf '#!/usr/bin/env bash\nexec bash scripts/check-kit.sh\n' > .git/hooks/pre-commit && chmod +x .git/hooks/pre-commit
```
