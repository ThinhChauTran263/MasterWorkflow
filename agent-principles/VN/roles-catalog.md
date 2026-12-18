# Danh Mục Vai Trò Kỹ Thuật Phần Mềm & IT Trong Dự Án Chuyên Nghiệp

> Tổng hợp từ các taxonomy ngành: Stack Overflow Developer Survey 2025 (bảng lương theo developer role), levels.fyi Title Directory, thang nghề Google (SWE L3–L11, Tech Lead là vai trò chứ không phải level, SRE, Engineering Productivity, TPM, Developer Relations) và các job category của Amazon (Software Development, Solutions Architecture, Applied Science, Systems/Quality/Security Engineering, Project/Program/Product Management—Technical).
> Mỗi vai trò gồm: (1) mô tả một dòng, (2) các miền nguyên tắc tương ứng trong hệ 25 miền (`01-general` → `25-red-team-adversarial`; luật định tuyến và nạp file ở `AGENTS.md` §4), (3) một ví dụ cụ thể về "làm tốt".

## Bảng Tra Cứu 25 Miền Nguyên Tắc
| Mã | Miền |
|---|---|
| `01-general` | Nguyên tắc chung / tư duy kỹ sư |
| `02-backend` | Code & kiến trúc Backend |
| `03-test` | Kiểm thử & TDD |
| `04-devops` | CI/CD, Pipeline & Hạ tầng |
| `05-docker` | Docker & Container |
| `06-security` | Bảo mật theo thiết kế |
| `07-review` | Chuẩn PR & Code Review |
| `08-agent-verification` | Kiểm chứng độc lập |
| `09-frontend` | Frontend & kiến trúc UI |
| `10-ui-ux` | Thiết kế UI/UX & Design System |
| `11-accessibility` | Khả năng tiếp cận (a11y) |
| `12-database` | Cơ sở dữ liệu, schema & migration |
| `13-api-design` | Thiết kế API |
| `14-documentation` | Tài liệu kỹ thuật & ADR |
| `15-performance` | Hiệu năng & tối ưu hóa |
| `16-observability` | Quan sát hệ thống & SRE |
| `17-mobile` | Mobile đa nền tảng (React Native/Expo, Flutter, Kotlin Multiplatform) + luật mobile dùng chung |
| `18-data-engineering` | Kỹ thuật dữ liệu |
| `19-ai-ml-integration` | Tích hợp AI/ML, RAG & Evals |
| `20-distributed-architecture` | Kiến trúc hệ thống & hệ phân tán |
| `21-mobile-native` | iOS/Android native (Swift/SwiftUI/UIKit, Kotlin/Compose) |
| `22-game-development` | Phát triển game (Unity/Unreal/Godot) |
| `23-embedded-systems` | Hệ thống nhúng (firmware/RTOS/vi điều khiển) |
| `24-blockchain-smart-contracts` | Blockchain & smart contract |
| `25-red-team-adversarial` | Red team & kiểm thử bảo mật đối kháng |

## A. Lãnh Đạo Kỹ Thuật & Quản Lý

### 1. Tech Lead
- **Mô tả:** Kỹ sư dẫn dắt kỹ thuật của một team: chốt hướng thiết kế, chia việc, review và gỡ nút thắt kỹ thuật, vẫn trực tiếp viết code.
- **Miền nguyên tắc:** `01-general`, `02-backend`, `07-review`, `14-documentation`
- **Làm tốt:** Trước khi team code một tính năng lớn, viết bản plan + ADR ngắn nêu phương án đã loại, chia thành các PR nhỏ < 40 dòng và review từng PR trong ngày.

### 2. Staff / Principal Engineer
- **Mô tả:** Kỹ sư cấp cao ảnh hưởng xuyên nhiều team, định hình kiến trúc, chuẩn kỹ thuật và giải các bài toán mơ hồ có blast radius lớn.
- **Miền nguyên tắc:** `01-general`, `02-backend`, `07-review`, `14-documentation`, `20-distributed-architecture`
- **Làm tốt:** Phát hiện 5 team đang tự xây 5 cách retry khác nhau, viết RFC + thư viện dùng chung có timeout/backoff/jitter, và đo tỷ lệ lỗi liên dịch vụ giảm sau khi áp dụng.

