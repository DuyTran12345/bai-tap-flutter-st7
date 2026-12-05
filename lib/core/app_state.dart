// ignore_for_file: curly_braces_in_flow_control_structures, unnecessary_non_null_assertion
import 'package:flutter/foundation.dart' hide Category;

import 'business_rules.dart';
import 'models.dart';
import 'repository.dart';

class AppState extends ChangeNotifier {
  AppState(this.repository);
  final AppRepository repository;
  User? currentUser;
  bool initialized = false;
  String? errorMessage;
  CatalogQuery query = const CatalogQuery();

  List<Product> get products => repository.products;
  List<Category> get categories => repository.categories;
  List<Coupon> get coupons => repository.coupons;
  List<Order> get orders =>
      currentUser == null
            ? []
            : repository.orders
                  .where(
                    (o) =>
                        currentUser!.role == UserRole.admin ||
                        o.userId == currentUser!.id,
                  )
                  .toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  List<CartLine> get cart => repository.carts[currentUser?.id] ?? const [];
  Set<String> get wishlist =>
      repository.wishlists[currentUser?.id] ?? <String>{};
  List<Address> get addresses =>
      repository.addresses[currentUser?.id] ?? const [];
  List<AppNotification> get notifications =>
      repository.notifications[currentUser?.id] ?? const [];
  List<Product> get visibleProducts => filterProducts(products, query);
  int get cartCount => cart.fold(0, (sum, line) => sum + line.quantity);
  int get cartSubtotal => cart
      .where((e) => e.selected)
      .fold(
        0,
        (sum, line) =>
            sum +
            (productById(line.productId)?.priceCents ?? 0) * line.quantity,
      );
  Product? productById(String id) {
    for (final p in products) {
      if (p.id == id) return p;
    }
    return null;
  }

  User? userById(String id) {
    for (final u in repository.users) {
      if (u.id == id) return u;
    }
    return null;
  }

  Future<void> init() async {
    initialized = false;
    final sessionId = repository.sessionUserId;
    currentUser = sessionId == null ? null : userById(sessionId);
    if (currentUser != null && !currentUser!.active) {
      currentUser = null;
      await repository.setSessionUserId(null);
    }
    initialized = true;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    final match = repository.users
        .where((u) => u.email.toLowerCase() == email.trim().toLowerCase())
        .firstOrNull;
    if (match == null || match.passwordHash != hashPassword(password)) {
      errorMessage = 'Email hoặc mật khẩu không đúng';
      notifyListeners();
      return false;
    }
    if (!match.active) {
      errorMessage = 'Tài khoản đã bị khóa';
      notifyListeners();
      return false;
    }
    currentUser = match;
    await repository.setSessionUserId(match.id);
    errorMessage = null;
    notifyListeners();
    return true;
  }

  Future<bool> register(
    String name,
    String email,
    String phone,
    String password,
  ) async {
    if (repository.users.any(
      (u) => u.email.toLowerCase() == email.trim().toLowerCase(),
    )) {
      errorMessage = 'Email đã được đăng ký';
      notifyListeners();
      return false;
    }
    final user = User(
      id: newId('user'),
      name: name.trim(),
      email: email.trim(),
      phone: phone.trim(),
      passwordHash: hashPassword(password),
    );
    repository.users.add(user);
    currentUser = user;
    await repository.setSessionUserId(user.id);
    errorMessage = null;
    await repository.save();
    notifyListeners();
    return true;
  }

  Future<void> logout() async {
    await repository.setSessionUserId(null);
    currentUser = null;
    query = const CatalogQuery();
    notifyListeners();
  }

  void refresh() => notifyListeners();
  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  void setQuery(CatalogQuery value) {
    query = value;
    notifyListeners();
  }

