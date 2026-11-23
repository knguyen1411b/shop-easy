# 2. Giải thích từng tính năng

[Danh mục tài liệu](README.md) · [Trước: Kiến trúc](01-kien-truc.md) · [Tiếp: Phát triển và backend](03-phat-trien-va-backend.md)

## Xác thực: form gọi repository trực tiếp

Code chính nằm trong `lib/features/auth/`. `AuthRepository` khai báo `signIn`, `register`, `sendPasswordReset`, `signOut`, đều trả `Future<void>`. Nghĩa là lời gọi chỉ báo hoàn tất hoặc thất bại, chưa trả model tài khoản/token.

Khi bấm Đăng nhập, `_handleLogin` trong `login_screen.dart` thực hiện:

1. Chặn gửi lặp nếu `_isLoading` đang bật.
2. Chạy validator của `Form`; kiểm tra email và mật khẩu tối thiểu 6 ký tự.
3. Bật loading, gọi `auth.signIn` từ `AppDependencies`.
4. Nếu lỗi, tắt loading và dùng `AppNotice` hiển thị `AuthFailure.message` hoặc lời báo lỗi chung.
5. Nếu thành công và widget còn mounted, báo thành công rồi thay trang bằng `ProductListScreen`.

`TextEditingController` giữ nội dung ô nhập. `GlobalKey<FormState>` cho phép gọi `validate()` trên form. Việc nút được bật chỉ kiểm tra đầu vào cần thiết; validation khi submit vẫn quyết định dữ liệu có hợp lệ hay không.

`register_screen.dart` thêm họ tên, xác nhận mật khẩu và cờ `_agreeToTerms`. `_canSubmit` yêu cầu đồng ý và các trường không trống. Khi repository hoàn tất, trang quay lại đăng nhập. Các liên kết điều khoản dùng `Text.rich`/`TextSpan` và recognizer để chữ cùng baseline; nội dung chính sách hiện chỉ là thông báo minh họa.

`forgot_password_screen.dart` gọi `sendPasswordReset`. Khi hoàn tất, `_isSent = true` chuyển UI sang trạng thái kiểm tra hộp thư. Với `DemoAuthRepository`, không có email nào thực sự được gửi.

**Giới hạn:** các phương thức demo có thân rỗng bất đồng bộ; chúng không lưu hay kiểm tra tài khoản. Checkbox ghi nhớ chưa lưu phiên, các nút Facebook/Google chưa làm OAuth.

## Danh mục: tải một lần, lọc cục bộ

`Product` trong `catalog/domain/product.dart` chứa ID, tên, danh mục, mô tả, ảnh chính, các ảnh, giá, giá gốc, điểm đánh giá và số lượt đánh giá. Giá dùng `int` theo đơn vị đồng.

`DemoProductRepository.fetchProducts()` trả danh sách từ `demo_products.dart`. `CatalogController.load()` bật loading, xóa lỗi cũ, chờ repository và lưu kết quả. `finally` tắt loading nếu controller chưa dispose. Cờ `_disposed` giúp bỏ qua kết quả muộn sau khi rời màn hình; nó không hủy request mạng thật.

`search(query, category)` lọc trên danh sách đã tải:

- Bỏ khoảng trắng ở đầu/cuối và chuyển truy vấn sang chữ thường.
- So khớp tên bằng `contains`.
- Chỉ giữ sản phẩm thuộc danh mục chọn, trừ mục “Tất cả”.

Tìm kiếm chưa bỏ dấu tiếng Việt, chưa có phân trang hoặc tìm trên server. `_favorites` là `Set<String>` các ID nên mỗi sản phẩm chỉ có một trạng thái yêu thích; `toggleFavorite` thêm ID nếu chưa có, nếu đã có thì bỏ.

`ProductListScreen` kết nối controller với `ProductGrid` và `ProductCard`. Nó giữ truy vấn, danh mục và index tab ở state giao diện. Thanh điều hướng chuyển từ bottom navigation sang rail khi chiều rộng màn hình đạt 900; rail mở rộng ở 1100. Grid tự chọn số cột theo vùng hiển thị.

## Chi tiết: nhận dữ liệu và hành động từ trang cha

`ProductDetailScreen` nhận một `Product` và các callback. `_imageIndex` theo dõi ảnh đang xem, `_expanded` theo dõi mô tả mở rộng, `_isFavorite` thể hiện trạng thái yêu thích trên trang chi tiết.

Bấm yêu thích cập nhật UI tại trang và gọi callback để cập nhật controller danh mục. Bấm Thêm vào giỏ gọi callback giỏ. Bấm Mua ngay tại luồng hiện tại sẽ thêm sản phẩm, đóng chi tiết rồi mở giỏ; chưa chuyển đến một trang checkout riêng.

## Giỏ hàng: cùng một controller xuyên các trang

