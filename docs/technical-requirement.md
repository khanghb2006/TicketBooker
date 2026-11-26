# Yêu cầu kỹ thuật theo đề thi giữa kỳ

Nguồn: `De_thi_giua_ky_CNTN2024.pdf`, học phần Phát triển phần mềm cho thiết bị di động.
Đề tài chọn: **số 1, sơ đồ chỗ ngồi Concert/Sân vận động** (Standing, VIP, Standard).

Mỗi yêu cầu có một mã (ví dụ `CV-01`) để đánh dấu khi kiểm tra. Cột "Cách kiểm tra" nói rõ làm thế nào để biết đã đạt.

## 0. Thông tin chung

| Mục | Nội dung |
|---|---|
| Hình thức | Bài làm cá nhân |
| Thời gian | 1 tuần |
| Dữ liệu | Dữ liệu giả (mock data). Không bắt buộc API hay cơ sở dữ liệu |
| Sản phẩm | Ứng dụng di động có màn hình chính là sơ đồ vẽ trên Canvas |

## 1. Lựa chọn công nghệ

| Mục | Quyết định | Lý do |
|---|---|---|
| Ngôn ngữ | Dart | Ngôn ngữ của Flutter |
| Framework | Flutter | Đề cho phép "CustomPainter trên Flutter" |
| Công cụ viết code | VS Code với extension Flutter | Nhẹ, hot reload tốt |
| Vẽ | `CustomPaint` và `CustomPainter` | Đúng yêu cầu vẽ trên một Canvas |
| Cử chỉ | `GestureDetector` với các sự kiện scale (pan và pinch) và tap | Tự xử lý ma trận, không dùng `InteractiveViewer` |
| Quản lý trạng thái | `ChangeNotifier` kèm `ListenableBuilder` có sẵn trong Flutter | Không cần thêm thư viện |
| Cơ sở dữ liệu | SQLite trên máy qua `sqflite`, cấu trúc và dữ liệu giả viết bằng SQL trong `assets/db/` | Đề không bắt buộc, chọn vì quen SQL. Trạng thái "đang chọn" không lưu vào database |
| Thư viện ngoài | `sqflite`, và `sqflite_common_ffi` chỉ để test | Ngoài ra không thêm gì |
| Thiết bị chạy | Emulator Android hoặc máy thật | Cần để quay video và thử xoay màn hình |

Đề cho phép dùng "công nghệ tương đương được giảng viên chấp thuận". Flutter đã nằm sẵn trong danh sách ghi rõ, nên không cần xin phép thêm.

## 2. Yêu cầu chức năng

### 2.1. Bản đồ tương tác

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| CV-01 | Hiển thị từ 50 đến 250 đối tượng trên một Canvas. Phần thang điểm ghi 150 đến 250, nên làm khoảng 200 để thỏa cả hai | Đếm số chỗ trong dữ liệu giả lập, in ra màn hình hoặc kiểm bằng một bài test |
| CV-02 | Các đối tượng bố trí theo khu vực, có lưới hoặc khoảng phân cách, có nhãn phân khu rõ ràng | Nhìn vào ứng dụng ở mức thu phóng mặc định: thấy ngay các khu và nhãn |
| CV-03 | Người dùng nhận biết được cấu trúc tổng thể ở mức thu phóng mặc định | Mở ứng dụng, chưa chạm gì, vẫn thấy toàn bộ sơ đồ |
| CV-04 | Mỗi đối tượng có ít nhất 3 trạng thái trực quan. Dự kiến dùng 4: trống, đang chọn, đã đặt, bị khóa | Chụp màn hình từng trạng thái, so sánh bằng mắt |
| CV-05 | Các trạng thái phân biệt rõ bằng màu sắc, hình dạng, đường viền, biểu tượng hoặc độ trong suốt | Nhìn được khi đặt cạnh nhau, không nhầm lẫn |
| CV-06 | **Pan**: kéo một ngón tay để di chuyển sơ đồ theo mọi hướng | Kéo thử bốn hướng |
| CV-07 | Pan có giới hạn, sơ đồ không bị kéo hoàn toàn ra khỏi màn hình | Kéo mạnh về mọi phía, vẫn còn thấy một phần sơ đồ |
| CV-08 | **Pinch-to-Zoom**: dùng hai ngón tay để đổi tỷ lệ | Thử trên emulator giữ Ctrl rồi kéo, hoặc trên máy thật |
| CV-09 | Phóng to hoặc thu nhỏ diễn ra quanh trung tâm hai ngón tay | Đặt hai ngón lên một chỗ cụ thể, phóng to, chỗ đó vẫn nằm dưới ngón tay |
| CV-10 | Chuyển động zoom liên tục, mượt | Quan sát khi zoom, không giật nhảy |
| CV-11 | Có giới hạn tỷ lệ nhỏ nhất và lớn nhất | Zoom hết cỡ cả hai chiều, dừng ở mốc quy định |
| CV-12 | **Tap và hit-testing**: chạm chính xác vào từng đối tượng để chọn, bỏ chọn hoặc xem thông tin | Chạm vào nhiều chỗ khác nhau, đúng chỗ được chọn |
| CV-13 | Kết quả hit-testing đúng sau khi sơ đồ đã Pan hoặc Zoom | Pan, zoom, rồi chạm. Chạm đúng chỗ nào thì chọn đúng chỗ đó |
| CV-14 | Hit-testing đúng khi chạm gần biên của đối tượng | Chạm sát mép hai chỗ cạnh nhau, không chọn nhầm chỗ |
| CV-15 | Đối tượng đang chọn có biểu hiện trực quan rõ ràng | Nhìn khác hẳn các chỗ còn lại |
| CV-16 | Khi bỏ chọn, đối tượng trở về đúng trạng thái trước đó | Chọn rồi bỏ chọn, so với trạng thái ban đầu |
| CV-17 | Chọn hoặc bỏ chọn không làm đổi trạng thái của đối tượng khác ngoài ý muốn | Kiểm tra các chỗ lân cận sau mỗi thao tác |

