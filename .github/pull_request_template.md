## 1. Tại sao / Why
<!-- Bài toán hoặc yêu cầu / Problem or requirement -->

## 2. Làm gì / What
<!-- 1 đơn vị logic duy nhất, ghi rõ [structural] hoặc [behavioral] -->

## 3. Bán kính ảnh hưởng / Blast Radius
- [ ] Thấp / Low
- [ ] Trung bình / Medium
- [ ] Cao / High (file lõi, auth, thanh toán, DB migration — bắt buộc người review)

## 4. Bằng chứng kiểm chứng / Verification Evidence
- Lệnh đã chạy / Commands run:
- Output test (Red → Green) / E2E trên app thật:

## 5. Hoàn tác / Rollback
<!-- Cách revert an toàn / How to revert safely -->

## Checklist
- [ ] Diff gọn (< 40 dòng thực chất nếu khả thi), không sửa lan
- [ ] Không xóa/làm yếu test; không vi phạm luật cấm 99% comment
- [ ] Lint, typecheck và toàn bộ test đều xanh
