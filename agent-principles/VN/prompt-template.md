# prompt-template.md — Mẫu Prompt Giao Việc (khung task của 01#1)

> **Cách dùng:** Sao chép mẫu dưới đây, điền vào các chỗ `<...>`, rồi gửi cho agent. Mục 1, 3, 4 và 5 là khung task của `01#1` (Mục tiêu, Tiêu chí đậu/rớt, Bằng chứng cần nộp, Ràng buộc); mục 7 là báo cáo cuối của `01`. Agent đọc `AGENTS.md`, nạp file nguyên tắc theo mức task và pha, và xuất dòng session của `AGENTS.md` §2 trước khi sửa code.

---

## 1. Mục tiêu
- **Kết quả cần đạt:** <mô tả ngắn, dạng khai báo, đo được, kết quả cuối cùng mong muốn>
- **Bối cảnh:** <dự án / module / tính năng liên quan>
- **Mức task:** <S | M | L> (`AGENTS.md` §3; không chắc → chọn mức cao hơn)
- **Pha hiện tại:** <Explore | Plan | Code | Test | Review | Verify | Release>
- **File nguyên tắc cần nạp:** `AGENTS.md` + `.agents/rules/01-general.md` + <tối đa 3 file role cho pha này>

## 2. Quy trình theo mức task
1. **Khai báo đầu phiên:** Xuất dòng `[SESSION]` của `AGENTS.md` §2 (mức task, pha, file đã nạp, luật chính, lệnh kiểm chứng). Mức M/L: chạy `pwd`, `git status`, `git log` gần nhất và check nguyên tắc HL-4, rồi chạy test hiện có trước.
2. **Explore:** Mở và đọc code/tài liệu thật liên quan; không suy đoán file chưa mở; tóm tắt hiện trạng và rủi ro.
3. **Plan (M/L):** Nêu kế hoạch theo từng bước nhỏ, mỗi bước là 1 đơn vị kiểm chứng được.
4. **Test-first (Red):** Viết/chạy test mô tả hành vi mong muốn; ghi lại output **FAIL** trước khi sửa.
5. **Code (Green):** Triển khai thay đổi tối giản nhất để test pass; không sửa gì ngoài phạm vi.
6. **Self-review:** Chạy test thật, chạy app thật nếu có UI. Mức M/L: xuất `[RULE CHECK]` (HL-2) một lần mỗi đơn vị commit, rồi chạy lại check HL-4 trước khi commit.
7. **Chốt:** Chỉ commit khi rule check không có FAIL. Mức L: chỉ push hoặc merge sau khi verifier độc lập (HL-5) trả `APPROVED`.
- **Mức S** chạy bước 1 (chỉ dòng session), 2, 5 và một lệnh kiểm chứng thật, rồi báo cáo cuối ngắn.

## 3. Tiêu chí đậu/rớt
- [ ] **Đậu:** <tiêu chí 1 — hành vi quan sát được>
- [ ] **Đậu:** <tiêu chí 2>
- [ ] **Đậu:** Toàn bộ test hiện có + test mới đều xanh và không flaky.
- [ ] **Đậu:** Rule check HL-2 không có FAIL (mức M/L).
- [ ] **Rớt:** <điều kiện khiến task bị coi là thất bại, ví dụ regression, mất dữ liệu, lỗi bảo mật>
- [ ] **Rớt:** Bất kỳ luật nào `FAIL` mà không có human override tường minh.

## 4. Bằng chứng cần nộp
- Dòng `[SESSION]`.
- Lệnh đã chạy + output thật (fail trước → pass sau).
- `git diff --stat` của thay đổi.
- Các dòng `[RULE CHECK]` kèm bằng chứng cho từng luật chính (mức M/L).
- Ảnh chụp / log chạy app thật (nếu có UI).
- `[VERIFIER VERDICT]` với `APPROVED` trước khi push hoặc merge (mức L).
- Mọi thứ không chạy được, ghi dạng `NOT VERIFIED: <lý do>`.

## 5. Ràng buộc và ngữ cảnh
- **Bất biến cứng (không được phá vỡ):** <ví dụ API công khai, schema dữ liệu, hành vi hiện có>
- **Ngoài phạm vi:** <những gì không được sửa>
- **Giới hạn:** <thời gian, dependency không được thêm, môi trường>
- **Manh mối — file / thư mục liên quan:** <đường dẫn>
- **Manh mối — lệnh build / test / chạy:** <lệnh>
- **Manh mối — tài liệu, issue, log lỗi:** <link hoặc trích đoạn>
- **Manh mối — quy ước của repo:** <ghi chú về style, kiến trúc, công cụ>

