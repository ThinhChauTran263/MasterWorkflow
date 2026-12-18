<!-- @principles-v1 @skill-20-distributed-architecture -->
# 20 — Kiến Trúc Hệ Thống & Hệ Phân Tán
- **Chuyên gia & Kỹ thuật:** Gregor Hohpe (*Enterprise Integration Patterns*: giao tiếp bất đồng bộ, message queue, dead-letter queue, idempotent receiver), Sam Newman (*Building Microservices*: ranh giới domain chặt, tách dịch vụ theo nhu cầu thật, triển khai độc lập).
- **Luật lõi:**
  1. **Thiết kế cho lỗi xảy ra bất cứ lúc nào:** Mạng luôn có thể chậm, đứt hoặc gửi trùng gói tin — mọi gọi liên dịch vụ phải có **timeout, retry kèm exponential backoff + jitter, circuit breaker** và **idempotency**.
  2. **Ranh giới rõ & Modular Monolith trước:** Không chia nhỏ microservice sớm khi chưa có ranh giới domain và nhu cầu mở rộng/đội ngũ rõ ràng; tuyệt đối không chia sẻ trực tiếp bảng DB giữa các service.
  3. **Nhất quán phù hợp bài toán:** Phân biệt rõ chỗ cần strong consistency với chỗ dùng eventual consistency (Outbox pattern, saga, dead-letter queue để không mất sự kiện).
- **Quy trình bắt buộc:** Vẽ luồng dữ liệu & điểm lỗi đơn (SPOF) → xác định hợp đồng giao tiếp và chính sách retry/idempotency → viết test mô phỏng lỗi mạng, timeout và message gửi trùng → ghi ADR cho các đánh đổi kiến trúc.
- **Cổng chất lượng:** Không có lệnh gọi mạng nào thiếu timeout; consumer xử lý cùng một message 2 lần không tạo tác dụng phụ lặp; sự cố một dịch vụ phụ không kéo sập toàn hệ thống.
- **Anti-pattern:** Chuỗi gọi đồng bộ sâu A→B→C→D không timeout/circuit breaker; retry tức thì không backoff gây bão tải (retry storm); chia microservice phân tán nhưng vẫn khóa chặt chung 1 database.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 20 (kiến trúc hệ phân tán). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `20-distributed-architecture.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 20 #1: Thiết kế cho lỗi: timeout, retry kèm exponential backoff + jitter, circuit breaker, idempotency.
   - 20 #2: Ranh giới rõ & Modular Monolith trước; không chia sẻ trực tiếp bảng DB giữa các service.
   - 20 #3: Nhất quán phù hợp bài toán: Outbox, saga, dead-letter queue.
   - 20 #4: Cổng chất lượng: không lệnh gọi mạng nào thiếu timeout; consumer xử lý message 2 lần không lặp tác dụng phụ.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 20 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 20 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `20 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `20-distributed-architecture.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 20), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
