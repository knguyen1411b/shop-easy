<p align="center">
  <img src="assets/branding/shopeasy-icon.png" width="88" alt="Logo ShopEasy">
</p>

# ShopEasy

Ứng dụng mua sắm viết bằng Flutter, giao diện tiếng Việt theo phong cách Soft Premium. Dự án có cấu hình Web, Android và iOS, chia code theo từng tính năng để tiếp tục phát triển và nối backend.

> [!IMPORTANT]
> Đây là ứng dụng demo ở phía giao diện. Xác thực hiện không kiểm tra tài khoản thật; chưa có thanh toán, gửi email khôi phục mật khẩu, OAuth, lưu phiên hoặc phân quyền quản trị thật.

## Chức năng hiện có

| Khu vực | Hoạt động hiện tại |
| --- | --- |
| Xác thực | Form đăng nhập, đăng ký, quên mật khẩu; validation và trạng thái chờ/lỗi qua repository demo |
| Sản phẩm | Tải danh mục demo, tìm theo tên, lọc danh mục, đánh dấu yêu thích |
| Chi tiết | Xem ảnh, thông tin, thêm giỏ hàng và mua ngay để mở giỏ |
| Giỏ hàng | Tăng/giảm số lượng, vuốt hoặc bấm xóa có xác nhận, tính phí và tổng tiền |
| Hồ sơ | Thông tin mẫu và lối vào tổng quan quản trị |
| Cài đặt | Dialog lựa chọn và công tắc cục bộ; đăng xuất qua repository |
| Dashboard | Chỉ số, trạng thái đơn và đơn gần đây từ dữ liệu minh họa; đổi kỳ, tải lại |

Giỏ hàng, yêu thích và lựa chọn cài đặt chưa được lưu bền vững. Chọn ngôn ngữ/cỡ chữ trong cài đặt chưa thay đổi toàn bộ ứng dụng.

## Chạy nhanh

Cần Flutter có Dart tương thích `^3.13.0` theo `pubspec.yaml`, cùng Chrome để chạy web. Font đã đóng gói trong dự án; ảnh sản phẩm tải qua mạng.

```powershell
cd D:\Workspace\Study\flutter\shop_easy
flutter pub get
flutter run -d chrome
```

Có thể nhập `demo@example.com` và mật khẩu `password123` để xem demo. Đây chỉ là đầu vào hợp lệ cho form, không phải tài khoản được lưu trên server. Sau đăng ký, ứng dụng quay lại đăng nhập chứ không tạo tài khoản thật.

Để chạy trên Android, chuẩn bị Android SDK/JDK và thiết bị hoặc emulator:

```powershell
flutter devices
flutter run -d <device-id>
```

Để chạy iOS cần máy Mac, Flutter và Xcode. Mở `ios/Runner.xcworkspace`, cấu hình Signing & Capabilities và chọn thiết bị. Chưa cấu hình ký phát hành. Định danh hiện tại là `com.example.shop_easy` trên Android và `com.example.shopEasy` trên iOS.

## Cấu trúc chính

```text
lib/
  main.dart                 # Điểm khởi chạy
  app/                      # MaterialApp và dependency dùng chung
  core/                     # Theme, formatter, widget chung
  features/
    auth/                   # Đăng nhập, đăng ký, quên mật khẩu
    catalog/                # Danh mục và chi tiết sản phẩm
    cart/                   # Giỏ hàng và công thức tính phí
    admin/                  # Tổng quan quản trị
    profile/presentation/   # Hồ sơ demo
    settings/presentation/  # Cài đặt
assets/
  branding/                 # SVG nguồn và PNG logo
  fonts/                    # Be Vietnam Pro và giấy phép
android/                    # Cấu hình native Android
ios/                        # Cấu hình native iOS
web/                        # Trang khởi chạy web, favicon, manifest
docs/                       # Giải thích code và hướng phát triển
```

Các tính năng dùng `domain`, `data`, `application`, `presentation` khi cần; không phải tính năng nào cũng có đủ bốn thư mục. Repository cung cấp dữ liệu, controller điều phối trạng thái, widget hiển thị và nhận thao tác.

## Quy tắc giỏ hàng

- Tạm tính = tổng `giá × số lượng` của các sản phẩm.
- Đơn dưới **1.000.000đ**: phí vận chuyển **40.000đ**.
- Đơn từ **1.000.000đ**: miễn phí vận chuyển; giỏ trống không thu phí.
- Tổng cộng = tạm tính + vận chuyển.

Công thức nằm ở `lib/features/cart/domain/cart_totals.dart`. Nút Thanh toán hiện chỉ hiển thị thông báo, chưa tạo đơn.

## Tổng quan quản trị

Đi tới **Hồ sơ → Quản lý cửa hàng**. Dashboard mặc định hiển thị **7 ngày**, có thể chuyển sang **Hôm nay** hoặc **Tháng này**.

Doanh thu tính từ đơn hoàn tất; khách mua hàng là các tên khách khác nhau trong đơn không bị hủy. Đây là cách tổng hợp dữ liệu demo, chưa phải định nghĩa nghiệp vụ cho server thật. Tổng sản phẩm là số sản phẩm trong danh mục hiện tại, không phụ thuộc kỳ thống kê.

## Giao diện và logo

Màu/font tập trung trong `lib/core/theme/shop_theme.dart`; quy ước thiết kế ở [DESIGN.md](DESIGN.md). Giao diện dùng indigo/navy, font Be Vietnam Pro và các component chung.

Nguồn chuẩn của icon là `assets/branding/shopeasy-icon.svg`. PNG, favicon web và icon Android/iOS phải được xuất từ cùng SVG. `ShopEasyLogo` trong Flutter hiện dùng icon túi của Material cùng chữ ShopEasy; chưa nạp file PNG/SVG làm widget logo.

## Đọc và hiểu code

Bắt đầu tại [hướng dẫn đọc code](docs/README.md), sau đó đi theo thứ tự:

1. [Kiến trúc và các khái niệm Flutter/Dart](docs/01-kien-truc.md).
2. [Giải thích từng tính năng và luồng xử lý](docs/02-luong-chuc-nang.md).
3. [Cách sửa ứng dụng và chuẩn bị backend](docs/03-phat-trien-va-backend.md).

## Lệnh hỗ trợ khi cần

```powershell
dart format lib
flutter analyze
flutter build web
flutter build apk --debug
```

Các lệnh trên để chủ dự án chủ động sử dụng; việc tài liệu liệt kê lệnh không có nghĩa chúng đã được chạy hoặc thành công ở môi trường hiện tại. Không có bộ test Dart trong cây dự án hiện tại. Quy tắc làm việc của agent nằm trong [AGENTS.md](AGENTS.md).

Nếu đã dọn `.dart_tool` hoặc `build`, chạy lại `flutter pub get` trước khi mở ứng dụng. Nếu favicon vẫn cũ, thử tải lại bằng Ctrl + F5; icon đã cài trên thiết bị có thể cần cài lại ứng dụng.
