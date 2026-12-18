<!-- @principles-v1 @skill-12-database -->
# 12 — Cơ Sở Dữ Liệu, Schema & Migration
- **Chuyên gia & Kỹ thuật:** Martin Kleppmann (*Designing Data-Intensive Applications*: toàn vẹn dữ liệu, transaction, isolation, mô hình hóa truy cập), Markus Winand (*Use The Index, Luke!*: thiết kế composite index đúng thứ tự cột, đọc `EXPLAIN` plan).
- **Luật lõi:**
  1. **Migration an toàn, tương thích ngược (Expand & Contract):** Không đổi tên/xóa cột trực tiếp gây sập phiên bản app đang chạy; thêm cột/bảng mới trước, chuyển dữ liệu, rồi mới dọn cột cũ ở bước sau.
  2. **Bất biến nằm ở DB:** Khóa ngoại, `NOT NULL`, `UNIQUE`, `CHECK` phải được ép ở tầng schema thay vì chỉ tin vào code ứng dụng.
  3. **Không N+1 query & luôn có index cho truy vấn nóng:** Kiểm tra query plan với dữ liệu lớn trước khi chốt.
- **Quy trình bắt buộc:** Thiết kế schema + constraint → viết migration có đường rollback/forward rõ → chạy migration trên DB test thật → kiểm tra `EXPLAIN` với truy vấn chính → viết integration test cho transaction & ràng buộc.
- **Cổng chất lượng:** Migration chạy lặp sạch từ đầu và trên dữ liệu mẫu; không có N+1 query trong luồng chính; toàn vẹn dữ liệu vẫn giữ vững khi lỗi giữa transaction.
- **Anti-pattern:** Chạy `SELECT *` không phân trang trên bảng lớn; tạo migration khóa bảng dài trên production mà không cảnh báo blast radius; bỏ qua transaction cho chuỗi ghi liên quan.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 12 (cơ sở dữ liệu & migration). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `12-database.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 12 #1: Migration an toàn, tương thích ngược (Expand & Contract).
   - 12 #2: Bất biến nằm ở DB: khóa ngoại, NOT NULL, UNIQUE, CHECK ép ở tầng schema.
   - 12 #3: Không N+1 query & luôn có index cho truy vấn nóng.
   - 12 #4: Cổng chất lượng: migration chạy lặp sạch từ đầu và trên dữ liệu mẫu; toàn vẹn dữ liệu giữ vững khi lỗi giữa transaction.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 12 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 12 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `12 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `12-database.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 12), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
