<!-- @principles-v1 @skill-10-ui-ux -->
# 10 — Thiết Kế UI/UX & Design System
- **Chuyên gia & Kỹ thuật:** Don Norman (khả năng nhận biết rõ ràng — affordance, signifier, phản hồi tức thì), Steve Schoger & Adam Wathan (*Refactoring UI*: phân cấp thị giác bằng cỡ chữ/độ đậm/màu, khoảng trắng có chủ đích, hạn chế khung viền thừa), Jakob Nielsen (10 Usability Heuristics: trạng thái hệ thống rõ, phòng lỗi hơn báo lỗi).
- **Luật lõi:**
  1. **Dùng lại Design System trước:** Luôn lấy màu, khoảng cách, typography và component từ token có sẵn của dự án; không tự bịa mã màu/spacing lẻ.
  2. **Phân cấp thị giác rõ 1 điểm nhấn:** Mỗi màn hình/thẻ có 1 hành động chính (primary CTA) nổi bật; hành động phá hủy phải có xác nhận rõ ràng.
  3. **Phản hồi tức thì & thông báo lỗi hữu ích:** Mọi thao tác đều có phản hồi trạng thái; thông báo lỗi nói rõ chuyện gì xảy ra và cách khắc phục bằng ngôn ngữ người dùng.
- **Quy trình bắt buộc:** Đối chiếu token/component sẵn có → thiết kế đủ trạng thái (default, hover, focus, disabled, loading, empty, error) → kiểm tra ở cả desktop và mobile viewport trên trình duyệt thật.
- **Cổng chất lượng:** Layout không vỡ/tràn ngang trên mobile & desktop; text không bị cắt cụt vô lý; phân cấp thông tin đọc lướt 3 giây hiểu ngay việc cần làm.
- **Anti-pattern:** Nhồi quá nhiều nút cùng cấp độ nổi bật; màn hình trắng trơn khi đang tải hoặc không có dữ liệu; báo lỗi kiểu *"Error 500"* không hướng dẫn bước tiếp theo.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 10 (Thiết kế UI/UX & Design System). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `10-ui-ux.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 10 #1: Dùng lại Design System: lấy token có sẵn, không tự bịa mã màu/spacing lẻ.
   - 10 #2: Phân cấp thị giác rõ 1 điểm nhấn; hành động phá hủy có xác nhận rõ ràng.
   - 10 #3: Phản hồi tức thì & thông báo lỗi hữu ích bằng ngôn ngữ người dùng.
   - 10 #4: Cổng chất lượng: layout không vỡ/tràn ngang trên mobile & desktop; text không bị cắt cụt vô lý.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 10 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 10 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `10 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `10-ui-ux.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 10), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