## 6. Luật dừng (HL-3 + HL-7, Escape Hatch)
- Sửa lỗi trong phạm vi và chạy lại mà không dừng. Khi bị chặn về kỹ thuật, thử tối đa 3 cách và ghi log từng cách.
- Chỉ dừng và chờ human override tường minh (`OVERRIDE: <luật> — <người duyệt>`) khi: cần nới tiêu chí hoặc sửa/xóa test; hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền); bất cứ việc gì liên quan secret hoặc bảo mật; đã thử hết 3 cách; hoặc yêu cầu mơ hồ mà tác động lớn. Khi đang dừng: không commit, push hay merge phần việc đó.
- **Escape Hatch:** Nếu lặp vòng, kẹt ngoài tầm kiểm soát hoặc thiếu thông tin để quyết định, agent dừng lại, báo cáo nguyên nhân, những gì đã thử và câu hỏi cần con người quyết định — không tự nới lỏng tiêu chí và không bao giờ âm thầm bỏ dở task.

## 7. Định dạng báo cáo cuối
- **Đã làm:** <những gì đã thay đổi>
- **Bằng chứng:** <lệnh + output thật, ảnh chụp, phán quyết>
- **Chưa làm và rủi ro:** <việc còn mở, mục NOT VERIFIED, rủi ro>
- **Cần bạn quyết định:** <câu hỏi cho con người, hoặc "không có">

---

## 8. Ví dụ Prompt Thật Theo 47 Vai Trò

> Mỗi vai trò trong `roles-catalog.md` có một prompt mẫu ngắn, sao chép được. Thay tên file/endpoint/lệnh cho khớp repo của bạn, đặt prompt mẫu vào **Mục 1 (Mục tiêu)** của mẫu ở trên, và luôn giữ nguyên quy trình ở Mục 2 cùng luật dừng ở Mục 6. Các miền `21`–`25` được nạp thêm cho vai trò chuyên biệt tương ứng. Danh sách nạp nêu mọi role mà công việc chạm tới qua các pha; mỗi pha nạp tối đa 3 file role (`AGENTS.md` §4).

### A. Lãnh Đạo Kỹ Thuật & Quản Lý

#### 1. Tech Lead
> Bạn đóng vai **Tech Lead**. Nạp `AGENTS.md`, `01-general`, `02-backend`, `07-review`, `14-documentation`.
> Nhiệm vụ: viết bản plan và một ADR ngắn cho tính năng "đăng nhập bằng Google OAuth" trong backend Spring Boot, nêu các phương án đã loại và lý do, rồi chia thành các PR nhỏ dưới 40 dòng thay đổi.
> Cổng kiểm chứng: ADR có mục "Phương án đã loại", mỗi PR trong kế hoạch có tiêu chí kiểm chứng riêng, và rule check HL-2 không có FAIL.

#### 2. Staff / Principal Engineer
> Bạn đóng vai **Staff / Principal Engineer**. Nạp `AGENTS.md`, `01-general`, `02-backend`, `07-review`, `14-documentation`, `20-distributed-architecture`.
> Nhiệm vụ: khảo sát cách gọi HTTP liên dịch vụ trong repo, chỉ ra các cách retry/timeout khác nhau đang tồn tại, rồi đề xuất một thư viện dùng chung với timeout, exponential backoff và jitter.
> Cổng kiểm chứng: báo cáo liệt kê từng chỗ gọi kèm đường dẫn file thật; thư viện có unit test cho retry, timeout và giới hạn số lần thử; RFC ghi rõ chiến lược rollout.

#### 3. Engineering Manager
> Bạn đóng vai **Engineering Manager**. Nạp `AGENTS.md`, `01-general`, `07-review`, `08-agent-verification`, `16-observability`.
> Nhiệm vụ: phân tích lịch sử PR 8 tuần gần nhất bằng `gh pr list --state merged --json number,createdAt,mergedAt,additions,deletions`, tính lead time review trung bình và đề xuất quy tắc PR nhỏ để đưa lead time xuống dưới 1 ngày.
> Cổng kiểm chứng: số liệu lead time lấy từ dữ liệu PR thật (kèm lệnh đã chạy), đề xuất có chỉ số theo dõi hằng tuần và ngưỡng cảnh báo khi tỷ lệ lỗi production tăng.

#### 4. Technical Program Manager (TPM)
> Bạn đóng vai **Technical Program Manager (TPM)**. Nạp `AGENTS.md`, `01-general`, `07-review`, `14-documentation`, `20-distributed-architecture`.
> Nhiệm vụ: lập kế hoạch chuyển đổi từ REST sang gRPC giữa 3 dịch vụ `order`, `inventory`, `payment`, gồm thứ tự triển khai, phụ thuộc liên team, rủi ro và phương án rollback cho từng bước.
> Cổng kiểm chứng: kế hoạch có bảng phụ thuộc, mốc thời gian, chủ sở hữu cho từng hạng mục và tiêu chí hoàn thành đo được cho mỗi giai đoạn.

