# 🎬 Ứng dụng Bản đồ / Sơ đồ Tương tác — Sơ đồ phòng chiếu Rạp VGC

**Học phần:** Phát triển phần mềm cho thiết bị di động (`CSC13009`)  
**Kỳ thi:** Đề thi Giữa kỳ — Bài làm cá nhân  
**Sinh viên thực hiện:** Phan Ngọc Thức (`24120228@student.hcmus.edu.vn`)  
**Đề tài lựa chọn:** Đề tài số 2 — *Sơ đồ phòng chiếu rạp phim (Gồm màn hình, lối đi, ghế thường, ghế VIP, ghế đôi và trạng thái đặt vé)*  
**Công nghệ sử dụng:** Flutter (`CustomPainter` tự vẽ toàn bộ trên một bề mặt `Canvas` duy nhất)

---

## 1. Mô tả đề tài

Ứng dụng mô phỏng sơ đồ không gian tương tác (**Interactive Spatial Map**) cho **phòng chiếu phim 2D tại Rạp VGC**. Toàn bộ phòng chiếu gồm **184 đối tượng ghế**, màn hình chiếu cong kèm vùng hắt sáng, vạch dẫn lối đi, cửa thoát hiểm, lối vào và radar minimap định hướng (tự hiện khi phóng to) được tự vẽ hoàn toàn trên **một bề mặt `Canvas` duy nhất** thông qua `CustomPainter`:

- **Quy mô đối tượng (184 ghế — nằm trong khung điểm tối đa 150–250 đối tượng của Mục 6.1):**
  - **Khu A — Ghế thường (Hàng A – D):** `4 hàng × 18 ghế = 72 ghế thường` (`90.000 đ/ghế`), chia làm 3 khối (Cánh trái 4 ghế, Trung tâm 10 ghế, Cánh phải 4 ghế) ngăn cách bởi 2 lối đi dọc.
  - **Khu B — Ghế VIP (Hàng E – I):** `5 hàng × 18 ghế = 90 ghế VIP` (`125.000 đ/ghế`), đặt tại khu vực trung tâm phòng chiếu với tầm nhìn trực diện.
  - **Khu C — Ghế đôi (Hàng J – K):** `2 hàng × 11 ghế đôi = 22 ghế đôi` (`240.000 đ/ghế đôi`), thiết kế thân rộng với đệm đôi và hai gối tựa lưng song song.
- **04 Trạng thái trực quan phân biệt rõ bằng màu sắc, hình dáng, viền chọn, biểu tượng vector và độ trong suốt:**
  1. **Còn trống (`Available`):** Phân màu theo loại ghế — xanh thép (`Ghế thường`), nâu đồng (`Ghế VIP`) và tím mận (`Ghế đôi`). Áp dụng **Progressive Zoom LOD**: ở góc nhìn tổng quan hiển thị số cột (`1`..`18`) kết hợp huy hiệu hàng (`A`..`K`) hai bên giúp sơ đồ thoáng, dễ đọc; khi phóng to (`scale ≥ 0.52`) hiển thị đầy đủ mã ghế (`E05`, `J04`).
  2. **Đang chọn (`Selected`):** Nền đỏ vé rạp phim nổi bật, kèm viền chọn bao ngoài, dấu kiểm `✓` ở góc nhìn tổng quan. Khi phóng to, mã ghế hiện dưới dấu kiểm.
  3. **Đã đặt (`Booked`):** Nền xám chìm xuống mặt sàn để làm nổi bật ghế trống, kèm dấu `×`; chạm vào hiển thị thông báo trạng thái.
  4. **Bảo trì (`Locked`):** Nền đỏ trầm cảnh báo kèm ký hiệu `!`; không cho phép chọn nhầm.

---

## 2. Hướng dẫn cài đặt và chạy ứng dụng

Dự án hỗ trợ Android và Web (tích hợp sẵn khung mô phỏng điện thoại xoay dọc/ngang trên màn hình rộng). Môi trường kiểm định sử dụng **Flutter 3.50.1** và **Dart 3.14.0**.

```sh
flutter pub get
flutter analyze
flutter test
```

- **Chạy trên Android (Thiết bị thật / Android Emulator):**
  Kết nối thiết bị đã bật USB Debugging hoặc khởi động máy ảo Android, kiểm tra bằng `flutter devices`, sau đó chạy `flutter run -d <device-id>` (hoặc đóng gói APK thử nghiệm bằng `flutter build apk --debug`).
