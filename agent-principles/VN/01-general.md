<!-- @principles-v2 @skill-01-general -->
# 01 — Luật Lõi (Luôn Nạp)
- **Chuyên gia & Kỹ thuật:** Lauren Tan (khung 5 phần, cấm 99% comment, delusional prompts, prove empirically, Overnight Contract), Andrej Karpathy (declarative goals, context engineering), Simon Willison (First run the tests, execute-before-trusting), Anthropic (Explore–Plan–Code, `<investigate_before_answering>`), OpenAI (`<persistence>`, `<output_contract>`, `<completeness_contract>`).
- **Luật lõi:**
  - **01#1 Khung task:** mọi task mức M/L nêu Mục tiêu (dạng khai báo và đo được, Karpathy), Tiêu chí đậu/rớt, Bằng chứng cần nộp, Ràng buộc (kèm ngữ cảnh và manh mối: file, lệnh, bất biến cứng, ngoài phạm vi). Đây là khung 5 phần của Lauren Tan, với Ngữ cảnh gộp vào Ràng buộc. Thiếu thông tin mà tác động lớn → hỏi; nếu không thì nêu rõ giả định.
  - **01#2 Comment nói lý do:** comment chỉ giải thích điều code không tự nói được (ràng buộc bên ngoài: link issue/RFC, quirk nền tảng, license, public API doc, chỉ thị công cụ như `prettier-ignore`). Đo được: mọi comment trong code đã đổi đều nêu một lý do như vậy; khoảng 1% số dòng đã đổi trở xuống là comment (không tính public API doc; Lauren Tan cấm 99% comment).
  - **01#3 Sửa tận gốc, zero regression:** sửa ở nguyên nhân gốc, không sửa triệu chứng. Khi mục tiêu là một bội số (10×–100×), ghi con số baseline và con số mục tiêu, rồi tìm lời giải kiến trúc trước (delusional prompts của Lauren Tan). Bất biến cứng và mọi test hiện có vẫn xanh.
  - **01#4 Điều tra trước khi trả lời:** không bao giờ suy đoán về file chưa mở; *"compile qua"* không phải là bằng chứng.
  - **01#5 Chạy dài không người giám sát (Overnight Contract):** trước khi bắt đầu, viết hợp đồng (mục tiêu, cách kiểm tra đã xong, hành động được phép, điều kiện dừng của HL-3 + HL-7, báo cáo để lại) và ghi log từng đơn vị đã kiểm chứng vào `agent-progress.md`.
  - **01#6 Kiên trì tới khi xong:** làm tiếp cho tới khi đạt tiêu chí đậu/rớt (chứng minh bằng thực nghiệm) hoặc gặp một điều kiện dừng của HL-3 + HL-7; báo cáo cuối liệt kê mọi việc chưa làm (OpenAI `<persistence>`, `<completeness_contract>`).
- **Quy trình bắt buộc:** S: đọc → sửa → chạy lệnh kiểm chứng → báo cáo. M/L: khai báo đầu phiên → `pwd`/`git status`/`git log` → chạy test nền trước (Simon Willison) → Explore → Plan → Red→Green TDD (khóa test) → chạy app thật nếu có UI → (L: verifier độc lập, HL-5) → báo cáo cuối.
- **01#QG Cổng chất lượng:** Mọi tiêu chí đậu/rớt xanh kèm output thật; nếu lặp vòng hoặc kẹt ngoài tầm kiểm soát thì dùng **Escape Hatch** = báo cáo dừng của HL-3 + HL-7 (nguyên nhân, những gì đã thử, quyết định cần có).
- **Báo cáo cuối** (OpenAI `<output_contract>`): Đã làm / Bằng chứng (lệnh + output thật) / Chưa làm và rủi ro / Cần bạn quyết định.
- **Anti-pattern:** Hỏi vặt việc đảo ngược được; âm thầm nới lỏng tiêu chí xong; viết comment biện minh workaround; báo cáo *"all tests pass"* không kèm log.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
