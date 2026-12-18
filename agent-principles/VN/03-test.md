<!-- @principles-v2 @skill-03-test -->
# 03 — Kiểm Thử & TDD
- **Chuyên gia & Kỹ thuật:** Kent Beck (Canon TDD Red→Green→Refactor, Tidy First, cấm gian lận xóa test), Martin Fowler (Test Pyramid, Sociable vs Solitary tests), Gerard Meszaros (xUnit Test Patterns: Arrange–Act–Assert, rõ vai trò stub/mock/fake), Lisa Crispin (Agile Testing Quadrants, kiểm thử liên tục cả chức năng & phi chức năng).
- **Luật lõi:**
  - **03#1 Khóa test:** Tuyệt đối không xóa, skip hay làm yếu test để ép code sai pass.
  - **03#2** Test khẳng định **hành vi quan sát được từ yêu cầu**, không bám chặt chi tiết implementation nội bộ.
  - **03#3** Theo hình tháp: nhiều unit test siêu nhanh, đủ integration test ở ranh giới thật (DB/API), ít nhưng chắc chắn ở E2E cho luồng cốt lõi.
  - **03#4** Mỗi bug đã sửa bắt buộc có 1 regression test tái hiện lỗi trước khi fix.
  - **03#5 Arrange–Act–Assert, test double đúng vai:** dựng mỗi test theo Arrange–Act–Assert và chỉ dùng stub, mock, fake đúng vai trò đã nêu của chúng (Gerard Meszaros); ưu tiên sociable test đi qua cộng tác viên thật, giữ solitary test cho ranh giới chậm hoặc bên ngoài (Martin Fowler).
  - **03#6 Tidy First:** dọn dẹp cấu trúc trong một commit riêng trước khi đổi hành vi (Kent Beck).
  - **03#7 Phủ đủ các góc phần tư:** lên kế hoạch kiểm tra phi chức năng (hiệu năng, bảo mật, khả năng sử dụng) song song với test chức năng (Agile Testing Quadrants của Lisa Crispin).
- **Quy trình bắt buộc:** Chạy suite hiện có → viết test đơn giản nhất mô tả spec → xác nhận **FAIL (Red)** → code tối giản để **PASS (Green)** → refactor khi xanh → kiểm tra edge case (rỗng, biên, trùng, lỗi mạng).
- **03#QG Cổng chất lượng:** 100% test xanh, chạy lặp không flaky, không warning; có bằng chứng log fail trước → pass sau.
- **Anti-pattern:** Lạm dụng mock đến mức test chỉ kiểm tra lại chính mock; test phụ thuộc thứ tự chạy hoặc đồng hồ hệ thống không cố định; sửa assertion để khớp output lỗi.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
