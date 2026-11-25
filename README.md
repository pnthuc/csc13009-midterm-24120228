# 🎬 Ứng dụng Bản đồ / Sơ đồ Tương tác — Sơ đồ phòng chiếu Rạp VGC

**Học phần:** Phát triển phần mềm cho thiết bị di động (`CSC13009`)  
**Kỳ thi:** Đề thi Giữa kỳ — Bài làm cá nhân  
**Sinh viên thực hiện:** Phan Ngọc Thức (`24120228@student.hcmus.edu.vn`)  
**Đề tài lựa chọn:** Đề tài số 2 — *Sơ đồ phòng chiếu rạp phim (Gồm màn hình, lối đi, ghế thường, ghế VIP, ghế đôi và trạng thái đặt vé)*  
**Công nghệ sử dụng:** Flutter (`CustomPainter` vẽ trên một bề mặt Canvas duy nhất)

---

## 1. Mô tả đề tài

Ứng dụng mô phỏng hệ thống sơ đồ không gian tương tác (**Interactive Spatial Map**) cho **suất chiếu 2D tại Rạp VGC**. Toàn bộ khán phòng gồm **184 đối tượng ghế**, màn hình chiếu cong, 4 lối đi dọc/ngang, cửa thoát hiểm và 3 phân khu chức năng được tự vẽ hoàn toàn trên **một bề mặt `Canvas` duy nhất** thông qua `CustomPainter`:

- **Quy mô đối tượng (184 ghế — đạt mức tối đa thang điểm 150–250 đối tượng):**
  - **Khu A — Standard Front (Hàng A – D):** `4 hàng × 18 ghế = 72 ghế thường` (`90.000 đ/ghế`), chia làm 3 khối (Khối Trái 4 ghế, Khối Trung Tâm 10 ghế, Khối Phải 4 ghế) ngăn cách bởi 2 lối đi dọc.
  - **Khu B — VIP Prime Atmos (Hàng E – I):** `5 hàng × 18 ghế = 90 ghế VIP` (`125.000 đ/ghế`), nằm tại vùng điểm ngọt âm thanh và góc nhìn trung tâm.
  - **Khu C — Sweetbox Couple Lounge (Hàng J – K):** `2 hàng × 11 ghế đôi = 22 ghế sofa đôi` (`240.000 đ/ghế đôi`), thiết kế thân ghế rộng có vách chia đệm đôi.
- **04 Trạng thái trực quan phân biệt rõ bằng màu sắc, hình dạng, đường viền, biểu tượng và độ trong suốt:**
  1. **Còn trống (`Available`):** Phân biệt màu theo loại ghế — xanh biển cho ghế thường, cam san hô cho VIP và tím cho ghế đôi trong giao diện tối.
  2. **Đang chọn (`Selected`):** Nền đỏ rượu ở giao diện sáng mặc định, vàng ở giao diện tối, kèm dấu chọn `✓`.
  3. **Đã đặt** có dấu ×. Chạm vào ghế để xem thông báo trạng thái.
  4. **Bảo trì** có dấu !. Người dùng chỉ có thể chọn những ghế còn trống.

## 2. Chạy ứng dụng

Dự án có cấu hình cho Android và web. Bản kiểm tra dùng Flutter 3.50.1 và Dart 3.14.0. Các phiên bản tối thiểu được khai báo trong `pubspec.yaml`.

```sh
flutter pub get
flutter analyze
flutter test
```

**Android.** Cài Android SDK, kết nối điện thoại đã bật USB debugging hoặc mở Android Emulator. Chạy `flutter doctor -v` và `flutter devices`, sau đó dùng `flutter run -d <device-id>`. Lệnh `flutter build apk --debug` tạo APK để cài thử.

**Web.** Chạy `flutter run -d chrome` (hoặc `flutter run -d edge` trên Windows). Trên cửa sổ rộng, chọn **Khung máy ảo** để xem bố cục điện thoại. Bảng ký hiệu ghế và bộ lọc mở bên trong khung. Địa chỉ localhost và cổng do máy chạy chọn.

## 3. Kiến trúc mã nguồn & Cấu trúc thư mục

Dự án tuân thủ nghiêm ngặt nguyên tắc **tách biệt Dữ liệu (Model/Data), Quản lý trạng thái (Controller/State) và Lớp vẽ giao diện (CustomPainter & UI Widgets)**:

