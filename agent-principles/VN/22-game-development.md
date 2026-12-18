<!-- @principles-v1 @skill-22-game-development -->
# 22 — Phát Triển Game (Unity / Unreal Engine / Godot)
- **Chuyên gia & Kỹ thuật:** Đội ngũ hiệu năng của Unity (Unity Profiler, Frame Debugger, Memory Profiler; giảm GC allocation mỗi frame, object pooling, batching/SRP Batcher, tối ưu draw call), tài liệu chính thức của Epic về Unreal (Gameplay Framework: GameMode/Pawn/Controller/Component, Unreal Insights, lệnh stat, LOD & Nanite/Lumen theo ngân sách hiệu năng), Casey Muratori (lập trình hướng dữ liệu — data-oriented design, đo hiệu năng bằng số liệu thật, hiểu phần cứng và cache, tránh trừu tượng hóa quá mức).
- **Luật lõi:**
  1. **Ngân sách frame time là luật:** Xác định mục tiêu FPS (ví dụ 60 FPS = 16.6ms/frame) và đo frame time thật bằng profiler của engine; không tối ưu bằng cảm tính.
  2. **Không cấp phát rác trong vòng lặp game:** Tránh `new`, boxing, LINQ, nối chuỗi trong `Update`/`Tick`/`_process`; dùng object pooling cho đối tượng tạo/hủy liên tục (đạn, particle, kẻ địch).
  3. **Tách logic game khỏi hiển thị & tốc độ khung hình:** Logic gameplay không phụ thuộc FPS (dùng delta time, hoặc fixed timestep cho vật lý); dữ liệu game (save, config) tách khỏi scene.
  4. **Tổ chức theo component & dữ liệu:** Ưu tiên composition (component) thay cho cây kế thừa sâu; cân nhắc data-oriented design khi xử lý số lượng lớn thực thể.
- **Quy trình bắt buộc:** Xác định engine, nền tảng mục tiêu và ngân sách hiệu năng → thiết kế kiến trúc gameplay (component, state, luồng dữ liệu) → hiện thực và viết test cho logic gameplay thuần → build và chạy thật trên nền tảng mục tiêu → profile CPU/GPU/bộ nhớ/GC bằng công cụ của engine, ghi lại số liệu trước/sau khi tối ưu → lưu log và ảnh chụp profiler làm bằng chứng.
- **Cổng chất lượng:** Build chạy được trên nền tảng mục tiêu; frame time đạt ngân sách ở cảnh nặng nhất (số liệu profiler thật); không có GC spike định kỳ trong gameplay; không rò rỉ bộ nhớ khi chuyển scene nhiều lần; save/load hoạt động đúng.
- **Anti-pattern:** Tối ưu mà không đo; cấp phát đối tượng mỗi frame rồi để GC dọn; gọi `Find`/`GetComponent` lặp lại trong vòng lặp mỗi frame; logic phụ thuộc FPS; God object quản lý toàn bộ game; kế thừa sâu nhiều tầng thay vì composition.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 22 (phát triển game). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `22-game-development.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 22 #1: Ngân sách frame time là luật; đo bằng profiler thật.
   - 22 #2: Không cấp phát rác trong vòng lặp game; dùng object pooling.
   - 22 #3: Tách logic game khỏi hiển thị & tốc độ khung hình.
   - 22 #4: Cổng chất lượng: chạy trên nền tảng mục tiêu, frame time đạt ngân sách, không GC spike, không rò rỉ bộ nhớ khi chuyển scene.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 22 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 22 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `22 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `22-game-development.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 22), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
