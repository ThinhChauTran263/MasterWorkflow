<!-- @principles-v2 @skill-18-data-engineering -->
# 18 — Kỹ Thuật Dữ Liệu (Data Pipelines & Modeling)
- **Chuyên gia & Kỹ thuật:** Joe Reis & Matt Housley (*Fundamentals of Data Engineering*: quản trị vòng đời dữ liệu, hợp đồng dữ liệu, kiến trúc tiến hóa), Maxime Beauchemin (Functional Data Engineering: pipeline thuần, **idempotent**, phân vùng bất biến).
- **Luật lõi:**
  - **18#1 Idempotent & backfill an toàn:** Chạy lại pipeline nhiều lần trên cùng một phân vùng thời gian phải cho ra **đúng một kết quả y hệt**, không có bản ghi trùng.
  - **18#2 Kiểm tra chất lượng dữ liệu tại ranh giới (Data Contracts):** Validate schema, null, trùng khóa và phạm vi giá trị ở cả đầu vào và đầu ra trước khi công bố bảng cho downstream.
  - **18#3 Tách lớp rõ (Raw → Staging → Mart) & Lineage:** Giữ dữ liệu thô bất biến để tái xử lý được khi logic thay đổi.
  - **18#4 Thay cả phân vùng, tiến hóa schema theo kiểu cộng thêm:** mỗi lần chạy ghi đè toàn bộ phân vùng bất biến thay vì update từng dòng, và mọi thay đổi schema là cộng thêm và có version trong data contract (Maxime Beauchemin, Joe Reis & Matt Housley).
- **Quy trình bắt buộc:** Chốt schema & khóa phân vùng → viết transform idempotent + data quality assertion → chạy thử trên dữ liệu mẫu (kể cả dòng bẩn/thiếu/trùng) → chạy lần 2 để chứng minh tính idempotent.
- **18#QG Cổng chất lượng:** Kết quả lần chạy 1 và lần chạy 2 khớp 100%; mọi data quality assertion (row count, null, uniqueness) đều đậu; có log thống kê số dòng đọc/ghi/bỏ qua.
- **Anti-pattern:** Sửa đè trực tiếp bảng raw; `APPEND` không khử trùng khiến rerun sinh bản ghi trùng; âm thầm bỏ bản ghi lỗi mà không ghi log.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