### 3. Engineering Manager
- **Mô tả:** Quản lý con người và việc giao hàng của team kỹ sư: tuyển dụng, phát triển nhân sự, ưu tiên, quy trình và sức khỏe của team.
- **Miền nguyên tắc:** `01-general`, `07-review`, `08-agent-verification`, `16-observability`
- **Làm tốt:** Rút thời gian review PR trung bình từ 3 ngày xuống dưới 1 ngày bằng cách đặt quy tắc PR nhỏ và theo dõi lead time hằng tuần, mà không làm tăng tỷ lệ lỗi production.

### 4. Technical Program Manager (TPM)
- **Mô tả:** Điều phối các chương trình kỹ thuật nhiều team/nhiều phụ thuộc: lịch trình, rủi ro, phụ thuộc liên team và giao tiếp với các bên.
- **Miền nguyên tắc:** `01-general`, `07-review`, `14-documentation`, `20-distributed-architecture`
- **Làm tốt:** Lập bản đồ phụ thuộc giữa 4 team cho một đợt migration, phát hiện sớm điểm chặn ở API contract và đưa dự án về đúng hạn mà không cắt bớt test.

### 5. Product Manager (kỹ thuật)
- **Mô tả:** Xác định vấn đề người dùng, ưu tiên roadmap và viết yêu cầu/tiêu chí chấp nhận để team kỹ thuật xây đúng thứ cần.
- **Miền nguyên tắc:** `01-general`, `08-agent-verification`, `10-ui-ux`, `14-documentation`
- **Làm tốt:** Viết SPEC có tiêu chí chấp nhận đo được và danh sách edge case, nhờ đó agent kiểm chứng độc lập có thể đối chiếu từng yêu cầu với sản phẩm thật.

## B. Kiến Trúc

### 6. Solutions Architect
- **Mô tả:** Thiết kế giải pháp kỹ thuật khớp với nhu cầu của khách hàng/doanh nghiệp, chọn công nghệ và tích hợp các hệ thống.
- **Miền nguyên tắc:** `01-general`, `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`
- **Làm tốt:** Đưa ra kiến trúc tích hợp cho khách hàng kèm sơ đồ luồng dữ liệu, điểm lỗi đơn, yêu cầu bảo mật và ước tính chi phí, được kiểm chứng bằng một PoC chạy thật.