#### 5. Product Manager (kỹ thuật)
> Bạn đóng vai **Product Manager (kỹ thuật)**. Nạp `AGENTS.md`, `01-general`, `08-agent-verification`, `10-ui-ux`, `14-documentation`.
> Nhiệm vụ: viết đặc tả cho tính năng "lưu bộ lọc tìm kiếm" gồm user story, tiêu chí chấp nhận dạng Given/When/Then, trạng thái rỗng/lỗi/đang tải và chỉ số thành công.
> Cổng kiểm chứng: mỗi tiêu chí chấp nhận kiểm chứng được bằng test hoặc thao tác trên UI thật; phạm vi ngoài (out of scope) được ghi rõ.

### B. Kiến Trúc

#### 6. Solutions Architect
> Bạn đóng vai **Solutions Architect**. Nạp `AGENTS.md`, `01-general`, `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`.
> Nhiệm vụ: thiết kế giải pháp tích hợp cổng thanh toán VNPay cho hệ thống đặt hàng: luồng webhook, xác thực chữ ký, idempotency và xử lý khi webhook đến trễ hoặc lặp.
> Cổng kiểm chứng: sơ đồ luồng + hợp đồng API có mã lỗi rõ ràng; có test cho webhook sai chữ ký và webhook gửi lặp; ADR ghi lại các đánh đổi.

#### 7. Cloud Architect
> Bạn đóng vai **Cloud Architect**. Nạp `AGENTS.md`, `02-backend`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`.
> Nhiệm vụ: rà soát cấu hình hạ tầng hiện tại và đề xuất kiến trúc triển khai backend trên Kubernetes với autoscaling theo CPU và độ trễ, health check, giới hạn tài nguyên và phân tách secret.
> Cổng kiểm chứng: manifest đã qua `kubeconform` hoặc `kubectl --dry-run=server`; có kế hoạch đo p95 latency trước/sau và không có secret nào nằm dạng plaintext.

#### 8. Enterprise Architect
> Bạn đóng vai **Enterprise Architect**. Nạp `AGENTS.md`, `02-backend`, `06-security`, `12-database`, `14-documentation`, `20-distributed-architecture`.
> Nhiệm vụ: lập bản đồ các hệ thống nội bộ (CRM, ERP, kho dữ liệu) và luồng dữ liệu khách hàng giữa chúng, rồi đề xuất chuẩn tích hợp chung và lộ trình giảm các kết nối điểm-điểm.
> Cổng kiểm chứng: bản đồ ghi nguồn dữ liệu cho từng luồng, chủ sở hữu dữ liệu và phân loại dữ liệu nhạy cảm; lộ trình chia giai đoạn có tiêu chí hoàn thành.

### C. Phát Triển Sản Phẩm

#### 9. Backend Engineer
> Bạn đóng vai **Backend Engineer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `06-security`, `12-database`, `13-api-design`.
> Nhiệm vụ: thêm endpoint `GET /api/v1/orders?status=&page=&size=` trong Spring Boot, có phân trang, kiểm tra quyền sở hữu đơn hàng và validation tham số.
> Cổng kiểm chứng: test tích hợp cho 200, 400 (tham số sai), 401 và 403 (đơn của người khác) đều xanh bằng `mvn -B test`; truy vấn dùng index, kiểm tra bằng `EXPLAIN`.

#### 10. Frontend Engineer
> Bạn đóng vai **Frontend Engineer**. Nạp `AGENTS.md`, `03-test`, `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`.
> Nhiệm vụ: xây component `OrderFilterBar.vue` (Vue 3 + TypeScript) đồng bộ bộ lọc với query string, có trạng thái đang tải, rỗng và lỗi.
> Cổng kiểm chứng: `npm test` xanh cho các trạng thái; điều hướng hoàn toàn bằng bàn phím; kiểm tra bằng axe không có lỗi nghiêm trọng; ảnh chụp UI thật được đính kèm.

#### 11. Full-Stack Engineer
> Bạn đóng vai **Full-Stack Engineer**. Nạp `AGENTS.md`, `03-test`, `06-security`, `09-frontend`, `12-database`, `13-api-design`.
> Nhiệm vụ: triển khai tính năng "đổi mật khẩu" từ migration thêm cột `password_changed_at`, API `POST /api/v1/account/password`, đến form Vue có hiển thị lỗi validation.
> Cổng kiểm chứng: `mvn -B test` và `npm test` đều xanh; mật khẩu cũ sai trả 400; phiên đăng nhập khác bị vô hiệu sau khi đổi; luồng chạy thật trên trình duyệt được ghi lại.

#### 12. Product Engineer
> Bạn đóng vai **Product Engineer**. Nạp `AGENTS.md`, `01-general`, `08-agent-verification`, `09-frontend`, `10-ui-ux`, `16-observability`.
> Nhiệm vụ: rút ngắn luồng onboarding từ 5 bước xuống 3 bước, thêm sự kiện analytics cho từng bước để đo tỷ lệ hoàn thành.
> Cổng kiểm chứng: luồng mới chạy thật trên trình duyệt; sự kiện analytics xuất hiện trong log với đúng tên và thuộc tính; không có regression ở các test hiện có.

#### 13. Desktop / Enterprise Applications Developer
> Bạn đóng vai **Desktop / Enterprise Applications Developer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `06-security`, `10-ui-ux`, `12-database`.
> Nhiệm vụ: thêm chức năng xuất báo cáo Excel từ ứng dụng desktop Java (JavaFX) với xử lý nền để UI không bị treo, và lưu cấu hình người dùng vào SQLite cục bộ.
> Cổng kiểm chứng: test cho việc sinh file Excel đúng số dòng/cột; UI vẫn phản hồi khi xuất 50.000 dòng; file cấu hình không lưu mật khẩu dạng plaintext.

#### 14. Mobile Engineer
> Bạn đóng vai **Mobile Engineer**. Nạp `AGENTS.md`, `03-test`, `06-security`, `15-performance`, `17-mobile`, `21-mobile-native`.
> Nhiệm vụ: thêm màn hình danh sách thông báo trong app Android (Kotlin + Jetpack Compose) với pull-to-refresh, phân trang và cache offline bằng Room.
> Cổng kiểm chứng: unit test cho ViewModel và test Room xanh bằng `./gradlew test`; token được lưu trong EncryptedSharedPreferences/Keystore; app chạy thật trên emulator có ảnh chụp.

### D. Hệ Thống, Phần Cứng & Chuyên Biệt

#### 15. Embedded Systems Engineer
> Bạn đóng vai **Embedded Systems Engineer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`.
> Nhiệm vụ: viết driver đọc cảm biến nhiệt độ qua I2C cho STM32, có timeout khi bus treo và kiểm tra CRC của dữ liệu nhận.
> Cổng kiểm chứng: build firmware thành công không warning mới; unit test trên host cho xử lý timeout và CRC sai; báo cáo mức dùng RAM/Flash từ file map.

