# Ý tưởng: Ứng dụng đặt vé tour diễn của một ban nhạc

Tài liệu này mô tả ý tưởng bằng lời, không có code. Các yêu cầu kỹ thuật chi tiết nằm ở `technical-requirement.md`.

## 1. Ý tưởng là gì

Một ứng dụng di động dùng để chọn chỗ và đặt vé cho tour diễn của một ban nhạc. Tour đi qua ba thành phố là Hồ Chí Minh, Hà Nội và Đà Nẵng. Màn hình chính của ứng dụng là sơ đồ chỗ ngồi của địa điểm biểu diễn, được vẽ trên một mặt Canvas duy nhất. Người dùng nhìn sơ đồ, di chuyển, phóng to thu nhỏ, rồi chạm vào từng chỗ để chọn vé.

Ý tưởng này thuộc đề số 1 trong đề thi giữa kỳ: sơ đồ chỗ ngồi Concert, chia theo các khu vực Standing, VIP, Standard, hiển thị trạng thái trống, đã đặt, đang chọn và bị khóa.

## 2. Ba hạng vé

| Hạng vé | Tên trong đề | Cách thể hiện trên sơ đồ |
|---|---|---|
| Vé VIP | VIP | Các hàng ghế gần sân khấu nhất, giá cao nhất. |
| Vé ngồi | Standard | Các hàng ghế ở khu giữa và phía sau, giá trung bình. |
| Vé đứng | Standing | Hai khu đứng A và B, mỗi khu là một khối liền, giá thấp nhất. |

Khu vé đứng không có ghế nên không chia ô. Mỗi khu A, B là một đối tượng có thể chạm chọn, hiện số vé còn lại trên tổng số vé, và chuyển sang màu xám khi hết vé.

Mỗi tài khoản được mua tối đa năm vé cho mỗi thành phố.

## 3. Ba thành phố

Người dùng chọn một trong ba thành phố ở phía trên màn hình. Mỗi thành phố là một đêm diễn riêng, có sơ đồ riêng về chỗ nào đã bán và chỗ nào bị khóa.

Để giữ bài đơn giản, cả ba thành phố dùng chung một kiểu bố cục sân khấu. Điểm khác nhau là dữ liệu giả lập: vị trí các chỗ đã đặt và bị khóa, và có thể là giá vé. Khi đổi thành phố, danh sách vé đang chọn được xóa sạch để tránh lẫn vé của hai đêm diễn khác nhau. Việc chọn thành phố là phần thêm, không thay thế bất kỳ yêu cầu bắt buộc nào của đề.

## 4. Các trạng thái của một chỗ

Mỗi chỗ có đủ bốn trạng thái, phân biệt rõ bằng màu sắc, viền hoặc độ trong suốt:

- **Trống**: còn bán, có thể chọn.
- **Đang chọn**: người dùng vừa chọn, đang nằm trong giỏ vé.
- **Đã đặt**: đã có người mua, không chọn được.
- **Bị khóa**: không mở bán, ví dụ ghế bị che tầm nhìn hoặc dành cho ban tổ chức.

Màu sắc cũng cần phân biệt được ba hạng vé, nên khi nhìn vào sơ đồ người dùng biết ngay đâu là khu VIP, khu ngồi, khu đứng.

## 5. Người dùng làm được gì

1. **Xem toàn cảnh sơ đồ**: mở ứng dụng là thấy cả địa điểm, có sân khấu, các khu vực, lối đi và nhãn tên từng khu.
2. **Di chuyển sơ đồ** bằng cách kéo một ngón tay. Sơ đồ không bị kéo ra khỏi màn hình hoàn toàn.
3. **Phóng to, thu nhỏ** bằng hai ngón tay. Việc phóng to diễn ra quanh điểm giữa hai ngón tay và có mức nhỏ nhất, lớn nhất.
4. **Chạm để chọn chỗ**. Chạm lần nữa vào chỗ đang chọn thì bỏ chọn, chỗ đó trở về đúng trạng thái trước đó.
5. **Xem chú thích** giải thích màu sắc và ký hiệu. Bảng chú thích dễ mở ra nhưng không che khuất phần lớn sơ đồ.
6. **Lọc theo hạng vé hoặc theo trạng thái**. Các chỗ không khớp bị làm mờ. Màn hình luôn cho biết đang lọc theo điều kiện nào, có nút xóa lọc, và có thông báo khi không có chỗ nào phù hợp.
7. **Reset View** để đưa sơ đồ về vị trí và tỷ lệ ban đầu bằng một chuyển động mượt. Nút này chỉ đưa góc nhìn về mặc định, không xóa bộ lọc hay vé đang chọn.
8. **Xem giỏ vé ở Bottom Sheet** kéo từ dưới lên. Khi thu gọn, nó hiện tóm tắt: số vé đã chọn và tổng tiền giả lập. Khi mở rộng, nó hiện danh sách từng vé và có thể cuộn. Chạm vào một vé trong danh sách thì sơ đồ chuyển tới chỗ đó và làm nổi bật nó. Mỗi vé có nút xóa.
9. **Xoay ngang, xoay dọc** mà không mất vé đang chọn, bộ lọc hay thành phố đang xem.