### 7. Cloud Architect
- **Mô tả:** Thiết kế hạ tầng và kiến trúc ứng dụng trên cloud: mạng, bảo mật, khả năng mở rộng, độ tin cậy và chi phí.
- **Miền nguyên tắc:** `02-backend`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`
- **Làm tốt:** Thiết kế triển khai multi-AZ với least-privilege IAM, autoscaling dựa trên số đo tải thật, và kiểm thử failover để chứng minh dịch vụ vẫn chạy khi một AZ hỏng.

### 8. Enterprise Architect
- **Mô tả:** Định hình bức tranh công nghệ toàn tổ chức: chuẩn hóa hệ thống, tích hợp, dữ liệu, lộ trình hiện đại hóa và quản trị kiến trúc.
- **Miền nguyên tắc:** `02-backend`, `06-security`, `12-database`, `14-documentation`, `20-distributed-architecture`
- **Làm tốt:** Lập bản đồ các hệ thống và luồng dữ liệu toàn công ty, xác định hệ thống trùng lặp, và đề xuất lộ trình hiện đại hóa theo từng giai đoạn có ADR cho từng quyết định lớn.

## C. Phát Triển Sản Phẩm

### 9. Backend Engineer
- **Mô tả:** Xây logic phía server, API, xử lý nghiệp vụ và truy cập dữ liệu.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `06-security`, `12-database`, `13-api-design`
- **Làm tốt:** Xây endpoint tạo đơn hàng có idempotency key, transaction và test cho 400/401/403/409, đồng thời kiểm tra không có N+1 query.

### 10. Frontend Engineer
- **Mô tả:** Xây giao diện người dùng trên web: component, state, tương tác và kết nối API.
- **Miền nguyên tắc:** `03-test`, `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`
- **Làm tốt:** Hoàn thiện một trang có đủ 4 trạng thái loading/empty/error/success, dùng được hoàn toàn bằng bàn phím, console trình duyệt sạch và đạt Core Web Vitals.

### 11. Full-Stack Engineer
- **Mô tả:** Làm cả frontend lẫn backend, đưa một tính năng đi từ giao diện đến API và database.
- **Miền nguyên tắc:** `03-test`, `06-security`, `09-frontend`, `12-database`, `13-api-design`
- **Làm tốt:** Giao một tính năng end-to-end trong các PR nhỏ tách biệt, có contract API rõ ràng, migration tương thích ngược và E2E test chạy trên app thật.

### 12. Product Engineer
- **Mô tả:** Kỹ sư gắn chặt với sản phẩm và người dùng, tự khám phá vấn đề, xây và đo lường kết quả của tính năng.
- **Miền nguyên tắc:** `01-general`, `08-agent-verification`, `09-frontend`, `10-ui-ux`, `16-observability`
- **Làm tốt:** Phát hành một luồng onboarding mới sau khi nói chuyện với người dùng, gắn metric đo tỷ lệ hoàn tất, và lặp lại dựa trên dữ liệu thay vì cảm tính.

### 13. Desktop / Enterprise Applications Developer
- **Mô tả:** Xây ứng dụng desktop hoặc ứng dụng nghiệp vụ doanh nội bộ (ERP, CRM, công cụ nội bộ).
- **Miền nguyên tắc:** `02-backend`, `03-test`, `06-security`, `10-ui-ux`, `12-database`
- **Làm tốt:** Xây công cụ nội bộ có phân quyền theo vai trò được kiểm tra phía server, hoạt động ổn định khi mất kết nối tạm thời và có bộ cài/cập nhật tự động được kiểm thử.

### 14. Mobile Engineer
- **Mô tả:** Xây ứng dụng Android/iOS/đa nền tảng, chú trọng vòng đời, hiệu năng và trải nghiệm offline.
- **Miền nguyên tắc:** `03-test`, `06-security`, `15-performance`, `17-mobile`, `21-mobile-native`
- **Làm tốt:** Không chạy I/O trên Main Thread, giữ trạng thái đúng khi xoay màn hình hoặc app bị hệ điều hành thu hồi, và app vẫn dùng được khi offline.

## D. Hệ Thống, Phần Cứng & Chuyên Biệt

### 15. Embedded Systems Engineer
- **Mô tả:** Xây phần mềm cho thiết bị nhúng có tài nguyên hạn chế, giao tiếp với cảm biến, phần cứng và giao thức thời gian thực.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`
- **Làm tốt:** Viết driver đọc cảm biến có kiểm tra giới hạn bộ nhớ và thời gian đáp ứng, chạy test trên thiết bị thật và xử lý đúng khi mất nguồn giữa chừng.

### 16. Firmware Engineer
- **Mô tả:** Viết phần mềm cấp thấp chạy trực tiếp trên vi điều khiển/phần cứng, quản lý boot, bộ nhớ flash và cập nhật firmware.
- **Miền nguyên tắc:** `03-test`, `04-devops`, `06-security`, `15-performance`, `23-embedded-systems`
- **Làm tốt:** Triển khai cập nhật firmware qua OTA có chữ ký số và cơ chế rollback an toàn, được kiểm thử bằng cách ngắt nguồn giữa quá trình cập nhật.

### 17. Systems / Kernel Engineer
- **Mô tả:** Xây và tối ưu hệ điều hành, kernel, runtime, driver hoặc các thành phần hạ tầng cấp thấp.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `04-devops`, `06-security`, `15-performance`
- **Làm tốt:** Sửa một race condition trong kernel bằng cách tái hiện lỗi bằng stress test, dùng công cụ phát hiện race, và chứng minh lỗi không còn sau bản vá.

### 18. Compiler Engineer
- **Mô tả:** Xây trình biên dịch, trình thông dịch, tối ưu hóa mã và công cụ ngôn ngữ.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `08-agent-verification`, `15-performance`
- **Làm tốt:** Thêm một bước tối ưu và chứng minh bằng bộ test ngôn ngữ đầy đủ cùng benchmark trước/sau rằng mã sinh ra nhanh hơn mà không đổi ngữ nghĩa.