  Future<bool> addToCart(String productId) async {
    final product = productById(productId);
    if (product == null || !product.active || product.stock < 1) {
      errorMessage = 'Sản phẩm hiện không còn hàng';
      notifyListeners();
      return false;
    }
    final lines = [...cart];
    final index = lines.indexWhere((e) => e.productId == productId);
    if (index >= 0) {
      if (lines[index].quantity >= product.stock) {
        errorMessage = 'Số lượng vượt quá tồn kho';
        notifyListeners();
        return false;
      }
      lines[index] = lines[index].copyWith(quantity: lines[index].quantity + 1);
    } else {
      lines.add(CartLine(productId: productId, quantity: 1));
    }
    repository.carts[currentUser!.id] = lines;
    await repository.save();
    notifyListeners();
    return true;
  }

  Future<void> updateCart(String productId, int quantity) async {
    final product = productById(productId);
    if (product == null) return;
    final lines = [...cart];
    final index = lines.indexWhere((e) => e.productId == productId);
    if (index < 0) return;
    if (quantity <= 0) {
      lines.removeAt(index);
    } else if (quantity <= product.stock) {
      lines[index] = lines[index].copyWith(quantity: quantity);
    } else {
      errorMessage = 'Tối đa ${product.stock} sản phẩm';
    }
    repository.carts[currentUser!.id] = lines;
    await repository.save();
    notifyListeners();
  }

  Future<void> toggleCartSelection(String productId) async {
    final lines = [...cart];
    final i = lines.indexWhere((e) => e.productId == productId);
    if (i >= 0) lines[i] = lines[i].copyWith(selected: !lines[i].selected);
    repository.carts[currentUser!.id] = lines;
    await repository.save();
    notifyListeners();
  }

  Future<void> selectAllCart(bool selected) async {
    repository.carts[currentUser!.id] = cart
        .map((e) => e.copyWith(selected: selected))
        .toList();
    await repository.save();
    notifyListeners();
  }

  Future<void> toggleWishlist(String productId) async {
    final set = {...wishlist};
    set.contains(productId) ? set.remove(productId) : set.add(productId);
    repository.wishlists[currentUser!.id] = set;
    await repository.save();
    notifyListeners();
  }

  Future<void> saveAddress(Address address) async {
    final list = [...addresses];
    if (address.isDefault) {
      for (var i = 0; i < list.length; i++) {
        list[i] = list[i].copyWith(isDefault: false);
      }
    }
    final i = list.indexWhere((e) => e.id == address.id);
    if (i >= 0) {
      list[i] = address;
    } else {
      list.add(address);
    }
    if (list.isNotEmpty && !list.any((e) => e.isDefault))
      list[0] = list[0].copyWith(isDefault: true);
    repository.addresses[currentUser!.id] = list;
    await repository.save();
    notifyListeners();
  }

  Future<void> removeAddress(String id) async {
    final list = addresses.where((a) => a.id != id).toList();
    if (list.isNotEmpty && !list.any((a) => a.isDefault))
      list[0] = list[0].copyWith(isDefault: true);
    repository.addresses[currentUser!.id] = list;
    await repository.save();
    notifyListeners();
  }

