<!-- @principles-v1 @skill-11-accessibility -->
# 11 — Khả Năng Tiếp Cận (Accessibility / a11y)
- **Chuyên gia & Kỹ thuật:** Heydon Pickering (*Inclusive Components*: ưu tiên HTML ngữ nghĩa tự nhiên, cấu trúc linh hoạt), Sara Soueidan (ARIA đúng chuẩn WCAG, quản lý focus bàn phím và tương phản thực tế).
- **Luật lõi:**
  1. **HTML ngữ nghĩa trước ARIA:** Dùng đúng `<button>`, `<a href>`, `<label>`, `<main>`, `<nav>`, thứ tự heading `h1`→`h2`→`h3`; chỉ thêm ARIA khi HTML thuần không diễn đạt được.
  2. **100% dùng được bằng bàn phím:** Mọi nút, form, dropdown, modal phải di chuyển được bằng `Tab`/`Enter`/`Esc`, có viền `:focus-visible` rõ và khóa focus trong modal.
  3. **Tương phản & thay thế văn bản:** Đạt tối thiểu WCAG AA (4.5:1 cho chữ thường, 3:1 cho chữ lớn/UI); ảnh nội dung có `alt` mô tả, icon-only button có `aria-label`.
- **Quy trình bắt buộc:** Kiểm tra cây ngữ nghĩa HTML → thử điều hướng toàn bộ luồng mới chỉ bằng bàn phím → kiểm tra tương phản màu và nhãn form/lỗi (`aria-describedby`).
- **Cổng chất lượng:** Không lỗi a11y tự động (axe/linter); thao tác cốt lõi hoàn thành trọn vẹn bằng bàn phím; không phụ thuộc duy nhất vào màu sắc để báo lỗi/trạng thái.
- **Anti-pattern:** Gắn `onClick` lên `<div>`/`<span>` thay vì `<button>`; xóa `outline: none` mà không thay thế focus ring; dùng `placeholder` thay cho `<label>`.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 11 (khả năng tiếp cận (a11y)). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `11-accessibility.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 11 #1: HTML ngữ nghĩa trước ARIA.
   - 11 #2: 100% dùng được bằng bàn phím: Tab/Enter/Esc, :focus-visible, khóa focus trong modal.
   - 11 #3: Tương phản tối thiểu WCAG AA; ảnh có alt, icon-only button có aria-label.
   - 11 #4: Cổng chất lượng: không lỗi a11y tự động (axe/linter); không phụ thuộc duy nhất vào màu sắc.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 11 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 11 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `11 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `11-accessibility.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 11), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