### 2.2. Công cụ hỗ trợ

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| CC-01 | **Bảng chú thích (Legend)** giải thích đầy đủ màu sắc, ký hiệu và trạng thái đang dùng | Mọi màu và trạng thái trên sơ đồ đều có trong chú thích |
| CC-02 | Bảng chú thích dễ mở ra nhưng không che khuất đáng kể vùng bản đồ | Mở chú thích khi đang xem, vẫn thao tác được trên sơ đồ |
| CC-03 | **Bộ lọc hoặc tìm kiếm** theo ít nhất một tiêu chí: khu vực, loại đối tượng hoặc trạng thái. Dự kiến lọc theo hạng vé và theo trạng thái | Áp dụng từng bộ lọc, kiểm tra kết quả |
| CC-04 | Đối tượng không phù hợp bị làm mờ hoặc ẩn đi | Nhìn thấy khác biệt rõ giữa chỗ khớp và chỗ không khớp |
| CC-05 | Lựa chọn hiện có được xử lý nhất quán khi áp dụng bộ lọc. Cách chọn của bài này: vé đang chọn vẫn giữ nguyên và vẫn nằm trong giỏ, kể cả khi bị làm mờ | Chọn vé, bật lọc, xem giỏ vé và sơ đồ vẫn khớp nhau |
| CC-06 | Người dùng nhìn thấy điều kiện lọc đang áp dụng | Có nhãn hoặc chip hiển thị điều kiện |
| CC-07 | Người dùng xóa được điều kiện lọc để trở về hiển thị đầy đủ | Bấm xóa lọc, mọi chỗ sáng lại |
| CC-08 | Nếu không có kết quả phù hợp thì hiện thông báo rõ ràng | Chọn tổ hợp lọc không có kết quả, thấy thông báo |
| CC-09 | **Reset View** đưa sơ đồ về vị trí và tỷ lệ mặc định bằng hiệu ứng chuyển động mượt | Pan, zoom, bấm Reset View, thấy sơ đồ trượt về |
| CC-10 | Reset View chỉ đặt lại góc nhìn. Không tự xóa bộ lọc hay danh sách đang chọn, trừ khi ứng dụng thông báo rõ cho người dùng. Cách làm của bài này: không xóa gì cả | Chọn vé, bật lọc, bấm Reset View, vé và lọc vẫn còn |

