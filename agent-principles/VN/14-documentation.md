<!-- @principles-v2 @skill-14-documentation -->
# 14 — Tài Liệu Kỹ Thuật & ADR
- **Chuyên gia & Kỹ thuật:** Daniele Procida (hệ thống **Diátaxis**: tách rõ Tutorial, How-to, Reference, Explanation), Michael Nygard (Architecture Decision Records — ADR ngắn gọn ghi lại *Bối cảnh → Quyết định → Hệ quả*).
- **Luật lõi:**
  - **14#1 Tài liệu sống, ngắn gọn, kiểm chứng được:** Chỉ viết những gì người/agent cần để chạy, hiểu quyết định kiến trúc hoặc tích hợp; không bao giờ chép lại code đã tự nói rõ.
  - **14#2 Đúng loại Diátaxis:** Không trộn hướng dẫn thao tác nhanh (How-to) với giải thích lý thuyết dài (Explanation).
  - **14#3 Ghi ADR cho quyết định kiến trúc lớn:** Khi chọn công nghệ, đổi schema lớn hay có trade-off quan trọng, viết 1 ADR ngắn (< 1 trang) nêu lý do và các phương án đã loại.
- **Quy trình bắt buộc:** Xác định đúng đối tượng đọc & loại tài liệu → viết ngắn gọn, chạy thật mọi lệnh shell/API mẫu để kiểm chứng → cập nhật hoặc xóa phần đã lỗi thời.
- **14#QG Cổng chất lượng:** Mọi lệnh ví dụ trong README/How-to đã được chạy thật và kiểm chứng output; không có link chết hay giá trị cấu hình lệch với code hiện tại.
- **Anti-pattern:** Viết hàng trăm dòng markdown không ai bảo trì; để lệnh cài đặt hỏng trong README; ghi lại những điều code/type đã tự thể hiện.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
