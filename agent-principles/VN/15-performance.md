<!-- @principles-v2 @skill-15-performance -->
# 15 — Hiệu Năng & Tối Ưu Hóa
- **Chuyên gia & Kỹ thuật:** Brendan Gregg (*Systems Performance*: phương pháp USE — Utilization, Saturation, Errors; flame graph, đo trước khi đoán), Addy Osmani (Web Performance & Core Web Vitals: LCP, INP, CLS, cắt JS không dùng và tối ưu đường găng).
- **Luật lõi:**
  - **15#1 Đo trước (Measure First):** Không bao giờ đoán điểm nghẽn bằng mắt đọc code; mọi tối ưu phải có số đo baseline trước và sau (kèm số lần chạy và phân phối p50/p95/p99).
  - **15#2 Tối ưu đường găng:** Sửa nút cổ chai lớn nhất (thuật toán, I/O/DB query, kích thước bundle, render thừa) trước khi tinh chỉnh vi mô.
  - **15#3 Đánh đổi với sự đơn giản:** Tăng tốc rất nhỏ không đáng để đổi lấy độ phức tạp xấu, khó bảo trì (Simplicity Criterion của Karpathy).
  - **15#4 Có phương pháp, không đoán mò:** trên server, đi theo phương pháp USE (utilization, saturation, errors) cho từng tài nguyên và đọc flame graph; trên trang web, theo dõi LCP, INP và CLS và cắt JS không dùng khỏi đường găng (Brendan Gregg, Addy Osmani).
- **Quy trình bắt buộc:** Dựng benchmark tái lập được → profile để tìm đúng điểm nghẽn → khóa bất biến đúng đắn (test xanh) → áp dụng tối ưu → đo lại trước/sau và loại trừ nhiễu.
- **15#QG Cổng chất lượng:** Số liệu trước/sau đo trên cùng môi trường; toàn bộ test đúng đắn vẫn xanh; không tăng bộ nhớ bất thường hay rò rỉ tài nguyên.
- **Anti-pattern:** Tối ưu sớm khi chưa có số đo; thêm lớp cache phức tạp gây dữ liệu cũ thay vì sửa query chậm; chỉ báo cáo 1 lần chạy tốt nhất mà bỏ qua độ phân tán.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