### 19. Game Developer
- **Mô tả:** Xây gameplay, logic game, công cụ và tích hợp engine cho trò chơi.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `10-ui-ux`, `15-performance`, `22-game-development`
- **Làm tốt:** Giữ frame time ổn định ở 16.6ms trên thiết bị mục tiêu bằng profiling, và sửa lỗi va chạm được tái hiện bằng một kịch bản test tự động.

### 20. Graphics / Shader Engineer
- **Mô tả:** Xây rendering pipeline, shader, hiệu ứng hình ảnh và tối ưu GPU.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `15-performance`
- **Làm tốt:** Dùng GPU profiler tìm shader là điểm nghẽn, tối ưu lại và đo frame time trước/sau trên cùng phần cứng, kèm ảnh so sánh để xác nhận chất lượng hình ảnh không giảm.

### 21. Blockchain / Smart Contract Engineer
- **Mô tả:** Viết và kiểm toán smart contract, tích hợp blockchain, quản lý ví và giao dịch on-chain.
- **Miền nguyên tắc:** `02-backend`, `03-test`, `06-security`, `07-review`, `08-agent-verification`, `24-blockchain-smart-contracts`
- **Làm tốt:** Viết test phủ các kịch bản tấn công (reentrancy, tràn số, quyền truy cập), chạy phân tích tĩnh và nhờ audit độc lập trước khi deploy contract không thể sửa.

## E. Chất Lượng, Phát Hành & Độ Tin Cậy

### 22. QA Engineer
- **Mô tả:** Kiểm thử sản phẩm thủ công và khám phá, thiết kế test case, báo cáo và xác minh lỗi.
- **Miền nguyên tắc:** `01-general`, `03-test`, `04-devops`, `08-agent-verification`, `11-accessibility`
- **Làm tốt:** Từ SPEC lập ma trận test case gồm happy path, edge case và trường hợp trái phép, rồi báo lỗi kèm các bước tái hiện, kết quả mong đợi và thực tế.

### 23. SDET (Software Development Engineer in Test)
- **Mô tả:** Kỹ sư viết code kiểm thử tự động, framework test và công cụ kiểm thử trong CI.
- **Miền nguyên tắc:** `03-test`, `07-review`, `08-agent-verification`, `15-performance`
- **Làm tốt:** Xây bộ E2E test ổn định, loại bỏ flaky test bằng cách chờ theo điều kiện thay vì sleep cố định, và chứng minh test mới fail trên code cũ.

### 24. Release Engineer
- **Mô tả:** Quản lý quy trình phát hành: versioning, pipeline release, rollout từng bước và rollback.
- **Miền nguyên tắc:** `03-test`, `07-review`, `08-agent-verification`, `14-documentation`, `16-observability`
- **Làm tốt:** Thực hiện canary release có theo dõi tỷ lệ lỗi và độ trễ, tự động rollback khi vượt ngưỡng, và ghi rõ release notes kèm cách rollback.

### 25. Build Engineer
- **Mô tả:** Xây và bảo trì hệ thống build, CI, quản lý dependency và tối ưu thời gian build.
- **Miền nguyên tắc:** `03-test`, `06-security`, `07-review`, `15-performance`
- **Làm tốt:** Làm build tái lập được (reproducible), cache đúng để giảm thời gian CI đo được trước/sau, và không để secret lộ trong log build.

### 26. Site Reliability Engineer (SRE)
- **Mô tả:** Đảm bảo độ tin cậy, khả năng sẵn sàng và khả năng mở rộng của hệ thống production bằng SLO, tự động hóa và giảm toil.
- **Miền nguyên tắc:** `04-devops`, `15-performance`, `16-observability`, `20-distributed-architecture`
- **Làm tốt:** Định nghĩa SLO theo trải nghiệm người dùng, đặt cảnh báo dựa trên tốc độ tiêu hao error budget, và viết postmortem không đổ lỗi kèm hành động phòng ngừa.

### 27. DevOps Engineer
- **Mô tả:** Kết nối phát triển và vận hành: CI/CD, Infrastructure as Code, tự động hóa triển khai và môi trường.
- **Miền nguyên tắc:** `03-test`, `06-security`, `14-documentation`, `16-observability`, `20-distributed-architecture`
- **Làm tốt:** Mô tả toàn bộ hạ tầng bằng IaC được review qua PR, triển khai tự động từ commit đến production, và khôi phục môi trường từ đầu chỉ bằng code.

