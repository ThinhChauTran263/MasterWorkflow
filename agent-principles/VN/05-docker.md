<!-- @principles-v2 @skill-05-docker -->
# 05 — Docker & Đóng Gói Container
- **Chuyên gia & Kỹ thuật:** Docker Official Best Practices (multi-stage builds, layer caching, `.dockerignore`), Bret Fisher (container gọn nhẹ chuẩn production, tín hiệu dừng PID 1), Kelsey Hightower (stateless immutable artifacts, cấu hình nằm ngoài image).
- **Luật lõi:**
  - **05#1** Bắt buộc dùng **multi-stage build** để tách môi trường build khỏi runtime image cuối.
  - **05#2** Sắp xếp layer từ ít thay đổi đến hay thay đổi (copy manifest/lockfile → cài dependency → copy source) để tận dụng cache.
  - **05#3** Ghim phiên bản base image rõ ràng (digest hoặc tag cụ thể, không bao giờ dùng `:latest`), ưu tiên image tối giản (`slim`/`distroless`/`alpine`).
  - **05#4** Chạy container bằng **non-root user**, khai báo `HEALTHCHECK` và duy trì `.dockerignore` đầy đủ.
  - **05#5 Xử lý tín hiệu PID 1:** app (hoặc một init như `tini` / `docker run --init`) nhận SIGTERM và tắt êm trong thời gian stop timeout (Bret Fisher).
  - **05#6 Artifact bất biến, stateless:** build một image và đưa nguyên image đó qua mọi môi trường; cấu hình lấy từ env vars hoặc file mount, trạng thái nằm ngoài container (Kelsey Hightower).
- **Quy trình bắt buộc:** Kiểm tra `.dockerignore` → viết/sửa `Dockerfile` multi-stage → build thật (`docker build`) → chạy container thật và kiểm tra healthcheck + log + kích thước image.
- **05#QG Cổng chất lượng:** Image build sạch, chạy với non-root, không còn build tool/source thừa hay file `.env`/secret trong bất kỳ layer nào.
- **Anti-pattern:** Dùng `FROM node:latest`; chạy app bằng `root`; copy cả `.git` và `node_modules` vào build context; nhét API key qua `ARG`/`ENV` vào image.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
