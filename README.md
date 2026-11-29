# Ticket Booker

Ứng dụng chọn vé cho tour diễn **"Cửa Tiệm Đồng Hồ"** của một ban nhạc, viết bằng Flutter. Bài giữa kỳ học phần Phát triển phần mềm cho thiết bị di động.

## 1. Mô tả đề tài

Đề tài số 1: **sơ đồ chỗ ngồi Concert/Sân vận động**. Toàn bộ sơ đồ được tự vẽ trên một Canvas.

| Khu vực         | Số lượng mỗi thành phố          | Giá       | Cách vẽ                               |
| --------------- | ------------------------------- | --------- | ------------------------------------- |
| VIP             | 50 ghế (5 hàng × 10)            | 900.000 đ | Từng ghế, ngay trước sân khấu         |
| Ngồi (Standard) | 150 ghế (2 bên × 15 hàng × 5)   | 750.000 đ | Từng ghế, hai bên sân khấu và khu VIP |
| Đứng (Standing) | 100 vé (khu A và B, mỗi khu 50) | 650.000 đ | Hai khối liền, sau khu VIP            |

Canvas có **202 đối tượng chạm được**: 200 ghế và 2 khu đứng.

Chức năng:

- Kéo một ngón để di chuyển, hai ngón để phóng to, thu nhỏ (1× đến 5×).
- Chạm ghế để chọn hoặc bỏ chọn. Chạm khu đứng để chọn số vé.
- Bốn trạng thái: trống, đang chọn, đã đặt, bị khóa. Có bảng chú thích.
- Lọc theo hạng vé và trạng thái. Chỗ không khớp bị làm mờ, có nút xóa lọc và thông báo khi không có kết quả.
- Reset View trượt sơ đồ về mặc định, giữ nguyên vé và bộ lọc.
- Bottom Sheet làm giỏ vé: thu gọn hiện số vé và tổng tiền, mở rộng hiện danh sách. Chạm một vé thì sơ đồ chuyển tới chỗ đó.
- Tối đa 5 vé. Chạy được cả dọc và ngang.
- Phần thêm: ba thành phố (Hồ Chí Minh, Hà Nội, Đà Nẵng), mỗi nơi có dữ liệu riêng.

## 2. Hướng dẫn chạy

Yêu cầu:

- Flutter 3.50.1 (Dart 3.14.0) hoặc mới hơn.
- Máy ảo hoặc điện thoại Android. Đã thử trên máy ảo Android 17 (API 37). Chưa thử trên iOS. Ứng dụng không hỗ trợ web và desktop.

```powershell
git clone https://github.com/khanghb2006/TicketBooker.git
cd TicketBooker
flutter pub get
flutter devices            # xem mã thiết bị
flutter run -d <mã-thiết-bị>
```

Kiểm tra mã nguồn và chạy test (37 test):

```powershell
flutter analyze
flutter test
```

Ghi chú:

- Database chỉ được tạo ở lần mở đầu tiên. Sau khi sửa file `.sql`, cần gỡ ứng dụng rồi cài lại.
- Trên máy ảo, giữ `Ctrl` và kéo chuột để giả lập hai ngón tay.

## 3. Kiến trúc mã nguồn

```
lib/
├── main.dart                  mở database, chạy ứng dụng
├── data/
│   └── ticket_database.dart   tạo và đọc SQLite
├── models/
│   └── seat.dart              Seat, TicketType, SeatStatus
├── state/                     không phụ thuộc widget
│   ├── map_view.dart          camera: zoom, tâm, đổi tọa độ
│   ├── ticket_selection.dart  vé đang chọn
│   └── ticket_filter.dart     điều kiện lọc
└── ui/
    ├── seat_map_screen.dart   màn hình chính, giữ các đối tượng trạng thái
    ├── seat_map.dart          cử chỉ và CustomPaint
    ├── seat_map_layout.dart   vị trí trên bản đồ, hit-testing
    ├── seat_map_painter.dart  vẽ Canvas
    ├── ticket_sheet.dart      Bottom Sheet
    ├── map_toolbar.dart       menu lọc, nhãn điều kiện
    ├── reset_view_button.dart hiệu ứng Reset View
    ├── zone_dialog.dart       chọn số vé khu đứng
    ├── seat_legend.dart       bảng chú thích
    └── ...                    header, chính sách, màu, theme, định dạng tiền
assets/db/                     schema.sql, constraint.sql, seed.sql
test/                          test cho dữ liệu, trạng thái và giao diện
```

