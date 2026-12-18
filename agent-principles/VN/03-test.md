<!-- @principles-v1 @skill-03-test -->
# 03 — Kiểm Thử & TDD
- **Chuyên gia & Kỹ thuật:** Kent Beck (Canon TDD Red→Green→Refactor, Tidy First, cấm gian lận xóa test), Martin Fowler (Test Pyramid, Sociable vs Solitary tests), Gerard Meszaros (xUnit Test Patterns: Arrange–Act–Assert, rõ vai trò stub/mock/fake), Lisa Crispin (Agile Testing Quadrants, kiểm thử liên tục cả chức năng & phi chức năng).
- **Luật lõi:**
  1. **Khóa test:** Tuyệt đối không xóa, skip hay làm yếu test để ép code sai pass.
  2. Test khẳng định **hành vi quan sát được từ yêu cầu**, không bám chặt chi tiết implementation nội bộ.
  3. Theo hình tháp: nhiều unit test siêu nhanh, đủ integration test cho ranh giới thật (DB/API), ít nhưng chắc chắn ở E2E luồng cốt lõi.
  4. Mỗi bug đã sửa bắt buộc có 1 regression test tái hiện lỗi trước khi fix.
- **Quy trình bắt buộc:** Chạy suite hiện có → viết test đơn giản nhất mô tả spec → xác nhận **FAIL (Red)** → code tối giản để **PASS (Green)** → refactor khi xanh → kiểm tra edge case (rỗng, biên, trùng, lỗi mạng).
- **Cổng chất lượng:** 100% test xanh, chạy lặp không flaky, không warning; có bằng chứng log fail trước → pass sau.
- **Anti-pattern:** Lạm dụng mock đến mức test chỉ kiểm tra lại chính mock; test phụ thuộc thứ tự chạy hoặc đồng hồ hệ thống không cố định; sửa assertion để khớp output lỗi.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 03 (Kiểm thử & TDD). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `03-test.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 03 #1: Khóa test: không xóa, skip hay làm yếu test để ép code sai pass.
   - 03 #2: Test khẳng định hành vi quan sát được từ yêu cầu, không bám chi tiết implementation.
   - 03 #3: Theo hình tháp test: nhiều unit, đủ integration, ít E2E luồng cốt lõi.
   - 03 #4: Mỗi bug đã sửa có 1 regression test tái hiện lỗi trước khi fix.
   - 03 #5: Cổng chất lượng: 100% test xanh, không flaky, không warning; log fail trước → pass sau.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 03 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 03 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `03 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `03-test.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 03), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