### 28. Platform Engineer
- **Mô tả:** Xây nền tảng nội bộ cho nhà phát triển (Internal Developer Platform): self-service, template, công cụ và golden path.
- **Miền nguyên tắc:** `02-backend`, `06-security`, `13-api-design`, `14-documentation`, `16-observability`
- **Làm tốt:** Cung cấp template service mới có sẵn CI, logging, metric và bảo mật mặc định, giúp team mới đưa service lên production trong vài giờ thay vì vài tuần.

### 29. Performance Engineer
- **Mô tả:** Đo, phân tích và cải thiện hiệu năng của hệ thống, ứng dụng hoặc client.
- **Miền nguyên tắc:** `03-test`, `04-devops`, `12-database`, `15-performance`, `16-observability`
- **Làm tốt:** Thiết lập load test tái lập được, profile tìm điểm nghẽn thật, tối ưu và báo cáo p50/p95/p99 trước/sau trên cùng môi trường.

### 30. Chaos Engineer
- **Mô tả:** Chủ động tiêm lỗi có kiểm soát để kiểm chứng khả năng chịu lỗi của hệ thống.
- **Miền nguyên tắc:** `03-test`, `08-agent-verification`, `16-observability`, `20-distributed-architecture`, `25-red-team-adversarial`
- **Làm tốt:** Đặt giả thuyết steady-state dựa trên metric, chạy thí nghiệm tắt một instance trong phạm vi giới hạn có kế hoạch dừng khẩn cấp, và biến điểm yếu phát hiện được thành bản sửa có kiểm chứng.

### 31. Incident Commander
- **Mô tả:** Chỉ huy việc ứng phó sự cố: điều phối người xử lý, giao tiếp, quyết định giảm thiểu và dẫn dắt đến khi khắc phục.
- **Miền nguyên tắc:** `04-devops`, `14-documentation`, `16-observability`, `20-distributed-architecture`
- **Làm tốt:** Trong sự cố lớn, phân vai rõ (điều tra, giao tiếp, ghi chép), cập nhật trạng thái định kỳ, ưu tiên khôi phục dịch vụ trước rồi mới tìm nguyên nhân gốc, và tổ chức postmortem.

## F. Bảo Mật

### 32. Security Engineer / Application Security (AppSec)
- **Mô tả:** Bảo vệ ứng dụng và hệ thống: threat modeling, review bảo mật, kiểm thử xâm nhập và vá lỗ hổng.
- **Miền nguyên tắc:** `03-test`, `06-security`, `07-review`, `08-agent-verification`, `25-red-team-adversarial`
- **Làm tốt:** Làm threat modeling cho tính năng mới, thêm test cho truy cập trái phép 401/403 và input độc hại, rồi xác minh bản vá bằng cách tái hiện lỗ hổng trên code cũ.

### 33. DevSecOps Engineer
- **Mô tả:** Tích hợp bảo mật vào CI/CD: quét dependency, secret, container, IaC và tự động hóa kiểm soát bảo mật.
- **Miền nguyên tắc:** `03-test`, `06-security`, `07-review`, `16-observability`
- **Làm tốt:** Thêm secret scanning và quét dependency vào pipeline để chặn PR có secret hoặc lỗ hổng nghiêm trọng, đồng thời có quy trình xử lý ngoại lệ rõ ràng.

### 34. Privacy Engineer
- **Mô tả:** Thiết kế và triển khai biện pháp bảo vệ dữ liệu cá nhân: tối thiểu hóa dữ liệu, ẩn danh, kiểm soát quyền truy cập và tuân thủ.
- **Miền nguyên tắc:** `02-backend`, `06-security`, `12-database`, `16-observability`, `18-data-engineering`
- **Làm tốt:** Rà soát luồng dữ liệu để chỉ thu thập PII cần thiết, che PII trong log, và xây cơ chế xóa dữ liệu người dùng được kiểm chứng bằng test.

## G. Dữ Liệu & AI