- **Chạy trên trình duyệt Web / Desktop:**
  Chạy `flutter run -d chrome` (hoặc `flutter run -d edge`). Trên cửa sổ rộng, bấm nút **Khung máy ảo** trên thanh công cụ trên cùng để trải nghiệm khung điện thoại `412×880` và thử xoay ngang `880×412`.

---

## 3. Kiến trúc mã nguồn & Cấu trúc thư mục

Dự án tuân thủ nghiêm ngặt nguyên tắc **tách biệt Dữ liệu (`models` / `data`), Quản lý trạng thái (`controllers`) và Lớp vẽ giao diện (`painters` / `screens` / `widgets`)**:

```text
cinema_spatial_map/
├── docs/
│   └── demo-rap-vgc.mp4                       # Video minh họa đầy đủ các thao tác trên sơ đồ
├── lib/
│   ├── main.dart                              # Điểm vào ứng dụng, cấu hình giao diện Sáng tinh gọn
│   ├── theme/
│   │   └── app_theme.dart                     # Hệ thống màu sắc phòng chiếu CinemaColors & AppTheme
│   ├── models/
│   │   ├── seat_model.dart                    # CinemaSeat (tiền tính toán hình học RRect), SeatType, SeatStatus, CinemaZone
│   │   └── filter_state.dart                  # Mô hình bất biến SeatFilterState cho bộ lọc đa tiêu chí & tìm kiếm
│   ├── data/
│   │   └── mock_cinema_data.dart              # Sinh Mock Data 184 ghế, phân khu, lối đi trong World Coordinates (1280x1124)
│   ├── controllers/
│   │   └── cinema_map_controller.dart         # Quản lý trạng thái trung tâm (ChangeNotifier), toán học tọa độ, Pan/Zoom, Hit-testing
│   ├── painters/
│   │   └── cinema_canvas_painter.dart         # CinemaCanvasPainter (1 Canvas duy nhất), CinemaGraphicsCache, LOD & Minimap
│   ├── screens/
│   │   └── cinema_map_screen.dart             # Màn hình chính kết nối cử chỉ đa điểm, AnimationController và bố cục dọc/ngang
│   └── widgets/
│       ├── seat_glyph.dart                    # Vẽ biểu tượng ghế thu nhỏ khớp hình học với ghế trên Canvas
│       ├── map_legend_bar.dart                # Bảng Ký hiệu ghế & giải thích phân khu
│       ├── filter_search_bar.dart             # Thanh tìm kiếm mã ghế & hiển thị tiêu chí lọc đang áp dụng
│       ├── map_floating_controls.dart         # Cụm nút nổi Thu nhỏ (-), Phóng to (+) và Reset View mượt mà
│       ├── expandable_booking_sheet.dart      # Cuống vé Expandable Bottom Sheet đồng bộ 2 chiều & định vị ghế mượt
│       └── mobile_emulator_frame.dart         # Khung mô phỏng điện thoại bảo toàn trạng thái bằng GlobalKey trên màn hình rộng
└── test/
    ├── coordinate_and_hittest_test.dart       # Unit test kiểm chứng biến đổi tọa độ, Hit-testing RRect, xoay màn hình
    ├── widget_test.dart                       # Widget test kiểm chứng tương tác UI, đồng bộ 2 chiều, bàn phím ngang
    └── test_fonts.dart                        # Nạp phông chữ BeVietnamPro đồng nhất cho môi trường kiểm thử
```

```mermaid
flowchart LR
    subgraph DataLayer["Tầng Dữ liệu (Models & Mock Data)"]
        M1["CinemaSeat (184 đối tượng)"]
        M2["SeatFilterState"]
        M3["MockCinemaData (World 1280x1124)"]
    end

    subgraph StateLayer["Tầng Trạng thái (CinemaMapController)"]
        C1["Biến đổi Tọa độ (scale, panOffset)"]
        C2["Hit-Testing (Screen -> World -> RRect)"]
        C3["Danh sách chọn & Bộ lọc thống nhất"]
    end

    subgraph UILayer["Tầng Giao diện & Lớp vẽ"]
        V1["CinemaCanvasPainter (1 Canvas duy nhất)"]
        V2["FilterSearchBar & MapLegendBar"]
        V3["ExpandableBookingSheet (Đồng bộ 2 chiều)"]
    end

    DataLayer --> StateLayer
    StateLayer <-->|"Chọn/Bỏ chọn, Pan, Zoom"| V1
    StateLayer <-->|"Lọc, Tìm kiếm, Reset View"| V2
    StateLayer <-->|"Định vị mượt, xóa mục, đặt vé"| V3
```

