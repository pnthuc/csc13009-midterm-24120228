# 🎬 Ứng dụng Bản đồ / Sơ đồ Tương tác — Sơ đồ Phòng chiếu Rạp phim IMAX (Interactive Spatial Map)

**Học phần:** Phát triển phần mềm cho thiết bị di động (`CSC13009`)  
**Kỳ thi:** Đề thi Giữa kỳ — Bài làm cá nhân  
**Sinh viên thực hiện:** Phan Ngọc Thức (`24120228@student.hcmus.edu.vn`)  
**Đề tài lựa chọn:** Đề tài số 2 — *Sơ đồ phòng chiếu rạp phim (Gồm màn hình, lối đi, ghế thường, ghế VIP, ghế đôi và trạng thái đặt vé)*  
**Công nghệ sử dụng:** Flutter (`CustomPainter` vẽ trên một bề mặt Canvas duy nhất)

---

## 1. Mô tả đề tài

Ứng dụng mô phỏng hệ thống sơ đồ không gian tương tác (**Interactive Spatial Map**) cho **Phòng chiếu Rạp phim IMAX Laser 4K & Dolby Atmos**. Toàn bộ khán phòng gồm **184 đối tượng ghế**, màn hình chiếu cong IMAX, 4 lối đi dọc/ngang, cửa thoát hiểm và 3 phân khu chức năng được tự vẽ hoàn toàn trên **một bề mặt `Canvas` duy nhất** thông qua `CustomPainter`:

- **Quy mô đối tượng (184 ghế — đạt mức tối đa thang điểm 150–250 đối tượng):**
  - **Khu A — Standard Front (Hàng A – D):** `4 hàng × 18 ghế = 72 ghế thường` (`90.000 đ/ghế`), chia làm 3 khối (Khối Trái 4 ghế, Khối Trung Tâm 10 ghế, Khối Phải 4 ghế) ngăn cách bởi 2 lối đi dọc.
  - **Khu B — VIP Prime Atmos (Hàng E – I):** `5 hàng × 18 ghế = 90 ghế VIP` (`125.000 đ/ghế`), nằm tại vùng điểm ngọt âm thanh và góc nhìn trung tâm.
  - **Khu C — Sweetbox Couple Lounge (Hàng J – K):** `2 hàng × 11 ghế đôi = 22 ghế sofa đôi` (`240.000 đ/ghế đôi`), thiết kế thân ghế rộng có vách chia đệm đôi.
- **04 Trạng thái trực quan phân biệt rõ bằng màu sắc, hình dạng, đường viền, biểu tượng và độ trong suốt:**
  1. **Còn trống (`Available`):** Phân biệt màu theo loại ghế — Xanh Cyan (Standard), Vàng Gold + biểu tượng chấm sao `★` (VIP), Hồng Rose + biểu tượng chấm đôi `••` & vách chia đệm (Ghế Đôi).
  2. **Đang chọn (`Selected`):** Nền Xanh Ngọc Lục Bảo (`#059669`), viền sáng dày `2.8px` (`#6EE7B7`), hiệu ứng phát sáng hào quang (glow) và biểu tượng dấu tick `✓`.
  3. **Đã đặt (`Booked`):** Nền Xám Tím trầm (`#1E293B`), viền `#475569` và biểu tượng chữ thập chéo `✕` (không cho phép đặt trùng, chạm vào hiển thị thông tin chi tiết vị trí).
  4. **Khóa / Bảo trì (`Locked`):** Nền Đỏ Nâu tối (`#281317`), viền `#991B1B` và biểu tượng cảnh báo bảo trì `!`.

---

## 2. Hướng dẫn cài đặt và chạy dự án

### Yêu cầu môi trường
- **Flutter SDK:** `>= 3.0.0` (Dart `>= 3.0.0`)
- Thiết bị máy ảo Android Emulator, iOS Simulator, thiết bị thật hoặc trình duyệt Web/Desktop.