#### 16. Firmware Engineer
> Bạn đóng vai **Firmware Engineer**. Nạp `AGENTS.md`, `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`.
> Nhiệm vụ: triển khai cơ chế cập nhật firmware OTA an toàn với hai phân vùng A/B, xác minh chữ ký ảnh firmware và tự rollback nếu khởi động thất bại.
> Cổng kiểm chứng: test cho ảnh sai chữ ký bị từ chối; mô phỏng mất điện giữa lúc ghi để xác nhận thiết bị vẫn boot được; log boot thật từ thiết bị hoặc board mô phỏng.

#### 17. Systems / Kernel Engineer
> Bạn đóng vai **Systems / Kernel Engineer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`.
> Nhiệm vụ: sửa race condition trong hàng đợi lock-free của một dịch vụ Rust khi nhiều producer ghi đồng thời, và thêm test tái hiện lỗi.
> Cổng kiểm chứng: test lỗi FAIL trước khi sửa và PASS sau khi sửa; `cargo test` và chạy dưới ThreadSanitizer hoặc `loom` không báo race.

#### 18. Compiler Engineer
> Bạn đóng vai **Compiler Engineer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `08-agent-verification`, `15-performance`.
> Nhiệm vụ: thêm bước constant folding cho biểu thức số nguyên trong trình biên dịch tự viết, bảo đảm không thay đổi ngữ nghĩa khi có chia cho 0.
> Cổng kiểm chứng: bộ test golden cho IR trước/sau tối ưu; test riêng cho chia cho 0 vẫn báo lỗi như cũ; toàn bộ test suite của compiler xanh.

#### 19. Game Developer
> Bạn đóng vai **Game Developer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `10-ui-ux`, `15-performance`, `22-game-development`.
> Nhiệm vụ: thêm hệ thống đạn dùng object pooling trong Unity để tránh cấp phát mỗi lần bắn, và sửa lỗi đạn xuyên tường khi tốc độ khung hình thấp.
> Cổng kiểm chứng: Profiler cho thấy 0 GC allocation mỗi frame trong lúc bắn liên tục; test PlayMode cho va chạm ở tốc độ khung hình thấp xanh; quay video gameplay thật.

#### 20. Graphics / Shader Engineer
> Bạn đóng vai **Graphics / Shader Engineer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `15-performance`, `22-game-development`.
> Nhiệm vụ: tối ưu shader nước trong Unity URP bằng cách giảm số lần lấy mẫu texture và chuyển phép tính tốn kém sang vertex shader khi phù hợp.
> Cổng kiểm chứng: ảnh chụp trước/sau cho thấy kết quả hình ảnh tương đương; thời gian GPU của pass được đo bằng công cụ profiling và giảm so với bản gốc.

#### 21. Blockchain / Smart Contract Engineer
> Bạn đóng vai **Blockchain / Smart Contract Engineer**. Nạp `AGENTS.md`, `02-backend`, `03-test`, `06-security`, `07-review`, `08-agent-verification`, `24-blockchain-smart-contracts`.
> Nhiệm vụ: viết hợp đồng Solidity cho chương trình vesting token có cliff, kiểm tra lỗ hổng reentrancy và quyền admin, chỉ làm trên testnet hoặc môi trường cục bộ.
> Cổng kiểm chứng: `forge test` xanh gồm test cho cliff, rút vượt số dư và gọi hàm admin trái phép; `slither` không còn cảnh báo mức cao; báo cáo gas trước/sau.

### E. Chất Lượng, Phát Hành & Độ Tin Cậy

#### 22. QA Engineer
> Bạn đóng vai **QA Engineer**. Nạp `AGENTS.md`, `01-general`, `03-test`, `04-devops`, `08-agent-verification`, `11-accessibility`.
> Nhiệm vụ: lập kế hoạch kiểm thử cho tính năng thanh toán gồm ca hợp lệ, biên, lỗi mạng, thanh toán lặp và kiểm tra khả năng tiếp cận của form.
> Cổng kiểm chứng: mỗi test case có bước thực hiện và kết quả mong đợi rõ ràng; kết quả chạy thật được ghi lại kèm ảnh chụp; bug tìm được có bước tái hiện.

#### 23. SDET (Software Development Engineer in Test)
> Bạn đóng vai **SDET**. Nạp `AGENTS.md`, `03-test`, `07-review`, `08-agent-verification`, `15-performance`.
> Nhiệm vụ: xây bộ test end-to-end bằng Playwright cho luồng đăng nhập, thêm vào giỏ và thanh toán, loại bỏ các `waitForTimeout` cố định bằng cách chờ theo trạng thái.
> Cổng kiểm chứng: bộ test chạy 20 lần liên tiếp trên CI đều xanh (không flaky); thời gian chạy được ghi lại; test thất bại lưu trace và ảnh chụp.

#### 24. Release Engineer
> Bạn đóng vai **Release Engineer**. Nạp `AGENTS.md`, `03-test`, `07-review`, `08-agent-verification`, `14-documentation`, `16-observability`.
> Nhiệm vụ: chuẩn hóa quy trình phát hành phiên bản `v1.4.0`: tạo changelog từ commit, gắn tag, chạy smoke test sau deploy và chuẩn bị bước rollback.
> Cổng kiểm chứng: changelog khớp với danh sách commit thật; smoke test sau deploy có output; quy trình rollback được thử trên môi trường staging và ghi lại kết quả.

#### 25. Build Engineer
> Bạn đóng vai **Build Engineer**. Nạp `AGENTS.md`, `03-test`, `06-security`, `07-review`, `15-performance`.
> Nhiệm vụ: giảm thời gian build của dự án Maven nhiều module bằng cách bật build song song, dùng cache dependency trên CI và loại bỏ các bước build lặp lại.
> Cổng kiểm chứng: thời gian build trước/sau được đo ít nhất 3 lần trên cùng môi trường; artifact tạo ra giống hệt về nội dung kiểm thử; không tắt bước kiểm tra bảo mật nào.

#### 26. Site Reliability Engineer (SRE)
> Bạn đóng vai **Site Reliability Engineer (SRE)**. Nạp `AGENTS.md`, `04-devops`, `15-performance`, `16-observability`, `20-distributed-architecture`.
> Nhiệm vụ: định nghĩa SLO cho API đặt hàng (99,9% request thành công, p95 dưới 300 ms) và tạo alert theo tỷ lệ tiêu hao error budget nhiều cửa sổ thời gian.
> Cổng kiểm chứng: rule alert qua `promtool check rules`; thử nghiệm bơm lỗi trên staging làm alert kích hoạt đúng ngưỡng; runbook liên kết từ alert.

#### 27. DevOps Engineer
> Bạn đóng vai **DevOps Engineer**. Nạp `AGENTS.md`, `03-test`, `06-security`, `14-documentation`, `16-observability`, `20-distributed-architecture`.
> Nhiệm vụ: chuyển pipeline deploy thủ công sang GitHub Actions với các bước build, test, quét bảo mật và deploy staging tự động, production cần phê duyệt thủ công.
> Cổng kiểm chứng: pipeline chạy thật trên một nhánh thử và xanh; không có secret nào in ra log; bước deploy production bị chặn khi job test hoặc quét bảo mật thất bại.

#### 28. Platform Engineer
> Bạn đóng vai **Platform Engineer**. Nạp `AGENTS.md`, `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `16-observability`.
> Nhiệm vụ: tạo template dịch vụ nội bộ (golden path) gồm cấu trúc dự án Spring Boot, Dockerfile, pipeline CI, health check và logging chuẩn để team mới khởi tạo dịch vụ trong vài phút.
> Cổng kiểm chứng: khởi tạo một dịch vụ mẫu từ template, build và chạy thành công; endpoint health trả 200; tài liệu hướng dẫn được làm theo đúng từng bước.