  Future<bool> checkout({
    required String addressId,
    required PaymentMethod paymentMethod,
    String? couponCode,
  }) async {
    if (cart.where((e) => e.selected).isEmpty) {
      errorMessage = 'Hãy chọn ít nhất một sản phẩm để thanh toán';
      notifyListeners();
      return false;
    }
    final address = addresses.firstWhereOrNull((a) => a.id == addressId);
    if (address == null) {
      errorMessage = 'Vui lòng chọn địa chỉ giao hàng';
      notifyListeners();
      return false;
    }
    final selected = cart.where((e) => e.selected).toList();
    final items = <OrderItem>[];
    for (final line in selected) {
      final p = productById(line.productId);
      if (p == null || !p.active || p.stock < line.quantity) {
        errorMessage = 'Sản phẩm ${p?.name ?? ''} không đủ tồn kho';
        notifyListeners();
        return false;
      }
      items.add(
        OrderItem(
          productId: p.id,
          nameSnapshot: p.name,
          skuSnapshot: p.sku,
          unitPriceCents: p.priceCents,
          quantity: line.quantity,
        ),
      );
    }
    final subtotal = items.fold(0, (sum, item) => sum + item.totalCents);
    final coupon = couponCode == null
        ? null
        : coupons.firstWhereOrNull(
            (c) => c.code.toUpperCase() == couponCode.trim().toUpperCase(),
          );
    final discount = coupon == null
        ? 0
        : couponDiscount(coupon, subtotal, DateTime.now());
    if (couponCode != null && (coupon == null || discount == 0)) {
      errorMessage = 'Mã giảm giá không hợp lệ hoặc chưa đủ điều kiện';
      notifyListeners();
      return false;
    }
    final now = DateTime.now();
    final order = Order(
      id: newId('order'),
      code: 'DH${now.millisecondsSinceEpoch.toString().substring(5)}',
      userId: currentUser!.id,
      items: items,
      addressSnapshot: address,
      subtotalCents: subtotal,
      discountCents: discount,
      shippingCents: subtotal >= 10000000 ? 0 : 30000,
      totalCents: subtotal - discount + (subtotal >= 10000000 ? 0 : 30000),
      paymentMethod: paymentMethod,
      paymentStatus: paymentMethod == PaymentMethod.cod
          ? PaymentStatus.pending
          : PaymentStatus.success,
      status: OrderStatus.pending,
      createdAt: now,
      updatedAt: now,
      couponCode: coupon?.code,
    );
    repository.orders.add(order);
    for (final item in items) {
      final p = productById(item.productId)!;
      final i = repository.products.indexWhere((x) => x.id == p.id);
      repository.products[i] = p.copyWith(stock: p.stock - item.quantity);
    }
    repository.carts[currentUser!.id] = cart
        .where((line) => !line.selected)
        .toList();
    if (coupon != null) {
      final i = coupons.indexWhere((c) => c.code == coupon.code);
      repository.coupons[i] = Coupon(
        code: coupon.code,
        type: coupon.type,
        value: coupon.value,
        minimumOrderCents: coupon.minimumOrderCents,
        maximumDiscountCents: coupon.maximumDiscountCents,
        startsAt: coupon.startsAt,
        endsAt: coupon.endsAt,
        usageLimit: coupon.usageLimit,
        usedCount: coupon.usedCount + 1,
        active: coupon.active,
      );
    }
    _notify('Đặt hàng thành công', 'Đơn ${order.code} đã được tạo.');
    await repository.save();
    errorMessage = null;
    notifyListeners();
    return true;
  }

  void _notify(String title, String message) {
    final list = [
      ...notifications,
      AppNotification(
        id: newId('noti'),
        title: title,
        message: message,
        createdAt: DateTime.now(),
      ),
    ];
    repository.notifications[currentUser!.id] = list;
  }

  Future<bool> cancelOrder(String orderId) async {
    final i = repository.orders.indexWhere(
      (o) => o.id == orderId && o.userId == currentUser?.id,
    );
    if (i < 0 ||
        !canTransition(repository.orders[i].status, OrderStatus.cancelled)) {
      errorMessage = 'Đơn hàng không thể hủy ở trạng thái hiện tại';
      notifyListeners();
      return false;
    }
    final old = repository.orders[i];
    repository.orders[i] = old.copyWith(
      status: OrderStatus.cancelled,
      updatedAt: DateTime.now(),
    );
    for (final item in old.items) {
      final productIndex = repository.products.indexWhere(
        (p) => p.id == item.productId,
      );
      if (productIndex >= 0)
        repository.products[productIndex] = repository.products[productIndex]
            .copyWith(
              stock: repository.products[productIndex].stock + item.quantity,
            );
    }
    await repository.save();
    notifyListeners();
    return true;
  }

