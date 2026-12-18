# Hướng dẫn sử dụng agent-workflow (dành cho người)

`agent-workflow` là bộ cổng kiểm tra chất lượng chạy bằng script bash: mỗi lệnh trả về mã thoát xác định (0/1/2) để quyết định cho phép hay chặn commit, push và deploy.

> `AGENTS.md` là bản tham chiếu lệnh ngắn (dưới 200 dòng, lint kiểm) dành cho AI agent. File này dành cho người, giải thích cách dùng hằng ngày.

## 1. Cài vào dự án

Cần có **bash**:

- Linux/macOS: dùng bash có sẵn.
- Windows: dùng Git Bash (`C:\Program Files\Git\bin\bash.exe`).

Các bước:

1. Copy cả thư mục `agent-workflow/` vào thư mục gốc của dự án.
2. (Tùy chọn) Cài hook pre-commit để tự kiểm tra trước mỗi lần commit. Chạy tại gốc dự án (phải là git repo):

   ```bash
   bash agent-workflow/commands/install-hook.sh
   ```

   ```powershell
   & 'C:\Program Files\Git\bin\bash.exe' agent-workflow/commands/install-hook.sh
   ```

   Lệnh này ghi `.git/hooks/pre-commit` thành một wrapper 2 dòng gọi `agent-workflow/commands/pre-commit.sh` từ gốc repo. Không dùng `ln -sf` hay `cp` file `pre-commit.sh` vào `.git/hooks/`: khi đó script tìm các check trong `.git/` và chặn mọi commit. Nếu đã có hook khác, lệnh dừng với exit 2; đặt `FORCE=1` để ghi đè.

3. Bật bit thực thi cho script trong git. Git trên Windows ghi mode `100644`, nên trên runner Linux `lint.sh` báo FAIL. Chạy một lần sau khi `git add` (và mỗi khi thêm file `.sh` mới từ Windows), rồi commit:

   ```powershell
   git ls-files '*.sh' | ForEach-Object { git update-index --chmod=+x $_ }
   ```

   ```bash
   git ls-files -z '*.sh' | xargs -0 git update-index --chmod=+x
   ```

   Kiểm tra: `git ls-files -s -- '*.sh'` phải hiện `100755` cho mọi script.

4. (Tùy chọn) Bật CI trên GitHub: copy `agent-workflow/.github/workflows/master-gate.yml` vào `.github/workflows/` của dự án, rồi đánh dấu check `master-gate` (tên của job duy nhất) là required check trong branch protection.
   Workflow chạy khi `push` hoặc `pull_request`, trong một job: checkout → cài toolchain theo stack (Node, Python, Java, Go, chỉ khi có file tương ứng) → `commands/setup.sh` cài dependency (`npm ci`, pnpm, yarn, `pip install -r`) → lint → type-check → test → security-scan → dependency-audit → deploy-gate → upload bằng chứng. Bước trước lỗi thì các bước sau dừng.

## 2. Lệnh chạy

Chạy tại gốc dự án. `[TARGET_DIR]` là tùy chọn, mặc định là thư mục hiện tại (`.`).

Trên Linux/macOS, hoặc trong cửa sổ Git Bash:

```bash
bash agent-workflow/commands/pre-commit.sh [TARGET_DIR]   # trước mỗi commit: lint -> type-check -> security-scan
bash agent-workflow/commands/ci-check.sh [TARGET_DIR]     # CI / trước khi push: lint -> type-check -> test -> security-scan -> dependency-audit
bash agent-workflow/commands/test-runner.sh [TARGET_DIR]  # chạy checks/test.sh: test của dự án; không có test nào thì FAIL (ALLOW_NO_TESTS=1 để chấp nhận); self-test chỉ chạy khi đích là agent-workflow
bash agent-workflow/commands/deploy-gate.sh [TARGET_DIR]  # trước khi deploy: ci-check -> git tree sạch -> lockfile -> kế hoạch rollback -> log bằng chứng SHA-256
```

Trên Windows, gọi từ PowerShell:

```powershell
& 'C:\Program Files\Git\bin\bash.exe' agent-workflow/commands/ci-check.sh .
echo "exit=$LASTEXITCODE"
```

Kiểm tra riêng từng chặng khi cần tìm lỗi: `bash agent-workflow/checks/<lint|type-check|test|security-scan|dependency-audit>.sh [TARGET_DIR]`.

Lưu ý `deploy-gate.sh`: dự án phải là git repo, cây làm việc phải sạch (commit hoặc stash trước), và phải có kế hoạch rollback (`ROLLBACK.md`, hoặc chỉ định bằng `ROLLBACK_PLAN=<file>`).

## 3. Khi nào là PASS

- Mã thoát `0`, và dòng cuối có dạng `PASS exit=0`, ví dụ:

  ```text
  ci-check: PASS exit=0
  ```

- Mỗi chặng cũng in `=== [n/5 ...] PASS (exit=0) ===`.
- Xem mã thoát ngay sau khi chạy:

  ```bash
  echo "exit=$?"                 # bash / Git Bash
  ```

  ```powershell
  echo "exit=$LASTEXITCODE"      # PowerShell
  ```

## 4. Khi FAIL thì làm gì

| Mã thoát | Ý nghĩa | Việc cần làm |
|---|---|---|
| 0 | PASS | Tiếp tục commit / push / deploy |
| 1 | CHECK FAIL: một check riêng lẻ trong `checks/` (hoặc `test-runner.sh`) tìm thấy vi phạm | Đọc các dòng `FAIL` trong output của check đó, sửa nguyên nhân gốc, chạy lại |
| 2 | GATE BLOCKED: `pre-commit`/`ci-check`/`deploy-gate` dừng vì có chặng lỗi, thư mục đích không tồn tại, hoặc thiếu công cụ bắt buộc | Tìm dòng `=== [...] FAIL (exit=...) -> GATE BLOCKED ===` hoặc `BLOCKED`, sửa nguyên nhân, chạy lại |

Quy trình khi lỗi:

1. Đọc output từ trên xuống, tìm chặng FAIL đầu tiên và các dòng `FAIL`/`BLOCKED` bên trong nó.
2. Sửa đúng nguyên nhân gốc (ví dụ: lỗi lint, test đỏ, secret bị lộ, lockfile thiếu, git tree chưa sạch, thiếu `ROLLBACK.md`).
3. Chạy lại đúng lệnh đó cho đến khi `exit 0`.
4. Không che lỗi bằng `|| true` hoặc `continue-on-error`.

Các biến môi trường tùy chọn (giá trị mặc định, `MAX_DIFF_LINES`, `ALLOW_NO_TESTS`, `TEST_DIRS`, `SELFTEST`, `ROLLBACK_PLAN`, ...) xem bảng trong `agent-workflow/AGENTS.md`.

Ngoại lệ đã review: kết thúc dòng bằng `sdl-allow` (security-scan) hoặc `hl6-allow` (quét HL-6). Bảng Hard Locks trong `agent-workflow/AGENTS.md` ghi rõ khóa nào script kiểm được và khóa nào chỉ do agent tự khai (HL-1, HL-4, HL-5 cần review hoặc branch protection).
