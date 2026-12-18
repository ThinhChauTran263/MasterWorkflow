# Hướng dẫn sử dụng agent-workflow (dành cho người)

`agent-workflow` là bộ cổng kiểm tra chất lượng chạy bằng script bash: mỗi lệnh trả về mã thoát xác định (0/1/2) để quyết định cho phép hay chặn commit, push và deploy.

> `AGENTS.md` là bản tham chiếu lệnh ngắn (68 dòng) dành cho AI agent. File này dành cho người, giải thích cách dùng hằng ngày.

## 1. Cài vào dự án

Cần có **bash**:

- Linux/macOS: dùng bash có sẵn.
- Windows: dùng Git Bash (`C:\Program Files\Git\bin\bash.exe`).

Các bước:

1. Copy cả thư mục `agent-workflow/` vào thư mục gốc của dự án.
2. (Tùy chọn) Cài hook pre-commit để tự kiểm tra trước mỗi lần commit. Chạy trong Git Bash / bash, tại gốc dự án:

   ```bash
   ln -sf ../../agent-workflow/commands/pre-commit.sh .git/hooks/pre-commit
   ```

   Nếu Windows không tạo được symlink, copy file thay thế:

   ```bash
   cp agent-workflow/commands/pre-commit.sh .git/hooks/pre-commit
   ```

3. (Tùy chọn) Bật CI trên GitHub: copy `agent-workflow/.github/workflows/master-gate.yml` vào `.github/workflows/` của dự án, rồi đánh dấu `master-gate` là required check trong branch protection.
   Workflow chạy khi `push` hoặc `pull_request`; các job chạy tuần tự qua `needs:` (lint → type-check → test → security-scan → dependency-audit → deploy-gate), job trước lỗi thì dừng.

## 2. Lệnh chạy

Chạy tại gốc dự án. `[TARGET_DIR]` là tùy chọn, mặc định là thư mục hiện tại (`.`).

Trên Linux/macOS, hoặc trong cửa sổ Git Bash:

```bash
bash agent-workflow/commands/pre-commit.sh [TARGET_DIR]   # trước mỗi commit: lint -> type-check -> security-scan
bash agent-workflow/commands/ci-check.sh [TARGET_DIR]     # CI / trước khi push: lint -> type-check -> test -> security-scan -> dependency-audit
bash agent-workflow/commands/test-runner.sh [TARGET_DIR]  # chạy checks/test.sh: test của dự án + self-test của bộ workflow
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

Các biến môi trường tùy chọn (giá trị mặc định, `MAX_DIFF_LINES`, `REQUIRE_REVIEW`, `ROLLBACK_PLAN`, ...) xem bảng trong `agent-workflow/AGENTS.md`.