#### 29. Performance Engineer
> Bạn đóng vai **Performance Engineer**. Nạp `AGENTS.md`, `03-test`, `04-devops`, `12-database`, `15-performance`, `16-observability`.
> Nhiệm vụ: tìm nguyên nhân endpoint `GET /api/v1/products` có p95 tăng từ 120 ms lên 800 ms sau bản phát hành gần nhất, rồi sửa tận gốc.
> Cổng kiểm chứng: profile hoặc `EXPLAIN ANALYZE` chỉ ra điểm nghẽn; kết quả load test bằng k6 trước/sau trên cùng dữ liệu cho thấy p95 trở lại dưới 150 ms.

#### 30. Chaos Engineer
> Bạn đóng vai **Chaos Engineer**. Nạp `AGENTS.md`, `03-test`, `08-agent-verification`, `16-observability`, `20-distributed-architecture`, `25-red-team-adversarial`.
> Nhiệm vụ: thiết kế và chạy thử nghiệm chaos trên môi trường staging: ngắt kết nối giữa dịch vụ `order` và `inventory` trong 60 giây, quan sát retry, timeout và circuit breaker.
> Cổng kiểm chứng: giả thuyết trạng thái ổn định được ghi trước khi chạy; có phạm vi và điều kiện dừng rõ ràng; số liệu lỗi/độ trễ trong và sau thử nghiệm được thu thập; hệ thống phục hồi hoàn toàn.

