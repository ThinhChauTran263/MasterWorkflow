<!-- @principles-v1 @skill-05-docker -->
# 05 — Docker & Đóng Gói Container
- **Chuyên gia & Kỹ thuật:** Docker Official Best Practices (multi-stage builds, layer caching, `.dockerignore`), Bret Fisher (container nhỏ gọn chuẩn production, tín hiệu dừng PID 1), Kelsey Hightower (stateless immutable artifacts, cấu hình ngoài image).
- **Luật lõi:**
  1. Bắt buộc dùng **multi-stage build** để tách môi trường build khỏi runtime image cuối.
  2. Sắp xếp layer từ ít thay đổi đến hay thay đổi (copy manifest/lockfile → cài dependency → copy source) để tận dụng cache.
  3. Ghim phiên bản base image rõ ràng (digest hoặc tag cụ thể, không dùng `:latest`), ưu tiên image tối giản (`slim`/`distroless`/`alpine`).
  4. Chạy container bằng **non-root user**, khai báo `HEALTHCHECK` và có `.dockerignore` đầy đủ.
- **Quy trình bắt buộc:** Kiểm tra `.dockerignore` → viết/sửa `Dockerfile` multi-stage → build thật (`docker build`) → chạy container thật và kiểm tra healthcheck + log + kích thước image.
- **Cổng chất lượng:** Image build sạch, chạy được với non-root, không chứa build tool/source thừa hay file `.env`/secret trong bất kỳ layer nào.
- **Anti-pattern:** Dùng `FROM node:latest`; chạy app bằng `root`; copy cả `.git` và `node_modules` vào context; nhét API key qua `ARG`/`ENV` vào image.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 05 (Docker & container). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `05-docker.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 05 #1: Bắt buộc multi-stage build.
   - 05 #2: Sắp xếp layer từ ít thay đổi đến hay thay đổi để tận dụng cache.
   - 05 #3: Ghim phiên bản base image, không dùng :latest.
   - 05 #4: Chạy non-root, khai báo HEALTHCHECK, có .dockerignore đầy đủ.
   - 05 #5: Cổng chất lượng: không chứa build tool/source thừa hay .env/secret trong bất kỳ layer nào.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 05 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 05 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `05 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `05-docker.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 05), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