Luồng dữ liệu:

```
SQLite ─► TicketDatabase ─► List<Seat> ─► SeatMapLayout ─┐
                                                         ├─► SeatMapPainter
cử chỉ ─► MapView, TicketSelection, TicketFilter ────────┘   TicketSheet, MapToolbar
```

Lớp dữ liệu và model không import gì từ giao diện. Painter chỉ đọc dữ liệu, không sửa.

## 4. Cách tổ chức dữ liệu

Dữ liệu giả nằm trong SQLite trên máy (`sqflite`).

| Bảng          | Nội dung                                                                               |
| ------------- | -------------------------------------------------------------------------------------- |
| `CITY`        | Ba thành phố                                                                           |
| `TICKET_TYPE` | Ba hạng vé: giá, số hàng, số cột                                                       |
| `SEAT`        | Mỗi dòng một vé: thành phố, hạng, tọa độ `X`, `Y`, trạng thái. Vé đứng không có tọa độ |
| `SEAT_LOCK`   | Lượt giữ chỗ, hết hạn sau 30 phút                                                      |

- `schema.sql` chỉ khai báo bảng.
- `constraint.sql` chứa ràng buộc. SQLite không thêm ràng buộc bằng `ALTER TABLE` được, nên dùng index và trigger: khóa ngoại, kiểm tra giá trị, chỉ khóa được ghế trống, tối đa 5 lượt khóa mỗi khách mỗi thành phố.
- `seed.sql` sinh dữ liệu bằng truy vấn đệ quy, cho kết quả giống nhau ở mọi lần cài. Ghế bị khóa mẫu có thời điểm khóa ở năm 2100 để không tự hết hạn.

Trạng thái "đang chọn" **không** lưu vào database, chỉ nằm trong bộ nhớ của ứng dụng.

Khi đọc lên, mỗi dòng thành một `Seat`. `SeatMapLayout` tách ghế (có vị trí riêng) và vé đứng (chia đôi theo mã vé thành khu A, B), rồi tính sẵn hình chữ nhật của từng chỗ.

## 5. Công thức chuyển đổi tọa độ

Có hai hệ tọa độ:

- **Bản đồ (world):** kích thước cố định 912 × 792 đơn vị. Ghế cạnh 32, bước lưới 40.
- **Màn hình (screen):** pixel logic trong vùng vẽ, kích thước `viewport`.

Camera chỉ gồm `zoom` (1 đến 5) và `center` (điểm bản đồ đang nằm giữa vùng vẽ).

```
scale  = zoom × min(viewport.width / 912, viewport.height / 792)
screen = (world − center) × scale + viewport / 2
world  = (screen − viewport / 2) / scale + center
```

Ở `zoom = 1`, cả sơ đồ nằm vừa trong vùng vẽ.

**Pan và pinch.** Lúc bắt đầu cử chỉ, ghi lại `anchor` là điểm bản đồ nằm dưới tâm các ngón tay. Mỗi lần cập nhật:

```
zoom   = clamp(zoom_lúc_đầu × tỷ_lệ_chụm, 1, 5)
center = anchor − (focal − viewport / 2) / scale
center = giữ trong khung bản đồ
```

Công thức thứ hai giải từ phép đổi tọa độ với điều kiện `anchor` vẫn nằm dưới `focal`, nên zoom diễn ra quanh tâm hai ngón. Kéo một ngón là trường hợp tỷ lệ chụm bằng 1.

**Giới hạn pan.** `center` không ra khỏi bản đồ, nên điểm giữa vùng vẽ luôn nằm trên sơ đồ. Khi chạm giới hạn, sơ đồ dừng lại dù ngón tay còn di chuyển.