### Các bước khởi chạy
```bash
# 1. Di chuyển vào thư mục dự án
cd cinema_spatial_map

# 2. Tải các gói phụ thuộc
flutter pub get

# 3. Chạy kiểm thử đơn vị (Unit Tests cho chuyển đổi tọa độ & Hit-testing)
flutter test

# 4. Biên dịch và khởi chạy ứng dụng trên thiết bị / máy ảo đang kết nối
flutter run
```

---

## 3. Kiến trúc mã nguồn & Cấu trúc thư mục

Dự án tuân thủ nghiêm ngặt nguyên tắc **tách biệt Dữ liệu (Model/Data), Quản lý trạng thái (Controller/State) và Lớp vẽ giao diện (CustomPainter & UI Widgets)**:

```text
cinema_spatial_map/
├── lib/
│   ├── main.dart                              # Điểm vào ứng dụng, cấu hình Material 3 Dark Theme
│   ├── models/
│   │   ├── seat_model.dart                    # Định nghĩa CinemaSeat, SeatType, SeatStatus, CinemaZone, ZoneBoundary, AuditoriumAisle
│   │   └── filter_state.dart                  # Mô hình bất biến SeatFilterState cho bộ lọc đa tiêu chí & tìm kiếm
│   ├── data/
│   │   └── mock_cinema_data.dart              # Sinh Mock Data 184 ghế, khung phân khu, lối đi trong hệ tọa độ World (1600x1320)
│   ├── controllers/
│   │   └── cinema_map_controller.dart         # Quản lý trạng thái trung tâm (ChangeNotifier), toán học tọa độ, Pan/Zoom, Hit-testing
│   ├── painters/
│   │   └── cinema_canvas_painter.dart         # CinemaCanvasPainter (CustomPainter) & CinemaGraphicsCache (tái sử dụng Paint/Path/TextPainter)
│   ├── screens/
│   │   └── cinema_map_screen.dart             # Màn hình chính kết nối GestureDetector, AnimationController và bố cục Portrait/Landscape
│   └── widgets/
│       ├── map_legend_bar.dart                # Bảng chú thích (Legend) thu gọn/mở rộng
│       ├── filter_search_bar.dart             # Thanh tìm kiếm mã ghế & bộ lọc theo Khu vực / Loại ghế / Trạng thái
│       ├── map_floating_controls.dart         # Nút Phóng to (+), Thu nhỏ (-), % Zoom và Reset View mượt mà
│       └── expandable_booking_sheet.dart      # Expandable Bottom Sheet đồng bộ 2 chiều, định vị ghế & xóa từng mục
└── test/
    └── coordinate_and_hittest_test.dart       # Kiểm thử tự động cho chuyển đổi tọa độ, Hit-testing và đồng bộ trạng thái
```

```mermaid
flowchart LR
    subgraph DataLayer["Tầng Dữ liệu (Models & Mock Data)"]
        M1["CinemaSeat (184 đối tượng)"]
        M2["SeatFilterState"]
        M3["MockCinemaData (World 1600x1320)"]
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
    StateLayer <-->|"Định vị Spotlight, Xóa mục"| V3
```

---

## 4. Cách tổ chức dữ liệu

- Toàn bộ 184 ghế được khởi tạo trong hệ tọa độ bản đồ độc lập (**World Coordinates**: chiều rộng `1600.0`, chiều cao `1320.0`), hoàn toàn tách biệt với độ phân giải màn hình thiết bị.
- Mỗi đối tượng `CinemaSeat` lưu giữ:
  - Định danh `id` (`A01`..`K11`), hàng `row`, cột `column`, phân khu `zone`, khối lối đi `wing`.
  - Hình chữ nhật bao đóng `worldRect` (`Rect`) trong không gian bản đồ.
  - `initialStatus` (trạng thái gốc ban đầu trước khi người dùng tương tác) và `status` (trạng thái hiện tại). Khi người dùng bỏ chọn một ghế, phương thức `toggleSelection()` hoặc `deselect()` sẽ khôi phục `status = initialStatus`, bảo đảm đối tượng luôn trở về đúng trạng thái trước đó và không làm ảnh hưởng đến các đối tượng khác.

