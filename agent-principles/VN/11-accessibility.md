<!-- @principles-v2 @skill-11-accessibility -->
# 11 — Khả Năng Tiếp Cận (Accessibility / a11y)
- **Chuyên gia & Kỹ thuật:** Heydon Pickering (*Inclusive Components*: HTML ngữ nghĩa trước tiên, cấu trúc bền vững), Sara Soueidan (ARIA đúng chuẩn WCAG, quản lý focus bàn phím, tương phản trong thực tế).
- **Luật lõi:**
  - **11#1 HTML ngữ nghĩa trước ARIA:** Dùng đúng `<button>`, `<a href>`, `<label>`, `<main>`, `<nav>` và thứ tự heading `h1`→`h2`→`h3`; chỉ thêm ARIA khi HTML native không diễn đạt được.
  - **11#2 100% dùng được bằng bàn phím:** Mọi nút, form, dropdown và modal phải dùng được với `Tab`/`Enter`/`Esc`, có viền `:focus-visible` rõ và giữ focus bên trong modal.
  - **11#3 Tương phản & văn bản thay thế:** Đạt tối thiểu WCAG AA (4.5:1 cho chữ thường, 3:1 cho chữ lớn/UI); ảnh nội dung có `alt` mô tả, nút chỉ có icon có `aria-label`.
- **Quy trình bắt buộc:** Kiểm tra cây HTML ngữ nghĩa → điều hướng toàn bộ luồng mới chỉ bằng bàn phím → kiểm tra tương phản màu và nhãn form/lỗi (`aria-describedby`).
- **11#QG Cổng chất lượng:** Không lỗi a11y tự động (axe/linter); luồng cốt lõi hoàn thành trọn vẹn chỉ bằng bàn phím; không bao giờ chỉ dựa vào màu sắc để báo lỗi/trạng thái.
- **Anti-pattern:** Gắn `onClick` lên `<div>`/`<span>` thay vì `<button>`; xóa outline (`outline: none`) mà không có focus ring thay thế; dùng `placeholder` thay cho `<label>`.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
