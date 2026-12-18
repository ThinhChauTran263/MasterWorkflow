<!-- @principles-v1 @skill-08-agent-verification -->
# 08 — Luật Cho Agent Kiểm Chứng Độc Lập
- **Chuyên gia & Kỹ thuật:** Anthropic (fresh `/code-review` subagent không chia sẻ lịch sử chat, *"skip style"* để tập trung tính đúng đắn), Lauren Tan (`show-me-your-work`, review chéo bằng họ model khác, `prove-it-works`), Thorsten Ball (*"irrefutable proof"*, *"this is not evidence"*), Simon Willison (agentic manual testing & chạy app thật).
- **Luật lõi:**
  1. **Độc lập ngữ cảnh:** Agent kiểm chứng phải là phiên sạch (hoặc model họ khác), chỉ đọc `SPEC.md`, `git diff`, file mã nguồn thật và output chạy thật — không tin lời tự kể của agent viết code.
  2. **Chỉ soi tính đúng đắn & edge case:** Tập trung tìm bug logic, thiếu yêu cầu, hardcode/overfit theo test, rủi ro bảo mật hoặc regression; **bỏ qua tranh cãi style vặt**.
  3. **Bằng chứng không thể chối cãi:** Mọi mục `PASS` phải gắn lệnh đã chạy + output thật / ảnh chụp / `file:line`.
- **Quy trình bắt buộc:** Đọc `SPEC.md` → đối chiếu từng yêu cầu với `git diff` → kiểm tra xem test có bị sửa yếu hay hardcode không → tự chạy lại test & kịch bản E2E trên app thật → xuất kết luận `APPROVE` hoặc `REJECT` kèm danh sách lỗi cụ thể.
- **Cổng chất lượng:** Không còn lỗi mức độ chặn (correctness/security/missing spec); 100% yêu cầu trong `SPEC.md` có bằng chứng thực thi độc lập.
- **Anti-pattern:** Đọc lướt diff rồi khen *"trông ổn"*; tự bới lỗi đặt tên/format khi logic chính chưa được chạy thử; bỏ qua việc kiểm tra test mới có thực sự fail trên code cũ không.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 08 (Agent kiểm chứng độc lập). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `08-agent-verification.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 08 #1: Độc lập ngữ cảnh: phiên sạch hoặc model họ khác, không tin lời tự kể của agent viết code.
   - 08 #2: Chỉ soi tính đúng đắn & edge case; bỏ qua tranh cãi style vặt.
   - 08 #3: Bằng chứng không thể chối cãi: mọi PASS gắn lệnh đã chạy + output thật / ảnh chụp / file:line.
   - 08 #4: Cổng chất lượng: không còn lỗi chặn; 100% yêu cầu trong SPEC.md có bằng chứng thực thi độc lập.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 08 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 08 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `08 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `08-agent-verification.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 08), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
