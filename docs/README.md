# Hướng dẫn đọc code ShopEasy

Tài liệu này giải thích code hiện có bằng tiếng Việt. Các ví dụ mô tả luồng và chỗ sửa; phần backend là hướng phát triển, chưa phải chức năng đã được triển khai.

## Nên đọc theo thứ tự nào?

| Thứ tự | Tài liệu | Bạn sẽ hiểu |
| --- | --- | --- |
| 1 | [Kiến trúc](01-kien-truc.md) | Ứng dụng chạy từ đâu, các tầng làm gì, state và callback là gì |
| 2 | [Luồng chức năng](02-luong-chuc-nang.md) | Khi bấm một nút, dữ liệu và giao diện thay đổi ra sao |
| 3 | [Phát triển và backend](03-phat-trien-va-backend.md) | Muốn đổi giao diện/nghiệp vụ thì sửa file nào, nối API ở đâu |

## Lộ trình đọc mã nguồn

Mở lần lượt các file sau, đối chiếu với tài liệu:

1. `lib/main.dart`: gọi `runApp`.
2. `lib/app/shop_app.dart`: tạo `MyApp`, chọn repository, theme và màn đầu tiên.
3. `lib/app/app_dependencies.dart`: đưa repository xuống cây widget.
4. `lib/features/auth/presentation/login_screen.dart`: một form có state, validation và tác vụ bất đồng bộ.
5. `lib/features/catalog/presentation/product_list_screen.dart`: điều hướng chính, controller và callback.
6. `lib/features/catalog/application/catalog_controller.dart`: tải, lọc và yêu thích sản phẩm.
7. `lib/features/cart/application/cart_controller.dart` và `domain/cart_totals.dart`: cập nhật giỏ và tính tiền.
8. `lib/features/admin/application/dashboard_controller.dart`: xử lý các request thống kê có thể hoàn thành sai thứ tự.

Đường dẫn mã nguồn trong các chương tính từ thư mục gốc dự án. Không cần đọc hết phần bố cục dài trước; tìm tên phương thức được nhắc, hiểu dữ liệu đầu vào và kết quả của nó, rồi xem widget gọi nó ở đâu.

## Tự giải thích lại sau khi đọc

Bạn nên trả lời được bốn câu: ai sở hữu dữ liệu này, ai thay đổi nó, ai được báo khi nó đổi, và khi rời trang thì tài nguyên được giải phóng ở đâu. Đây cũng là cách lần theo lỗi mà không phải đọc toàn bộ app.