Phép đổi nằm trong [map_view.dart](lib/state/map_view.dart) (`toScreen`, `toWorld`). Painter và hit-testing dùng chung. Vì `center` tính bằng đơn vị bản đồ nên góc nhìn vẫn đúng sau khi xoay màn hình.

## 6. Phương pháp hit-testing

1. `GestureDetector.onTapUp` cho vị trí chạm theo tọa độ màn hình.
2. `MapView.toWorld` đổi sang tọa độ bản đồ. Zoom và pan được tính ở bước này.
3. `SeatMapLayout.seatAt` tìm hình chữ nhật ghế chứa điểm đó.
4. Nếu không trúng ghế, `zoneAt` kiểm tra hai khu đứng.

Chi tiết:

- Vùng chạm đúng bằng ô ghế 32 × 32 đã vẽ. `Rect.contains` tính cạnh trái và trên, không tính cạnh phải và dưới.
- Giữa hai ghế có khoảng hở 8 đơn vị, chạm vào đó không chọn gì, nên không chọn nhầm ghế bên cạnh.
- Duyệt tuần tự 200 ghế mỗi lần chạm. Số lượng này nhỏ nên không cần chỉ mục không gian.
- Test `hit test is exact after zoom and pan, up to the seat edges` kiểm tra trường hợp sát mép sau khi zoom và pan.

## 7. Quản lý trạng thái

Dùng `ChangeNotifier` có sẵn của Flutter, không thêm thư viện.

| Trạng thái               | Nơi giữ                     | Nội dung                            |
| ------------------------ | --------------------------- | ----------------------------------- |
| Góc nhìn                 | `MapView`                   | zoom, tâm                           |
| Vé đã chọn               | `TicketSelection`           | tối đa 5 vé, tổng tiền, vé đang xem |
| Bộ lọc                   | `TicketFilter`              | hạng vé, trạng thái                 |
| Thành phố, dữ liệu sơ đồ | `State` của `SeatMapScreen` |                                     |

- Sơ đồ, thanh công cụ và Bottom Sheet dùng **chung một đối tượng** cho mỗi loại trạng thái, nên đồng bộ hai chiều mà không phải chép dữ liệu.
- Vé được lưu theo mã, nên không có dòng trùng.
- **Xoay màn hình:** các đối tượng nằm trong `State` và Android không tạo lại Activity khi xoay, nên vé, bộ lọc, góc nhìn và thành phố được giữ nguyên. Bottom Sheet trở về dạng thu gọn.
- **Đổi thành phố:** xóa vé đang chọn vì mỗi thành phố là một đêm diễn riêng.
- **Bộ lọc:** chọn nhiều giá trị trong một nhóm là "hoặc", giữa hai nhóm là "và". Vé đang chọn vẫn nằm trong giỏ kể cả khi bị làm mờ. Khu đứng chỉ mờ khi không còn vé nào bên trong khớp.
- **Reset View:** chỉ đổi góc nhìn. Nếu người dùng chạm vào sơ đồ giữa chừng thì hiệu ứng dừng.

Giới hạn: trạng thái không được lưu xuống bộ nhớ máy, tắt ứng dụng thì vé đang chọn mất.

## 8. Tối ưu hiệu năng

| Kỹ thuật           | Chi tiết                                                                                                                                               |
| ------------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------ |
| Một Canvas         | Một `CustomPaint`, không tạo widget cho từng ghế                                                                                                       |
| Dùng lại `Paint`   | Khai báo `static final`, không tạo trong `paint()`                                                                                                     |
| Tính sẵn hình học  | `Rect` và `RRect` của ghế, khu đứng, nhãn đếm được tính một lần cho mỗi sơ đồ                                                                          |
| Tính sẵn chữ       | `TextPainter` được dàn chữ một lần, gồm cả nhãn "Chọn 1" đến "Chọn 5"                                                                                  |
| Chỉ vẽ lại khi cần | `CustomPainter(repaint: ...)` nghe ba đối tượng trạng thái, không dựng lại widget. Trạng thái không đổi (ví dụ kéo chạm giới hạn) thì không báo vẽ lại |
| Tách lớp vẽ        | `RepaintBoundary` quanh sơ đồ                                                                                                                          |
| Không truy vấn lại | Kết quả đọc database được giữ trong `State`                                                                                                            |