---

## 5. Công thức chuyển đổi tọa độ (Coordinate Transformation)

Gọi:
- $P_{\text{world}} = (x_w, y_w)$ là tọa độ của một điểm trên sơ đồ gốc (**World/Canvas Coordinates**).
- $P_{\text{screen}} = (x_s, y_s)$ là tọa độ điểm tương ứng trên khung nhìn màn hình (**Screen Coordinates**).
- $s \in [s_{\min}, s_{\max}] = [0.22, 2.80]$ là tỷ lệ thu phóng hiện tại (`scale`).
- $T = (T_x, T_y)$ là độ dịch chuyển (`panOffset`) tính theo đơn vị pixel màn hình.

### 5.1. Chuyển từ Tọa độ Bản đồ sang Tọa độ Màn hình (`worldToScreen`)
Khi vẽ trên `Canvas`, ta áp dụng phép dịch chuyển `canvas.translate(T_x, T_y)` sau đó thu phóng `canvas.scale(s, s)`, tương đương công thức:

$$x_s = x_w \cdot s + T_x, \qquad y_s = y_w \cdot s + T_y$$

### 5.2. Chuyển ngược từ Tọa độ Màn hình sang Tọa độ Bản đồ (`screenToWorld`)
Khi người dùng chạm vào màn hình tại $P_{\text{screen}} = (x_s, y_s)$, tọa độ thực trên bản đồ dùng để kiểm tra va chạm (Hit-testing) được tính bởi phép biến đổi nghịch đảo:

$$x_w = \frac{x_s - T_x}{s}, \qquad y_w = \frac{y_s - T_y}{s}$$

### 5.3. Thu phóng quanh tâm hai ngón tay (Focal-Point Pinch-to-Zoom)
Khi người dùng đặt hai ngón tay với tâm chạm ban đầu $F_{\text{start\_screen}}$, điểm tương ứng trên bản đồ được neo cố định là:

$$F_{\text{world}} = \frac{F_{\text{start\_screen}} - T_{\text{start}}}{s_{\text{start}}}$$

Trong suốt quá trình thu phóng với tỷ lệ mới $s_{\text{new}} = \text{clamp}(s_{\text{start}} \cdot \text{scaleFactor}, s_{\min}, s_{\max})$ và vị trí tâm hai ngón tay di chuyển tới $F_{\text{current\_screen}}$, độ dịch chuyển mới $T_{\text{new}}$ được tính để điểm $F_{\text{world}}$ luôn nằm chính xác ngay dưới tâm hai ngón tay:

$$T_{\text{new}} = F_{\text{current\_screen}} - F_{\text{world}} \cdot s_{\text{new}}$$

### 5.4. Giới hạn biên dịch chuyển (Pan Boundary Clamping)
Với khung nhìn kích thước $(W_v, H_v)$ và kích thước bản đồ sau thu phóng $(W_m, H_m) = (W_{\text{world}} \cdot s, H_{\text{world}} \cdot s)$, hàm `clampPanOffset` giới hạn $T_x, T_y$ sao cho luôn giữ lại tối thiểu một vùng biên an toàn $(m_x, m_y)$ của sơ đồ nằm trong màn hình:

$$T_x \in \left[\min(m_x - W_m, W_v - m_x),\; \max(m_x - W_m, W_v - m_x)\right]$$
$$T_y \in \left[\min(m_y - H_m, H_v - m_y),\; \max(m_y - H_m, H_v - m_y)\right]$$

---

## 6. Phương pháp Hit-Testing

