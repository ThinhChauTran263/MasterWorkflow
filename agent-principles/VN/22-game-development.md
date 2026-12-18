<!-- @principles-v2 @skill-22-game-development -->
# 22 — Phát Triển Game (Unity / Unreal Engine / Godot)
- **Chuyên gia & Kỹ thuật:** Đội hiệu năng của Unity (Unity Profiler, Frame Debugger, Memory Profiler; giảm GC allocation mỗi frame, object pooling, batching/SRP Batcher, tối ưu draw call), tài liệu Unreal chính thức của Epic (Gameplay Framework: GameMode/Pawn/Controller/Component, Unreal Insights, lệnh stat, LOD & Nanite/Lumen trong ngân sách hiệu năng), Casey Muratori (data-oriented design, đo hiệu năng bằng số liệu thật, hiểu phần cứng và cache, tránh trừu tượng hóa quá mức).
- **Luật lõi:**
  - **22#1 Ngân sách frame time là luật:** Xác định mục tiêu FPS (ví dụ 60 FPS = 16.6ms/frame) và đo frame time thật bằng profiler của engine; không bao giờ tối ưu theo cảm tính.
  - **22#2 Không cấp phát rác trong game loop:** Tránh `new`, boxing, LINQ và nối chuỗi trong `Update`/`Tick`/`_process`; dùng object pooling cho đối tượng tạo/hủy liên tục (đạn, particle, kẻ địch).
  - **22#3 Tách logic game khỏi rendering & frame rate:** Logic gameplay không được phụ thuộc frame rate (dùng delta time, hoặc fixed timestep cho vật lý); dữ liệu game (save, config) tách khỏi scene.
  - **22#4 Tổ chức theo component & dữ liệu:** Ưu tiên composition (component) thay cho cây kế thừa sâu; cân nhắc data-oriented design khi xử lý số lượng lớn entity.
  - **22#5 Có ngân sách rendering, dùng framework của engine:** giữ draw call, batching (SRP Batcher), LOD và Nanite/Lumen trong ngân sách của nền tảng, đo bằng Frame Debugger hoặc Unreal Insights; đặt code gameplay vào đúng các vai trò của framework engine (GameMode, Pawn, Controller, Component) (Unity, Epic).
- **Quy trình bắt buộc:** Xác định engine, nền tảng mục tiêu và ngân sách hiệu năng → thiết kế kiến trúc gameplay (component, state, luồng dữ liệu) → hiện thực và viết test cho logic gameplay thuần → build và chạy thật trên nền tảng mục tiêu → profile CPU/GPU/bộ nhớ/GC bằng công cụ của engine, ghi số liệu trước/sau khi tối ưu → lưu log và ảnh chụp profiler làm bằng chứng.
- **22#QG Cổng chất lượng:** Build chạy được trên nền tảng mục tiêu; frame time đạt ngân sách ở cảnh nặng nhất (số liệu profiler thật); không có GC spike định kỳ trong gameplay; không rò rỉ bộ nhớ khi chuyển scene nhiều lần; save/load hoạt động đúng.
- **Anti-pattern:** Tối ưu mà không đo; cấp phát đối tượng mỗi frame rồi để GC dọn; gọi `Find`/`GetComponent` lặp lại trong vòng lặp mỗi frame; logic phụ thuộc FPS; God object quản lý toàn bộ game; kế thừa sâu nhiều tầng thay vì composition.

## Luật sống còn (bản đầy đủ: AGENTS.md §Cơ chế khóa cứng)
- **HL-8 Bằng chứng thật:** chỉ báo xong khi có output lệnh thật; nếu không thì ghi NOT VERIFIED: <lý do>.
- **HL-6 Không code dở dang:** không commit marker TODO/FIXME, thân hàm rỗng hay dữ liệu giả.
- **HL-3 + HL-7 Không nới tiêu chí:** không nới tiêu chí đậu/rớt, không sửa/xóa test để cho xanh khi chưa có người duyệt.
- **HL-3 + HL-7 Hỏi trước:** không làm hành động khó đảo ngược (push, deploy, migration, xóa dữ liệu, đổi quyền) khi chưa được người đồng ý.