### 2.3. Expandable Bottom Sheet

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| BS-01 | **Trạng thái thu gọn** hiển thị thông tin tóm tắt: tên hoặc mã đối tượng, trạng thái, số lượng mục đã chọn hoặc tổng giá trị giả lập | Chọn vài chỗ, thấy số lượng và tổng tiền ở dạng thu gọn |
| BS-02 | **Trạng thái mở rộng** hiển thị chi tiết hoặc danh sách các đối tượng đã chọn | Kéo lên, thấy từng vé |
| BS-03 | Nội dung bên trong cuộn được khi vượt quá vùng hiển thị | Chọn nhiều vé đến khi danh sách dài hơn khung, cuộn thử |
| BS-04 | Bottom Sheet không che phủ hoàn toàn khu vực tương tác chính | Khi mở rộng, vẫn còn thấy một phần sơ đồ |
| BS-05 | Chạm một mục trong Bottom Sheet thì định vị hoặc làm nổi bật đối tượng tương ứng trên Canvas | Chạm một vé, sơ đồ chuyển tới và làm nổi chỗ đó |
| BS-06 | Với danh sách lựa chọn, cho phép xóa từng mục | Xóa một vé, danh sách ngắn đi |
| BS-07 | **Đồng bộ hai chiều**: chọn hoặc bỏ chọn trên Canvas cập nhật Bottom Sheet ngay lập tức | Chạm trên sơ đồ, giỏ cập nhật tức thì |
| BS-08 | Xóa, chọn hoặc đổi mục trong Bottom Sheet cập nhật đúng trạng thái trên Canvas | Xóa vé trong giỏ, chỗ đó trên sơ đồ trở về trống |
| BS-09 | Bottom Sheet phản ánh đúng kết quả sau khi lọc, Reset View hoặc xoay màn hình | Thực hiện từng thao tác rồi đối chiếu giỏ vé với sơ đồ |
| BS-10 | Không xuất hiện mục trùng lặp hoặc thông tin không còn phù hợp với trạng thái hiện tại | Chọn, bỏ chọn, đổi thành phố nhiều lần, giỏ không có dòng thừa |

## 3. Yêu cầu kỹ thuật bắt buộc

### 3.1. Vẽ bằng Canvas

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| KT-01 | Toàn bộ sơ đồ vẽ trên một bề mặt Canvas duy nhất | Trong Flutter là một `CustomPaint` với một `CustomPainter` |
| KT-02 | Không tạo 50 đến 250 Button, View, Widget hoặc thành phần giao diện riêng lẻ để thay thế các đối tượng | Đọc code: không có vòng lặp tạo widget cho từng chỗ. Có thể mở Flutter Inspector, chỉ thấy một `CustomPaint` |
| KT-03 | Dữ liệu đối tượng quản lý độc lập với lớp vẽ | Lớp dữ liệu không import gì từ phần vẽ. Painter chỉ đọc dữ liệu |
| KT-04 | Dùng Custom View, `CustomPainter` hoặc công nghệ tương đương | Dùng `CustomPainter` |

### 3.2. Chuyển đổi tọa độ

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| TD-01 | Xử lý chính xác phép chuyển đổi giữa tọa độ màn hình (Screen Coordinates) và tọa độ bản đồ (World/Canvas Coordinates) | Viết một bài test: chuyển điểm từ màn hình sang bản đồ rồi ngược lại phải ra điểm ban đầu |
| TD-02 | Phép chuyển đổi có xét tỷ lệ thu phóng và độ dịch chuyển | Test với nhiều giá trị scale và offset khác nhau |
| TD-03 | Phép chuyển đổi dùng chung cho cả vẽ và hit-testing, để hit-testing đúng | Một hàm duy nhất, hai nơi cùng gọi |

### 3.3. Quản lý trạng thái

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| TT-01 | Tách biệt dữ liệu, trạng thái và lớp vẽ giao diện | Ba nhóm file riêng: dữ liệu, trạng thái, giao diện và vẽ |
| TT-02 | Canvas, bộ lọc và Bottom Sheet dùng nguồn dữ liệu thống nhất hoặc được đồng bộ chính xác | Cả ba cùng đọc từ một đối tượng trạng thái |
| TT-03 | Không làm mất danh sách đối tượng đang chọn khi xoay màn hình | Chọn vài vé, xoay ngang rồi dọc, vé vẫn còn |
| TT-04 | Giao diện hoạt động ổn định ở cả chế độ dọc và ngang | Chạy cả hai chiều, không tràn, không lỗi, không mất chức năng |

### 3.4. Hiệu năng

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| HN-01 | Không khởi tạo lặp lại các đối tượng đồ họa nặng trong `onDraw()` hoặc `paint()` | Trong `paint()` không có `Paint()`, `Path()` mới được tạo mỗi lần vẽ |
| HN-02 | Tái sử dụng Paint, Path, Rect và dữ liệu hình học khi có thể | Tính trước hình chữ nhật của từng chỗ, giữ Paint dưới dạng trường của painter |
| HN-03 | Chỉ vẽ lại khi dữ liệu hoặc trạng thái hiển thị thay đổi | Cấu hình `repaint` và `shouldRepaint` đúng. Bật Performance Overlay xem có vẽ lại thừa không |
| HN-04 | Pan, Zoom và thao tác chọn phản hồi mượt, không giật hình rõ rệt | Bật Performance Overlay khi pan và zoom, ở chế độ profile hoặc release |

