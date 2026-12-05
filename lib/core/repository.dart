import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'business_rules.dart';
import 'models.dart';

class AppRepository {
  AppRepository._(this._prefs, {this.inMemory = false});
  final SharedPreferences? _prefs;
  final bool inMemory;
  static const _storageKey = 'ecommerce_app_state_v1';
  static const _sessionKey = 'ecommerce_session_user_id';
  String? get sessionUserId => _prefs?.getString(_sessionKey);
  Future<void> setSessionUserId(String? id) async {
    if (id == null) {
      await _prefs?.remove(_sessionKey);
    } else {
      await _prefs?.setString(_sessionKey, id);
    }
  }

  late List<User> users;
  late List<Category> categories;
  late List<Product> products;
  late List<Coupon> coupons;
  late Map<String, List<CartLine>> carts;
  late Map<String, List<Address>> addresses;
  late Map<String, Set<String>> wishlists;
  late List<Order> orders;
  late Map<String, List<AppNotification>> notifications;

  static Future<AppRepository> create({bool inMemory = false}) async {
    final repository = AppRepository._(
      inMemory ? null : await SharedPreferences.getInstance(),
      inMemory: inMemory,
    );
    await repository.load();
    return repository;
  }

  Future<void> load() async {
    final raw = _prefs?.getString(_storageKey);
    if (raw == null) {
      _seed();
      await save();
      return;
    }
    try {
      final j = Map<String, dynamic>.from(jsonDecode(raw) as Map);
      users = (j['users'] as List)
          .map((e) => User.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      categories = (j['categories'] as List)
          .map((e) => Category.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      products = (j['products'] as List)
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      coupons = (j['coupons'] as List)
          .map((e) => Coupon.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      orders = (j['orders'] as List)
          .map((e) => Order.fromJson(Map<String, dynamic>.from(e as Map)))
          .toList();
      carts = _decodeMapList(j['carts']);
      addresses = _decodeAddressMap(j['addresses']);
      wishlists = (j['wishlists'] as Map).map(
        (key, value) => MapEntry(
          key.toString(),
          Set<String>.from((value as List).cast<String>()),
        ),
      );
      notifications = _decodeNotifications(j['notifications']);
    } catch (_) {
      _seed();
      await save();
    }
  }

  Map<String, List<CartLine>> _decodeMapList(dynamic value) =>
      (value as Map).map(
        (key, list) => MapEntry(
          key.toString(),
          (list as List)
              .map(
                (e) => CartLine.fromJson(Map<String, dynamic>.from(e as Map)),
              )
              .toList(),
        ),
      );
  Map<String, List<Address>> _decodeAddressMap(dynamic value) =>
      (value as Map).map(
        (key, list) => MapEntry(
          key.toString(),
          (list as List)
              .map((e) => Address.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList(),
        ),
      );
  Map<String, List<AppNotification>> _decodeNotifications(dynamic value) =>
      (value as Map).map(
        (key, list) => MapEntry(
          key.toString(),
          (list as List)
              .map(
                (e) => AppNotification.fromJson(
                  Map<String, dynamic>.from(e as Map),
                ),
              )
              .toList(),
        ),
      );

  Future<void> save() async {
    final j = {
      'users': users.map((e) => e.toJson()).toList(),
      'categories': categories.map((e) => e.toJson()).toList(),
      'products': products.map((e) => e.toJson()).toList(),
      'coupons': coupons.map((e) => e.toJson()).toList(),
      'orders': orders.map((e) => e.toJson()).toList(),
      'carts': carts.map(
        (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
      ),
      'addresses': addresses.map(
        (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
      ),
      'wishlists': wishlists.map((key, value) => MapEntry(key, value.toList())),
      'notifications': notifications.map(
        (key, value) => MapEntry(key, value.map((e) => e.toJson()).toList()),
      ),
    };
    await _prefs?.setString(_storageKey, jsonEncode(j));
  }

  void _seed() {
    final now = DateTime.now();
    users = [
      User(
        id: 'user-admin',
        name: 'Quản trị viên',
        email: 'admin@example.com',
        passwordHash: hashPassword('Admin123!'),
        role: UserRole.admin,
        phone: '0900000000',
      ),
      User(
        id: 'user-demo',
        name: 'Nguyễn Khách Hàng',
        email: 'customer@example.com',
        passwordHash: hashPassword('Customer123!'),
        phone: '0912345678',
      ),
    ];
    categories = const [
      Category(id: 'laptop', name: 'Laptop', icon: 'laptop_mac'),
      Category(id: 'phone', name: 'Điện thoại', icon: 'smartphone'),
      Category(id: 'tablet', name: 'Máy tính bảng', icon: 'tablet_mac'),
      Category(id: 'accessory', name: 'Phụ kiện', icon: 'headphones'),
    ];
    products = [
      Product(
        id: 'p1',
        sku: 'LT-ASUS-001',
        name: 'ASUS Vivobook 15 OLED',
        description: 'Laptop học tập và làm việc với màn hình OLED sắc nét, hiệu năng ổn định.',
        categoryId: 'laptop',
        brand: 'ASUS',
        priceCents: 18990000,
        originalPriceCents: 20990000,
        stock: 12,
        rating: 4.8,
        reviewCount: 42,
        imageUrl: 'https://images.unsplash.com/photo-1496181133206-80ce9b88a853?w=600',
        createdAt: now.subtract(const Duration(days: 2)),
      ),
      Product(
        id: 'p2',
        sku: 'IP-15-128',
        name: 'iPhone 15 128GB',
        description: 'Thiết kế tinh tế, camera sắc nét và hiệu năng mạnh mẽ cho cả ngày dài.',
        categoryId: 'phone',
        brand: 'Apple',
        priceCents: 19990000,
        originalPriceCents: 21990000,
        stock: 8,
        rating: 4.9,
        reviewCount: 68,
        imageUrl: 'https://images.unsplash.com/photo-1592899677977-9c10ca588bbd?w=600',
        createdAt: now.subtract(const Duration(days: 5)),
      ),
      Product(
        id: 'p3',
        sku: 'TAB-S9-FE',
        name: 'Samsung Galaxy Tab S9 FE',
        description: 'Máy tính bảng đa năng cho học tập, giải trí và sáng tạo.',
        categoryId: 'tablet',
        brand: 'Samsung',
        priceCents: 9490000,
        stock: 20,
        rating: 4.6,
        reviewCount: 31,
        imageUrl:
            'https://images.unsplash.com/photo-1544244015-0df4b3ffc6b0?w=600',
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      Product(
        id: 'p4',
        sku: 'HP-USB-C-65W',
        name: 'Sạc nhanh USB-C 65W',
        description: 'Củ sạc GaN nhỏ gọn, hỗ trợ nhiều chuẩn sạc nhanh.',
        categoryId: 'accessory',
        brand: 'Baseus',
        priceCents: 690000,
        originalPriceCents: 890000,
        stock: 35,
        rating: 4.5,
        reviewCount: 19,
        imageUrl: 'https://images.unsplash.com/photo-1583863788434-e58a36330cf0?w=600',
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      Product(
        id: 'p5',
        sku: 'AIRPODS-3',
        name: 'AirPods 3',
        description:
            'Tai nghe không dây với âm thanh trong trẻo và kết nối liền mạch.',
        categoryId: 'accessory',
        brand: 'Apple',
        priceCents: 3890000,
        stock: 0,
        rating: 4.7,
        reviewCount: 27,
        imageUrl: 'https://images.unsplash.com/photo-1600294037681-c80b4cb5b434?w=600',
        createdAt: now.subtract(const Duration(days: 20)),
      ),
    ];
    coupons = [
      Coupon(
        code: 'WELCOME10',
        type: CouponType.percentage,
        value: 10,
        maximumDiscountCents: 1000000,
        minimumOrderCents: 5000000,
        startsAt: now.subtract(const Duration(days: 1)),
        endsAt: now.add(const Duration(days: 30)),
      ),
    ];
    carts = {};
    addresses = {};
    wishlists = {};
    orders = [];
    notifications = {};
  }
}