```text
cinema_spatial_map/
├── lib/
│   ├── main.dart                              # Điểm vào ứng dụng, cấu hình giao diện sáng và tối
│   ├── models/
│   │   ├── seat_model.dart                    # Định nghĩa CinemaSeat, SeatType, SeatStatus, CinemaZone, ZoneBoundary, AuditoriumAisle
│   │   └── filter_state.dart                  # Mô hình bất biến SeatFilterState cho bộ lọc đa tiêu chí & tìm kiếm
│   ├── data/
│   │   └── mock_cinema_data.dart              # Sinh Mock Data 184 ghế, khung phân khu, lối đi trong hệ tọa độ World (1280x1124)
│   ├── controllers/
│   │   └── cinema_map_controller.dart         # Quản lý trạng thái trung tâm (ChangeNotifier), toán học tọa độ, Pan/Zoom, Hit-testing
│   ├── painters/
│   │   └── cinema_canvas_painter.dart         # CinemaCanvasPainter (CustomPainter) & CinemaGraphicsCache (tái sử dụng Paint/Path/TextPainter)
│   ├── screens/
│   │   └── cinema_map_screen.dart             # Màn hình chính kết nối GestureDetector, AnimationController và bố cục Portrait/Landscape
│   └── widgets/
│       ├── map_legend_bar.dart                # Bảng chú thích (Legend) thu gọn/mở rộng
│       ├── filter_search_bar.dart             # Thanh tìm kiếm mã ghế & bộ lọc theo Khu vực / Loại ghế / Trạng thái
│       ├── map_floating_controls.dart         # Nút Phóng to (+), Thu nhỏ (-) và Reset View mượt mà
│       └── expandable_booking_sheet.dart      # Expandable Bottom Sheet đồng bộ 2 chiều, làm sáng ghế & xóa từng mục
└── test/
    └── coordinate_and_hittest_test.dart       # Kiểm thử tự động cho chuyển đổi tọa độ, Hit-testing và đồng bộ trạng thái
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
    StateLayer <-->|"Làm sáng ghế, xóa mục"| V3
```

---

## 4. Cách tổ chức dữ liệu

- Toàn bộ 184 ghế được khởi tạo trong hệ tọa độ bản đồ độc lập (**World Coordinates**: chiều rộng `1280.0`, chiều cao `1124.0`), hoàn toàn tách biệt với độ phân giải màn hình thiết bị.
- Mỗi đối tượng `CinemaSeat` lưu giữ:
  - Định danh `id` (`A01`..`K11`), hàng `row`, cột `column`, phân khu `zone`, khối lối đi `wing`.
  - Hình chữ nhật bao đóng `worldRect` (`Rect`) trong không gian bản đồ.
  - `initialStatus` (trạng thái gốc ban đầu trước khi người dùng tương tác) và `status` (trạng thái hiện tại). Khi người dùng bỏ chọn một ghế, phương thức `toggleSelection()` hoặc `deselect()` sẽ khôi phục `status = initialStatus`, bảo đảm đối tượng luôn trở về đúng trạng thái trước đó và không làm ảnh hưởng đến các đối tượng khác.

---

## 5. Công thức chuyển đổi tọa độ (Coordinate Transformation)

Gọi:
- $P_{\text{world}} = (x_w, y_w)$ là tọa độ của một điểm trên sơ đồ gốc (**World/Canvas Coordinates**).
- $P_{\text{screen}} = (x_s, y_s)$ là tọa độ điểm tương ứng trên khung nhìn màn hình (**Screen Coordinates**).
- $s \in [s_{\min}, s_{\max}]$ là tỷ lệ thu phóng hiện tại. Cận trên là 2,80. Cận dưới là giá trị nhỏ hơn giữa 0,22 và tỷ lệ vừa khung, để Reset View hiển thị đủ cả phòng trên màn hình thấp.
- $T = (T_x, T_y)$ là độ dịch chuyển (`panOffset`) tính theo đơn vị pixel màn hình.

Ghế, chữ và toàn bộ sơ đồ dùng chung một tỷ lệ trên cả hai trục. Lúc mở, toàn bộ phòng chiếu vừa khung với lề 4 pixel logic. Nút **Xem toàn bộ phòng chiếu** đưa sơ đồ trở lại cùng góc nhìn. Chụm hoặc tách hai ngón để thay đổi kích thước hiển thị ghế.

### 5.1. Từ bản đồ sang màn hình

$$x_s = x_w \cdot s + T_x,\qquad y_s = y_w \cdot s + T_y$$

### 5.2. Từ màn hình về bản đồ