---

## 4. Cách tổ chức dữ liệu

- Toàn bộ 184 ghế được khởi tạo trong không gian bản đồ độc lập (**World Coordinates**: chiều rộng `1280.0`, chiều cao `1124.0`), tách biệt hoàn toàn với kích thước pixel của từng thiết bị.
- Mỗi đối tượng `CinemaSeat` lưu trữ:
  - Định danh `id` (`A01`..`K11`), hàng `row`, cột `column`, phân khu `zone`, cánh lối đi `wing` và ghi chú vị trí `viewNote`.
  - Hộp bao `worldRect` (`Rect`) và các `RRect` thành phần (`worldRRect`, `cushionRRect`, `headrestRRect`, `leftTwinHeadrestRRect`, `rightTwinHeadrestRRect`, hai tay vịn) được **tiền tính toán duy nhất 1 lần** khi khởi tạo.
  - `initialStatus` (trạng thái gốc trước khi tương tác) và `status` (trạng thái hiện tại). Khi bỏ chọn ghế qua `toggleSelection()` hoặc `deselect()`, đối tượng luôn khôi phục `status = initialStatus`, bảo đảm không bao giờ làm sai lệch trạng thái của ghế đó hoặc các ghế lân cận.

---

## 5. Công thức chuyển đổi tọa độ (Coordinate Transformation)

Gọi:
- $P_{\text{world}} = (x_w, y_w)$ là tọa độ điểm trong không gian sơ đồ gốc (**World/Canvas Coordinates**).
- $P_{\text{screen}} = (x_s, y_s)$ là tọa độ điểm tương ứng trên khung nhìn màn hình (**Screen Coordinates**).
- $s \in [s_{\min}, s_{\max}]$ là tỷ lệ thu phóng đồng nhất trên hai trục (`maxScale = 2.80`, $s_{\min} = \min(0.22, s_{\text{fit}})$). Lúc mở ứng dụng, sơ đồ tự căn khít khung nhìn với lề `6.0` pixel logic.
- $T = (T_x, T_y)$ là độ dịch chuyển (`panOffset`) tính theo đơn vị pixel màn hình.

### 5.1. Từ bản đồ sang màn hình (`worldToScreen`)

$$x_s = x_w \cdot s + T_x,\qquad y_s = y_w \cdot s + T_y$$

### 5.2. Từ màn hình về bản đồ (`screenToWorld`)

$$x_w = \frac{x_s - T_x}{s},\qquad y_w = \frac{y_s - T_y}{s}$$

### 5.3. Thu phóng quanh tâm hai ngón tay (`onScaleUpdate`)

Tại mỗi bước cử chỉ, ứng dụng lấy tọa độ bản đồ nằm ngay dưới tâm hai ngón tay của khung hình liền trước $(u, v) = \text{screenToWorld}(F_{\text{prev}})$. Với tỷ lệ thu phóng mới $s'$ và tâm chạm hiện tại $F = (f_x, f_y)$, độ dịch chuyển mới được tính sao cho điểm $(u, v)$ luôn neo dưới tâm hai ngón tay:

$$T' = (f_x - u \cdot s',\; f_y - v \cdot s')$$

Cách cập nhật theo tâm liền trước vừa giữ cố định điểm nhìn khi Pinch-to-Zoom, vừa triệt tiêu độ trễ (dead-zone) khi người dùng kéo chạm biên rồi kéo ngược lại.

### 5.4. Giới hạn biên dịch chuyển (`clampPanOffset`)

Với khung nhìn kích thước $(W_v, H_v)$, kích thước bản đồ sau thu phóng $(W_m, H_m) = (W_{\text{world}} \cdot s, H_{\text{world}} \cdot s)$ và biên an toàn $m_x = \min(0.35 W_v, 180)$, $m_y = \min(0.35 H_v, 160)$:

$$T_x \in \left[\min(m_x - W_m, W_v - m_x),\; \max(m_x - W_m, W_v - m_x)\right]$$
$$T_y \in \left[\min(m_y - H_m, H_v - m_y),\; \max(m_y - H_m, H_v - m_y)\right]$$

---

## 6. Phương pháp Hit-Testing

