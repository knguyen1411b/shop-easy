# AGENTS.md

Hướng dẫn dành cho agent làm việc trong dự án ShopEasy. Áp dụng cho toàn bộ repository; ưu tiên yêu cầu cụ thể mới nhất của người dùng khi có khác biệt.

## Cách làm việc

- Trao đổi bằng tiếng Việt, ngắn gọn, nêu kết quả và giới hạn thực tế.
- Đọc file liên quan và xem `git status --short` trước khi sửa. Giữ nguyên thay đổi có sẵn của người dùng.
- Thực hiện trực tiếp khi phạm vi rõ; chỉ hỏi khi thiếu thông tin ảnh hưởng đến kết quả hoặc có nguy cơ mất dữ liệu.
- Sửa đúng phạm vi, ưu tiên tái sử dụng code hiện có. Tránh đổi kiến trúc, thêm package hoặc nâng phiên bản ngoài yêu cầu.
- Không tự commit, push hay triển khai ứng dụng nếu chưa được yêu cầu.

## Tổng quan dự án

- Ứng dụng Flutter, giao diện tiếng Việt, hỗ trợ Web, Android và iOS.
- Phiên bản SDK và dependency lấy từ `pubspec.yaml`; giữ `pubspec.lock` để cài đặt nhất quán.
- Các tính năng: xác thực, danh mục, chi tiết sản phẩm, giỏ hàng, hồ sơ, cài đặt và tổng quan quản trị.
- Hiện dùng repository demo. Đăng nhập mạng xã hội, thanh toán và lưu phiên chưa phải tích hợp thật; không mô tả chúng là đã hoạt động với backend.
- Khi cần cách chạy, cấu trúc hoặc hướng nối backend, đọc `README.md` và đối chiếu với code hiện tại.

## Kiến trúc và code

- `lib/app/`: khởi tạo ứng dụng và cấp dependency qua `AppDependencies`.
- `lib/core/`: theme, formatter và widget dùng chung giữa các tính năng.
- `lib/features/<feature>/domain/`: model, hợp đồng repository và quy tắc nghiệp vụ; giữ độc lập với widget Flutter.
- `data/`: dữ liệu demo và adapter triển khai repository; đặt HTTP, ánh xạ JSON và lỗi ở tầng này khi có backend.
- `application/`: controller điều phối dữ liệu và trạng thái nghiệp vụ.
- `presentation/`: màn hình và widget; trạng thái cục bộ như focus, ẩn mật khẩu và mở dialog nằm tại đây.
- Chỉ tạo tầng/thư mục khi có trách nhiệm thực tế, không tạo cấu trúc trống.
- Cấp repository qua `MyApp`/`AppDependencies`, không khởi tạo HTTP client hay repository demo trong màn hình.
- Dùng chung controller giỏ hàng giữa danh mục, chi tiết và giỏ hàng. Nơi tạo controller chịu trách nhiệm dispose; nơi mượn chỉ tháo listener.
- Với tác vụ bất đồng bộ, xử lý lỗi, ngăn gửi lặp và kiểm tra vòng đời trước khi cập nhật UI.
- Tách widget khi có thể tái sử dụng hoặc có trách nhiệm riêng; tránh chia nhỏ máy móc.
- Giải phóng controller, listener, focus node và gesture recognizer do widget sở hữu.

## Giao diện và tài nguyên

- Khi sửa UI, đọc `DESIGN.md` và dùng token trong `lib/core/theme/shop_theme.dart`.
- Giữ phong cách Soft Premium, màu indigo/navy và font Be Vietnam Pro, trừ khi người dùng yêu cầu đổi.
- Tái sử dụng `ShopSurface`, `PageHeading`, `PageWidth`, `ShopEasyLogo`, `AuthPage` và các component hiện có.
- Bố cục thích ứng màn hình hẹp/rộng; chữ dài hoặc cỡ chữ lớn cần xuống dòng tự nhiên, không bị cắt hay tràn.
- Dùng `AppNotice` cho Snackbar nổi, tự ẩn và không đẩy bố cục. Nút quay lại chỉ dùng icon, có tooltip/nhãn truy cập.
- Giữ đầy đủ trạng thái loading, lỗi, rỗng và thao tác thử lại của luồng đang sửa.
- Dòng văn bản chứa liên kết dùng chung kiểu chữ và baseline; tránh ghép `TextButton` gây lệch dòng.
- Nguồn chuẩn của icon là `assets/branding/shopeasy-icon.svg`. Xuất PNG trực tiếp từ SVG, không vẽ lại bằng thuật toán khác.
- Khi đổi icon, đồng bộ các bản liên quan trong `web/`, Android và iOS. Icon iOS phải có nền đục; icon maskable cần khoảng an toàn.
- Giữ giấy phép đi kèm font và tài nguyên của bên thứ ba.

## Quy tắc nghiệp vụ cần giữ

- Tiền hiển thị bằng formatter VND trong `core/formatters/currency.dart`.
- Phí vận chuyển tính tại `CartTotals`: dưới 1.000.000đ thu 40.000đ; từ 1.000.000đ miễn phí; giỏ trống không thu phí.
- Tổng thanh toán gồm tạm tính và phí vận chuyển. Không sao chép công thức tính tiền vào widget.
- Xóa sản phẩm khỏi giỏ phải có xác nhận, bao gồm thao tác vuốt để xóa.
- Dữ liệu Dashboard hiện là minh họa; giữ nhãn này cho tới khi có nguồn thật.
- Khi nối backend, để server xác nhận giá, tồn kho, phí, tổng tiền và quyền quản trị. Không đặt bí mật của server trong ứng dụng.

## Kiểm tra và bàn giao

- Theo yêu cầu chủ dự án: không tự tạo thư mục/file test, không chạy test, build, browser automation hoặc mở server để kiểm tra, trừ khi được yêu cầu rõ.
- Có thể format các file Dart đã sửa và đọc lại phần thay đổi. Chỉ chạy analyze khi người dùng yêu cầu kiểm tra mã.
- Không chạy kiểm tra lặp lại hoặc mở rộng phạm vi kiểm tra cho sửa đổi nhỏ.
- Nếu được yêu cầu chạy ứng dụng, báo địa chỉ/thiết bị đang chạy; dừng tiến trình do mình tạo khi người dùng yêu cầu.
- Kết thúc bằng thay đổi chính và phần chưa xác minh. Chỉ nói kiểm tra thành công khi đã thực sự chạy và có kết quả.

## Dọn dẹp an toàn

- Khi được yêu cầu dọn dự án, phân biệt cache/build có thể tạo lại với mã nguồn, cấu hình và tài nguyên đang được tham chiếu.
- Xác minh đường dẫn tuyệt đối nằm trong phạm vi được yêu cầu trước khi xóa hoặc di chuyển đệ quy.
- Giữ `.git`, file cấu hình nền tảng, lockfile, giấy phép và cấu hình editor của người dùng.
- Nếu chuyển file sang thư mục lưu tạm, báo đúng là đã chuyển, kèm vị trí; không gọi đó là đã xóa vĩnh viễn.