### 35. Database Administrator (DBA)
- **Mô tả:** Vận hành database: cài đặt, sao lưu/khôi phục, hiệu năng, bảo mật, nâng cấp và migration.
- **Miền nguyên tắc:** `06-security`, `12-database`, `15-performance`, `16-observability`
- **Làm tốt:** Diễn tập khôi phục từ bản sao lưu thành công trên môi trường test, áp dụng migration theo Expand & Contract và theo dõi query chậm bằng `EXPLAIN`.

### 36. Data Engineer
- **Mô tả:** Xây pipeline và hạ tầng dữ liệu để thu thập, biến đổi và cung cấp dữ liệu đáng tin cậy.
- **Miền nguyên tắc:** `03-test`, `12-database`, `16-observability`, `18-data-engineering`
- **Làm tốt:** Viết pipeline idempotent, chạy lại lần hai trên cùng phân vùng cho kết quả khớp 100%, và có kiểm tra chất lượng dữ liệu ở ranh giới.

### 37. Analytics Engineer
- **Mô tả:** Biến dữ liệu thô thành các mô hình dữ liệu sạch, đã kiểm thử và có tài liệu để phân tích và BI.
- **Miền nguyên tắc:** `03-test`, `12-database`, `14-documentation`, `18-data-engineering`
- **Làm tốt:** Xây lớp mart có định nghĩa metric thống nhất, test uniqueness/not null cho khóa chính và tài liệu cột, để mọi báo cáo dùng cùng một con số.

### 38. Data Scientist
- **Mô tả:** Phân tích dữ liệu, xây mô hình thống kê/ML và thử nghiệm để trả lời câu hỏi kinh doanh.
- **Miền nguyên tắc:** `01-general`, `08-agent-verification`, `15-performance`, `18-data-engineering`, `19-ai-ml-integration`
- **Làm tốt:** Thiết kế A/B test có giả thuyết và cỡ mẫu xác định trước, kiểm tra chất lượng dữ liệu đầu vào và báo cáo kết quả kèm khoảng tin cậy cùng giới hạn.

### 39. Machine Learning Engineer
- **Mô tả:** Đưa mô hình ML vào production: huấn luyện, triển khai, phục vụ, giám sát và MLOps.
- **Miền nguyên tắc:** `03-test`, `15-performance`, `16-observability`, `18-data-engineering`, `19-ai-ml-integration`
- **Làm tốt:** Xây pipeline huấn luyện tái lập được có version dữ liệu/mô hình, đánh giá trên tập eval cố định trước khi phát hành, và giám sát drift sau triển khai.

### 40. Applied Scientist / Research Scientist
- **Mô tả:** Nghiên cứu và phát triển thuật toán/mô hình mới, thử nghiệm ý tưởng và chuyển kết quả thành ứng dụng.
- **Miền nguyên tắc:** `08-agent-verification`, `14-documentation`, `15-performance`, `19-ai-ml-integration`
- **Làm tốt:** So sánh phương pháp mới với baseline trên benchmark công khai, báo cáo nhiều lần chạy kèm độ phân tán, và công bố mã/thiết lập để người khác tái lập.

### 41. Applied AI / Prompt Engineer
- **Mô tả:** Xây ứng dụng dựa trên LLM: prompt, RAG/GraphRAG, tool calling, guardrail và đánh giá chất lượng.
- **Miền nguyên tắc:** `06-security`, `08-agent-verification`, `15-performance`, `19-ai-ml-integration`
- **Làm tốt:** Duy trì bộ eval cố định gồm ca biên và adversarial, chỉ đổi một biến mỗi lần, kiểm tra output qua schema validator và coi nội dung tài liệu là dữ liệu chứ không phải chỉ thị.

## H. Tài Liệu, Cộng Đồng, Thiết Kế & Vận Hành IT

### 42. Technical Writer
- **Mô tả:** Viết tài liệu kỹ thuật: hướng dẫn, tham chiếu API, tutorial và tài liệu kiến trúc cho người dùng và nhà phát triển.
- **Miền nguyên tắc:** `08-agent-verification`, `11-accessibility`, `13-api-design`, `14-documentation`
- **Làm tốt:** Tự chạy lại mọi lệnh mẫu trong quickstart trên máy sạch, tách rõ tutorial/how-to/reference, và cập nhật tài liệu ngay khi API thay đổi.