## 6. Hai chiều đồng bộ giữa sơ đồ và giỏ vé

Đây là điểm dễ sai nhất nên ghi rõ bằng lời:

- Chọn một chỗ trên sơ đồ thì giỏ vé có thêm một dòng ngay lập tức.
- Bỏ chọn trên sơ đồ thì dòng đó biến mất khỏi giỏ vé.
- Xóa một vé trong giỏ thì chỗ tương ứng trên sơ đồ trở về trạng thái trống.
- Sau khi lọc, Reset View hoặc xoay màn hình, giỏ vé vẫn đúng, không có dòng trùng và không có dòng lỗi thời.

Nói cách khác, sơ đồ, bộ lọc và giỏ vé cùng đọc từ một nguồn dữ liệu duy nhất, không mỗi nơi giữ một bản riêng.

## 7. Phạm vi: những gì không làm

Đề chỉ yêu cầu dữ liệu giả và nói rõ không bắt buộc API hay cơ sở dữ liệu. Ứng dụng chỉ lưu dữ liệu giả trong một cơ sở dữ liệu SQLite ngay trên máy. Ứng dụng không có:

- Đăng nhập, tài khoản người dùng.
- Thanh toán thật.
- Máy chủ, API hay cơ sở dữ liệu từ xa.
- Gửi vé qua email hay mã QR.

Nút "Đặt vé" nếu có chỉ cần chuyển các chỗ đang chọn sang trạng thái đã đặt trong bộ nhớ, để minh họa. Đề ghi chức năng thêm không thay thế các yêu cầu bắt buộc và không được cộng điểm bù, nên không dành thời gian cho phần ngoài đề.

## 8. Tiêu chí để ý tưởng phù hợp với đề

Đối chiếu với thang điểm 10 của đề, ý tưởng này cần đạt các tiêu chí sau:

| Tiêu chí | Cách ý tưởng đáp ứng |
|---|---|
| Có từ 150 đến 250 đối tượng trên một Canvas, có phân khu, lưới và nhãn (25%) | 202 đối tượng (200 ghế và 2 khu đứng), chia ba hạng VIP, ngồi, đứng, có sân khấu và nhãn từng khu. |
| Pan có giới hạn, Pinch-to-Zoom đúng tâm và có giới hạn, hit-testing đúng sau Pan và Zoom (25%) | Tự xử lý chuyển đổi giữa tọa độ màn hình và tọa độ sơ đồ. |
| Có chú thích, bộ lọc, Reset View, Bottom Sheet thu gọn và mở rộng, đồng bộ hai chiều (20%) | Đủ năm phần đó, theo mô tả ở mục 5 và mục 6. |
| Tách dữ liệu, trạng thái và lớp vẽ, giữ trạng thái khi xoay, giao diện chạy được cả dọc và ngang (15%) | Dữ liệu chỗ ngồi, trạng thái chọn và phần vẽ nằm ở ba lớp riêng. |
| Mã nguồn rõ ràng, xử lý biên, không lỗi nghiêm trọng (10%) | Giới hạn pan, zoom và các trường hợp chạm sát biên chỗ ngồi được xử lý. |
| Lịch sử Git, video, README và nhật ký dùng AI (5%) | Có từ 5 đến 7 commit rải đều, video từ 1 đến 5 phút, README đầy đủ. |

## 9. Rủi ro cần nhớ

- **Hit-testing sai sau Pan hoặc Zoom** thì mất toàn bộ điểm mục hit-testing. Phần đổi tọa độ phải đúng ngay từ đầu.
- **Không vẽ trên Canvas** thì điểm mục Canvas tối đa chỉ còn 5 trên 25.
- **Không chạy được** thì điểm tối đa của cả bài chỉ còn 5 trên 10.
- **Làm quá rộng**, đặc biệt là sơ đồ riêng cho từng thành phố, tốn công mà không được thêm điểm.
- **Nộp dồn vào một hai commit cuối** sẽ không được chấp nhận.