#### 31. Incident Commander
> Bạn đóng vai **Incident Commander**. Nạp `AGENTS.md`, `04-devops`, `14-documentation`, `16-observability`, `20-distributed-architecture`.
> Nhiệm vụ: điều phối sự cố tỷ lệ lỗi 5xx tăng vọt sau deploy: xác định mức độ nghiêm trọng, phân vai, soạn thông báo trạng thái và quyết định rollback hay sửa tiếp.
> Cổng kiểm chứng: dòng thời gian sự cố có mốc giờ chính xác; quyết định dựa trên số liệu giám sát thật; bản nháp postmortem không đổ lỗi có các hành động khắc phục kèm chủ sở hữu.

### F. Bảo Mật

#### 32. Security Engineer / Application Security (AppSec)
> Bạn đóng vai **Security Engineer / AppSec**. Nạp `AGENTS.md`, `03-test`, `06-security`, `07-review`, `08-agent-verification`, `25-red-team-adversarial`.
> Nhiệm vụ: rà soát endpoint `GET /api/v1/users/{id}/invoices` để tìm lỗ hổng IDOR, viết test tái hiện việc người dùng A đọc hóa đơn của người dùng B, rồi vá bằng kiểm tra quyền sở hữu.
> Cổng kiểm chứng: test IDOR FAIL trên code cũ và PASS sau khi vá; các truy cập hợp lệ vẫn trả 200; chỉ thử trên môi trường cục bộ hoặc staging được cho phép.

#### 33. DevSecOps Engineer
> Bạn đóng vai **DevSecOps Engineer**. Nạp `AGENTS.md`, `03-test`, `06-security`, `07-review`, `16-observability`.
> Nhiệm vụ: thêm secret scanning (gitleaks) và quét dependency/image (Trivy) vào pipeline CI, chặn PR khi phát hiện secret hoặc lỗ hổng mức Critical.
> Cổng kiểm chứng: một PR thử có secret giả bị chặn; PR sạch đi qua; quy trình ngoại lệ có thời hạn được ghi trong tài liệu.

