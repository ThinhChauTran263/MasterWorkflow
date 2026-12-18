<!-- @principles-v1 @skill-06-security -->
# 06 — Bảo Mật Theo Thiết Kế
- **Chuyên gia & Kỹ thuật:** Dan Kaminsky (phòng thủ nhiều lớp, không tin tưởng đầu vào mạng/hệ thống), Troy Hunt (bảo vệ xác thực/mật khẩu/phiên, giảm diện tích rò rỉ dữ liệu), OWASP Top 10 & ASVS (chống injection, broken access control, SSRF, XSS, CSRF).
- **Luật lõi:**
  1. **Không bao giờ tin input từ client/bên ngoài:** Validate schema, kiểu và giới hạn ngay tại ranh giới; luôn dùng parameterized query / ORM an toàn.
  2. **Đặc quyền tối thiểu (Least Privilege):** Kiểm tra xác thực (AuthN) và phân quyền (AuthZ) ở mọi endpoint/tài nguyên phía server, không dựa vào ẩn nút trên UI.
  3. **Bảo vệ bí mật tuyệt đối:** Không commit key/token/mật khẩu; không in secret hay PII vào log hoặc thông báo lỗi trả về client.
  4. Mật khẩu hash bằng thuật toán chuẩn (Argon2id/bcrypt); cookie phiên đặt `HttpOnly`, `Secure`, `SameSite`.
- **Quy trình bắt buộc:** Rà soát bề mặt tấn công (input, auth, quyền, secret, dependency) → viết test phủ trường hợp trái phép (401/403) và input độc hại → kiểm tra log không rò rỉ dữ liệu nhạy cảm.
- **Cổng chất lượng:** Không còn secret hardcode; mọi endpoint nhạy cảm đều có test kiểm tra quyền; dependency mới không có lỗ hổng nghiêm trọng.
- **Anti-pattern:** Nối chuỗi SQL/shell từ input người dùng; tắt kiểm tra TLS/CORS `*` kèm credentials; trả stack trace nội bộ ra API công khai; tự chế thuật toán mã hóa.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 06 (Bảo mật theo thiết kế). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `06-security.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 06 #1: Không tin input từ client/bên ngoài: validate tại ranh giới, dùng parameterized query / ORM an toàn.
   - 06 #2: Đặc quyền tối thiểu: kiểm tra AuthN và AuthZ ở mọi endpoint/tài nguyên phía server.
   - 06 #3: Bảo vệ bí mật tuyệt đối: không commit key/token/mật khẩu; không in secret hay PII vào log/lỗi.
   - 06 #4: Hash mật khẩu bằng Argon2id/bcrypt; cookie phiên đặt HttpOnly, Secure, SameSite.
   - 06 #5: Cổng chất lượng: không còn secret hardcode; endpoint nhạy cảm có test kiểm tra quyền.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 06 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 06 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `06 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `06-security.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 06), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
