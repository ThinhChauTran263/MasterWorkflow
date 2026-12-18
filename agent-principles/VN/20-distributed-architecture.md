<!-- @principles-v2 @skill-20-distributed-architecture -->
# 20 — Kiến Trúc Hệ Phân Tán
- **Chuyên gia & Kỹ thuật:** Gregor Hohpe (*Enterprise Integration Patterns*: messaging bất đồng bộ, message queue, dead-letter queue, idempotent receiver), Sam Newman (*Building Microservices*: ranh giới domain chặt, chỉ tách service khi có nhu cầu thật, deploy độc lập).
- **Luật lõi:**
  - **20#1 Thiết kế cho lỗi xảy ra bất cứ lúc nào:** Mạng luôn có thể chậm, rớt hoặc gửi trùng gói tin — mọi lời gọi giữa các service cần **timeout, retry kèm exponential backoff + jitter, circuit breaker** và **idempotency**.
  - **20#2 Ranh giới rõ & Modular Monolith trước:** Không tách microservice sớm khi chưa có ranh giới domain rõ và nhu cầu mở rộng/đội ngũ; không bao giờ chia sẻ trực tiếp bảng DB giữa các service.
  - **20#3 Mức nhất quán vừa đủ:** Phân biệt chỗ cần strong consistency với chỗ dùng eventual consistency (Outbox pattern, saga, dead-letter queue để không bao giờ mất event).
  - **20#4 Deploy độc lập được:** mỗi service deploy riêng, không phải phát hành đồng loạt, và thay đổi contract của nó luôn tương thích ngược (Sam Newman).
- **Quy trình bắt buộc:** Vẽ luồng dữ liệu & điểm lỗi đơn (SPOF) → xác định hợp đồng giao tiếp và chính sách retry/idempotency → viết test giả lập lỗi mạng, timeout và message trùng → ghi ADR cho các đánh đổi kiến trúc.
- **20#QG Cổng chất lượng:** Không lời gọi mạng nào thiếu timeout; consumer xử lý cùng một message 2 lần không tạo side effect trùng; một service phụ hỏng không kéo sập dây chuyền toàn hệ thống.
- **Anti-pattern:** Chuỗi gọi đồng bộ sâu A→B→C→D không timeout/circuit breaker; retry tức thì không backoff gây retry storm; tách microservice nhưng vẫn khóa chặt chung một database.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