Quá trình Hit-testing khi người dùng chạm vào màn hình tại $P_{\text{screen}}$ được thực hiện qua 3 bước trong `CinemaMapController.hitTestAtScreenPoint`:
1. **Biến đổi nghịch đảo:** Tính $P_{\text{world}} = \text{screenToWorld}(P_{\text{screen}})$ có xét đầy đủ `scale` và `panOffset` hiện tại.
2. **Kiểm tra hộp bao nhanh (AABB Broad-phase):** Kiểm tra `seat.worldRect.contains(P_world)` để loại nhanh các ghế ở xa.
3. **Kiểm tra hình học bo góc chính xác (RRect Narrow-phase):** Mỗi chiếc ghế trên Canvas được vẽ dưới dạng hình chữ nhật bo góc (`RRect` với bán kính góc trên `10px`, góc dưới `6px`). Hàm Hit-testing khởi tạo đúng `RRect` đó và kiểm tra `rrect.contains(P_world)`, bảo đảm độ chính xác tuyệt đối ngay cả khi người dùng chạm sát biên hoặc góc bo của ghế sau khi đã Pan và Zoom nhiều lần.

---

## 7. Quản lý trạng thái & Đồng bộ hai chiều

- **Nguồn dữ liệu thống nhất (Single Source of Truth):** Lớp `CinemaMapController` (`ChangeNotifier`) quản lý tập trung danh sách `_seats`, danh sách `_selectedSeatIds`, trạng thái bộ lọc `_filterState`, ghế đang xem `_focusedSeat` và ghế đang được định vị `_highlightedSeatId`.
- **Đồng bộ hai chiều (Canvas ↔ Expandable Bottom Sheet):**
  - Chạm chọn/bỏ chọn ghế trên `Canvas` lập tức cập nhật số lượng ghế, danh sách mã ghế, thẻ chi tiết và tổng tiền tạm tính trong `ExpandableBookingSheet`.
  - Trong `ExpandableBookingSheet` (trạng thái mở rộng), khi người dùng bấm nút **Xóa (`🗑`)** ở một mục ghế hoặc bấm **"Bỏ chọn tất cả"**, ghế tương ứng trên `Canvas` lập tức trở về trạng thái `available` ban đầu.
  - Khi người dùng chạm vào một mục ghế trong `ExpandableBookingSheet` (hoặc bấm **"Định vị trên Canvas"**), ứng dụng kích hoạt `AnimationController` đưa tâm khung nhìn trượt mượt mà tới vị trí ghế đó đồng thời vẽ vòng sáng **Spotlight** màu vàng nổi bật trên `Canvas`.
- **Giữ trạng thái khi xoay màn hình (Portrait ↔ Landscape):**
  - `CinemaMapController` được giữ trong `State` của `CinemaMapScreen`. Khi xoay ngang/dọc, hàm `updateViewportSize(newSize)` tự động tính lại `panOffset` dựa trên điểm tâm bản đồ cũ `centerWorld` để giữ nguyên góc nhìn, đồng thời bảo toàn 100% danh sách ghế đang chọn, bộ lọc đang áp dụng và trạng thái Bottom Sheet.

---

## 8. Tối ưu hiệu năng (Performance Optimization)

Để đạt tốc độ khung hình ổn định 60–120 FPS khi Pan và Pinch-to-Zoom với 184 đối tượng ghế:
1. **Không cấp phát đối tượng đồ họa nặng trong `paint()`:** Lớp `CinemaGraphicsCache` (Singleton Pool) khởi tạo trước toàn bộ các đối tượng `Paint` (`floorPaint`, `gridPaint`, `screenConePaint`, `screenGlowPaint`, `seatFillPaint`, `seatBorderPaint`, `symbolPaint`, v.v.) một lần duy nhất.
2. **Tiền tính toán đường dẫn hình học (`Path`):** Đường lưới sàn khán phòng (`gridPath`), đường cong màn hình IMAX (`screenArcPath`) và nón ánh sáng (`screenConePath`) được tính toán một lần khi khởi tạo cache, tuyệt đối không tạo lại trong mỗi lệnh gọi `paint()`.
3. **Bộ nhớ đệm văn bản (`TextPainter` Caching):** Việc gọi `TextPainter.layout()` cho hơn 184 nhãn mã ghế và tiêu đề phân khu rất tốn CPU nếu lặp lại ở mỗi frame. `CinemaGraphicsCache.getOrLayoutText()` lưu các `TextPainter` đã `layout()` vào `Map<String, TextPainter>` theo khóa định danh, giúp thao tác vẽ chữ trong `paint()` chỉ tốn một lệnh `tp.paint(canvas, offset)` siêu nhẹ.
4. **Chỉ vẽ lại khi trạng thái thay đổi:** `CinemaCanvasPainter` truyền `repaint: controller` vào `super(repaint: controller)`, nhờ đó Flutter chỉ yêu cầu vẽ lại Canvas khi `controller.notifyListeners()` được kích hoạt.