$$x_w = (x_s - T_x)/s,\qquad y_w = (y_s - T_y)/(s)$$

### 5.3. Thu phóng quanh tâm hai ngón tay

Ứng dụng đổi tâm chạm ở lần cập nhật trước về điểm bản đồ $(u,v)$. Với tỷ lệ mới $s'$ và tâm chạm hiện tại $(f_x,f_y)$, độ dịch chuyển mới là $(f_x-u s', f_y-v s')$. Sau đó ứng dụng áp dụng giới hạn biên.

### 5.4. Giới hạn biên dịch chuyển (Pan Boundary Clamping)
Với khung nhìn kích thước $(W_v, H_v)$ và kích thước bản đồ sau thu phóng $(W_m, H_m) = (W_{\text{world}} \cdot s, H_{\text{world}} \cdot s)$, hàm `clampPanOffset` giới hạn $T_x, T_y$ sao cho luôn giữ lại tối thiểu một vùng biên an toàn $(m_x, m_y)$ của sơ đồ nằm trong màn hình:

$$T_x \in \left[\min(m_x - W_m, W_v - m_x),\; \max(m_x - W_m, W_v - m_x)\right]$$
$$T_y \in \left[\min(m_y - H_m, H_v - m_y),\; \max(m_y - H_m, H_v - m_y)\right]$$

---

## 6. Phương pháp Hit-Testing

Quá trình Hit-testing khi người dùng chạm vào màn hình tại $P_{\text{screen}}$ được thực hiện qua 3 bước trong `CinemaMapController.hitTestAtScreenPoint`:
1. **Biến đổi nghịch đảo:** Tính $P_{\text{world}} = \text{screenToWorld}(P_{\text{screen}})$ có xét đầy đủ `scale` và `panOffset` hiện tại.
2. **Kiểm tra hộp bao nhanh (AABB Broad-phase):** Kiểm tra `seat.worldRect.contains(P_world)` để loại nhanh các ghế ở xa.
3. **Kiểm tra hình học bo góc chính xác (RRect Narrow-phase):** Mỗi chiếc ghế trên Canvas được vẽ dưới dạng hình chữ nhật bo góc (`RRect` với bán kính góc trên 11 và góc dưới 8 đơn vị bản đồ). Hàm hit-testing dùng lại `worldRRect` được tính sẵn của ghế và kiểm tra `rrect.contains(P_world)`, bảo đảm độ chính xác tuyệt đối ngay cả khi người dùng chạm sát biên hoặc góc bo của ghế sau khi đã Pan và Zoom nhiều lần.

---

## 7. Quản lý trạng thái & Đồng bộ hai chiều

- **Nguồn dữ liệu thống nhất (Single Source of Truth):** Lớp `CinemaMapController` (`ChangeNotifier`) quản lý tập trung danh sách `_seats`, danh sách `_selectedSeatIds`, trạng thái bộ lọc `_filterState`, ghế đang xem `_focusedSeat` và ghế được làm sáng `_highlightedSeatId`.
- **Đồng bộ hai chiều (Canvas ↔ Expandable Bottom Sheet):**
  - Thanh vé thu gọn hiển thị số ghế, tổng tiền và nút **Đặt ghế**. Mở bảng để xem từng mã ghế. Khi đặt, tất cả ghế đang chọn chuyển sang **Đã đặt** và danh sách chọn được làm trống. Dữ liệu đặt ghế giả lập tồn tại trong phiên chạy hiện tại.
  - Chạm chọn/bỏ chọn ghế trên `Canvas` lập tức cập nhật số lượng ghế, danh sách mã ghế và tổng tiền tạm tính trong `ExpandableBookingSheet`.
  - Mỗi dòng trong bảng vé gồm mã ghế, loại ghế, giá và nút ×. Xóa một dòng sẽ bỏ chọn ghế đó trên Canvas và cập nhật tổng tiền.
  - Chạm một dòng sẽ làm sáng ghế trên sơ đồ. Khi ghế nằm ngoài khung, Canvas dịch chuyển để thấy ghế và giữ nguyên mức zoom. Nếu ghế đang bị ẩn bởi bộ lọc, riêng ghế đó sẽ hiện để người dùng nhận ra lựa chọn.
- **Giữ trạng thái khi xoay màn hình (Portrait ↔ Landscape):**
  - `CinemaMapController` được giữ trong `State` của `CinemaMapScreen`. Khi xoay ngang/dọc, hàm `updateViewportSize(newSize)` tự động tính lại `panOffset` dựa trên điểm tâm bản đồ cũ `centerWorld` để giữ nguyên góc nhìn, đồng thời bảo toàn 100% danh sách ghế đang chọn, bộ lọc đang áp dụng và trạng thái Bottom Sheet.