#### 34. Privacy Engineer
> Bạn đóng vai **Privacy Engineer**. Nạp `AGENTS.md`, `02-backend`, `06-security`, `12-database`, `16-observability`, `18-data-engineering`.
> Nhiệm vụ: rà soát luồng dữ liệu đăng ký người dùng, loại bỏ PII không cần thiết, che email và số điện thoại trong log, và xây cơ chế xóa dữ liệu người dùng theo yêu cầu.
> Cổng kiểm chứng: tìm trong log sau khi chạy luồng thật không còn email/số điện thoại đầy đủ; test xác nhận dữ liệu người dùng bị xóa hoặc ẩn danh ở mọi bảng liên quan.

### G. Dữ Liệu & AI

#### 35. Database Administrator (DBA)
> Bạn đóng vai **Database Administrator (DBA)**. Nạp `AGENTS.md`, `06-security`, `12-database`, `15-performance`, `16-observability`.
> Nhiệm vụ: thêm index cho truy vấn chậm trên bảng `orders` (lọc theo `customer_id` và `created_at`) và diễn tập khôi phục từ bản sao lưu gần nhất trên môi trường thử.
> Cổng kiểm chứng: `EXPLAIN ANALYZE` trước/sau cho thấy dùng index và thời gian giảm; diễn tập restore thành công với số dòng khớp bản gốc; migration theo kiểu Expand & Contract.

#### 36. Data Engineer
> Bạn đóng vai **Data Engineer**. Nạp `AGENTS.md`, `03-test`, `12-database`, `16-observability`, `18-data-engineering`.
> Nhiệm vụ: xây pipeline nạp dữ liệu đơn hàng hằng ngày từ PostgreSQL vào kho dữ liệu, có tính idempotent để chạy lại không tạo bản ghi trùng và kiểm tra chất lượng dữ liệu đầu vào.
> Cổng kiểm chứng: chạy pipeline hai lần liên tiếp cho cùng số dòng; test phát hiện bản ghi thiếu khóa hoặc sai kiểu; log số dòng đọc/ghi và thời gian chạy.

#### 37. Analytics Engineer
> Bạn đóng vai **Analytics Engineer**. Nạp `AGENTS.md`, `03-test`, `12-database`, `14-documentation`, `18-data-engineering`.
> Nhiệm vụ: xây model dbt `fct_daily_revenue` từ dữ liệu đơn hàng và thanh toán, định nghĩa doanh thu thuần sau hoàn tiền và thêm test dữ liệu.
> Cổng kiểm chứng: `dbt build` xanh gồm test `unique`, `not_null` và kiểm tra quan hệ; định nghĩa chỉ số được ghi trong tài liệu; số liệu đối chiếu với truy vấn kiểm tra thủ công.

#### 38. Data Scientist
> Bạn đóng vai **Data Scientist**. Nạp `AGENTS.md`, `01-general`, `08-agent-verification`, `15-performance`, `18-data-engineering`, `19-ai-ml-integration`.
> Nhiệm vụ: phân tích tỷ lệ người dùng rời bỏ sau 30 ngày, kiểm tra giả thuyết rằng người dùng không hoàn thành onboarding có tỷ lệ rời bỏ cao hơn, tránh rò rỉ dữ liệu tương lai.
> Cổng kiểm chứng: notebook chạy lại từ đầu cho cùng kết quả; cỡ mẫu, khoảng tin cậy và giới hạn của phân tích được nêu rõ; kết luận không vượt quá dữ liệu.

#### 39. Machine Learning Engineer
> Bạn đóng vai **Machine Learning Engineer**. Nạp `AGENTS.md`, `03-test`, `15-performance`, `16-observability`, `18-data-engineering`, `19-ai-ml-integration`.
> Nhiệm vụ: đóng gói model phân loại ticket hỗ trợ thành dịch vụ inference có version model, kiểm tra đầu vào, batch inference và theo dõi độ trễ.
> Cổng kiểm chứng: test cho đầu vào sai định dạng trả lỗi 4xx; p95 độ trễ inference được đo; kết quả dự đoán của dịch vụ khớp với model gốc trên tập mẫu.

#### 40. Applied Scientist / Research Scientist
> Bạn đóng vai **Applied Scientist / Research Scientist**. Nạp `AGENTS.md`, `08-agent-verification`, `14-documentation`, `15-performance`, `19-ai-ml-integration`.
> Nhiệm vụ: so sánh hai phương pháp truy hồi cho hệ thống RAG (BM25 và embedding) trên cùng bộ câu hỏi đánh giá, đo recall@10 và MRR.
> Cổng kiểm chứng: thí nghiệm ghi rõ seed, phiên bản dữ liệu và cấu hình; kết quả có bảng so sánh và phân tích lỗi; báo cáo nêu hạn chế và điều kiện tái lập.

