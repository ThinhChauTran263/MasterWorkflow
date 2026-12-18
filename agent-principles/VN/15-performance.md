<!-- @principles-v1 @skill-15-performance -->
# 15 — Hiệu Năng & Tối Ưu Hóa
- **Chuyên gia & Kỹ thuật:** Brendan Gregg (*Systems Performance*: phương pháp USE — Utilization, Saturation, Errors; flame graph, đo trước khi đoán), Addy Osmani (Web Performance & Core Web Vitals: LCP, INP, CLS, cắt giảm JS thừa và tải tài nguyên theo đường găng).
- **Luật lõi:**
  1. **Đo trước, tối ưu sau (Measure First):** Tuyệt đối không đoán điểm nghẽn chỉ bằng mắt đọc code; mọi tối ưu phải có baseline đo đạc trước và sau (kèm số lần chạy và phân phối p50/p95/p99).
  2. **Tối ưu đường găng:** Giải quyết nút cổ chai lớn nhất (thuật toán, I/O/DB query, kích thước bundle, render thừa) trước khi tinh chỉnh vi mô.
  3. **Cân bằng độ phức tạp:** Mức tăng hiệu năng nhỏ không đáng để đánh đổi bằng code rối khó bảo trì (quy tắc Simplicity Criterion của Karpathy).
- **Quy trình bắt buộc:** Thiết lập benchmark tái lập được → profile tìm đúng điểm nghẽn → chốt bất biến đúng đắn (test xanh) → áp dụng tối ưu → đo lại trước/sau và loại trừ yếu tố nhiễu.
- **Cổng chất lượng:** Có bảng số liệu trước/sau đo trên cùng môi trường; toàn bộ test đúng đắn vẫn xanh; không tăng bộ nhớ/rò rỉ tài nguyên bất thường.
- **Anti-pattern:** Tối ưu sớm khi chưa có số đo; thêm lớp cache phức tạp gây lệch dữ liệu thay vì sửa câu query chậm; chỉ báo cáo 1 lần chạy tốt nhất mà bỏ qua độ phân tán.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 15 (hiệu năng & tối ưu hóa). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `15-performance.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 15 #1: Đo trước, tối ưu sau (Measure First): baseline trước/sau kèm p50/p95/p99.
   - 15 #2: Tối ưu đường găng: giải quyết nút cổ chai lớn nhất trước.
   - 15 #3: Cân bằng độ phức tạp (Simplicity Criterion của Karpathy).
   - 15 #4: Cổng chất lượng: bảng số liệu trước/sau cùng môi trường; test đúng đắn vẫn xanh; không rò rỉ tài nguyên.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 15 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 15 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `15 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `15-performance.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 15), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