Khi người dùng chạm tại $P_{\text{screen}}$, hàm `CinemaMapController.hitTestAtScreenPoint` xử lý qua 3 bước:
1. **Biến đổi nghịch đảo:** Đổi $P_{\text{world}} = \text{screenToWorld}(P_{\text{screen}})$ theo đúng `scale` và `panOffset` hiện hành.
2. **Loại trừ nhanh bằng hộp bao (AABB Broad-phase) & kiểm tra hiển thị:** Kiểm tra `seat.worldRect.contains(P_world)` và bỏ qua các ghế đang bị ẩn khi bật chế độ *"Ẩn ghế khác"* của bộ lọc.
3. **Kiểm tra hình học bo góc chính xác (RRect Narrow-phase):** Kiểm tra `seat.worldRRect.contains(P_world)` trên khung chữ nhật bo góc bao quanh thân ghế (bán kính góc trên `11`, góc dưới `8` đơn vị bản đồ), bảo đảm chạm chính xác cả ở tâm lẫn sát biên ghế sau nhiều lần Pan/Zoom, đồng thời loại trừ vùng góc nhọn nằm ngoài đường bo.

---

## 7. Quản lý trạng thái & Đồng bộ hai chiều

- **Nguồn dữ liệu thống nhất (Single Source of Truth):** `CinemaMapController` (`ChangeNotifier`) quản lý tập trung danh sách 184 ghế, danh sách mã ghế đang chọn `_selectedSeatIds` (chống trùng lặp tuyệt đối), bộ lọc `_filterState`, ghế vừa chạm `_focusedSeat` và ghế đang định vị `_highlightedSeatId`.
- **Đồng bộ hai chiều (`Canvas` ↔ `ExpandableBookingSheet`):**
  - Ở trạng thái thu gọn: hiển thị tổng tiền tạm tính. Nút **Đặt ghế** ghi số lượng ghế sẽ đặt.
  - Ở trạng thái mở rộng: danh sách cuộn mượt có chiều cao chi tiết giới hạn trong **44% chiều cao màn hình** (không che khuất vùng tương tác Canvas), hiển thị mã ghế, hạng ghế, khu, vị trí và giá vé. Có thể xóa từng dòng hoặc **Bỏ chọn tất cả** khi đã chọn nhiều ghế.
  - Chọn/bỏ chọn trên `Canvas` cập nhật cuống vé tức thì; xóa ghế từ cuống vé trả ghế trên `Canvas` về ngay trạng thái trống.
  - Chạm vào một dòng ghế trong cuống vé sẽ bật vòng sáng Spotlight trên `Canvas`; nếu ghế đang nằm ngoài vùng nhìn thấy, `AnimationController` tự động lướt mượt (`380ms`) đưa ghế vào giữa khung nhìn mà vẫn giữ nguyên tỷ lệ thu phóng và bộ lọc.
- **Giữ trạng thái khi xoay màn hình (Portrait ↔ Landscape):**
  - Khi kích thước khung nhìn thay đổi, `updateViewportSize(newSize)` tính lại `panOffset` từ điểm tâm `centerWorld` cũ để giữ nguyên vùng đang quan sát, đồng thời bảo toàn 100% danh sách ghế đã chọn và điều kiện lọc/tìm kiếm.

---

## 8. Tối ưu hiệu năng (Performance Optimization)

- **Không cấp phát đối tượng đồ họa trong `paint()`:** Lớp Singleton `CinemaGraphicsCache` khởi tạo một lần duy nhất toàn bộ đối tượng `Paint`, `Shader`, các đường cong `Path` tĩnh (`screenArcPath`, `screenFasciaPath`, `screenConePath`, `aisleLinesPath`, `aisleStepLedsPath`) và các hằng số màu ghế tĩnh (`_SeatVisual`).
- **Cache `TextPainter` với khởi tạo lười (`Lazy Style Builder`):** Hàm `getOrLayoutText` kiểm tra khóa cache trước khi gọi hàm `styleBuilder()`, nhờ đó không cấp phát mới `TextStyle` hay gọi lại `TextPainter.layout()` ở các khung hình kế tiếp khi kéo hoặc thu phóng.
- **Loại bỏ đối tượng ngoài khung nhìn (Viewport Frustum Culling):** Khi người dùng phóng to, vòng lặp vẽ tính hình chữ nhật vùng nhìn thấy `visible` trong hệ World và bỏ qua ngay các ghế nằm ngoài màn hình (`!visible.overlaps(seat.worldRect)`).
- **Vẽ lại có kiểm soát:** `CinemaMapController` tách riêng `uiListenable` cho cây Widget bên ngoài, còn `CinemaCanvasPainter` (bọc trong `RepaintBoundary`) lắng nghe trực tiếp `Listenable.merge([controller, feedback])` để chỉ vẽ lại `Canvas` mà không dựng lại các thanh giao diện xung quanh khi Pan/Zoom.

