<!-- @principles-v1 @skill-19-ai-ml-integration -->
# 19 — Tích Hợp AI/ML, RAG & Evals
- **Chuyên gia & Kỹ thuật:** Chip Huyen (*AI Engineering*: đánh giá hệ thống theo vòng đời, cân bằng chất lượng–độ trễ–chi phí, phòng vệ guardrail), Hamel Husain & Eugene Yan (LLM Evals dựa trên lỗi thực tế — error analysis, dataset kiểm chứng lặp lại thay vì chấm bằng cảm tính).
- **Luật lõi:**
  1. **Eval trước, tối ưu sau:** Mọi thay đổi prompt, chunking, retrieval/GraphRAG hay model đều phải đo trên bộ test/eval cố định, không kết luận chỉ từ 1–2 ví dụ đẹp mắt.
  2. **Cách ly dữ liệu không tin cậy:** Nội dung từ web, tài liệu người dùng hay DB luôn là **dữ liệu**, không phải chỉ thị; áp dụng structured output/schema validation và chống prompt injection.
  3. **Kiểm soát độ trễ, chi phí & phương án dự phòng:** Đặt timeout, giới hạn token/retry, có fallback rõ ràng khi model lỗi hoặc trả sai schema; lưu phiên bản prompt & tham số.
- **Quy trình bắt buộc:** Xác định tiêu chí eval & tập ca kiểm thử (gồm ca biên/adversarial) → đo baseline → thay đổi 1 biến số mỗi lần → đo lại chất lượng, độ trễ và chi phí token → kiểm tra trích dẫn/grounding thật.
- **Cổng chất lượng:** Điểm eval tăng hoặc giữ vững trên toàn bộ tập test (không regression ở ca khó); output luôn pass schema validator; có bằng chứng trích nguồn thật nếu là RAG.
- **Anti-pattern:** Đổi prompt theo cảm giác không có tập eval; tin tưởng mù quáng đầu ra LLM để thực thi hành động nguy hiểm không qua kiểm soát; không giới hạn vòng lặp tool/chi phí.

## Cơ chế khóa cứng (Hard Locks)

> Mục bắt buộc, tự đủ cho file 19 (tích hợp AI/ML, RAG & evals). Bản đặc tả đầy đủ, có thẩm quyền cao nhất nằm trong `AGENTS.md` §Cơ chế khóa cứng. Agent **KHÔNG ĐƯỢC** sửa, làm yếu, bỏ qua hay xóa mục này.

1. **PRE-FLIGHT CHECK (Kiểm tra trước khi chạy):** Trước **bất kỳ** thay đổi code nào, agent **BẮT BUỘC** xuất danh sách chính xác các file nguyên tắc đã đọc (`AGENTS.md`, `01-general.md`, `19-ai-ml-integration.md`) và các luật cụ thể từ những file đó áp dụng cho task hiện tại, bao gồm các luật của file này:
   - 19 #1: Eval trước, tối ưu sau: đo trên bộ test/eval cố định.
   - 19 #2: Cách ly dữ liệu không tin cậy; structured output và chống prompt injection.
   - 19 #3: Kiểm soát độ trễ, chi phí & phương án dự phòng; lưu phiên bản prompt & tham số.
   - 19 #4: Cổng chất lượng: điểm eval giữ vững hoặc tăng trên toàn tập test; output pass schema validator.
   - Định dạng: `[PRE-FLIGHT CHECK] File nguyên tắc đã đọc: <danh sách> | Luật áp dụng: <danh sách> | Kết quả: READY | BLOCKED`. Thiếu danh sách → **KHÔNG ĐƯỢC** sửa code.
2. **VIOLATION DETECTOR (Bộ phát hiện vi phạm):** Sau **mỗi** diff, agent **BẮT BUỘC** tự quét diff đối chiếu từng luật áp dụng của file 19 và xuất tường minh `PASS` hoặc `FAIL` cho **từng** luật (kèm bằng chứng: lệnh + output thật / `file:line`) trước khi tiếp tục. Định dạng: `[VIOLATION DETECTOR] - [PASS|FAIL] 19 #<số luật>: <bằng chứng>`.
3. **HARD STOP (Dừng cứng):** Nếu **BẤT KỲ** luật nào là `FAIL`, agent **BẮT BUỘC** dừng ngay lập tức và **KHÔNG ĐƯỢC** commit, push hoặc merge; phải báo cáo đúng luật bị vi phạm (ví dụ `19 #<số luật>`) và chờ con người override tường minh. Agent không được tự cấp override cho chính mình.
4. **Checksum / Hash nguyên tắc đầu phiên (Principle File Checksum/Hash):** Tính và ghi log hash SHA-256 của `AGENTS.md` và mọi file nguyên tắc đã nạp, gồm `19-ai-ml-integration.md`, ngay **đầu phiên** (`sha256sum AGENTS.md .agents/rules/*.md | tee .agents/locks/principles.sha256`), rồi xác minh lại **trước khi commit** (`sha256sum -c .agents/locks/principles.sha256`), để agent không thể âm thầm sửa, làm yếu hoặc bỏ qua bất kỳ file nguyên tắc nào. `MISMATCH` hoặc thiếu hash = `FAIL` → HARD STOP.
5. **Hợp đồng Agent Kiểm chứng Độc lập (Independent Verifier Agent Contract):** Trước bất kỳ `git push` nào, một agent/model kiểm chứng độc lập (ngữ cảnh tách biệt) **BẮT BUỘC** kiểm tra diff, nhật ký `PASS`/`FAIL` từng luật (kể cả luật của file 19), các checksum SHA-256 và output test thật, rồi trả về phán quyết tường minh `APPROVED`. Không có `APPROVED` → cấm `git push`.
6. **HL-6. KHÔNG FAKE CODE / KHÔNG HASH CODE (NO FAKE CODE / NO HASH CODE):** Agent **TUYỆT ĐỐI BỊ CẤM** viết cả hai dạng: (1) văn bản giữ chỗ (placeholder), code khung rỗng (stub), đánh dấu `TODO`/`FIXME`, dấu ba chấm bỏ lửng (`...`) hay nội dung giả/mẫu, VÀ (2) các dòng giả dạng hash-code như `---` hoặc chuỗi ký tự lặp vô nghĩa. Mọi dòng được commit bắt buộc phải là code thật, chạy được và đạt chuẩn production, không có ngoại lệ. Vi phạm = `FAIL` → HARD STOP.
7. **HL-7. NO GIVING UP (Cấm bỏ cuộc):** Agent **KHÔNG ĐƯỢC** dừng giữa chừng, đứng im hay trả lượt khi chưa hoàn thành task; nếu bị chặn phải chủ động thử hướng thay thế và báo cáo tiến độ, tuyệt đối không tự ý bỏ cuộc.
8. **HL-8. REAL EVIDENCE ONLY (Chỉ nhận bằng chứng chạy thật):** Agent **KHÔNG ĐƯỢC** tuyên bố thành công hay báo cáo kết quả khi thiếu bằng chứng chạy thật ở runtime (output test thật, log chạy app thật, ảnh chụp màn hình); mọi tuyên bố không có bằng chứng đều là vi phạm `FAIL` → HARD STOP.
