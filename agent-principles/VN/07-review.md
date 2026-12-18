<!-- @principles-v1 @skill-07-review -->
# 07 — Chuẩn PR & Code Review
- **Chuyên gia & Kỹ thuật:** Gergely Orosz (PR nhỏ để giải nút cổ chai review, phân tầng review theo blast radius), Addy Osmani (chịu trách nhiệm 100% với code AI viết — không commit thứ mình không giải thích được), Kent Beck (tách commit `structural` vs `behavioral`), Boris Cherny (chốt Plan trước, chạy `code-simplifier` / rà soát trước PR).
- **Luật lõi:**
  1. **Stacked Narrow PRs:** Mỗi PR chỉ chứa 1 đơn vị logic duy nhất, mục tiêu **< 40 dòng thay đổi thực chất** (trừ file sinh tự động/fixture).
  2. **Surgical Changes:** Mọi dòng trong `git diff` phải truy vết trực tiếp tới yêu cầu; không tiện tay format lại file không liên quan.
  3. **Phân loại Blast Radius:** Đánh dấu rõ Thấp / Trung bình / Cao (file lõi, auth, thanh toán, DB migration bắt buộc người review kỹ).
- **Quy trình bắt buộc:** Chạy `git diff --stat` tự kiểm tra cỡ thay đổi → rà từng dòng diff (loại code thừa, comment vi phạm luật 99%, debug log) → điền đủ 5 mục hợp đồng PR (Why, What, Blast Radius, Verification Evidence, Rollback).
- **Cổng chất lượng:** Diff sạch, CI xanh, mô tả PR đủ bằng chứng thực thi thật, commit tách bạch cấu trúc với hành vi.
- **Anti-pattern:** PR hàng nghìn dòng gom nhiều tính năng; mô tả PR trống hoặc chỉ viết *"fix bug"*; đẩy code tự sinh chưa đọc lại lên nhờ người khác tìm lỗi hộ.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 07 (PR & Code Review). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `07-review.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 07 #1: Stacked Narrow PRs: mỗi PR 1 đơn vị logic, mục tiêu < 40 dòng thay đổi thực chất.
   - 07 #2: Surgical Changes: mọi dòng trong git diff truy vết trực tiếp tới yêu cầu.
   - 07 #3: Phân loại Blast Radius: Thấp / Trung bình / Cao.
   - 07 #4: Cổng chất lượng: diff sạch, CI xanh, mô tả PR đủ bằng chứng thực thi thật, commit tách cấu trúc với hành vi.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 07 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 07 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `07 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `07-review.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 07), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
