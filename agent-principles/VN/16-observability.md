<!-- @principles-v2 @skill-16-observability -->
# 16 — Quan Sát Hệ Thống (Observability & SRE)
- **Chuyên gia & Kỹ thuật:** Charity Majors (*Observability Engineering*: structured event giàu ngữ cảnh, high-cardinality debugging), Betsy Beyer & Google SRE (4 Golden Signals: Latency, Traffic, Errors, Saturation; SLO và Error Budget).
- **Luật lõi:**
  - **16#1 Structured Logging có Correlation ID:** Log dạng JSON/key-value nhất quán, luôn mang `request_id`/`trace_id` để lần vết xuyên dịch vụ; không bao giờ log secret/PII.
  - **16#2 Đo 4 Golden Signals & triệu chứng người dùng:** Ưu tiên metric phản ánh trải nghiệm thật của người dùng (tỷ lệ lỗi, độ trễ p95/p99, lưu lượng, độ bão hòa tài nguyên).
  - **16#3 Chỉ cảnh báo khi hành động được:** Chỉ page/alert khi người dùng bị ảnh hưởng hoặc SLO error budget đang bị đốt, luôn kèm runbook.
  - **16#4 Event rộng, high-cardinality:** phát một event giàu ngữ cảnh cho mỗi request hoặc đơn vị công việc, với các trường như user, tenant, build và feature flag, để truy vấn được mọi lát cắt khi debug (Charity Majors).
- **Quy trình bắt buộc:** Xác định các điểm lỗi trọng yếu của tính năng mới → thêm structured log, metric và trace span ở ranh giới I/O → kiểm chứng định dạng log/metric phát ra trên app đang chạy.
- **16#QG Cổng chất lượng:** Khi gây lỗi giả lập, log/trace chỉ ra nguyên nhân gốc trong vài phút; không spam log trong vòng lặp nóng.
- **Anti-pattern:** `console.log`/`System.out.println` rời rạc không ngữ cảnh; log token/mật khẩu; page cả đêm vì CPU 70% khi người dùng không bị ảnh hưởng.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