---

## 8. Tối ưu hiệu năng (Performance Optimization)

Hình học của ghế được tính khi khởi tạo dữ liệu. `CinemaGraphicsCache` tái sử dụng các đối tượng `Paint`, đường cong màn chiếu và vùng ánh sáng. Các nhãn ghế và nhãn khu dùng lại `TextPainter` đã bố trí. Painter theo dõi controller và animation phản hồi chạm, đồng thời kiểm tra thay đổi giao diện trong `shouldRepaint`.

## 9. Video minh họa

[Xem hoặc tải video thao tác trên Rạp VGC (MP4, 1 phút 13 giây)](docs/demo-rap-vgc.mp4)

Video ghi các khung hình của ứng dụng Flutter đang chạy trong môi trường widget test. Vòng tròn đánh dấu vị trí ngón tay. Video lần lượt thể hiện bảng ký hiệu, pinch hai ngón, pan một ngón, chọn và bỏ chọn sau khi zoom, bảng vé đồng bộ hai chiều, lọc khu VIP, Reset View, xoay màn hình, tìm mã ghế và đặt vé trong phiên.

## 10. Nhật ký sử dụng AI Agent (AI Usage Log)

> Thực hiện theo đúng Mục 4 và Mục 5.5 của đề thi: Ghi rõ AI Agent đã sử dụng, nhiệm vụ giao cho Agent, phần mã được sinh hoặc chỉnh sửa, lỗi hoặc hạn chế của kết quả và cách sinh viên kiểm tra, điều chỉnh.

