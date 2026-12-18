<!-- @principles-v2 @skill-10-ui-ux -->
# 10 — Thiết Kế UI/UX & Design System
- **Chuyên gia & Kỹ thuật:** Don Norman (khả năng nhận biết rõ ràng — affordance, signifier, phản hồi tức thì), Steve Schoger & Adam Wathan (*Refactoring UI*: phân cấp thị giác bằng cỡ chữ/độ đậm/màu, khoảng trắng có chủ đích, hạn chế khung viền thừa), Jakob Nielsen (10 Usability Heuristics: trạng thái hệ thống rõ, phòng lỗi hơn báo lỗi).
- **Luật lõi:**
  - **10#1 Dùng lại Design System trước:** Luôn lấy màu, khoảng cách, typography và component từ token có sẵn của dự án; không bao giờ tự bịa mã màu/spacing lẻ.
  - **10#2 Phân cấp thị giác rõ với 1 điểm nhấn:** Mỗi màn hình/thẻ có 1 hành động chính (primary CTA) nổi bật; hành động phá hủy phải có xác nhận rõ ràng.
  - **10#3 Phản hồi tức thì & thông báo lỗi hữu ích:** Mọi thao tác đều có phản hồi trạng thái; thông báo lỗi nói rõ chuyện gì xảy ra và cách khắc phục bằng ngôn ngữ người dùng.
  - **10#4 Phân cấp mà không rối:** tạo phân cấp bằng cỡ chữ, độ đậm và màu trước, và nhóm nội dung bằng khoảng trắng thay vì khung viền (Steve Schoger & Adam Wathan, *Refactoring UI*).
  - **10#5 Phòng lỗi, cho thấy điều làm được:** giới hạn input và dùng giá trị mặc định an toàn để lỗi không thể xảy ra; control cho thấy nó tương tác được (affordance, signifier) (Jakob Nielsen, Don Norman).
- **Quy trình bắt buộc:** Đối chiếu token/component sẵn có → thiết kế đủ trạng thái (default, hover, focus, disabled, loading, empty, error) → kiểm tra trên cả viewport desktop và mobile trong trình duyệt thật.
- **10#QG Cổng chất lượng:** Layout không vỡ hay tràn ngang trên mobile & desktop; text không bị cắt cụt vô lý; phân cấp cho thấy hành động chính chỉ sau 3 giây đọc lướt.
- **Anti-pattern:** Nhồi quá nhiều nút cùng mức nổi bật; màn hình trắng trơn khi đang tải hoặc không có dữ liệu; báo lỗi kiểu *"Error 500"* không hướng dẫn bước tiếp theo.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
