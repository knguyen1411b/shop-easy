# 1. Kiến trúc và cách ứng dụng chạy

[Danh mục tài liệu](README.md) · [Tiếp: Luồng chức năng](02-luong-chuc-nang.md)

## Từ main đến màn đăng nhập

```mermaid
flowchart TD
  A[main.dart: main] --> B[runApp với MyApp]
  B --> C[AppDependencies chứa auth, products, admin]
  C --> D[MaterialApp: ShopTheme.light]
  D --> E[LoginScreen]
  E -->|Đăng nhập demo thành công| F[ProductListScreen]
```

`main()` trong `lib/main.dart` chỉ gọi `runApp(const MyApp())`. Flutter từ đó xây cây widget.

`MyApp` trong `lib/app/shop_app.dart` nhận ba dependency qua constructor: `auth`, `products`, `admin`. Nếu không truyền, nó dùng `DemoAuthRepository`, `DemoProductRepository`, `DemoAdminRepository`. Nó bọc `MaterialApp` bằng `AppDependencies`, chọn theme và đặt `LoginScreen` làm `home`.

`AppDependencies` kế thừa `InheritedWidget`. Khi màn hình gọi `AppDependencies.of(context).products`, nó tìm dependency ở phía trên cây widget. `of` báo `StateError` nếu không có lớp bọc phù hợp. `updateShouldNotify` xác định khi nào widget phụ thuộc cần được thông báo vì instance repository thay đổi.

**Dependency injection** ở đây là truyền đối tượng cần dùng từ ngoài vào. Nhờ vậy có thể thay repository demo bằng repository API tại điểm khởi tạo thay vì sửa từng màn hình.

## Vì sao chia theo feature?

`features/cart` chứa các phần liên quan đến giỏ hàng; `features/catalog` chứa sản phẩm. Khi sửa một nghiệp vụ, bạn thường làm trong một feature thay vì tìm giữa một thư mục rất lớn chứa mọi màn hình.

| Tầng | Trách nhiệm | Ví dụ thật |
| --- | --- | --- |
| `domain` | Định nghĩa dữ liệu, hợp đồng và quy tắc | `Product`, `ProductRepository`, `CartTotals` |
| `data` | Cung cấp dữ liệu theo hợp đồng | `DemoProductRepository` |
| `application` | Điều phối thao tác và trạng thái nghiệp vụ | `CatalogController`, `CartController` |
| `presentation` | Dựng UI, nhận thao tác, điều hướng | `ProductListScreen`, `ProductCard` |

Luồng tải sản phẩm là **màn hình gọi controller → controller gọi repository → dữ liệu trả về → controller báo thay đổi → màn hình dựng lại**. Tầng domain không cần biết button, màu hay `BuildContext` là gì.

Dự án áp dụng phân tầng vừa đủ. Auth đang xử lý submit trực tiếp trong state của form; profile và settings chỉ có presentation; cart chưa có repository. Không nên hiểu rằng dự án đã có đầy đủ một kiến trúc Clean Architecture nhiều tầng hoặc backend cho mọi feature.

## State là gì?

State là dữ liệu ảnh hưởng đến nội dung đang hiển thị.

| Loại state | Ví dụ | Nơi giữ |
| --- | --- | --- |
| Cục bộ giao diện | Ẩn mật khẩu, ảnh đang xem, tab đang chọn | `State` của widget |
| Nghiệp vụ trong phiên | Sản phẩm đã tải, ID yêu thích, giỏ hàng | Controller |
| Cấu hình khởi tạo | Repository nào được dùng | `MyApp`/`AppDependencies` |

`StatefulWidget` có một đối tượng `State` đi kèm. Gọi `setState` cập nhật state và yêu cầu Flutter gọi lại `build`. Nó không tự lưu dữ liệu xuống ổ đĩa hay gửi lên server.

Các controller kế thừa `ChangeNotifier`. Khi dữ liệu đổi, controller gọi `notifyListeners()`. Màn hình đăng ký listener, rồi dùng `setState` để hiển thị giá trị mới. Dự án không cần Provider, Riverpod hoặc Bloc cho cơ chế hiện tại.

## Callback nối widget con với logic

`ProductDetailScreen` nhận `onFavorite`, `onAddToCart`, `onBuyNow`. Đây là các hàm do nơi mở trang truyền vào. Trang chi tiết gọi hàm khi người dùng bấm, còn trang danh mục quyết định phải cập nhật controller nào.

Ví dụ thực tế trong `ProductListScreen`:

```dart
onAddToCart: () => _cart.add(product),
```

`ProductCard` cũng nhận callback thay vì tự tạo giỏ hàng. Cách này giúp widget tập trung hiển thị và tránh tạo nhiều bản dữ liệu giỏ không đồng bộ.

## Ai tạo thì ai giải phóng?

`ProductListScreen` tạo `_cart` và khởi tạo `_catalog` trong `didChangeDependencies`. Cờ `_initialized` ngăn khởi tạo lại vì phương thức này có thể được gọi nhiều lần. Màn hình đăng ký `_refresh` làm listener và giải phóng cả hai controller khi bị dispose.

`CartScreen` mượn controller từ ngoài. Nó đăng ký listener trong `initState`, đổi listener trong `didUpdateWidget` nếu controller được thay, và chỉ tháo listener trong `dispose`. Nó không dispose controller mà trang danh mục còn sở hữu.

Các form giải phóng `TextEditingController`; trang chi tiết giải phóng `PageController`; trang đăng ký giải phóng `TapGestureRecognizer`. Nếu bỏ qua, tài nguyên hoặc callback có thể còn tồn tại sau khi widget không còn dùng.

## Điều hướng hiện tại

Ứng dụng dùng `Navigator` và `MaterialPageRoute`, chưa có hệ thống route theo URL riêng.

- `push`: chồng màn hình mới lên; quay lại bằng `pop`.
- `pushReplacement`: thay màn hiện tại; dùng khi đăng nhập thành công.
- `pushAndRemoveUntil`: dùng khi đăng xuất để xóa các màn phía trước.
- `IndexedStack`: giữ các tab Sản phẩm, Hồ sơ, Cài đặt trong cùng màn chính; đổi index để chuyển tab.

## Một số cú pháp Dart thường gặp

| Cú pháp | Ý nghĩa trong dự án |
| --- | --- |
| `final` | Biến chỉ được gán một lần; đối tượng nó trỏ đến vẫn có thể có trạng thái thay đổi |
| `const` | Giá trị/đối tượng hằng khi đủ điều kiện, ví dụ repository demo không có state |
| `_items` | Tên bắt đầu `_` là riêng tư trong thư viện Dart |
| `late final` | Khởi tạo muộn một lần, ví dụ controller cần dependency từ context |
| `String?` | Có thể là chuỗi hoặc `null`, ví dụ thông báo lỗi |
| `??` | Dùng giá trị bên phải khi bên trái là `null` |
| `Future` và `await` | Chờ kết quả bất đồng bộ mà không biến lời gọi thành thao tác đồng bộ |
| `mounted` | State còn gắn với cây widget; thường kiểm tra sau `await` |
| `List.unmodifiable` | Trả danh sách mà bên gọi không thể tự thêm/xóa phần tử |

`List.unmodifiable` không làm mọi đối tượng bên trong bất biến sâu. Nó bảo vệ cấu trúc danh sách; ví dụ `Product.imageUrls` hiện chỉ là một trường `List<String>`, chưa được constructor sao chép thành danh sách bất biến.