```mermaid
sequenceDiagram
  participant U as Người dùng
  participant V as Widget sản phẩm
  participant C as CartController
  participant M as Màn hình đang lắng nghe
  U->>V: Thêm vào giỏ
  V->>C: add(product) qua callback
  C->>C: Gộp theo ID, tăng quantity
  C-->>M: notifyListeners()
  M->>M: setState và đọc items/totals mới
```

`CartController._items` là `Map<String, CartItem>` với khóa là ID sản phẩm. `add` tạo dòng mới hoặc tăng số lượng dòng đã có. `setQuantity` bỏ qua ID không tồn tại, từ chối số lượng âm; số lượng bằng 0 nghĩa là xóa. Với số lượng dương, nó thay dòng bằng `withQuantity`.

`CartItem` giữ thông tin cần hiển thị trong giỏ và `subtotal = price * quantity`. Dữ liệu giá trong giỏ là dữ liệu phía client tại thời điểm cập nhật, không phải xác nhận giá từ server.

`CartController.totals` tạo `CartTotals` từ các dòng hiện tại. `count` là tổng số lượng, không phải số loại sản phẩm. Chẳng hạn 2 tai nghe và 1 đồng hồ có `count = 3`, dù chỉ có 2 dòng.

| Tạm tính | Phí vận chuyển | Tổng |
| --- | --- | --- |
| Giỏ trống | 0đ | 0đ |
| 799.000đ | 40.000đ | 839.000đ |
| 1.000.000đ | 0đ | 1.000.000đ |

`remainingForFreeShipping` tính số tiền còn thiếu để đủ ngưỡng và chặn kết quả về khoảng hợp lệ. `formatPrice` chỉ chuyển số thành chuỗi như `799.000 đ`, không quyết định phí hoặc giá trị tiền.

Trong `CartScreen`, vuốt `Dismissible` gọi `confirmDismiss`, chờ dialog xác nhận rồi mới xóa. Nút xóa cũng gọi `_confirmDelete`. `_removeItem` đưa số lượng về 0 và báo kết quả qua Snackbar. Việc xác nhận nằm ở UI; controller không tự mở dialog.

Nút Thanh toán chưa gọi API tạo đơn. Thêm hàng vào giỏ cũng không sinh đơn cho Dashboard.

## Dashboard: chống kết quả cũ ghi đè kết quả mới

`DashboardScreen` dùng `DashboardController` với `AdminRepository`. `DashboardPeriod` có ba kỳ: hôm nay, 7 ngày gồm hôm nay và tháng này. `startAt` tính mốc theo ngày giờ cục bộ.

`DashboardController.load(selected)` cập nhật kỳ nếu có, tăng `_request`, bật loading và xóa dữ liệu tổng quan cũ. Sau khi `fetchOverview` hoàn tất, nó chỉ nhận kết quả nếu controller chưa dispose và mã request vẫn là mã mới nhất.

Ví dụ bạn bấm “7 ngày” rồi ngay lập tức “Tháng này”. Nếu request đầu trả về chậm hơn, `_request` ngăn nó ghi đè dữ liệu tháng. Đây là bỏ qua kết quả cũ, chưa phải hủy request HTTP.

`DemoAdminRepository` sinh 36 đơn cách nhau 9 giờ, dùng tên khách và giá từ dữ liệu mẫu, sau đó lọc theo kỳ. Nó tính:

| Chỉ số | Cách tính trong demo |
| --- | --- |
| Doanh thu | Tổng `total` của đơn `completed` |
| Đơn hàng | Mọi đơn trong kỳ, gồm cả đơn hủy |
| Khách mua hàng | Tên khách duy nhất trong các đơn không bị hủy |
| Sản phẩm | Tổng danh mục demo, không lọc theo kỳ |
| Đơn gần đây | Tối đa 6 đơn đầu của danh sách đã sinh từ mới tới cũ |

`DashboardOverview.isDemo` giúp UI gắn nhãn minh họa. Các số liệu này độc lập với giỏ hiện tại. Chưa có phân quyền hoặc màn quản lý chi tiết đơn/khách/sản phẩm.

## Hồ sơ, cài đặt và thông báo

`ProfileScreen` hiển thị thông tin mẫu, giữ trạng thái theo dõi cục bộ và mở Dashboard. `SettingsScreen` giữ các công tắc, ngôn ngữ, cỡ chữ trong state. Những lựa chọn đó chưa được lưu xuống thiết bị và chưa có cơ chế áp dụng locale/text scale toàn app.

Đăng xuất có xác nhận, gọi `auth.signOut`, xử lý lỗi và đưa người dùng về đăng nhập bằng `pushAndRemoveUntil`. Rời cây màn mua sắm sẽ giải phóng controller của phiên đó.

`AppNotice.show` trong `core/widgets/app_notice.dart` dùng `ScaffoldMessenger` để thay Snackbar hiện tại. Nó nổi trên giao diện, rộng tối đa 520, tự ẩn sau 3 giây và có nút Đóng. Đây là thông báo trong ứng dụng, không phải push notification của hệ điều hành.