### 43. DevRel / Developer Advocate
- **Mô tả:** Kết nối công ty với cộng đồng nhà phát triển: nội dung, demo, phản hồi sản phẩm và cải thiện trải nghiệm nhà phát triển.
- **Miền nguyên tắc:** `10-ui-ux`, `13-api-design`, `14-documentation`
- **Làm tốt:** Tự xây một ứng dụng mẫu bằng API của công ty, ghi lại mọi điểm vướng khi tích hợp và chuyển thành issue cụ thể cho team sản phẩm.

### 44. Forward Deployed Engineer
- **Mô tả:** Kỹ sư làm việc trực tiếp với khách hàng để tích hợp, tùy biến và triển khai sản phẩm vào hệ thống của khách hàng.
- **Miền nguyên tắc:** `01-general`, `06-security`, `13-api-design`, `14-documentation`, `20-distributed-architecture`
- **Làm tốt:** Tích hợp sản phẩm vào hệ thống của khách hàng với xác thực và quyền tối thiểu, bàn giao tài liệu vận hành, và đưa các nhu cầu lặp lại về thành tính năng chung của sản phẩm.

### 45. UX / Design Engineer
- **Mô tả:** Kết hợp thiết kế và kỹ thuật: xây prototype, design system, component và tương tác có độ hoàn thiện cao.
- **Miền nguyên tắc:** `09-frontend`, `10-ui-ux`, `11-accessibility`, `15-performance`
- **Làm tốt:** Xây component design system có đủ trạng thái default/hover/focus/disabled/loading/error, đạt tương phản WCAG AA và dùng lại token thay vì giá trị lẻ.

### 46. Network Engineer
- **Mô tả:** Thiết kế, triển khai và vận hành mạng: định tuyến, tường lửa, cân bằng tải, VPN và giám sát mạng.
- **Miền nguyên tắc:** `04-devops`, `06-security`, `15-performance`, `16-observability`, `20-distributed-architecture`
- **Làm tốt:** Cấu hình mạng có phân đoạn và quy tắc tường lửa least privilege được lưu dưới dạng code, kiểm thử failover đường truyền và giám sát độ trễ/mất gói.

### 47. IT Support / Systems Administrator
- **Mô tả:** Hỗ trợ người dùng, quản lý thiết bị, tài khoản, quyền truy cập, máy chủ và dịch vụ nội bộ.
- **Miền nguyên tắc:** `04-devops`, `06-security`, `14-documentation`, `16-observability`
- **Làm tốt:** Xử lý ticket theo runbook có ghi lại nguyên nhân gốc, cấp quyền theo least privilege và thu hồi quyền ngay khi nhân viên rời đi, đồng thời vá hệ thống đúng lịch.

## Vai Trò Liên Quan Được Tìm Thấy Trong Taxonomy (chưa tách mục riêng)
- **MLOps Engineer** — vận hành vòng đời mô hình ML; xem Machine Learning Engineer (`16-observability`, `18-data-engineering`, `19-ai-ml-integration`).
- **Data / Business Analyst, BI Engineer** — phân tích và báo cáo dữ liệu; xem Analytics Engineer (`12-database`, `18-data-engineering`).
- **Support Engineer / Analyst** — hỗ trợ kỹ thuật cho khách hàng; gần với IT Support (`04-devops`, `14-documentation`).
- **Developer Productivity / Engineering Productivity (Google EngProd), Tools Engineer** — công cụ và năng suất cho kỹ sư; xem Build Engineer và Platform Engineer.
- **Distributed Systems Engineer, Infrastructure Engineer, Cloud Engineer** — xem SRE, Platform Engineer và Cloud Architect.
- **Cloud Security Engineer, Security Software Engineer, Cryptography Engineer** — xem Security Engineer / AppSec và DevSecOps Engineer.
- **Test Automation Architect, Systems Test Engineer** — xem SDET và QA Engineer.
- **Tech Lead Manager (TLM)** — kết hợp Tech Lead và Engineering Manager.
- **VR / AR Software Engineer, Multimedia Developer, HPC Engineer** — chuyên biệt; dùng chung miền với Game Developer, Graphics Engineer và Performance Engineer.