### Kết quả đo

Không có máy Android thật, và emulator không hỗ trợ chế độ profile hay release. Vì vậy kết quả dưới đây đo ở chế độ debug, chỉ mang tính tham khảo. Debug chậm hơn profile nhiều lần.

| Mục                     | Kết quả                                                                                     |
| ----------------------- | ------------------------------------------------------------------------------------------- |
| Thiết bị                | Emulator Android (API 37), chế độ debug                                                     |
| Thời gian mỗi frame     | Raster: trung bình 10,3 ms, chậm nhất 29,1 ms. UI: trung bình 6,5 ms, chậm nhất 113,4 ms    |
| Khi kéo và zoom         | Phản hồi mượt. Trung bình dưới 16 ms/frame, chỉ có vài frame lẻ vượt ngưỡng                 |
| Khi chọn vé và lọc      | Chỉ vẽ thêm vài frame rồi dừng                                                              |
| Khi không thao tác      | Performance Overlay không ghi nhận frame mới (HN-03)                                        |
| Ảnh Performance Overlay | ![Performance Overlay](docs/perf-overplay.png)                                              |

## 9. Video minh họa 

Link: https://youtu.be/OArLtns_4vg

## 10. Nhật ký sử dụng AI Agent

### 10.1. Công cụ

| Mục       | Nội dung                                                                       |
| --------- | ------------------------------------------------------------------------------ |
| AI Agent  | Claude Code (tiện ích trong VS Code), mô hình Claude Sonnet 5.5                |
| Plugin    | `ponytail` (yêu cầu viết code tối giản), `superpowers` (bộ quy trình làm việc) |
| Thời gian | 25/11/2026 đến 28/11/2026                                                      |

### 10.2. Nhật ký theo ngày

Câu prompt được chép nguyên văn từ lịch sử chat.

