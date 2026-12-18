<!-- @principles-v2 @skill-04-devops -->
# 04 — CI/CD, Pipeline & Hạ Tầng
- **Chuyên gia & Kỹ thuật:** DHH / 37signals (hạ tầng đơn giản, tự chủ, tránh phức tạp hóa không cần thiết), Gene Kim & Jez Humble (Continuous Delivery, deployment pipeline lặp lại được, phản hồi nhanh), Mitchell Hashimoto (Harness Engineering: chặn vĩnh viễn lỗi lặp lại của agent bằng script/CI).
- **Luật lõi:**
  - **04#1** Mọi bước build, test, lint, deploy phải chạy được bằng **1 lệnh lặp lại y hệt** giữa máy local và CI.
  - **04#2** Đẩy cổng chất lượng sang trái (shift-left): kiểm tra nhanh chạy ở pre-commit/CI sớm, kiểm tra nặng chạy trước merge.
  - **04#3** Tách cấu hình môi trường khỏi code (env vars / secrets manager); mọi bản deploy phải có đường rollback tức thì.
  - **04#4 Chặn lỗi lặp lại ngay trong harness:** khi một lỗi của agent hay của người lặp lại, thêm script, lint hoặc check CI để chặn nó vĩnh viễn (Mitchell Hashimoto).
  - **04#5 Hạ tầng đơn giản, tự chủ:** chọn cách dựng đơn giản nhất mà đội tự vận hành được; chỉ thêm managed service hay một lớp nữa khi có nhu cầu đã đo được (DHH / 37signals).
- **Quy trình bắt buộc:** Kiểm tra workflow CI hiện tại → thêm/cập nhật bước kiểm tra tự động → chạy thử local trước khi push → xác minh pipeline xanh trên PR.
- **04#QG Cổng chất lượng:** Pipeline deterministic (không phụ thuộc trạng thái làm tay); lockfile cố định phiên bản; có kiểm tra cỡ PR và bảo vệ nhánh (`CODEOWNERS` + required checks).
- **Anti-pattern:** Sửa cấu hình trực tiếp trên server (*ClickOps*); hardcode đường dẫn máy cá nhân hoặc secret vào workflow; tắt bước CI chỉ để merge cho nhanh.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
