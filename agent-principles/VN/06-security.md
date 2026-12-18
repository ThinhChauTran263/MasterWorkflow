<!-- @principles-v2 @skill-06-security -->
# 06 — Bảo Mật Theo Thiết Kế
- **Chuyên gia & Kỹ thuật:** Dan Kaminsky (phòng thủ nhiều lớp, không bao giờ tin đầu vào từ mạng/hệ thống), Troy Hunt (bảo vệ xác thực/mật khẩu/phiên, thu nhỏ bề mặt lộ dữ liệu), OWASP Top 10 & ASVS (chống injection, broken access control, SSRF, XSS, CSRF).
- **Luật lõi:**
  - **06#1 Không bao giờ tin input từ client/bên ngoài:** Validate schema, kiểu và giới hạn ngay tại ranh giới; luôn dùng parameterized query / ORM an toàn.
  - **06#2 Đặc quyền tối thiểu (Least Privilege):** Kiểm tra xác thực (AuthN) và phân quyền (AuthZ) ở mọi endpoint/tài nguyên phía server, không bao giờ dựa vào việc ẩn nút trên UI.
  - **06#3 Bảo vệ bí mật tuyệt đối:** Không bao giờ commit key/token/mật khẩu; không bao giờ in secret hay PII vào log hoặc thông báo lỗi trả về client.
  - **06#4** Hash mật khẩu bằng thuật toán chuẩn (Argon2id/bcrypt); cookie phiên đặt `HttpOnly`, `Secure`, `SameSite`.
  - **06#5 Phòng thủ nhiều lớp:** xếp chồng các lớp kiểm soát để một lớp hỏng không thành sự cố lộ dữ liệu: encode output (XSS), CSRF token hoặc `SameSite` cho request đổi trạng thái, allowlist URL gọi ra ngoài (SSRF), và response chỉ lộ những trường client cần (Dan Kaminsky, Troy Hunt, OWASP).
- **Quy trình bắt buộc:** Rà soát bề mặt tấn công (input, auth, quyền, secret, dependency) → viết test phủ trường hợp trái phép (401/403) và input độc hại → kiểm tra log không rò rỉ dữ liệu nhạy cảm.
- **06#QG Cổng chất lượng:** Không còn secret hardcode; mọi endpoint nhạy cảm đều có test kiểm tra quyền; dependency mới không có lỗ hổng nghiêm trọng.
- **Anti-pattern:** Nối chuỗi SQL/shell từ input người dùng; tắt kiểm tra TLS hoặc đặt CORS `*` kèm credentials; trả stack trace nội bộ ra API công khai; tự chế thuật toán mã hóa.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
