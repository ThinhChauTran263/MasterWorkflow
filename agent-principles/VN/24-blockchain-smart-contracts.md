<!-- @principles-v2 @skill-24-blockchain-smart-contracts -->
# 24 — Blockchain & Smart Contract (Solidity / EVM / Kiểm Toán Bảo Mật)
- **Chuyên gia & Kỹ thuật:** Trail of Bits (công cụ phân tích bảo mật như Slither, fuzzing bằng Echidna, hướng dẫn audit và checklist bảo mật smart contract, nhấn mạnh threat modeling và kiểm thử thuộc tính), OpenZeppelin (thư viện contract đã được audit: Ownable/AccessControl, ReentrancyGuard, chuẩn ERC-20/ERC-721, mẫu nâng cấp an toàn; Checks-Effects-Interactions), Dan Guido (Trail of Bits: tư duy tấn công có hệ thống, audit dựa trên rủi ro, ưu tiên lỗ hổng tác động lớn nhất trước khi deploy bản không sửa được).
- **Luật lõi:**
  - **24#1 Coi mọi lời gọi ra ngoài là thù địch:** Áp dụng Checks-Effects-Interactions; chống reentrancy (`ReentrancyGuard` hoặc cập nhật state trước khi gọi ra ngoài); không bao giờ bỏ qua giá trị trả về của `call`/hàm transfer token.
  - **24#2 Kiểm soát truy cập chặt:** Mọi hàm đổi state nhạy cảm (mint, rút tiền, nâng cấp, pause, đổi quyền) phải có kiểm tra quyền tường minh; dùng thư viện đã audit (OpenZeppelin) thay vì tự viết cơ chế phân quyền/mã hóa.
  - **24#3 Kinh tế học & dữ liệu on-chain không đáng tin:** Xem xét thao túng giá oracle, flash loan, front-running/MEV, sai số làm tròn và tràn số; mọi giả định về giá, thứ tự giao dịch và người gọi phải được kiểm chứng.
  - **24#4 Deploy là vĩnh viễn:** Contract đã deploy thường không sửa được; bắt buộc test đầy đủ, phân tích tĩnh, fuzzing/invariant testing và audit độc lập trước mainnet; kế hoạch nâng cấp/pause khẩn cấp phải được thiết kế kèm kiểm soát quyền ngay từ đầu.
- **Quy trình bắt buộc:** Xác định tài sản, tác nhân và mô hình đe dọa (ai làm được gì, có thể mất gì) → thiết kế contract tối giản dùng thư viện đã audit → viết unit test và test kịch bản tấn công (reentrancy, truy cập trái phép, thao túng giá, tràn số) → chạy Slither/phân tích tĩnh và fuzzing/invariant test → deploy lên testnet/local fork và chạy giao dịch thật → audit độc lập và xử lý mọi phát hiện → lưu output test, báo cáo phân tích và địa chỉ/tx hash làm bằng chứng.
- **24#QG Cổng chất lượng:** Mọi test pass với output thật, gồm cả test tấn công; không còn phát hiện mức cao/trung bình chưa xử lý từ phân tích tĩnh; fuzzing/invariant test không tìm thấy vi phạm; mọi hàm nhạy cảm có kiểm tra quyền; có báo cáo audit hoặc review độc lập trước mainnet.
- **Anti-pattern:** Gọi contract ngoài trước khi cập nhật state (mở đường cho reentrancy); dùng `tx.origin` để xác thực; dùng spot price của một pool làm oracle giá; tự viết lại ERC-20/logic phân quyền thay vì dùng thư viện đã audit; deploy mainnet khi chưa test trên testnet/fork; `delegatecall` tới địa chỉ không tin cậy.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
