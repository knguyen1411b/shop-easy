# 3. Muốn sửa gì thì vào đâu?

[Danh mục tài liệu](README.md) · [Trước: Luồng chức năng](02-luong-chuc-nang.md)

## Bản đồ chỉnh sửa

| Bạn muốn thay đổi | File/khu vực nên bắt đầu |
| --- | --- |
| Màu, font, kiểu button chung | `lib/core/theme/shop_theme.dart` |
| Bề mặt card và tiêu đề chung | `lib/core/widgets/shop_surface.dart` |
| Giới hạn chiều rộng nội dung | `lib/core/widgets/page_width.dart` |
| Thông báo nổi | `lib/core/widgets/app_notice.dart` |
| Khung trang xác thực | `lib/features/auth/presentation/widgets/auth_page.dart` |
| Ô nhập và nút submit auth | `lib/features/auth/presentation/widgets/auth_form_style.dart` |
| Validation của form | Màn tương ứng trong `features/auth/presentation/` |
| Dữ liệu sản phẩm mẫu | `lib/features/catalog/data/demo_products.dart` |
| Thuật toán tìm/lọc/yêu thích | `lib/features/catalog/application/catalog_controller.dart` |
| Giao diện thẻ sản phẩm và lưới | `lib/features/catalog/presentation/widgets/` |
| Tăng/giảm và gộp sản phẩm vào giỏ | `lib/features/cart/application/cart_controller.dart` |
| Ngưỡng miễn phí và phí vận chuyển | `lib/features/cart/domain/cart_totals.dart` |
| Xác nhận xóa, bố cục giỏ | `lib/features/cart/presentation/cart_screen.dart` |
| Bảng tổng tiền giỏ | `lib/features/cart/presentation/widgets/cart_summary.dart` |
| Kỳ và dữ liệu tổng quan | `features/admin/domain/` và `data/demo_admin_repository.dart` trong `lib/` |
| Cấp repository cho toàn app | `lib/app/shop_app.dart` và `app_dependencies.dart` |

Đổi phí tại `CartTotals.shippingFee` và ngưỡng tại `freeShippingThreshold`, không đổi chuỗi tổng tiền trong widget. Đổi dữ liệu sản phẩm mẫu tại data, không chèn danh sách mới vào `ProductCard`.

## Ví dụ: thêm một trường sản phẩm

Giả sử cần hiển thị thương hiệu:

1. Bổ sung trường `brand` vào `Product` trong domain.
2. Cập nhật các nơi tạo `Product`, bao gồm danh sách demo và adapter dữ liệu nếu sau này có API.
3. Truyền hoặc đọc `product.brand` ở widget cần hiển thị.
4. Chỉ thay bộ lọc trong `CatalogController` nếu có yêu cầu lọc thương hiệu.

Mỗi bước tương ứng một trách nhiệm. Việc thêm trường không mặc nhiên cần một repository hay controller mới.

## Các component giao diện dùng chung

`ShopTheme` quy định màu, text theme và theme của control. `ShopSurface` tạo thẻ có padding, bo góc và bóng nhẹ; cùng file có `PageHeading` cho tiêu đề/mô tả trang. `PageWidth` giữ nội dung không trải quá rộng trên desktop. `AuthPage` dùng một cột trên điện thoại và phần thương hiệu cạnh form ở màn rộng.

Tham khảo `DESIGN.md` trước khi thay phong cách. Một số màn vẫn có giá trị màu cục bộ; thay token không bảo đảm đổi mọi chỗ hardcode. Nếu đổi brand toàn diện, tìm thêm mã màu cũ ở presentation.

## Logo và font

- `assets/branding/shopeasy-icon.svg`: nguồn chuẩn để xuất icon.
- `assets/branding/shopeasy-icon.png`: bản raster xuất từ SVG.
- `web/favicon.svg`, `web/favicon.png`, `web/icons/`: icon trình duyệt, PWA và shortcut.
- `android/app/src/main/res/mipmap-*/ic_launcher.png`: launcher icon Android.
- `ios/Runner/Assets.xcassets/AppIcon.appiconset/`: icon iOS theo kích thước khai báo trong `Contents.json`.
- `lib/core/widgets/shop_easy_logo.dart`: logo trong UI Flutter hiện dùng Material icon và chữ, không đọc các file branding.
- `assets/fonts/`: font Be Vietnam Pro; các weight được khai báo trong `pubspec.yaml`.

Xuất raster bằng renderer SVG để giữ đúng stroke, góc bo và handle của túi; không dựng lại hình bằng các lệnh vẽ gần giống. iOS cần nền đục; maskable cần khoảng an toàn để hệ điều hành cắt hình. File SVG trong branding chưa được đăng ký làm asset cho `Image.asset`, và Flutter cũng không đọc SVG trực tiếp bằng `Image.asset`.

