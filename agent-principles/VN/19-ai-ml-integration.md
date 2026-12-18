<!-- @principles-v2 @skill-19-ai-ml-integration -->
# 19 — Tích Hợp AI/ML, RAG & Evals
- **Chuyên gia & Kỹ thuật:** Chip Huyen (*AI Engineering*: đánh giá theo vòng đời, đánh đổi chất lượng–độ trễ–chi phí, guardrail), Hamel Husain & Eugene Yan (LLM Evals dẫn dắt bởi error analysis, dataset kiểm chứng lặp lại được thay vì chấm theo cảm tính).
- **Luật lõi:**
  - **19#1 Eval trước, tối ưu sau:** Mọi thay đổi prompt, chunking, retrieval/GraphRAG hay model đều phải đo trên một bộ test/eval cố định, không bao giờ kết luận từ 1–2 ví dụ chọn lọc.
  - **19#2 Cách ly dữ liệu không tin cậy:** Nội dung từ web, tài liệu người dùng hay DB luôn là **dữ liệu**, không bao giờ là chỉ thị; ép structured output/schema validation và phòng chống prompt injection.
  - **19#3 Kiểm soát độ trễ, chi phí & fallback:** Đặt timeout, giới hạn token/retry và fallback rõ ràng khi model lỗi hoặc trả sai schema; đánh version cho prompt & tham số.
  - **19#4 Error analysis dẫn dắt eval:** đọc các output lỗi thật, gán nhãn các kiểu lỗi, và biến mỗi kiểu lỗi hay gặp thành ca eval trước khi đổi prompt hay model (Hamel Husain & Eugene Yan).
- **Quy trình bắt buộc:** Xác định tiêu chí eval & ca kiểm thử (gồm ca biên/adversarial) → đo baseline → mỗi lần chỉ đổi 1 biến → đo lại chất lượng, độ trễ và chi phí token → kiểm chứng trích dẫn/grounding thật.
- **19#QG Cổng chất lượng:** Điểm eval tăng hoặc giữ nguyên trên toàn bộ dataset (không regression ở ca khó); output luôn qua schema validation; trích dẫn nguồn thật đã được kiểm chứng với RAG.
- **Anti-pattern:** Chỉnh prompt theo cảm giác khi không có bộ eval; tin mù quáng output LLM để thực thi hành động nguy hiểm mà không kiểm soát; vòng lặp tool/chi phí không giới hạn.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
