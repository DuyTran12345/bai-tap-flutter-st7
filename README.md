# Mộc Store — ứng dụng thương mại điện tử Flutter

Mộc Store là ứng dụng thương mại điện tử mobile được xây dựng bằng Flutter/Dart cho mục đích học tập và trình bày đồ án. Ứng dụng chạy local-first, có hai vai trò **Customer** và **Admin**, hỗ trợ luồng mua sắm từ khám phá sản phẩm đến tạo đơn, đồng thời có khu vực quản trị cơ bản.

> **Trạng thái bàn giao:** bản hiện tại đã chạy được, có nghiệp vụ cốt lõi, lưu dữ liệu local, kiểm thử tự động và đã kiểm tra `flutter analyze`, `flutter test` và `flutter test --coverage` vào **ngày 05/12/2026**. Một số module nâng cao được đánh dấu **Chưa triển khai** ở bên dưới; không nên hiểu đây là backend thương mại điện tử production.

## 1. Tổng quan dự án

### Customer đã triển khai

- Đăng nhập, đăng ký, đăng xuất và khôi phục phiên local.
- Phân quyền customer/admin ở tầng `AppState` và giao diện.
- Xem sản phẩm, danh mục, SKU, thương hiệu, giá, giá gốc, tồn kho và đánh giá seed.
- Tìm kiếm không phân biệt hoa thường theo tên, SKU và thương hiệu.
- Lọc theo danh mục, chỉ xem sản phẩm còn hàng; sắp xếp theo mới nhất, giá và rating.
- Xem chi tiết sản phẩm.
- Thêm/xóa wishlist.
- Thêm, tăng/giảm, chọn/bỏ chọn, xóa sản phẩm trong giỏ.
- Lưu sổ địa chỉ, chọn địa chỉ mặc định và giữ snapshot địa chỉ trong đơn hàng.
- Coupon phần trăm, giá trị tối thiểu, giới hạn giảm tối đa, thời gian hiệu lực và lượt sử dụng.
- Checkout với COD, chuyển khoản mô phỏng và thanh toán online mô phỏng.
- Tạo đơn, snapshot tên/SKU/đơn giá, trừ tồn kho một lần và xóa các dòng giỏ đã chọn.
- Xem lịch sử đơn, trạng thái đơn, địa chỉ giao hàng, phương thức/trạng thái thanh toán.
- Hủy đơn khi đơn còn ở trạng thái cho phép và hoàn lại tồn kho một lần.
- Nhận thông báo trong ứng dụng khi tạo đơn hoặc Admin cập nhật trạng thái.
- Chỉnh sửa hồ sơ ở mức dữ liệu seed/đăng ký và quản lý địa chỉ.

### Admin đã triển khai

- Dashboard tính từ dữ liệu đang lưu: doanh thu, tổng đơn, khách hàng, sản phẩm sắp hết hàng.
- Xem đơn chờ xử lý và xác nhận đơn.
- Danh sách, thêm, sửa, ẩn/hiện sản phẩm.
- Kiểm tra SKU duy nhất, giá dương, giá gốc không thấp hơn giá bán và tồn kho không âm.
- Cập nhật trạng thái đơn qua tập transition được định nghĩa.
- Xem và khóa/mở khóa khách hàng; không cho Admin tự khóa tài khoản hiện tại.
- Bảo vệ thao tác quản trị trong `AppState`, không chỉ ẩn nút giao diện.

### Mô phỏng và giới hạn cần biết

- Đây là app local-only dùng `SharedPreferences`, không có server/API và không đồng bộ nhiều thiết bị.
- Thanh toán bank transfer/online chỉ đổi trạng thái mô phỏng; **không chuyển tiền thật**, không kết nối ngân hàng hay cổng thanh toán.
- Notification là thông báo in-app local, không phải push notification.
- Ảnh seed dùng URL Unsplash; cần Internet để hiện ảnh, nếu lỗi sẽ hiện icon thay thế.
- Rating/review hiện mới ở dạng thông tin rating seed trên Product; màn tạo review, kiểm duyệt review và verified purchase **chưa triển khai**.
- Banner, brand CRUD riêng, coupon CRUD riêng, inventory transaction audit, báo cáo theo khoảng ngày và migration SQLite **chưa triển khai**.
- Authentication dùng hash SHA-256 local để phục vụ học tập; không thay thế hashing/password policy và authorization phía server trong production.