## Nối backend: điểm thay đã có

Ba hợp đồng hiện tại là `AuthRepository`, `ProductRepository`, `AdminRepository`. Viết adapter API trong `data/` của tính năng, implement đúng hợp đồng, rồi truyền instance vào `MyApp(auth: ..., products: ..., admin: ...)` tại điểm khởi tạo.

Đây là **hướng phát triển**; dự án hiện chưa có HTTP client, base URL, DTO/JSON parser hoặc adapter API thật. Không có endpoint nào được xác định sẵn trong tài liệu này.

```mermaid
flowchart LR
  UI[Widget] --> C[Controller nếu tính năng có]
  C --> R[Hợp đồng repository]
  UI -->|Auth gọi trực tiếp| R
  R --> D[Adapter API trong data - cần bổ sung]
  D --> API[Backend - cần xây dựng]
```

### Sản phẩm

`ProductRepository.fetchProducts()` trả `Future<List<Product>>`. Adapter chịu trách nhiệm gọi server, kiểm tra phản hồi và chuyển JSON sang `Product`. Model hiện chưa có `fromJson`; tên trường server cần được ánh xạ trong data.

Có thể giữ nguyên hợp đồng nếu chỉ tải danh sách. Nếu cần phân trang/tìm kiếm server, phải thiết kế lại tham số và kiểu kết quả repository, đồng thời cập nhật controller và UI. Luồng hiện tại tải toàn bộ rồi lọc cục bộ.

### Xác thực

Các form đã chờ Future và xử lý `AuthFailure`. Adapter có thể dùng lỗi này để đưa thông báo dễ hiểu cho UI thay vì lộ nội dung lỗi server.

Đăng nhập thật còn cần model người dùng, lưu/refresh token, khôi phục phiên và xử lý hết hạn. Chữ ký `Future<void>` hiện không cung cấp các phần đó; thay repository một mình chưa đủ cho toàn bộ hệ thống session. Cần bổ sung thiết kế trạng thái xác thực và cách cấp user cho các tính năng. OAuth, gửi mail khôi phục và liên kết tài khoản cũng chưa được triển khai.

### Giỏ hàng và checkout

Cart hiện chỉ là dữ liệu trong RAM. Muốn đồng bộ tài khoản phải bổ sung hợp đồng lưu/tải giỏ, adapter và cách controller xử lý đồng bộ, không gọi API trực tiếp từ nút tăng/giảm.

Khi thanh toán, gửi ID sản phẩm và số lượng để server xác minh giá, tồn kho, phí và tổng tiền. Cần luồng tạo đơn và trạng thái kết quả; `CartTotals` chỉ là tính toán phía client. Tạo đơn trên server cũng chưa tự cập nhật Dashboard nếu chưa có luồng tải lại phù hợp.

### Quản trị

`AdminRepository.fetchOverview(period)` trả `DashboardOverview`. Backend cần thống nhất múi giờ, mốc kỳ, định nghĩa doanh thu, ID khách duy nhất và thứ tự đơn mới nhất. Demo dùng tên khách để đếm; hệ thống thật nên dùng định danh khách thay vì tên hiển thị.

Chỉ bỏ `isDemo` khi dữ liệu là thật. Việc ẩn nút quản trị theo role ở UI không thay thế kiểm tra quyền của backend. Hiện mục Dashboard được mở từ hồ sơ mẫu, chưa có ràng buộc quyền.

## Đọc lỗi theo luồng dữ liệu

Nếu số tiền sai, kiểm tra `CartItem.subtotal` và `CartTotals` trước phần format. Nếu bấm thêm nhưng giỏ không đổi, kiểm tra callback có gọi đúng controller và màn có listener không. Nếu danh mục không tải, theo `CatalogController.load` đến repository và thông báo lỗi. Nếu Dashboard hiện dữ liệu kỳ cũ, kiểm tra mã request và hợp đồng thời gian của adapter.

Các lỗi môi trường như thiếu SDK, Gradle, Xcode khác với lỗi nghiệp vụ. Chạy `flutter pub get` nếu đã dọn cache package. Việc tài liệu mô tả một lệnh hay luồng không chứng minh môi trường máy đã chạy thành công.

## Giữ tài liệu đúng khi phát triển

Khi thay hợp đồng repository, công thức tiền, nơi sở hữu state hoặc một chức năng demo thành thật, cập nhật chương tương ứng. Giữ README ngắn để chạy và tìm tài liệu; phần giải thích chi tiết nằm trong `docs/`.