## 4. Quy định sử dụng AI

| Mã | Yêu cầu |
|---|---|
| AI-01 | Được phép dùng AI Agent để hỗ trợ: phân tích yêu cầu, đề xuất kiến trúc, sinh hoặc chỉnh sửa mã nguồn, hỗ trợ debug, viết kiểm thử và giải thích lỗi |
| AI-02 | Chịu trách nhiệm về toàn bộ mã nguồn đã nộp và hiểu rõ phần mã đã dùng |
| AI-03 | Kiểm tra và điều chỉnh kết quả do AI đề xuất |
| AI-04 | Ghi lại quá trình dùng AI Agent trong `README.md` |
| AI-05 | Tuân thủ quy định học thuật của học phần và nhà trường |

## 5. Yêu cầu nộp bài

### 5.1. GitHub Repository và mã nguồn

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| NB-01 | Dự án biên dịch và chạy được | Chạy `flutter run` trên máy sạch hoặc clone mới |
| NB-02 | Cấu trúc thư mục, tên lớp và tên biến rõ ràng | Đọc lướt cây thư mục |
| NB-03 | Không nộp các tệp sinh tự động hoặc dữ liệu không cần thiết | `.gitignore` loại `build/`, `.dart_tool/` và các tệp tương tự |

### 5.2. Lịch sử Git

| Mã | Yêu cầu | Cách kiểm tra |
|---|---|---|
| GT-01 | Có tối thiểu 5 đến 7 commit có ý nghĩa, phân bố trong thời gian thực hiện | Chạy `git log --oneline --date=short` |
| GT-02 | Thông điệp commit thể hiện rõ nội dung thay đổi | Đọc thông điệp từng commit |
| GT-03 | Không chấp nhận toàn bộ bài làm đưa lên trong một hoặc hai commit vào cuối thời hạn | Commit rải qua nhiều ngày |

### 5.3. Video minh họa

Độ dài từ 1 đến 5 phút. Video phải thể hiện đủ các mục sau:

| Mã | Nội dung phải có trong video |
|---|---|
| VD-01 | Pan |
| VD-02 | Pinch-to-Zoom |
| VD-03 | Chọn và bỏ chọn đối tượng |
| VD-04 | Bộ lọc hoặc tìm kiếm |
| VD-05 | Bottom Sheet |
| VD-06 | Đồng bộ trạng thái giữa Canvas và Bottom Sheet |
| VD-07 | Reset View |
| VD-08 | Giữ trạng thái khi xoay màn hình |

### 5.4. README.md

README.md phải trình bày đủ các mục sau:

| Mã | Mục trong README |
|---|---|
| RD-01 | Mô tả đề tài |
| RD-02 | Hướng dẫn chạy |
| RD-03 | Kiến trúc mã nguồn |
| RD-04 | Cách tổ chức dữ liệu |
| RD-05 | Công thức chuyển đổi tọa độ |
| RD-06 | Phương pháp hit-testing |
| RD-07 | Quản lý trạng thái |
| RD-08 | Tối ưu hiệu năng |
| RD-09 | Đường dẫn video |
| RD-10 | Nhật ký sử dụng AI Agent |

### 5.5. Nhật ký sử dụng AI

Phải ghi rõ bốn điều sau:

| Mã | Nội dung |
|---|---|
| NK-01 | AI Agent nào đã được dùng |
| NK-02 | Nhiệm vụ đã giao cho Agent |
| NK-03 | Phần mã được sinh hoặc chỉnh sửa, lỗi hoặc hạn chế của kết quả |
| NK-04 | Cách sinh viên kiểm tra và điều chỉnh |

## 6. Thang điểm (tổng 10,0)

| STT | Hạng mục | Trọng số | Tiêu chí |
|---|---|---|---|
| 1 | Canvas, bố cục và hiệu năng | 25% | Vẽ 150 đến 250 đối tượng trên một Canvas. Bố cục hợp lý, có phân khu, lưới đi và nhãn. Trạng thái trực quan rõ ràng. Tối ưu tài nguyên đồ họa. Thao tác mượt |
| 2 | Tương tác và xử lý tọa độ | 25% | Pan có giới hạn biên. Pinch-to-Zoom đúng tâm điểm và có giới hạn. Chuyển đổi tọa độ chính xác. Hit-testing chính xác sau Pan và Zoom |
| 3 | Chức năng và trải nghiệm người dùng | 20% | Có bảng chú thích. Bộ lọc hoặc tìm kiếm. Reset View. Bottom Sheet thu gọn và mở rộng. Đồng bộ hai chiều với Canvas |
| 4 | Kiến trúc và quản lý trạng thái | 15% | Tách biệt dữ liệu, trạng thái và lớp vẽ. Tổ chức mã nguồn rõ ràng. Giữ trạng thái khi xoay màn hình. Giao diện hoạt động ở chế độ dọc và ngang |
| 5 | Chất lượng mã nguồn và độ ổn định | 10% | Mã nguồn rõ ràng, hạn chế lặp. Xử lý trường hợp biên. Không có lỗi nghiêm trọng trong các luồng chính |
| 6 | Hồ sơ và quy trình nộp bài | 5% | Lịch sử Git hợp lý. Video thể hiện đầy đủ chức năng. README.md và Nhật ký sử dụng AI Agent đầy đủ |