## 2. Công nghệ sử dụng

- Flutter/Dart theo constraint trong `pubspec.yaml`: Dart SDK `^3.13.5`.
- Material 3 và Navigator/`MaterialPageRoute` tích hợp của Flutter.
- State management: `ChangeNotifier` + `InheritedNotifier` (`AppState` và `AppScope`), không dùng thêm thư viện state management.
- Persistence: `shared_preferences` lưu một JSON state local và session user id.
- Password hashing: package `crypto`, SHA-256 cho mục đích demo local.
- Kiểm thử: `flutter_test`, gồm unit test, widget test và integration-style test chạy trong test VM.
- Các package khai báo thực tế: `cupertino_icons`, `shared_preferences`, `crypto`, `flutter_lints`.

## 3. Kiến trúc

Ứng dụng dùng kiến trúc phân lớp nhẹ, phù hợp đồ án Flutter nhỏ nhưng vẫn tách business logic khỏi widget:

```mermaid
flowchart LR
  UI[Screen / Widget] --> STATE[AppState - ChangeNotifier]
  STATE --> RULES[Business Rules / Validators]
  STATE --> REPO[AppRepository]
  REPO --> PREFS[SharedPreferences JSON]
  STATE --> MODEL[Models / Entities]
  ADMIN[Admin Screen] --> STATE
```

Luồng dữ liệu điển hình:

1. Screen nhận thao tác người dùng.
2. Screen gọi method của `AppState`, không truy cập raw storage.
3. `AppState` kiểm tra quyền, validation, tồn kho, coupon hoặc order transition.
4. `AppRepository` đọc/ghi state JSON qua `SharedPreferences`.
5. `AppState` gọi `notifyListeners()` để các widget cập nhật.

### Vai trò các lớp chính

- `lib/core/models.dart`: model, enum, serialization/deserialization.
- `lib/core/business_rules.dart`: hash mật khẩu, validator, format tiền, catalog filter/sort, coupon discount và order transition.
- `lib/core/repository.dart`: seed data, load/save local state, session persistence.
- `lib/core/app_state.dart`: use-case/controller trung tâm cho login, cart, wishlist, address, checkout, order và Admin.
- `lib/features/shop/shop_screens.dart`: auth, home, catalog, product detail, wishlist, cart, checkout, orders, profile, address và notifications.
- `lib/features/admin/admin_screen.dart`: dashboard, product CRUD cơ bản, customer management và order management.
- `lib/main.dart`: bootstrap repository/state và khởi động app.

## 4. Cấu trúc thư mục thực tế

```text
lib/
├── main.dart
├── core/
│   ├── app_state.dart
│   ├── business_rules.dart
│   ├── models.dart
│   └── repository.dart
└── features/
    ├── admin/
    │   └── admin_screen.dart
    └── shop/
        └── shop_screens.dart

test/
├── integration/
│   └── shopping_flow_test.dart
├── unit/
│   └── business_rules_test.dart
└── widget_test.dart

android/ ios/ linux/ macos/ web/ windows/   # platform folders do Flutter tạo
```

Đây là feature-first ở mức thực dụng: model và nghiệp vụ dùng chung nằm trong `core`; UI customer và Admin được tách trong `features`. Chưa tạo các thư mục rỗng như `data/datasources` hoặc `domain/usecases` vì bản hiện tại không cần abstraction nghi lễ.

## 5. Thiết kế dữ liệu và persistence

App không dùng bảng SQLite. `AppRepository` serialize state thành một JSON object ở key `ecommerce_app_state_v1` của `SharedPreferences`. Session user được lưu ở key `ecommerce_session_user_id`.

Các entity chính:

