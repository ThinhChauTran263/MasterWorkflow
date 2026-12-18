<!-- @principles-v1 @skill-13-api-design -->
# 13 — Thiết Kế API (REST / GraphQL / gRPC)
- **Chuyên gia & Kỹ thuật:** Roy Fielding (REST nhất quán theo tài nguyên & ngữ nghĩa HTTP), Phil Sturgeon (API contract-first, versioning không phá client, chuẩn lỗi thống nhất RFC 9457), Lee Byron (GraphQL schema tiến hóa không breaking change, định kiểu chặt).
- **Luật lõi:**
  1. **Contract-first & Nhất quán:** Khai báo rõ schema request/response (OpenAPI / GraphQL / Protobuf); đặt tên, kiểu ngày giờ (ISO-8601 UTC) và cấu trúc phân trang thống nhất toàn hệ thống.
  2. **Không phá client cũ (Backward Compatibility):** Chỉ thêm trường tùy chọn; muốn bỏ trường cũ phải đánh dấu deprecated trước theo lộ trình.
  3. **Idempotency & Mã lỗi chuẩn:** Các thao tác ghi quan trọng (tạo đơn, thanh toán) hỗ trợ idempotency key; trả đúng HTTP status code kèm body lỗi có mã lỗi máy đọc được.
- **Quy trình bắt buộc:** Chốt hợp đồng schema → viết contract/integration test (happy path + 400/401/403/404/409/429) → triển khai handler → kiểm chứng bằng request thật (`curl`/test client).
- **Cổng chất lượng:** Schema khớp 100% với implementation; không rò rỉ cấu trúc nội bộ DB ra payload; có giới hạn kích thước payload và phân trang cho mọi endpoint trả danh sách.
- **Anti-pattern:** Trả HTTP `200 OK` kèm `{ "error": true }`; dùng `GET` để thay đổi dữ liệu; trả toàn bộ bảng không có `limit`/cursor; đổi kiểu dữ liệu trường đang dùng mà không tạo version mới.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 13 (thiết kế API). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `13-api-design.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 13 #1: Contract-first & nhất quán: schema rõ ràng, ISO-8601 UTC, phân trang thống nhất.
   - 13 #2: Không phá client cũ (Backward Compatibility).
   - 13 #3: Idempotency key cho thao tác ghi quan trọng; HTTP status và mã lỗi máy đọc được chuẩn.
   - 13 #4: Cổng chất lượng: schema khớp 100% implementation; không rò rỉ cấu trúc nội bộ DB; giới hạn payload và phân trang.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 13 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 13 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `13 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `13-api-design.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 13), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