| Ngày     | Câu prompt                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                     | Nội dung AI sinh ra                                                                                                                         | Nội dung sinh viên làm                                                                                                                                                                                                         |
| -------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| 25/11    | "Bạn đọc đề này đi tôi có 1 ý tưởng là làm 1 cái kiểu giống đặt vé cho 1 tour diễn ở các trạm (HCM , HN , ĐN) của một band nhạc với 3 hạng vé (vé vip , vé ngồi, vé đứng) kiểu v có được không"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                | Đối chiếu ý tưởng với đề                                                                                                                    | Đưa ra ý tưởng, chọn Flutter và VS Code                                                                                                                                                                                        |
| 25/11    | "vậy giờ dùng flutter cho vscode nhé. Bạn giúp tôi viết 1 thư mục docs trong đó có các tài liệu bao gồm<br>\* idea.md (trong đây nói về cái idea của tôi có những cái gì và tiêu chí gì sao cho phù hợp với đề bài và viết toàn bộ bằng ngôn ngữ tự nhiên)<br>\* technical-requirement.md là các yêu cầu về kĩ thuật mà đề bài yêu cầu không sót thứ gì hết (chọn ngôn ngữ , cách kiểm tra vâng vâng)"<br><br>"bây giờ tải flutter trước ròi sau đó mới tạo project flutter được"<br><br>"bạn làm giúp tôi 2 bước đó lun nhá"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                 | `docs/idea.md`, `docs/technical-requirement.md`; cài Flutter, tạo khung dự án                                                               | Nêu nội dung cần có trong tài liệu, kiểm tra máy ảo                                                                                                                                                                            |
| 26/11    | "tôi đã xong commit đầu tiên rồi giờ thì làm phần database đi. Phần database thì mình sẽ cấu trúc thư mục sao và tôi muốn viết bằng ngôn ngữ sql cho quen thuộc"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                               | Bản database đầu tiên: `assets/db/`, `seat.dart`, `ticket_database.dart`, `database_test.dart`                                              | Chọn viết database bằng SQL, xem lại bản đầu                                                                                                                                                                                   |
| 26/11    | "Tôi nghĩ thiết kế db như thế này<br>+ CITY(id , name , code) với id là mã số tỉnh thành , name là tên tỉnh thành , và code là kí hiệu viết tắt (ví dụ HN là Hà nội)<br>+ TICKET_TYPE(id , name , price , row , col) với id là mã vé , name là tên của hạng vé , price là giá tiền , row và col là vị trí ngồi (chỉ có hạng vip và hạng ngồi mới có tọa độ còn vé đứng thì 2 cái này là null)<br>+ SEAT(id , city_id , type_id , x , y , status) với id là khóa mã vé , city_id và type_id lần lượt là mã thành phố và type_id là loại vé được tham chiếu từ 2 bản CITY và TICKET_TYPE , x , y là vị trí chỗ ngồi (vé đứng thì không có) và status bao gồm 3 trạng thái "Available" , "Booked" , "Locked"<br>Tại đây tôi thấy thêm 1 số logic như là vì vé đứng không có chỗ ngồi nên ta chỉ giới hạn vé đứng cho 100 người mua thôi.<br>Trạng thái Locket của seat chỉ giữ khoảng 30p cho mỗi khách và một khách không thể Locked quá 2 lần (để tránh người xâm nhập và giữ mãi mãi)<br>Bạn sửa schema và seed lại giúp tôi xong rồi tôi review lại. Comment thì nên bằng tiếng anh ngắn gọn dễ hiểu"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                         | Viết lại `schema.sql` và `seed.sql` theo thiết kế; đề xuất thêm bảng `SEAT_LOCK` để thực hiện luật khóa ghế; sửa code Dart và test cho khớp | **Thiết kế database:** ba bảng `CITY`, `TICKET_TYPE`, `SEAT` với thuộc tính, ý nghĩa và tham chiếu. **Đặt luật nghiệp vụ:** 100 vé đứng, khóa ghế 30 phút, giới hạn số lần khóa                                                |
| 26/11    | "Bạn chỉnh lại giúp tôi Tên bảng viết in hoa, Tên thuộc tính thì viết in hoa chữ cái đầu. Các cái về tiền thì nên dùng decimal còn kí tự thì dùng NVARCHAR đi mấy cái code thì NCHAR"<br><br>"tôi nghĩ schema thì nên để schema thôi còn mấy cái check check hay unique hoặc default gì á thì nên để qua file mới là default.sql. Mấy cái references thì nên viết thành 1 file mới là file constraint.sql"<br><br>"tách thành hướng A đi"<br><br>"ý tôi là cái schema chỉ nên khai báo cái bảng thôi còn cái constraint.sql thì kiểu alter table ròi add constraint hay chekc gì đó chứ"<br><br>"cái schema chỉ có bảng khai báo các attribute thôi đừng có cái khác"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                          | Đổi tên và kiểu dữ liệu; tách `constraint.sql` thành index và trigger                                                                       | Quy định cách đặt tên, kiểu dữ liệu, tách bảng và ràng buộc; chạy thử database; review và commit                                                                                                                                         |
| 26/11    | "giờ mình vẽ context trên canvas đi đảm bảo khoảng 200 cái và bạn đừng viết code giùm tôi hãy trở thành người thầy dạy tôi code"<br><br>"đúng ròi á nhưng mà cái phần ghế ngòi thì nên để 2 bên side cua sân khấu ròi đứng thì sau vip"<br><br>"Đúng ròi trước mắt bạn sửa database đi ròi xong sau đó viết code vẽ canvas cho tôi (từng file gửi lên màn hình và giải thích cho tôi code đó)"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  | Bài giảng và code trong khung chat: `seat_map_layout.dart`, `seat_map_painter.dart`, `seat_map_screen.dart`; sửa dữ liệu mẫu                | **Thiết kế sơ đồ:** số vé từng hạng, ghế ngồi ở hai bên sân khấu, khu đứng sau VIP. Đưa code vào dự án, chạy test, sửa lỗi theo hướng dẫn   và commit                                                                                   |
| 26/11    | "tôi muốn kiểu có 1 thanh chọn ở dưới á có 3 tag với mỗi tag là 1 thành phố ròi khi chọn 1 tag nào đó thì nó sẽ nhảy ra 1 cái map kiểu kiểu v thì trong cái map có cỡ 250 số lượng. Bạn sửa thành vé vip có 50 ghế còn vé ngồi 100 ghế và 100 vé đúng kiểu vậy"<br><br>"tôi thấy oke ròi nhma cái ngồi thì đổi thành sitting kiểu tiếng anh á. còn cái đứng thì bạn để hình chũ nhật bình thường thôi ở trong thì ghi chữ A (bên A bên B). Ở phần vé đứng thì ghi 2 dòng (1 dòng cho bên A 1 dòng cho bên B) ghi dạng 25/50 kiểu số ghế available á. Sẵn thêm cái kiểu chú thích cho ngta zô bt nào còn nào không"<br><br>"tôi muốn cái số chỗ available nó nằm ở dưới chữ A á nhìn nó sẽ đẹp hơn.<br>Bạn thêm cái logo của ban nhạc ở trên và design tiêu đề của buổi diễn là "CỬA TIỆM ĐỒNG HỒ" rồi dưới cái tiêu đề bạn ghi là "2025 TOUR". Tôi sẽ gửi bạn ảnh của logo"<br><br>"sửa cho tôi full nền đen đi cho nó hợp hơn.<br>Ở phần dưới cái logo và tiêu đề thì ghi địa điểm và ngày (ví dụ như là Hồ Chí Minh (17 : 00 28/11) kiểu vậy<br>Rồi dời cái map lên phía trên một chút rồi ở dưới thì ghi thêm phần chính sách.<br>Chính sách bao gồm<br>+ Mỗi tài khoản được mua tối đa năm (5) Vé. Một (1) Mã Vé có giá trị sử dụng cho một (1) người và một (1) lần duy nhất.<br>+Quy định về độ tuổi: Sự kiện dành cho Người Tham Dự từ đủ 14 tuổi trở lên.<br>+ Vé đã mua KHÔNG đổi, trả, nâng cấp, hủy hay hoàn tiền trong bất kì trường hợp nào. Vé bị mất KHÔNG được xuất lại.<br>+ Người Tham Dự có trách nhiệm cần kiểm tra ngày giờ, địa điểm và giá vé trùng khớp với thông tin đơn hàng, nếu có bất cứ thay đổi nào trước khi sự kiện diễn ra." | Code trong khung chat: thanh chọn thành phố, chú thích, `tour_header.dart`, theme tối, `ticket_policy.dart`                                 | **Thiết kế giao diện:** thanh ba thành phố ở dưới, khu đứng A và B ghi số vé dạng 25/50, chú thích, logo, tiêu đề "CỬA TIỆM ĐỒNG HỒ", nền đen, địa điểm và ngày diễn. **Soạn nội dung chính sách.** Đưa code vào dự án, review chạy thử rồi commit |
| 26/11    | "UI xong rồi . Bạn check lại lần cúi coi UI đã thỏa mãn yêu cầu đề bài chưa. Nếu oke ròi thì mình qua cái phần thu phóng"<br><br>"bạn sửa code giúp tôi luôn đi"<br><br>"5 vé đi ròi chỉnh lại idea là khu đứng không có ô nhé"<br><br>"tôi thiếu đối tưỡng hả tôi muốn làm 200 đối tượng để không vị bắt bẻ"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  | Rà soát theo đề; sửa ghế khóa tự mở và bố cục ngang; giới hạn 5 vé; tăng lên 200 ghế; sửa test và `idea.md`                                 | **Đổi luật** giới hạn thành 5 vé, khu đứng không chia ô, yêu cầu đủ 200 đối tượng; commit                                                                                                                                      |                           
| 27/11    | "oke làm bộ lọc và Reset View đi"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                              | `ticket_filter.dart`, `map_toolbar.dart`, `reset_view_button.dart`, test                                                                    | Review code , test bằng máy ảo và commit                                                                                                                                                                                             |
| 27–28/11 | "Cái phần tối ưu hiệu nặng thì mình làm sao. Tôi thấy thì không nên là vẽ lại các object khi mà nó không thay đổi hoặc zoom thì nó cũng sẽ tối ưu hiệu nặng"                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                  | Tính sẵn hình vẽ, `RepaintBoundary`, bỏ vẽ lại thừa, thêm test                                                                              | Review code cũng như chạy máy chủ và đo thử hiệu năng rồi commit                                                                                                                                                                                           |
|          |                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                |                                                                                                                                             |                                                                                                                                                                                                                                |