- `User`: id, tên, email, password hash, phone, role, active.
- `Category`: id, tên và icon.
- `Product`: id, SKU, tên, mô tả, category, brand, giá cents, giá gốc, stock, rating, image URL, active, createdAt.
- `CartLine`: productId, quantity, selected.
- `Address`: người nhận, phone, city, district, ward, detail, note, default flag.
- `Coupon`: code, type, value, minimum order, max discount, thời gian, usage limit, used count, active.
- `Order`: code, customer, danh sách `OrderItem`, address snapshot, subtotal, discount, shipping, total, payment/order status và timestamps.
- `AppNotification`: title, message, createdAt, read.

Quan hệ logic:

```mermaid
erDiagram
  USER ||--o{ ORDER : places
  USER ||--o{ CART_LINE : owns
  USER ||--o{ ADDRESS : saves
  USER ||--o{ NOTIFICATION : receives
  CATEGORY ||--o{ PRODUCT : groups
  PRODUCT ||--o{ CART_LINE : appears_in
  ORDER ||--|{ ORDER_ITEM : contains
  PRODUCT ||--o{ ORDER_ITEM : snapshots
  COUPON ||--o{ ORDER : applies_to
```

`OrderItem` lưu snapshot tên, SKU và đơn giá tại thời điểm checkout, vì vậy lịch sử không phụ thuộc vào giá Product hiện tại. Checkout kiểm tra tồn kho lại trước khi tạo đơn, trừ stock đúng một lần và lưu toàn bộ thay đổi bằng một lần `repository.save()`.

### Seed data

Lần chạy đầu tiên khi chưa có JSON state, repository tạo:

- 2 tài khoản demo.
- 4 danh mục: Laptop, Điện thoại, Máy tính bảng, Phụ kiện.
- 5 sản phẩm với giá/tồn kho/rating khác nhau.
- Coupon `WELCOME10` giảm 10%, đơn tối thiểu 5.000.000 VNĐ, giới hạn giảm 1.000.000 VNĐ.

Xóa dữ liệu app hoặc xóa key `ecommerce_app_state_v1` sẽ seed lại từ đầu trên platform tương ứng.

## 6. Điều kiện cài đặt

- Flutter SDK có Dart tương thích `^3.13.5`.
- Android Studio + Android SDK nếu chạy Android, hoặc Xcode nếu chạy iOS trên macOS.
- Một emulator hoặc thiết bị thật. Web/desktop cũng có thể được dùng để thử giao diện nếu Flutter SDK đã bật platform đó.
- Không cần backend, API key hay database server.
- Cần Internet nếu muốn tải ảnh sản phẩm từ Unsplash; app vẫn render fallback khi ảnh không tải được.

## 7. Cài đặt và cấu hình

Từ thư mục repository:

```bash
flutter pub get
dart format --set-exit-if-changed .
```

Không có file `.env` bắt buộc và không cần đặt secret. Nếu muốn dùng ảnh local hoặc backend thật, đó là phần mở rộng tương lai; không được điền secret production vào source code.

## 8. Chạy ứng dụng

Xem thiết bị:

```bash
flutter devices
```

Chạy debug:

```bash
flutter run
```

Chọn thiết bị cụ thể:

```bash
flutter run -d <device-id>
```

Build Android APK nếu môi trường đã cài Android SDK:

```bash
flutter build apk --debug
# hoặc
flutter build apk --release
```

## 9. Tài khoản demo

Các account dưới đây được tạo bởi seed code, là credential demo, không phải credential production:

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Customer | `customer@example.com` | `Customer123!` |
| Admin | `admin@example.com` | `Admin123!` |

Nếu app đã từng chạy và state local bị thay đổi, có thể xóa app data rồi chạy lại để seed lại. Mật khẩu không được lưu dạng plaintext trong state; seed chuyển mật khẩu sang SHA-256 trước khi lưu.

## 10. Hướng dẫn Customer

