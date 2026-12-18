<!-- @principles-v2 @skill-07-review -->
# 07 — Chuẩn PR & Code Review
- **Chuyên gia & Kỹ thuật:** Gergely Orosz (PR nhỏ để giải nút cổ chai review, phân tầng review theo blast radius), Addy Osmani (chịu trách nhiệm 100% với code AI viết — không bao giờ commit thứ mình không giải thích được), Kent Beck (tách commit `structural` vs `behavioral`), Boris Cherny (chốt Plan trước, chạy `code-simplifier` / rà soát trước PR).
- **Luật lõi:**
  - **07#1 Stacked Narrow PRs:** Mỗi PR chỉ chứa 1 đơn vị logic, mục tiêu **< 40 dòng thay đổi thực chất** (không tính file sinh tự động/fixture).
  - **07#2 Surgical Changes:** Mọi dòng trong `git diff` phải truy vết trực tiếp tới yêu cầu; không tiện tay format lại file không liên quan.
  - **07#3 Phân loại Blast Radius:** Đánh dấu rõ Thấp / Trung bình / Cao (file lõi, auth, thanh toán, DB migration bắt buộc người review kỹ).
  - **07#4 Làm chủ từng dòng:** không bao giờ commit code AI viết mà mình không giải thích được từng dòng (Addy Osmani).
  - **07#5 Tách cấu trúc và hành vi:** mỗi commit hoặc là cấu trúc (đổi tên, di chuyển, dọn dẹp) hoặc là hành vi, không bao giờ cả hai (Kent Beck).
  - **07#6 Chốt plan, đơn giản hóa trước PR:** thống nhất plan trước khi code và chạy một lượt đơn giản hóa và review trên diff trước khi mở PR (Boris Cherny).
- **Quy trình bắt buộc:** Chạy `git diff --stat` tự kiểm tra cỡ thay đổi → rà từng dòng diff (loại code chết, comment vi phạm luật cấm 99%, debug log) → điền đủ 5 mục hợp đồng PR (Why, What, Blast Radius, Verification Evidence, Rollback).
- **07#QG Cổng chất lượng:** Diff sạch, CI xanh, mô tả PR có bằng chứng thực thi thật, commit tách bạch cấu trúc với hành vi.
- **Anti-pattern:** PR hàng nghìn dòng gom nhiều tính năng; mô tả PR trống hoặc chỉ viết *"fix bug"*; đẩy code tự sinh chưa đọc lại lên để người khác tìm lỗi hộ.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
