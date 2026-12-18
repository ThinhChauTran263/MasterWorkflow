<!-- @principles-v2 @skill-02-backend -->
# 02 — Code & Kiến trúc Backend
- **Chuyên gia & Kỹ thuật:** John Ousterhout (Deep Modules: giao diện đơn giản che giấu logic phức tạp), Martin Fowler (Refactoring có kỷ luật, tách domain logic khỏi hạ tầng), Armin Ronacher (Write Simple Code, kiểm tra quyền ngay tại call site, fail fast never hang).
- **Luật lõi:**
  - **02#1** Ưu tiên **module sâu**: ít tham số, ít rò rỉ chi tiết nội bộ, hợp đồng rõ ràng.
  - **02#2** Tách biệt nghiệp vụ thuần (domain) với I/O (DB, HTTP, filesystem) để test nhanh mà không phụ thuộc hạ tầng.
  - **02#3** Phụ thuộc tường minh; trạng thái và side-effect tối thiểu; kiểm tra phân quyền/validate ngay tại ranh giới.
  - **02#4** Thận trọng khi thêm dependency mới; ưu tiên hàm thuần rõ ràng thay vì kế thừa sâu.
- **Quy trình bắt buộc:** Đọc convention repo → xác định ranh giới module & kiểu dữ liệu/bất biến → viết test hành vi trước → triển khai tối giản → kiểm tra xử lý lỗi và timeout.
- **02#QG Cổng chất lượng:** Không cảnh báo compiler/linter/typecheck; mọi đường lỗi (timeout, null, input sai) đều trả mã lỗi có cấu trúc và không bao giờ treo tiến trình.
- **Anti-pattern:** Tạo interface/factory chỉ dùng 1 lần; nuốt exception im lặng; nhét logic nghiệp vụ vào controller hoặc SQL trigger khó truy vết; trộn refactor cấu trúc với đổi hành vi.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