  Future<bool> transitionOrder(String orderId, OrderStatus to) async {
    if (currentUser?.role != UserRole.admin) return false;
    final i = repository.orders.indexWhere((o) => o.id == orderId);
    if (i < 0 || !canTransition(repository.orders[i].status, to)) {
      errorMessage = 'Chuyển trạng thái đơn hàng không hợp lệ';
      notifyListeners();
      return false;
    }
    final old = repository.orders[i];
    repository.orders[i] = old.copyWith(
      status: to,
      updatedAt: DateTime.now(),
      paymentStatus: to == OrderStatus.refunded
          ? PaymentStatus.refunded
          : old.paymentStatus,
    );
    final userNotifications = <AppNotification>[
      ...(repository.notifications[old.userId] ?? []),
    ];
    userNotifications.add(
      AppNotification(
        id: newId('noti'),
        title: 'Cập nhật đơn hàng',
        message: 'Đơn ${old.code}: ${orderStatusLabel(to)}',
        createdAt: DateTime.now(),
      ),
    );
    repository.notifications[old.userId] = userNotifications;
    await repository.save();
    notifyListeners();
    return true;
  }

  Future<bool> saveProduct({
    String? id,
    required String sku,
    required String name,
    required String description,
    required String categoryId,
    required String brand,
    required int priceCents,
    int? originalPriceCents,
    required int stock,
    bool active = true,
  }) async {
    if (currentUser?.role != UserRole.admin) return false;
    if (priceCents <= 0 ||
        stock < 0 ||
        (originalPriceCents != null && originalPriceCents! < priceCents) ||
        sku.trim().isEmpty ||
        name.trim().isEmpty) {
      errorMessage = 'Thông tin sản phẩm không hợp lệ';
      notifyListeners();
      return false;
    }
    if (products.any(
      (p) => p.sku.toLowerCase() == sku.trim().toLowerCase() && p.id != id,
    )) {
      errorMessage = 'SKU đã tồn tại';
      notifyListeners();
      return false;
    }
    final existing = id == null ? null : productById(id);
    final p =
        existing?.copyWith(
          sku: sku.trim(),
          name: name.trim(),
          description: description.trim(),
          categoryId: categoryId,
          brand: brand.trim(),
          priceCents: priceCents,
          originalPriceCents: originalPriceCents,
          stock: stock,
          active: active,
        ) ??
        Product(
          id: newId('product'),
          sku: sku.trim(),
          name: name.trim(),
          description: description.trim(),
          categoryId: categoryId,
          brand: brand.trim(),
          priceCents: priceCents,
          originalPriceCents: originalPriceCents,
          stock: stock,
          createdAt: DateTime.now(),
        );
    final index = products.indexWhere((x) => x.id == p.id);
    if (index >= 0)
      repository.products[index] = p;
    else
      repository.products.add(p);
    await repository.save();
    notifyListeners();
    return true;
  }

  Future<void> setUserActive(String userId, bool active) async {
    if (currentUser?.role != UserRole.admin || userId == currentUser!.id)
      return;
    final i = repository.users.indexWhere((u) => u.id == userId);
    if (i >= 0)
      repository.users[i] = repository.users[i].copyWith(active: active);
    await repository.save();
    notifyListeners();
  }

  Future<void> markNotificationsRead() async {
    repository.notifications[currentUser!.id] = notifications
        .map((n) => n.copyWith(read: true))
        .toList();
    await repository.save();
    notifyListeners();
  }
}

extension IterableX<T> on Iterable<T> {
  T? get firstOrNull => isEmpty ? null : first;
  T? firstWhereOrNull(bool Function(T) test) {
    for (final item in this) {
      if (test(item)) return item;
    }
    return null;
  }
}

String orderStatusLabel(OrderStatus s) => const {
  OrderStatus.pending: 'Chờ xác nhận',
  OrderStatus.confirmed: 'Đã xác nhận',
  OrderStatus.processing: 'Đang xử lý',
  OrderStatus.shipping: 'Đang giao',
  OrderStatus.delivered: 'Đã giao',
  OrderStatus.completed: 'Hoàn tất',
  OrderStatus.cancelled: 'Đã hủy',
  OrderStatus.refunded: 'Đã hoàn tiền',
}[s]!;