Ngoài ra AI được hỏi về cách cài công cụ, chạy máy ảo, hot reload, lệnh database, cách commit và giải thích khái niệm.

### 10.3. Lỗi và hạn chế đã gặp

| Lỗi hoặc hạn chế                                                                                          | Phát hiện bằng cách      | Cách xử lý                                  |
| --------------------------------------------------------------------------------------------------------- | ------------------------ | ------------------------------------------- |
| Dữ liệu ban đầu có 160 ghế và 100 vé đứng, số lượng trên sơ đồ phải đổi nhiều lần                         | Đối chiếu với đề         | Chốt 200 ghế và 2 khu đứng                  |
| `widget_test.dart` mẫu của Flutter làm `flutter test` thất bại                                            | Chạy test                | Xóa file không còn dùng                     |
| Lỗi biên dịch khi đưa code vào: hằng số thiếu `static`, thiếu khai báo, dùng `const` với giá trị lúc chạy | `flutter analyze`        | Sửa theo giải thích của AI                  |
| Ghế bị khóa mẫu tự mở sau 30 phút, sơ đồ mất một trạng thái                                               | AI rà soát trên máy ảo   | Đặt thời điểm khóa ở năm 2100               |
| Sơ đồ rất nhỏ khi xoay ngang                                                                              | Chạy trên máy ảo         | Ẩn header, chia lại bố cục                  |
| `seat_map.dart` chưa được commit nên bản đã push không biên dịch được                                     | AI kiểm tra `git status` | Commit bổ sung (`f3b93bc`)                  |
| Thanh lọc làm sơ đồ ngang bị nhỏ, chú thích tràn ba dòng                                                  | Chạy trên máy ảo         | Chuyển thanh lọc sang cột phải, rút gọn chữ |
| Test mới thất bại vì tìm thấy nhiều `CustomPaint`                                                         | Chạy test                | Giới hạn phạm vi tìm trong `SeatMap`        |
| `dart format` cả thư mục làm đổi file không liên quan                                                     | Xem `git status`         | Hoàn tác, chỉ format file đã sửa            |
| Máy ảo đặt tâm zoom ở giữa màn hình, khó thử zoom ở góc                                                   | Sinh viên thử bằng chuột | Do máy ảo, không phải lỗi code              |

