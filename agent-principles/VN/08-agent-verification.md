<!-- @principles-v2 @skill-08-agent-verification -->
# 08 — Luật Cho Agent Kiểm Chứng Độc Lập
- **Chuyên gia & Kỹ thuật:** Anthropic (fresh `/code-review` subagent không chia sẻ lịch sử chat, *"skip style"* để tập trung vào tính đúng đắn), Lauren Tan (`show-me-your-work`, review chéo bằng họ model khác, `prove-it-works`), Thorsten Ball (*"irrefutable proof"*, *"this is not evidence"*), Simon Willison (agentic manual testing & chạy app thật).
- **Luật lõi:**
  - **08#1 Độc lập ngữ cảnh:** Agent kiểm chứng phải là phiên sạch (hoặc họ model khác), chỉ đọc `SPEC.md`, `git diff`, file mã nguồn thật và output chạy thật — không bao giờ tin lời tự báo cáo của agent viết code.
  - **08#2 Chỉ soi tính đúng đắn & edge case:** Tập trung tìm bug logic, thiếu yêu cầu, hardcode/overfit theo test, rủi ro bảo mật hoặc regression; **bỏ qua tranh cãi style vặt**.
  - **08#3 Bằng chứng không thể chối cãi:** Mọi mục `PASS` phải gắn lệnh đã chạy + output thật / ảnh chụp / `file:line`.
  - **08#4 Chạy thử app thật:** ngoài việc chạy lại test, tự thao tác tính năng vừa đổi trên app đang chạy (agentic manual testing, Simon Willison) và đính kèm những gì quan sát được.
- **Quy trình bắt buộc:** Đọc `SPEC.md` → đối chiếu từng yêu cầu với `git diff` → kiểm tra test có bị làm yếu hay hardcode không → tự chạy lại test & kịch bản E2E trên app thật → xuất `APPROVE` hoặc `REJECT` kèm danh sách lỗi cụ thể.
- **08#QG Cổng chất lượng:** Không còn lỗi mức chặn (correctness/security/missing spec); 100% yêu cầu trong `SPEC.md` có bằng chứng thực thi độc lập.
- **Anti-pattern:** Đọc lướt diff rồi khen *"trông ổn"*; bới lỗi đặt tên/format trước khi chạy thử logic chính; bỏ qua việc kiểm tra test mới có thực sự fail trên code cũ không.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