---

## 9. Đường dẫn Video minh họa

- **Link Video Demo (01–05 phút):** `[Cập nhật đường dẫn Google Drive / YouTube video minh họa tại đây]`
- **Các nội dung thể hiện trong video:**
  1. Tổng quan sơ đồ 184 ghế ở mức thu phóng mặc định (Khu A Standard, Khu B VIP, Khu C Sweetbox, lối đi và màn hình IMAX).
  2. Thao tác kéo 1 ngón (**Pan** có giới hạn biên) và thu phóng 2 ngón (**Pinch-to-Zoom** quanh tâm chạm).
  3. Chạm (**Tap/Hit-testing**) chính xác vào ghế trống, ghế đang chọn, ghế đã đặt và ghế bảo trì sau khi đã Pan & Zoom.
  4. Mở rộng/thu gọn **Bảng chú thích (Legend)**.
  5. Sử dụng **Bộ lọc & Tìm kiếm** (lọc theo Khu vực, Loại ghế, Trạng thái; chuyển đổi chế độ Làm mờ / Ẩn; thử tìm từ khóa không khớp để xem thông báo lỗi và bấm Xóa lọc).
  6. Mở rộng **Expandable Bottom Sheet**, chạm vào từng ghế đã chọn để **Định vị (Spotlight)** trên Canvas, xóa từng ghế trong Bottom Sheet để kiểm chứng đồng bộ 2 chiều.
  7. Bấm **Reset View** để đưa sơ đồ về góc nhìn mặc định bằng chuyển động mượt mà mà không mất danh sách chọn hay bộ lọc.
  8. **Xoay màn hình (Portrait ↔ Landscape)** kiểm chứng giao diện ổn định và giữ nguyên toàn bộ trạng thái.

---

## 10. Nhật ký sử dụng AI Agent (AI Usage Log)

> Thực hiện theo đúng Mục 4 và Mục 5.5 của đề thi: Ghi rõ AI Agent đã sử dụng, nhiệm vụ giao cho Agent, phần mã được sinh hoặc chỉnh sửa, lỗi hoặc hạn chế của kết quả và cách sinh viên kiểm tra, điều chỉnh.