---

## 9. Video minh họa

- [Xem video minh họa sơ đồ phòng chiếu trên Google Drive](https://drive.google.com/file/d/1ZH7Ee0bTx9zPJfaSjmrAy8r3c8DOcV9y/view?usp=sharing)
- **Tệp video trong kho mã nguồn:** [docs/demo-rap-vgc.mp4](docs/demo-rap-vgc.mp4) *(MP4 H.264, 1280×980, 24fps, thời lượng 1 phút 11 giây — đạt chuẩn 01–05 phút của Mục 5.3)*.
- **Nội dung trình diễn trong video:** Toàn cảnh 184 ghế → Bảng Ký hiệu ghế (Legend) → Pinch-to-Zoom hai ngón quanh tâm chạm (kèm LOD & Minimap) → Pan một ngón có giới hạn biên → Chạm chọn/bỏ chọn sau khi Zoom & phản hồi chạm ghế đã đặt → Mở rộng danh sách vé Bottom Sheet, chạm để làm nổi bật ghế & xóa ghế đồng bộ hai chiều → Bộ lọc hạng ghế VIP (làm mờ / ẩn ghế khác) → Reset View mượt mà → Xoay ngang màn hình (Landscape) giữ nguyên trạng thái → Tìm kiếm mã ghế (trường hợp không có kết quả & khớp chính xác) → Đặt vé giả lập trong phiên.

---

## 10. Nhật ký sử dụng AI Agent (AI Usage Log)

> Thực hiện theo Mục 4 và Mục 5.5 của đề thi: Ghi rõ AI Agent đã sử dụng, nhiệm vụ giao cho Agent, phần mã được sinh hoặc chỉnh sửa, lỗi hoặc hạn chế của kết quả và cách sinh viên kiểm tra, điều chỉnh.

| STT | AI Agent sử dụng | Nhiệm vụ giao cho Agent | Phần mã được sinh / chỉnh sửa | Lỗi hoặc hạn chế của kết quả ban đầu | Cách sinh viên kiểm tra và điều chỉnh |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | **Antigravity AI Agent** | Phân tích đề thi và thiết kế mô hình dữ liệu + Mock Data cho phòng chiếu rạp phim (Đề tài số 2). | `lib/models/seat_model.dart`, `lib/models/filter_state.dart`, `lib/data/mock_cinema_data.dart` | Bản phác thảo đầu tiên bố trí 8 hàng × 12 ghế (96 ghế) mới đạt ngưỡng tối thiểu 50–250 ở Mục 2.1 nhưng chưa đạt khung điểm tối đa 150–250 đối tượng ở Mục 6.1; tọa độ ghế đôi hàng J–K chưa thẳng hàng với 2 lối đi dọc. | Điều chỉnh bố cục lên 11 hàng (4 hàng Thường × 18 + 5 hàng VIP × 18 + 2 hàng Đôi × 11 = **184 đối tượng**), căn lại tọa độ X của ghế đôi thẳng hàng tuyệt đối với hai lối đi dọc và viết kiểm thử tự động xác nhận không có 2 ghế nào giao cắt hình học. |
| 2 | **Antigravity AI Agent** | Xây dựng `CinemaMapController` xử lý chuyển đổi tọa độ `Screen <-> World`, Pinch-to-Zoom và Hit-testing. | `lib/controllers/cinema_map_controller.dart` | Khi xoay màn hình Dọc ↔ Ngang, nếu gọi lại hàm căn vừa khung mặc định sẽ làm mất góc nhìn đang phóng to; phép Hit-testing ban đầu chỉ kiểm tra hộp chữ nhật vuông `Rect.contains()`. | Lưu lại tâm nhìn `centerWorld` trước khi xoay để tính lại `panOffset` giữ nguyên vùng quan sát; bổ sung kiểm tra pha hẹp bằng `worldRRect.contains()` để chạm sát biên bo góc của ghế sau Pan/Zoom vẫn chính xác. |
| 3 | **Antigravity AI Agent** | Viết `CinemaCanvasPainter` vẽ toàn bộ 184 ghế, màn hình cong và lối đi trên một Canvas duy nhất. | `lib/painters/cinema_canvas_painter.dart` | Khởi tạo `Paint()`, `RRect`, `_SeatVisual` hoặc gọi `TextPainter.layout()` lặp lại trong vòng lặp 184 ghế sẽ vi phạm Mục 3.4 và gây sụt khung hình khi thu phóng liên tục. | Tách lớp Singleton `CinemaGraphicsCache` tiền khởi tạo toàn bộ `Paint`/`Shader`/`Path`, chuyển `_SeatVisual` thành hằng tĩnh, tính trước các `RRect` trong constructor `CinemaSeat`, thêm Frustum Culling và dùng cơ chế lazy `styleBuilder` cho `TextPainter`. |
| 4 | **Antigravity AI Agent** | Xây dựng bảng chú thích, bộ lọc/tìm kiếm, nút Reset View mượt và `ExpandableBookingSheet` đồng bộ 2 chiều. | `lib/widgets/*.dart`, `lib/screens/cinema_map_screen.dart` | Nếu chiều cao mở rộng của Bottom Sheet đặt cố định quá lớn sẽ che khuất phần lớn bản đồ ở chế độ ngang; thao tác định vị ghế từ danh sách vé ban đầu nhảy tọa độ tức thì. | Giới hạn tổng chiều cao mở rộng của Bottom Sheet trong mức `44%` chiều cao màn hình để vùng Canvas luôn tương tác được, đồng thời kết nối hàm định vị ghế với `AnimationController` (`380ms`) để bản đồ lướt mượt tới ghế nằm ngoài khung nhìn. |
| 5 | **Codex** | Tinh chỉnh tương tác bàn phím ngang, khung giả lập điện thoại trên màn hình rộng và bổ sung bộ Widget Test. | `lib/screens/cinema_map_screen.dart`, `lib/widgets/mobile_emulator_frame.dart`, `test/widget_test.dart` | Khi bật bàn phím ảo ở màn hình ngang (`800×360`), chiều cao vùng Canvas từng bị ép về `0`; hộp thoại chú thích/bộ lọc từng tràn ra ngoài khung điện thoại mô phỏng. | Ẩn tạm thanh công cụ phụ khi bàn phím mở ở chế độ ngang, bọc `Navigator` bên trong `MobileEmulatorFrame` kèm `GlobalKey` bảo toàn trạng thái, và bổ sung ca kiểm thử tự động cho màn hình `800×360` và `320×640`. |
| 6 | **Antigravity AI Agent** | Thiết kế lại toàn bộ giao diện phòng chiếu tràn viền, tinh gọn hệ thống màu Sáng và rà soát đối chiếu đề thi. | `lib/theme/app_theme.dart`, `lib/painters/cinema_canvas_painter.dart`, `lib/screens/cinema_map_screen.dart`, `lib/widgets/*.dart` | Bản giao diện AI đề xuất ban đầu còn nhiều chi tiết trang trí thừa kiểu mẫu sẵn (hộp icon lấp lánh, chấm trạng thái, lạm dụng dấu `·` ngăn cách, và chế độ Tối/đa bảng màu làm `app_theme.dart` phình hơn 1.000 dòng nhưng rối mắt). | Yêu cầu bỏ hẳn chế độ Tối và các preset màu thừa (rút gọn `app_theme.dart` xuống `CinemaColors` tĩnh ~180 dòng), xóa các huy hiệu/icon lặp thông tin và dấu `·` ngăn cách, bổ sung đủ 04 trạng thái vào Bảng chú thích và chạy lại toàn bộ Unit/Widget Test. |
| 7 | Codex | Chỉnh bố cục dọc/ngang, tăng độ dễ đọc của sơ đồ, thu gọn bảng vé và cập nhật video. | Màn hình sơ đồ, Canvas, bảng ký hiệu, bảng vé, màu chủ đề, kiểm thử giao diện và video. | Các nút từng đè lên Canvas. Ở tỷ lệ tổng quan, mã ghế và ký hiệu trạng thái khó phân biệt. | Agent kiểm tra thao tác chọn ghế, mở bảng vé và xoay ngang với bộ lọc VIP đang bật. Video ghi lại các thao tác trên giao diện Flutter bằng sự kiện chạm trong widget test. |
