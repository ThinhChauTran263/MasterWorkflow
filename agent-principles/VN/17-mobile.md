<!-- @principles-v1 @skill-17-mobile -->
# 17 — Phát Triển Mobile (Android / iOS)
- **Chuyên gia & Kỹ thuật:** Jake Wharton (Android/Kotlin chuẩn mực, quản lý luồng/bộ nhớ chặt, tránh rò rỉ tài nguyên), Paul Hudson (Swift/iOS idiomatic, thiết kế UI khai báo gọn và quản lý vòng đời an toàn).
- **Luật lõi:**
  1. **Không bao giờ chặn Main/UI Thread:** Mọi tác vụ mạng, đĩa, parse JSON lớn hay DB phải chạy trên background thread/coroutine; giữ khung hình mượt 60/120fps.
  2. **Tôn trọng vòng đời & ngoại tuyến (Offline-first):** Xử lý đúng khi app vào nền, xoay màn hình, bị hệ điều hành thu hồi bộ nhớ hoặc mất mạng đột ngột; cache hợp lý và đồng bộ an toàn.
  3. **Tiết kiệm pin, RAM & dung lượng:** Hủy subscription/job theo lifecycle, tải ảnh đúng kích thước hiển thị, xin quyền (permission) đúng lúc người dùng cần kèm giải thích.
- **Quy trình bắt buộc:** Kiểm tra vòng đời màn hình & luồng dữ liệu → viết unit test cho ViewModel/logic → build và chạy thử trên emulator/thiết bị thật (kể cả kịch bản mạng yếu/offline và xoay màn hình).
- **Cổng chất lượng:** Không crash/ANR, không memory leak ở các màn hình vừa sửa, hoạt động ổn định khi ngắt mạng và mở lại app.
- **Anti-pattern:** Gọi I/O trên Main Thread; giữ tham chiếu `Activity`/`Context` trong singleton gây leak bộ nhớ; xin toàn bộ quyền nhạy cảm ngay màn hình mở đầu.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 17 (phát triển mobile). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `17-mobile.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 17 #1: Không bao giờ chặn Main/UI Thread.
   - 17 #2: Tôn trọng vòng đời & offline-first.
   - 17 #3: Tiết kiệm pin, RAM & dung lượng; xin quyền đúng lúc.
   - 17 #4: Cổng chất lượng: không crash/ANR, không memory leak, ổn định khi ngắt mạng và mở lại app.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 17 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 17 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `17 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `17-mobile.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 17), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
