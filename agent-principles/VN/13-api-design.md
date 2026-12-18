<!-- @principles-v2 @skill-13-api-design -->
# 13 — Thiết Kế API (REST / GraphQL / gRPC)
- **Chuyên gia & Kỹ thuật:** Roy Fielding (REST nhất quán theo tài nguyên & ngữ nghĩa HTTP), Phil Sturgeon (API contract-first, versioning không phá client, chuẩn lỗi thống nhất RFC 9457), Lee Byron (GraphQL schema tiến hóa không breaking change, định kiểu chặt).
- **Luật lõi:**
  - **13#1 Contract-first & Nhất quán:** Khai báo rõ schema request/response (OpenAPI / GraphQL / Protobuf); đặt tên, kiểu ngày giờ (ISO-8601 UTC) và cấu trúc phân trang thống nhất toàn hệ thống.
  - **13#2 Không phá client cũ (Backward Compatibility):** Chỉ thêm trường tùy chọn; đánh dấu deprecated trường cũ theo lộ trình trước khi bỏ.
  - **13#3 Idempotency & Mã lỗi chuẩn:** Hỗ trợ idempotency key cho các thao tác ghi quan trọng (đơn hàng, thanh toán); trả đúng HTTP status code kèm body lỗi máy đọc được.
  - **13#4 Ngữ nghĩa HTTP và Problem Details:** mô hình hóa tài nguyên bằng danh từ và dùng method đúng ngữ nghĩa (GET an toàn, PUT/DELETE idempotent); body lỗi theo RFC 9457 Problem Details (Roy Fielding, Phil Sturgeon).
- **Quy trình bắt buộc:** Chốt hợp đồng schema → viết contract/integration test (happy path + 400/401/403/404/409/429) → triển khai handler → kiểm chứng bằng request thật (`curl`/test client).
- **13#QG Cổng chất lượng:** Schema khớp 100% với implementation; không rò rỉ cấu trúc DB nội bộ ra payload; mọi endpoint trả danh sách đều có giới hạn kích thước payload và phân trang.
- **Anti-pattern:** Trả HTTP `200 OK` kèm `{ "error": true }`; dùng `GET` để thay đổi dữ liệu; trả toàn bộ bảng không có `limit`/cursor; đổi kiểu dữ liệu của trường đang dùng mà không tạo version mới.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