| STT | AI Agent sử dụng | Nhiệm vụ giao cho Agent | Phần mã được sinh / chỉnh sửa | Lỗi hoặc hạn chế của kết quả ban đầu | Cách sinh viên kiểm tra và điều chỉnh |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | **Antigravity AI Agent** | Phân tích đề thi và thiết kế mô hình dữ liệu + Mock Data cho phòng chiếu rạp phim (Đề tài số 2). | `lib/models/seat_model.dart`, `lib/models/filter_state.dart`, `lib/data/mock_cinema_data.dart` | Ở phác thảo đầu tiên, số lượng ghế nếu chỉ bố trí 8 hàng × 12 ghế mới đạt 96 ghế (đạt mục 2.1 là 50–250 nhưng chưa đạt mức tối đa 150–250 đối tượng ở Mục 6.1 Thang điểm 25%). Ngoài ra khoảng cách ghế đôi ở hàng J–K chưa khớp thẳng hàng với 2 lối đi dọc. | Sinh viên kiểm tra lại Thang điểm Mục 6.1, điều chỉnh bố cục thành 11 hàng (4 hàng Standard × 18 ghế + 5 hàng VIP × 18 ghế + 2 hàng Couple × 11 ghế đôi = **184 đối tượng**) và căn chỉnh lại tọa độ X của khối ghế đôi để 2 lối đi dọc thẳng hàng tuyệt đối từ hàng A đến hàng K. |
| 2 | **Antigravity AI Agent** | Xây dựng bộ điều khiển `CinemaMapController` xử lý toán học chuyển đổi tọa độ `Screen <-> World`, Pinch-to-Zoom và Hit-testing. | `lib/controllers/cinema_map_controller.dart` | Khi xoay màn hình giữa chế độ Dọc và Ngang, nếu gọi lại hàm fit-to-viewport mặc định thì góc nhìn đang Zoom của người dùng sẽ bị reset về mặc định. Ngoài ra Hit-testing ban đầu chỉ kiểm tra hình chữ nhật `Rect.contains()`. | Sinh viên điều chỉnh hàm `updateViewportSize()`: lưu lại tọa độ tâm bản đồ `centerWorld = screenToWorld(oldCenterScreen)` trước khi xoay rồi tính lại `panOffset` theo kích thước mới để giữ nguyên điểm nhìn. Đồng thời bổ sung kiểm tra `RRect.contains()` trong `hitTestAtWorldPoint()` để chạm gần biên bo góc của ghế vẫn chính xác. |
| 3 | **Antigravity AI Agent** | Viết lớp vẽ `CinemaCanvasPainter` vẽ 184 ghế, màn hình IMAX, lối đi và phân khu trên 1 Canvas duy nhất. | `lib/painters/cinema_canvas_painter.dart` | Nếu khởi tạo `Paint()` và gọi `TextPainter.layout()` trực tiếp trong vòng lặp 184 ghế bên trong `paint()` sẽ vi phạm Mục 3.4 và gây tụt FPS khi Pinch-to-Zoom liên tục. | Sinh viên tách riêng lớp `CinemaGraphicsCache` (Singleton) để khởi tạo trước tất cả đối tượng `Paint`, dựng sẵn các `Path` tĩnh (`gridPath`, `screenArcPath`, `screenConePath`) và lưu cache `Map<String, TextPainter>` theo khóa trạng thái ghế. |
| 4 | **Antigravity AI Agent** | Xây dựng Legend, Bộ lọc/Tìm kiếm, nút Reset View mượt và Expandable Bottom Sheet đồng bộ 2 chiều. | `lib/widgets/*.dart`, `lib/screens/cinema_map_screen.dart` | Khi mở rộng Bottom Sheet ở chế độ màn hình ngang (Landscape), nếu đặt chiều cao cố định quá lớn sẽ che khuất phần lớn vùng bản đồ tương tác phía trên. | Sinh viên kiểm tra bằng `MediaQuery.of(context).orientation` và giới hạn chiều cao mở rộng tối đa của Bottom Sheet ở mức `48%` (dọc) và `54%` (ngang) chiều cao màn hình để người dùng luôn quan sát và chạm được vào Canvas. |
| 5 | **Antigravity AI Agent** | Viết Unit Tests kiểm chứng phép biến đổi tọa độ nghịch đảo, Hit-testing sau Pan/Zoom và đồng bộ trạng thái. | `test/coordinate_and_hittest_test.dart` | Cần kiểm chứng cả trường hợp bỏ chọn ghế phải trả về đúng `initialStatus` và trường hợp xoay màn hình không làm mất danh sách ghế đang chọn. | Sinh viên bổ sung các ca kiểm thử (test cases) cho `worldToScreen`/`screenToWorld`, Hit-testing sau khi biến đổi tỷ lệ `1.8x`, xoay khung nhìn `412x780 -> 780x412` và xóa mục từ Bottom Sheet. |
| 6 | Codex | Sửa tương tác và thiết kế giao diện rạp tối theo lựa chọn của sinh viên. | Màn hình sơ đồ, bảng tìm kiếm, màu ghế, bộ điều khiển, khung giả lập và kiểm thử. | Bảng chú thích chưa mở được từ màn hình chính. Ghế ngoài bộ lọc vẫn bị ẩn khi định vị. Ô tìm kiếm giữ từ khóa khi đóng. | Agent bổ sung kiểm thử định vị và đóng/mở tìm kiếm, kiểm tra ảnh giao diện dọc và ngang. Sinh viên cần xác nhận trên thiết bị dùng để demo. |
| 7 | Codex | Điều chỉnh suất chiếu 2D, hình ghế, thanh đặt vé và bảng ký hiệu theo phản hồi. | Painter, màn hình chọn ghế, khung điện thoại, bảng vé và widget test. | Sinh viên phát hiện ghế bị kéo biến dạng và bảng nổi ở ngoài khung mô phỏng. | Dùng một tỷ lệ trên hai trục, đặt Navigator trong khung điện thoại. Agent kiểm tra biên bảng nổi và tỷ lệ ghế trên cả hai hướng màn hình. |
| 8 | Codex | Đối chiếu với đề, sửa góc nhìn đầu, ghế ngoài màn hình và bàn phím ngang. | Controller, màn hình chọn ghế, kiểm thử tương tác và ảnh giao diện. | Reset từng về tỷ lệ khác lúc mở. Chạm mã ghế ngoài màn hình chỉ đổi màu. Bàn phím ngang từng đẩy chiều cao Canvas về 0. | Agent tái hiện tại 800 × 360 với bàn phím cao 220, kiểm tra Canvas còn hiển thị và thử chạm F09 trong bảng sau khi kéo ghế ra ngoài khung. |
| 9 | Codex | Chuẩn bị video và kiểm tra bộ mã nộp. | README, video, cấu hình gói Material và phông chữ dùng trong kiểm thử. | Video và link còn thiếu, kiểm thử ảnh từng phụ thuộc phông trên máy Windows. | Agent ghi thao tác trên widget Flutter bằng sự kiện chạm, kiểm tra trạng thái khi xoay, và dùng phông đi kèm ứng dụng cho kiểm thử ảnh. |
