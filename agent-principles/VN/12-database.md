<!-- @principles-v2 @skill-12-database -->
# 12 — Cơ Sở Dữ Liệu, Schema & Migration
- **Chuyên gia & Kỹ thuật:** Martin Kleppmann (*Designing Data-Intensive Applications*: toàn vẹn dữ liệu, transaction, isolation, mô hình hóa truy cập), Markus Winand (*Use The Index, Luke!*: thứ tự cột trong composite index, đọc `EXPLAIN` plan).
- **Luật lõi:**
  - **12#1 Migration an toàn, tương thích ngược (Expand & Contract):** Không bao giờ đổi tên/xóa cột trực tiếp theo cách làm sập các phiên bản app đang chạy; thêm cột/bảng mới trước, backfill, rồi mới xóa cột cũ ở một bước sau.
  - **12#2 Bất biến nằm ở DB:** Khóa ngoại, `NOT NULL`, `UNIQUE` và `CHECK` phải được ép ở tầng schema thay vì chỉ tin vào code ứng dụng.
  - **12#3 Không N+1 query & có index cho truy vấn nóng:** Kiểm tra query plan với khối lượng dữ liệu thực tế trước khi chốt.
  - **12#4 Transaction và isolation có chủ đích:** gói các thao tác ghi liên quan vào một transaction và chọn mức isolation theo bất thường cần chặn (lost update, write skew) (Martin Kleppmann).
  - **12#5 Index theo truy vấn:** sắp cột composite index theo bộ lọc bằng (equality) của truy vấn trước, rồi tới cột range hoặc sort, và xác nhận bằng `EXPLAIN` (Markus Winand).
- **Quy trình bắt buộc:** Thiết kế schema + constraint → viết migration có đường rollback/forward rõ → chạy migration trên DB test thật → kiểm tra `EXPLAIN` với truy vấn chính → viết integration test cho transaction & ràng buộc.
- **12#QG Cổng chất lượng:** Migration chạy sạch từ đầu và trên dữ liệu mẫu; không có N+1 query trong luồng chính; toàn vẹn dữ liệu vẫn giữ khi lỗi xảy ra giữa transaction.
- **Anti-pattern:** `SELECT *` không phân trang trên bảng lớn; migration khóa bảng trên production mà không cảnh báo blast radius; bỏ transaction cho chuỗi ghi liên quan.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