| STT | AI Agent sử dụng | Nhiệm vụ giao cho Agent | Phần mã được sinh / chỉnh sửa | Lỗi hoặc hạn chế của kết quả ban đầu | Cách sinh viên kiểm tra và điều chỉnh |
| :-: | :--- | :--- | :--- | :--- | :--- |
| 1 | **Antigravity AI Agent** | Phân tích đề thi và thiết kế mô hình dữ liệu + Mock Data cho phòng chiếu rạp phim (Đề tài số 2). | `lib/models/seat_model.dart`, `lib/models/filter_state.dart`, `lib/data/mock_cinema_data.dart` | Ở phác thảo đầu tiên, số lượng ghế nếu chỉ bố trí 8 hàng × 12 ghế mới đạt 96 ghế (đạt mục 2.1 là 50–250 nhưng chưa đạt mức tối đa 150–250 đối tượng ở Mục 6.1 Thang điểm 25%). Ngoài ra khoảng cách ghế đôi ở hàng J–K chưa khớp thẳng hàng với 2 lối đi dọc. | Sinh viên kiểm tra lại Thang điểm Mục 6.1, điều chỉnh bố cục thành 11 hàng (4 hàng Standard × 18 ghế + 5 hàng VIP × 18 ghế + 2 hàng Couple × 11 ghế đôi = **184 đối tượng**) và căn chỉnh lại tọa độ X của khối ghế đôi để 2 lối đi dọc thẳng hàng tuyệt đối từ hàng A đến hàng K. |
| 2 | **Antigravity AI Agent** | Xây dựng bộ điều khiển `CinemaMapController` xử lý toán học chuyển đổi tọa độ `Screen <-> World`, Pinch-to-Zoom và Hit-testing. | `lib/controllers/cinema_map_controller.dart` | Khi xoay màn hình giữa chế độ Dọc và Ngang, nếu gọi lại hàm fit-to-viewport mặc định thì góc nhìn đang Zoom của người dùng sẽ bị reset về mặc định. Ngoài ra Hit-testing ban đầu chỉ kiểm tra hình chữ nhật `Rect.contains()`. | Sinh viên điều chỉnh hàm `updateViewportSize()`: lưu lại tọa độ tâm bản đồ `centerWorld = screenToWorld(oldCenterScreen)` trước khi xoay rồi tính lại `panOffset` theo kích thước mới để giữ nguyên điểm nhìn. Đồng thời bổ sung kiểm tra `RRect.contains()` trong `hitTestAtWorldPoint()` để chạm gần biên bo góc của ghế vẫn chính xác. |
| 3 | **Antigravity AI Agent** | Viết lớp vẽ `CinemaCanvasPainter` vẽ 184 ghế, màn hình IMAX, lối đi và phân khu trên 1 Canvas duy nhất. | `lib/painters/cinema_canvas_painter.dart` | Nếu khởi tạo `Paint()` và gọi `TextPainter.layout()` trực tiếp trong vòng lặp 184 ghế bên trong `paint()` sẽ vi phạm Mục 3.4 và gây tụt FPS khi Pinch-to-Zoom liên tục. | Sinh viên tách riêng lớp `CinemaGraphicsCache` (Singleton) để khởi tạo trước tất cả đối tượng `Paint`, dựng sẵn các `Path` tĩnh (`gridPath`, `screenArcPath`, `screenConePath`) và lưu cache `Map<String, TextPainter>` theo khóa trạng thái ghế. |
| 4 | **Antigravity AI Agent** | Xây dựng Legend, Bộ lọc/Tìm kiếm, nút Reset View mượt và Expandable Bottom Sheet đồng bộ 2 chiều. | `lib/widgets/*.dart`, `lib/screens/cinema_map_screen.dart` | Khi mở rộng Bottom Sheet ở chế độ màn hình ngang (Landscape), nếu đặt chiều cao cố định quá lớn sẽ che khuất phần lớn vùng bản đồ tương tác phía trên. | Sinh viên kiểm tra bằng `MediaQuery.of(context).orientation` và giới hạn chiều cao mở rộng tối đa của Bottom Sheet ở mức `48%` (dọc) và `54%` (ngang) chiều cao màn hình để người dùng luôn quan sát và chạm được vào Canvas. |
| 5 | **Antigravity AI Agent** | Viết Unit Tests kiểm chứng phép biến đổi tọa độ nghịch đảo, Hit-testing sau Pan/Zoom và đồng bộ trạng thái. | `test/coordinate_and_hittest_test.dart` | Cần kiểm chứng cả trường hợp bỏ chọn ghế phải trả về đúng `initialStatus` và trường hợp xoay màn hình không làm mất danh sách ghế đang chọn. | Sinh viên bổ sung các ca kiểm thử (test cases) cho `worldToScreen`/`screenToWorld`, Hit-testing sau khi biến đổi tỷ lệ `1.8x`, xoay khung nhìn `412x780 -> 780x412` và xóa mục từ Bottom Sheet. |
