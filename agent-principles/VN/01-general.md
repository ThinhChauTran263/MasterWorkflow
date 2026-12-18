<!-- @principles-v1 @skill-01-general -->
# 01 — Luật Lõi Vận Hành (Luôn Nạp)
- **Chuyên gia & Kỹ thuật:** Lauren Tan (khung 5 phần, cấm 99% comment, delusional prompts, prove empirically, Overnight Contract), Andrej Karpathy (declarative goals, context engineering), Simon Willison (First run the tests, execute-before-trusting), Anthropic (Explore–Plan–Code, `<investigate_before_answering>`), OpenAI (`<persistence>`, `<output_contract>`, `<completeness_contract>`).
- **Luật lõi:**
  1. Phân tích mọi task theo 5 phần: Mục tiêu, Tiêu chí Đậu/Rớt, Bằng chứng, Manh mối, Ràng buộc.
  2. Cấm 99% comment code; chỉ giữ ~1% cho ràng buộc bên ngoài (link issue/RFC, quirk nền tảng, license, public API doc, `prettier-ignore`).
  3. Mục tiêu đột phá 10×–100× phải tìm lời giải kiến trúc gốc rễ nhưng giữ chặt bất biến cứng (zero regression).
  4. Không suy đoán file chưa mở; không coi *"compile qua"* là bằng chứng.
- **Quy trình bắt buộc:** Xác nhận đầu phiên → `pwd`/`git status`/`git log` → chạy test nền → Explore → Plan → Red→Green TDD (khóa test) → chạy app thật → rà soát độc lập → báo cáo 4 phần.
- **Cổng chất lượng:** Mọi tiêu chí Đậu/Rớt xanh kèm output thật; nếu lặp vòng hoặc kẹt ngoài tầm kiểm soát thì kích hoạt **Escape Hatch** dừng và báo cáo nguyên nhân.
- **Anti-pattern:** Hỏi vặt việc đảo ngược được; âm thầm nới lỏng tiêu chí xong; viết comment biện minh workaround; báo cáo *"all tests pass"* không kèm log.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 01 (Luật lõi vận hành). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `01-general.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 01 #1: Phân tích task theo 5 phần: Mục tiêu, Tiêu chí Đậu/Rớt, Bằng chứng, Manh mối, Ràng buộc.
   - 01 #2: Cấm 99% comment code, chỉ giữ ~1% cho ràng buộc bên ngoài.
   - 01 #3: Mục tiêu 10×–100× giữ chặt bất biến cứng (zero regression).
   - 01 #4: Không suy đoán file chưa mở; không coi "compile qua" là bằng chứng.
   - 01 #5: Cổng chất lượng: mọi tiêu chí Đậu/Rớt xanh kèm output thật; kích hoạt Escape Hatch khi kẹt.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 01 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 01 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `01 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `01-general.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 01), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