1. Mở app và đăng nhập bằng tài khoản demo hoặc đăng ký tài khoản mới.
2. Ở Trang chủ, dùng ô tìm kiếm theo tên/SKU/brand.
3. Chọn danh mục hoặc mở `Lọc` để chỉ xem sản phẩm còn hàng và đổi cách sắp xếp.
4. Mở thẻ sản phẩm để xem chi tiết; dùng trái tim để thêm wishlist.
5. Dùng nút giỏ hàng để thêm sản phẩm. Trong giỏ có thể chọn dòng, đổi quantity, xóa dòng hoặc chọn tất cả.
6. Vào thanh toán, chọn địa chỉ. Nếu chưa có địa chỉ, tạo người nhận, số điện thoại và địa chỉ chi tiết.
7. Nhập `WELCOME10` nếu subtotal đủ điều kiện; chọn COD hoặc một phương thức mô phỏng.
8. Xác nhận đơn. App kiểm tra lại stock/giá/coupon, snapshot order, trừ stock và tạo notification.
9. Mở `Đơn hàng` để xem chi tiết và trạng thái. Đơn `PENDING` có thể được hủy; stock được hoàn lại.
10. `Tài khoản` chứa sổ địa chỉ, notifications và đăng xuất.

## 11. Hướng dẫn Admin

1. Đăng xuất rồi đăng nhập bằng `admin@example.com / Admin123!`.
2. Tab `Quản trị` hiển thị doanh thu, số đơn, khách hàng và sản phẩm sắp hết hàng dựa trên state thật.
3. `Sản phẩm` cho phép thêm, sửa và ẩn/hiện. SKU phải duy nhất; giá và stock được kiểm tra trong `AppState`.
4. `Tất cả đơn hàng` cho phép chọn trạng thái. Chỉ transition hợp lệ mới được chấp nhận: `PENDING → CONFIRMED → PROCESSING → SHIPPING → DELIVERED → COMPLETED`; cancellation/refund là nhánh riêng.
5. `Khách hàng` cho phép khóa/mở khóa customer. Admin hiện tại không thể tự khóa.
6. Khi Admin cập nhật đơn, customer nhận notification local.

## 12. Quy tắc nghiệp vụ chính

- Tiền được lưu dưới dạng integer cents, tránh floating-point cho tổng tiền.
- `subtotal = tổng unitPriceSnapshot × quantity` của các dòng được chọn.
- Shipping là 0 nếu subtotal từ 10.000.000 VNĐ; ngược lại 30.000 VNĐ.
- Coupon chỉ hợp lệ khi active, trong thời gian hiệu lực, đủ minimum order và chưa vượt usage limit. Discount bị chặn bởi subtotal và maximum discount.
- Không checkout giỏ rỗng.
- Không thêm/tăng quantity vượt stock; checkout kiểm tra lại stock ngay trước khi tạo order.
- Đơn lưu tên/SKU/unit price snapshot và address snapshot.
- Customer chỉ được hủy đơn ở trạng thái cho phép; stock chỉ được hoàn khi hủy hợp lệ.
- Admin không thể cập nhật order bằng cách bỏ qua transition.
- COD có payment status `PENDING`; bank transfer/online là `SUCCESS` mô phỏng và không phát sinh giao dịch thật.

## 13. Kiểm thử

### Các nhóm test

- **Unit test:** validator email/phone, filter/sort sản phẩm, coupon cap/expiry, order transition, checkout, stock, duplicate email và authorization.
- **Widget test:** render màn hình đăng nhập, số trường form và credential demo.
- **Integration-style test:** customer login → thêm giỏ → thêm địa chỉ → checkout coupon → kiểm tra order/stock → Admin xử lý order; đồng thời kiểm tra customer không được đổi trạng thái.

Chạy tất cả:

```bash
flutter test
```

Chạy riêng:

```bash
flutter test test/unit/business_rules_test.dart
flutter test test/widget_test.dart
flutter test test/integration/shopping_flow_test.dart
```

Chạy coverage:

```bash
flutter test --coverage
```

Kết quả đã xác minh ngày **05/12/2026**:

- `dart format --set-exit-if-changed .`: đạt sau khi format.
- `flutter analyze`: `No issues found!`.
- `flutter test`: đạt, **8 tests passed**.
- `flutter test --coverage`: đạt, **8 tests passed**, file coverage được tạo trong `coverage/`.
- `flutter build web --release`: thành công ngày 05/12/2026.
- Web release build thành công; chưa kiểm thử trên Android/iOS emulator hoặc thiết bị thật.

