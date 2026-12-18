<!-- @principles-v2 @skill-09-frontend -->
# 09 — Frontend & Kiến Trúc UI
- **Chuyên gia & Kỹ thuật:** Evan You (reactivity gọn rõ, Composition/tách logic tái sử dụng trong Vue), Rich Harris (gửi ít JavaScript thừa xuống trình duyệt, ưu tiên chuẩn nền tảng web), Dan Abramov (luồng dữ liệu một chiều, nguồn sự thật duy nhất cho state, tránh effect thừa).
- **Luật lõi:**
  - **09#1 Một nguồn sự thật cho state:** Tính giá trị dẫn xuất (derived state) trực tiếp thay vì đồng bộ tay qua effect/watcher gây bug lệch trạng thái.
  - **09#2 Component nhỏ, trách nhiệm rõ:** Tách tầng gọi API/lấy dữ liệu khỏi component hiển thị thuần túy.
  - **09#3** Luôn xử lý đủ 4 trạng thái UI cho dữ liệu bất đồng bộ: **loading, empty, error, success** (kèm hủy request cũ để tránh race condition).
  - **09#4 Gửi ít JavaScript hơn:** dùng tính năng của nền tảng web (phần tử native, HTML form, CSS) trước khi thêm thư viện hay code phía client (Rich Harris).
  - **09#5 Tách logic tái sử dụng:** chuyển logic có state dùng chung vào composable/hook với input và output reactive tường minh, thay vì chép nó giữa các component (Evan You).
- **Quy trình bắt buộc:** Kiểm tra design token/component có sẵn trong repo → định nghĩa props/state tối giản → viết test tương tác người dùng → chạy app thật trên trình duyệt và kiểm tra console không lỗi + responsive.
- **09#QG Cổng chất lượng:** Không lỗi/warning trên browser console; không rò rỉ event listener/timer; typecheck và component/E2E test xanh; UI chạy thật đã được kiểm chứng/chụp ảnh.
- **Anti-pattern:** Nhân bản state dẫn xuất rồi vá bằng `useEffect`/`watch`; nhồi API call, business logic và 500 dòng template vào một component; bỏ qua trạng thái lỗi mạng.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
