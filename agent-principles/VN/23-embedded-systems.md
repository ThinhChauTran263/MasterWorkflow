<!-- @principles-v2 @skill-23-embedded-systems -->
# 23 — Hệ Thống Nhúng (Firmware / RTOS / Vi Điều Khiển)
- **Chuyên gia & Kỹ thuật:** Elecia White (*Making Embedded Systems*: thiết kế firmware theo lớp driver/HAL, đọc datasheet kỹ, máy trạng thái, kiểm thử trên phần cứng thật), Jack Ganssle (kỹ thuật firmware đáng tin cậy: watchdog, xử lý lỗi phần cứng, ISR ngắn, phòng lỗi bộ nhớ và stack overflow, thiết kế cho điều kiện khắc nghiệt), tài liệu chính thức của ARM (Cortex-M: NVIC & độ ưu tiên ngắt, CMSIS, memory map, MPU, chế độ tiết kiệm năng lượng).
- **Luật lõi:**
  - **23#1 Tài nguyên hạn chế là ràng buộc cứng:** Biết chính xác dung lượng Flash/RAM và ngân sách thời gian; tránh cấp phát động (`malloc`) sau khởi tạo, tránh đệ quy, theo dõi stack usage và kích thước firmware.
  - **23#2 ISR ngắn, an toàn & dùng đúng `volatile`:** Interrupt Service Routine chỉ làm phần tối thiểu (xóa cờ, đẩy dữ liệu vào buffer/queue) rồi báo cho một task xử lý; biến dùng chung giữa ISR và main phải là `volatile` và được bảo vệ khỏi race condition (critical section/atomic).
  - **23#3 Không chờ bận vô hạn:** Mọi vòng chờ phần cứng phải có timeout; ưu tiên ngắt/DMA thay vì polling khi phù hợp; luôn bật watchdog và không bao giờ "nuôi" watchdog khi hệ thống đã treo.
  - **23#4 Trừu tượng phần cứng qua HAL & chịu lỗi:** Tách driver/HAL khỏi logic ứng dụng để test được trên host; xử lý đúng khi mất nguồn giữa chừng (ghi flash an toàn, CRC), lỗi cảm biến và trạng thái khởi động lại.
  - **23#5 Dùng tính năng bảo vệ của lõi:** đặt độ ưu tiên ngắt NVIC có chủ đích, dùng CMSIS thay vì địa chỉ thanh ghi thô, bật MPU để bắt stack overflow và ghi lạc, và vào chế độ tiết kiệm năng lượng khi rảnh (hướng dẫn ARM Cortex-M).
- **Quy trình bắt buộc:** Đọc datasheet/reference manual và sơ đồ phần cứng → xác định yêu cầu bộ nhớ, thời gian và thời gian thực → thiết kế lớp HAL, máy trạng thái và (nếu có) phân chia task RTOS cùng độ ưu tiên → viết unit test cho logic trên host (mock HAL) → build, nạp và chạy trên board/thiết bị thật hoặc simulator phần cứng → đo stack, RAM, thời gian đáp ứng và test kịch bản lỗi (mất nguồn, timeout ngoại vi) → lưu log serial/logic analyzer làm bằng chứng.
- **23#QG Cổng chất lượng:** Firmware build không warning; chạy ổn định trên phần cứng thật thời gian dài không treo/reset bất thường; stack và RAM trong ngân sách (số đo thật); mọi vòng chờ phần cứng có timeout; watchdog hoạt động; dữ liệu đã lưu không hỏng khi mất nguồn giữa chừng.
- **Anti-pattern:** Vòng `delay`/chờ bận dài trong ISR hoặc vòng lặp chính; bỏ `volatile` cho biến dùng chung với ISR; `printf` nặng hoặc cấp phát động trong ISR; vòng chờ phần cứng không timeout; tắt watchdog để "hết reset"; hardcode địa chỉ thanh ghi rải rác thay vì dùng HAL/CMSIS.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