## 14. Troubleshooting

### `flutter pub get` lỗi dependency

Kiểm tra Flutter/Dart đang dùng:

```bash
flutter --version
dart --version
```

Sau đó chạy lại `flutter pub get`. Không tự ý xóa `pubspec.lock` nếu chưa xác định rõ nguyên nhân.

### Không thấy ảnh sản phẩm

Ảnh demo là URL Internet. Kiểm tra kết nối hoặc chờ fallback icon. Đây không phải lỗi mất dữ liệu sản phẩm.

### Muốn reset tài khoản/đơn hàng seed

Gỡ app khỏi emulator hoặc xóa dữ liệu app. Repository sẽ seed lại khi không còn key `ecommerce_app_state_v1`.

### Không vào được Admin

Đăng nhập đúng `admin@example.com`. Nếu tài khoản bị khóa trong state, reset app data để seed lại. Các method Admin cũng kiểm tra `UserRole.admin`, không chỉ dựa vào tab.

### Test widget bị chờ quá lâu

Không dùng `pumpAndSettle()` cho các màn có `Image.network`; test hiện tại dùng widget tối thiểu và không phụ thuộc network. Khi mở rộng widget test, nên dùng ảnh fake/local hoặc pump có thời lượng kiểm soát.

## 15. Phần còn thiếu và hướng phát triển

Các phần sau được đánh dấu rõ là **chưa hoàn thành**, không được trình bày như đã có:

- SQLite/migrations và transaction database thực sự; hiện dùng một JSON blob trong `SharedPreferences`.
- Backend, API, server-side authorization, multi-user sync và refresh token.
- CRUD đầy đủ cho category, brand, banner, coupon và review.
- Tạo review verified-purchase, moderation và tính rating từ bảng review persisted.
- Inventory transaction ledger có admin/reason/timestamp riêng.
- Payment gateway thật, refund gateway và webhook.
- Push notification.
- Báo cáo theo ngày/tháng/năm, custom date range và biểu đồ.
- Admin route guard cấp router; hiện guard nằm trong state/workflow và tab navigation.
- Integration test chạy trên emulator/physical device.
- Thay URL ảnh demo bằng asset/CDN ổn định và thêm kiểm thử responsive trên nhiều kích thước.

## 16. Quy trình phát triển tiếp theo

Khi thêm feature:

1. Thêm hoặc cập nhật model/serialization trong `lib/core/models.dart`.
2. Thêm quy tắc thuần và validator trong `lib/core/business_rules.dart`.
3. Thêm load/save vào `AppRepository`, không gọi `SharedPreferences` trực tiếp từ Screen.
4. Thêm use-case/controller vào `AppState`, bao gồm authorization, loading/error và persistence.
5. Thêm Screen/widget vào feature tương ứng.
6. Viết unit test cho business rule, widget test cho hành vi UI và integration-style test cho flow liên quan.
7. Chạy format, analyze, test và cập nhật README nếu schema/command/feature thay đổi.

## 17. Trạng thái dự án

- **Hoàn thành:** foundation Flutter, local repository, seed, authentication local, role model, product discovery, search/filter/sort, product detail, cart, wishlist, addresses, coupon validation, checkout, order snapshot/status, stock consistency, simulated payment, in-app notification, Admin dashboard/product/customer/order cơ bản, tests và README.
- **Một phần:** profile, reviews/ratings, admin reports, coupon/banner/category/brand management.
- **Đã xác minh:** các lệnh format/analyze/test/coverage và Web release build đều thành công ngày 05/12/2026.
- **Chưa xác minh:** chưa chạy trên Android/iOS emulator hoặc thiết bị thật; chưa build Android APK.
- **Known bugs:** chưa ghi nhận lỗi compile/analyze/test ở lần xác minh cuối; cần kiểm tra UI thực tế trên màn hình nhỏ vì môi trường hiện tại chưa chạy device.
- **Ngày cập nhật tài liệu:** 05/12/2026.

Dự án chỉ nên được mở rộng thành production sau khi bổ sung backend, database schema/migrations, server-side authorization, secret management, payment integration thật và kiểm thử trên thiết bị thật.