## 7. Quy định chấm điểm (các điều có thể bị trừ nặng)

| Mã | Quy định | Hệ quả |
|---|---|---|
| CD-01 | Chức năng không chạy hoặc không thể kiểm tra | Không được tính điểm |
| CD-02 | Không dùng Canvas đúng yêu cầu | Điểm mục Canvas, bố cục và hiệu năng tối đa là 5 trên 25 |
| CD-03 | Hit-testing chỉ đúng ở trạng thái mặc định nhưng sai sau Pan hoặc Zoom | Phần hit-testing không được tính điểm |
| CD-04 | Ứng dụng không thể biên dịch hoặc khởi chạy | Giảng viên chỉ chấm các phần có thể xác minh. Tổng điểm tối đa là 5,0 trên 10,0 |
| CD-05 | Chức năng bổ sung | Không thay thế các yêu cầu bắt buộc |
| CD-06 | Sao chép mã nguồn hoặc vi phạm học thuật | Xử lý theo quy định của học phần và nhà trường |

Hệ quả cho dự án: việc chọn thành phố là chức năng bổ sung, nên chỉ làm sau khi mọi yêu cầu bắt buộc đã chạy ổn.

## 8. Danh mục kiểm tra trước khi nộp

Lấy từ mục 8 của đề, kèm mã yêu cầu tương ứng. Đánh dấu `[x]` khi xong.

- [ ] Có từ 50 đến 250 đối tượng trên một Canvas (CV-01, KT-01)
- [ ] Có ít nhất 03 trạng thái trực quan (CV-04)
- [ ] Pan và Pinch-to-Zoom hoạt động đúng (CV-06 đến CV-11)
- [ ] Hit-testing chính xác sau Pan và Zoom (CV-13)
- [ ] Có bảng chú thích và bộ lọc hoặc tìm kiếm (CC-01, CC-03)
- [ ] Có chức năng Reset View (CC-09)
- [ ] Bottom Sheet đồng bộ hai chiều với Canvas (BS-07, BS-08)
- [ ] Giữ trạng thái khi xoay màn hình (TT-03)
- [ ] Giao diện hoạt động ở chế độ dọc và ngang (TT-04)
- [ ] Ứng dụng ổn định trong các luồng chính (NB-01)
- [ ] Repository có ít nhất 05 đến 07 commit có ý nghĩa (GT-01)
- [ ] Có video minh họa dài 01 đến 05 phút (mục 5.3)
- [ ] README.md và Nhật ký sử dụng AI Agent đầy đủ (mục 5.4, 5.5)
- [ ] Repository và video có thể truy cập được từ bên ngoài

## 9. Chỗ trong đề không thống nhất, và chỗ đề không nêu số đo

| Chỗ | Điều đề ghi | Cách xử lý |
|---|---|---|
| Số lượng đối tượng | Mục 2.1 và mục 8 ghi 50 đến 250. Thang điểm mục 6 ghi 150 đến 250 | Làm khoảng 200 đối tượng, thỏa cả hai |
| Hiệu năng | Mục 3.4 chỉ nêu nguyên tắc ("mượt", "không giật rõ rệt"), không có số đo cụ thể | Dùng Performance Overlay để chứng minh, ghi kết quả vào README |

## 10. Một bài kiểm tra tối thiểu nên có

Đề không bắt buộc viết unit test, nhưng phép chuyển đổi tọa độ là chỗ dễ sai nhất và mất nhiều điểm nhất. Nên có một tệp test nhỏ trong `test/` kiểm tra:

1. Đổi một điểm màn hình sang bản đồ rồi đổi ngược lại, ra điểm ban đầu.
2. Sau khi zoom quanh một điểm, điểm bản đồ nằm dưới điểm đó vẫn không đổi.
3. Chạm vào tâm của một chỗ thì hit-testing trả về đúng chỗ đó, kể cả khi scale khác 1 và offset khác 0.

Chạy bằng:

```powershell
flutter test
```