Hạn chế còn lại:

- Chưa thử trên điện thoại thật và trên iOS.
- Chưa có số liệu hiệu năng trước và sau khi tối ưu. Mức cải thiện chưa được chứng minh bằng số đo.
- Test tự động không thay thế được việc thử cử chỉ hai ngón bằng tay.

### 10.4. Cách kiểm tra và điều chỉnh

Kiểm tra:

- Chạy `flutter analyze` và `flutter test` sau mỗi phần.
- Chạy trên máy ảo Android, thử cả dọc và ngang.
- Đối chiếu từng chức năng với đề và [technical-requirement.md](docs/technical-requirement.md).
- Commit theo từng phần chức năng để xem lại được thay đổi.

Điều chỉnh do sinh viên yêu cầu:

- Thay thiết kế database ban đầu của AI bằng thiết kế của sinh viên (bảng, thuộc tính, luật khóa ghế).
- Quy ước đặt tên bảng và cột, kiểu dữ liệu; tách bảng và ràng buộc thành hai file.
- Bố cục: ghế ngồi ở hai bên sân khấu, khu đứng sau VIP, khu đứng là hai khối A và B không chia ô, số vé còn lại nằm dưới chữ.
- Thanh chọn thành phố ở dưới, logo, tiêu đề, nền tối, phần chính sách.
- Giới hạn 5 vé, nâng lên 200 ghế.
- Thông điệp commit dạng `feat`, `fix`, `docs`; commit theo từng file.
- Yêu cầu code rõ ràng, tách lớp, chú thích tiếng Anh ngắn.