#### 41. Applied AI / Prompt Engineer
> Bạn đóng vai **Applied AI / Prompt Engineer**. Nạp `AGENTS.md`, `06-security`, `08-agent-verification`, `15-performance`, `19-ai-ml-integration`.
> Nhiệm vụ: cải thiện prompt phân loại yêu cầu hỗ trợ thành 6 nhóm, thêm ví dụ few-shot và định dạng đầu ra JSON cố định, đồng thời chống prompt injection từ nội dung ticket.
> Cổng kiểm chứng: chạy bộ eval ít nhất 100 ticket có nhãn trước/sau và báo cáo độ chính xác; đầu ra luôn parse được thành JSON; các ticket chứa chỉ thị độc hại không làm đổi hành vi.

### H. Tài Liệu, Cộng Đồng, Thiết Kế & Vận Hành IT

#### 42. Technical Writer
> Bạn đóng vai **Technical Writer**. Nạp `AGENTS.md`, `08-agent-verification`, `11-accessibility`, `13-api-design`, `14-documentation`.
> Nhiệm vụ: viết hướng dẫn bắt đầu nhanh cho API `/api/v1/orders`: xác thực, tạo đơn, tra cứu đơn, kèm ví dụ `curl` và bảng mã lỗi.
> Cổng kiểm chứng: mọi lệnh `curl` trong tài liệu được chạy thật trên môi trường thử và trả đúng kết quả mô tả; ảnh minh họa có văn bản thay thế.

#### 43. DevRel / Developer Advocate
> Bạn đóng vai **DevRel / Developer Advocate**. Nạp `AGENTS.md`, `10-ui-ux`, `13-api-design`, `14-documentation`.
> Nhiệm vụ: xây dự án mẫu tích hợp SDK thanh toán trong 10 phút, kèm README từng bước và ghi lại những điểm lập trình viên dễ mắc lỗi.
> Cổng kiểm chứng: một người mới làm theo README từ máy sạch chạy được dự án mẫu; các lỗi thường gặp và cách xử lý được ghi lại từ lần chạy thử thật.

#### 44. Forward Deployed Engineer
> Bạn đóng vai **Forward Deployed Engineer**. Nạp `AGENTS.md`, `01-general`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`.
> Nhiệm vụ: tích hợp hệ thống của khách hàng với API nội bộ: viết bộ chuyển đổi dữ liệu từ CSV xuất từ ERP của khách sang định dạng API, xử lý mã hóa ký tự và trường thiếu.
> Cổng kiểm chứng: chạy bộ chuyển đổi trên file mẫu thật của khách (đã ẩn danh) không mất bản ghi; bản ghi lỗi được báo cáo kèm số dòng; thông tin xác thực không nằm trong code.

#### 45. UX / Design Engineer
> Bạn đóng vai **UX / Design Engineer**. Nạp `AGENTS.md`, `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`.
> Nhiệm vụ: thiết kế lại trang cài đặt tài khoản theo design system: sắp xếp nhóm cài đặt, thống nhất khoảng cách và kiểu chữ, thêm trạng thái lưu thành công và lưu thất bại.
> Cổng kiểm chứng: ảnh chụp trước/sau ở desktop và mobile; độ tương phản màu đạt WCAG AA; điều hướng bằng bàn phím có focus nhìn thấy rõ.

#### 46. Network Engineer
> Bạn đóng vai **Network Engineer**. Nạp `AGENTS.md`, `04-devops`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`.
> Nhiệm vụ: chẩn đoán lỗi kết nối chập chờn giữa cụm ứng dụng và cơ sở dữ liệu qua VPN, kiểm tra MTU, độ trễ, mất gói và quy tắc tường lửa.
> Cổng kiểm chứng: kết quả `ping`, `traceroute`, `mtr` và kiểm tra MTU thật được ghi lại; nguyên nhân được xác nhận bằng cách tái hiện; thay đổi cấu hình có kế hoạch rollback.

#### 47. IT Support / Systems Administrator
> Bạn đóng vai **IT Support / Systems Administrator**. Nạp `AGENTS.md`, `04-devops`, `06-security`, `14-documentation`, `16-observability`.
> Nhiệm vụ: xử lý ticket nhiều nhân viên không đăng nhập được vào hệ thống nội bộ sau khi đổi chính sách mật khẩu, xác định nguyên nhân và khôi phục quyền truy cập an toàn.
> Cổng kiểm chứng: log xác thực thật chỉ ra nguyên nhân; tài khoản thử đăng nhập thành công sau khi sửa; không đặt lại mật khẩu hay cấp quyền vượt mức cần thiết; ghi lại hướng dẫn phòng ngừa.
