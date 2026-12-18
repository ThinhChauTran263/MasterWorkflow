<!-- @principles-v1 @skill-18-data-engineering -->
# 18 — Kỹ Thuật Dữ Liệu (Data Pipelines & Modeling)
- **Chuyên gia & Kỹ thuật:** Joe Reis & Matt Housley (*Fundamentals of Data Engineering*: quản trị vòng đời dữ liệu, hợp đồng dữ liệu, kiến trúc tiến hóa), Maxime Beauchemin (Functional Data Engineering: pipeline thuần, **idempotent**, phân vùng bất biến).
- **Luật lõi:**
  1. **Idempotent & Backfill an toàn:** Chạy lại pipeline nhiều lần trên cùng một phân vùng thời gian phải cho ra **đúng một kết quả duy nhất**, không nhân đôi bản ghi.
  2. **Kiểm tra chất lượng dữ liệu tại ranh giới (Data Contracts):** Validate schema, null, trùng khóa, phạm vi giá trị ở cả đầu vào và đầu ra trước khi công bố bảng cho downstream.
  3. **Tách lớp rõ ràng (Raw → Staging → Mart) & Lineage:** Giữ nguyên dữ liệu thô để tái xử lý được khi logic thay đổi.
- **Quy trình bắt buộc:** Chốt schema & khóa phân vùng → viết transform idempotent + data quality assertions → chạy thử trên tập dữ liệu mẫu (kể cả dữ liệu bẩn/thiếu/trùng) → chạy lại lần 2 để chứng minh tính idempotent.
- **Cổng chất lượng:** Kết quả chạy lần 1 và lần 2 khớp 100%; các kiểm tra chất lượng dữ liệu (row count, null, uniqueness) đều đậu; có log thống kê bản ghi đọc/ghi/bỏ qua.
- **Anti-pattern:** Sửa đè trực tiếp bảng raw; dùng `APPEND` không khử trùng khiến rerun bị nhân đôi dữ liệu; âm thầm bỏ qua bản ghi lỗi không ghi nhận.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 18 (kỹ thuật dữ liệu). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `18-data-engineering.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 18 #1: Idempotent & backfill an toàn: chạy lại cho đúng một kết quả duy nhất.
   - 18 #2: Kiểm tra chất lượng dữ liệu tại ranh giới (Data Contracts).
   - 18 #3: Tách lớp rõ ràng (Raw → Staging → Mart) & Lineage.
   - 18 #4: Cổng chất lượng: lần chạy 1 và lần 2 khớp 100%; kiểm tra row count, null, uniqueness đều đậu.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 18 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 18 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `18 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `18-data-engineering.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 18), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
