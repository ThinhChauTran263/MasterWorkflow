<!-- @principles-v1 @skill-04-devops -->
# 04 — CI/CD, Pipeline & Hạ Tầng
- **Chuyên gia & Kỹ thuật:** DHH / 37signals (hạ tầng đơn giản, tự chủ, tránh phức tạp hóa không cần thiết), Gene Kim & Jez Humble (Continuous Delivery, deployment pipeline lặp lại được, phản hồi nhanh), Mitchell Hashimoto (Harness Engineering: mọi lỗi lặp lại của agent được chặn vĩnh viễn bằng script/CI).
- **Luật lõi:**
  1. Mọi bước build, test, lint, deploy phải chạy được bằng **1 lệnh lặp lại y hệt** giữa máy local và CI.
  2. Đẩy cổng kiểm tra sang trái (shift-left): kiểm tra nhanh chạy pre-commit/CI sớm, kiểm tra nặng chạy trước merge.
  3. Tách biệt cấu hình môi trường khỏi code (env vars / secrets manager); mọi bản deploy phải có đường rollback tức thì.
- **Quy trình bắt buộc:** Kiểm tra workflow CI hiện tại → thêm/cập nhật bước kiểm tra tự động → chạy thử local trước khi push → xác minh pipeline xanh trên PR.
- **Cổng chất lượng:** Pipeline deterministic (không phụ thuộc trạng thái tay); lockfile cố định phiên bản; có kiểm tra cỡ PR và bảo vệ nhánh (`CODEOWNERS` + required checks).
- **Anti-pattern:** Sửa cấu hình trực tiếp trên server (*ClickOps*); hardcode đường dẫn máy cá nhân hoặc secret vào workflow; tắt bước CI chỉ để merge cho nhanh.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 04 (CI/CD, Pipeline & hạ tầng). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `04-devops.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 04 #1: Build, test, lint, deploy chạy được bằng 1 lệnh lặp lại y hệt giữa local và CI.
   - 04 #2: Shift-left: kiểm tra nhanh chạy sớm, kiểm tra nặng chạy trước merge.
   - 04 #3: Tách cấu hình môi trường khỏi code; mọi deploy có đường rollback tức thì.
   - 04 #4: Cổng chất lượng: pipeline deterministic; lockfile cố định phiên bản; bảo vệ nhánh (CODEOWNERS + required checks).
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 04 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 04 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `04 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `04-devops.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 04), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
