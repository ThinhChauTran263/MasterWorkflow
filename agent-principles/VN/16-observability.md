<!-- @principles-v1 @skill-16-observability -->
# 16 — Quan Sát Hệ Thống (Observability & SRE)
- **Chuyên gia & Kỹ thuật:** Charity Majors (*Observability Engineering*: structured events giàu ngữ cảnh, high-cardinality debugging), Betsy Beyer & nhóm Google SRE (4 Golden Signals: Latency, Traffic, Errors, Saturation; SLO và Error Budget).
- **Luật lõi:**
  1. **Structured Logging có Correlation ID:** Log dạng JSON/key-value nhất quán, luôn đính kèm `request_id`/`trace_id` để lần vết xuyên dịch vụ; tuyệt đối không log secret/PII.
  2. **Đo theo 4 Golden Signals & triệu chứng người dùng:** Ưu tiên metric phản ánh trải nghiệm thật (tỷ lệ lỗi, độ trễ p95/p99, lưu lượng, độ bão hòa tài nguyên).
  3. **Cảnh báo phải hành động được:** Chỉ bắn alert khi có ảnh hưởng người dùng hoặc sắp cạn SLO error budget, kèm runbook xử lý.
- **Quy trình bắt buộc:** Xác định điểm lỗi trọng yếu của tính năng mới → bổ sung structured log, metric và trace span ở ranh giới I/O → kiểm chứng log/metric xuất ra đúng định dạng khi chạy app thật.
- **Cổng chất lượng:** Khi gây lỗi thử nghiệm, chỉ cần đọc log/trace là xác định được ngay nguyên nhân gốc trong vài phút; không spam log trong vòng lặp nóng.
- **Anti-pattern:** Dùng `console.log`/`System.out.println` rời rạc không ngữ cảnh; log cả token/mật khẩu; đặt cảnh báo CPU 70% kêu suốt đêm dù người dùng không bị ảnh hưởng.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 16 (observability & SRE). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `16-observability.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 16 #1: Structured Logging có Correlation ID; không log secret/PII.
   - 16 #2: Đo theo 4 Golden Signals & triệu chứng người dùng.
   - 16 #3: Cảnh báo phải hành động được, kèm runbook.
   - 16 #4: Cổng chất lượng: log/trace xác định được nguyên nhân gốc trong vài phút; không spam log trong vòng lặp nóng.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 16 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 16 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `16 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `16-observability.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 16), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
