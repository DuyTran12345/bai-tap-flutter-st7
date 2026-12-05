import 'dart:convert';

enum UserRole { customer, admin }

enum ProductSort { newest, priceAsc, priceDesc, rating }

enum CouponType { fixed, percentage }

enum PaymentMethod { cod, bankTransfer, online }

enum PaymentStatus { pending, success, failed, refunded }

enum OrderStatus {
  pending,
  confirmed,
  processing,
  shipping,
  delivered,
  completed,
  cancelled,
  refunded,
}

String enumName(Object value) => value.toString().split('.').last;
T enumValue<T extends Enum>(Iterable<T> values, String name, T fallback) =>
    values.firstWhere(
      (value) => enumName(value) == name,
      orElse: () => fallback,
    );

class User {
  const User({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.phone = '',
    this.role = UserRole.customer,
    this.active = true,
  });
  final String id, name, email, passwordHash, phone;
  final UserRole role;
  final bool active;
  User copyWith({String? name, String? phone, bool? active}) => User(
    id: id,
    name: name ?? this.name,
    email: email,
    passwordHash: passwordHash,
    phone: phone ?? this.phone,
    role: role,
    active: active ?? this.active,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'passwordHash': passwordHash,
    'phone': phone,
    'role': enumName(role),
    'active': active,
  };
  factory User.fromJson(Map<String, dynamic> j) => User(
    id: j['id'] as String,
    name: j['name'] as String,
    email: j['email'] as String,
    passwordHash: j['passwordHash'] as String,
    phone: j['phone'] as String? ?? '',
    role: enumValue(
      UserRole.values,
      j['role'] as String? ?? 'customer',
      UserRole.customer,
    ),
    active: j['active'] as bool? ?? true,
  );
}

class Category {
  const Category({
    required this.id,
    required this.name,
    this.icon = 'category',
  });
  final String id, name, icon;
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'icon': icon};
  factory Category.fromJson(Map<String, dynamic> j) => Category(
    id: j['id'] as String,
    name: j['name'] as String,
    icon: j['icon'] as String? ?? 'category',
  );
}

class Product {
  const Product({
    required this.id,
    required this.sku,
    required this.name,
    required this.description,
    required this.categoryId,
    required this.brand,
    required this.priceCents,
    this.originalPriceCents,
    required this.stock,
    this.rating = 0,
    this.reviewCount = 0,
    this.imageUrl = '',
    this.active = true,
    required this.createdAt,
  });
  final String id, sku, name, description, categoryId, brand, imageUrl;
  final int priceCents, stock, reviewCount;
  final int? originalPriceCents;
  final double rating;
  final bool active;
  final DateTime createdAt;
  bool get discounted =>
      originalPriceCents != null && originalPriceCents! > priceCents;
  Product copyWith({
    String? sku,
    String? name,
    String? description,
    String? categoryId,
    String? brand,
    int? priceCents,
    int? originalPriceCents,
    int? stock,
    bool? active,
  }) => Product(
    id: id,
    sku: sku ?? this.sku,
    name: name ?? this.name,
    description: description ?? this.description,
    categoryId: categoryId ?? this.categoryId,
    brand: brand ?? this.brand,
    priceCents: priceCents ?? this.priceCents,
    originalPriceCents: originalPriceCents ?? this.originalPriceCents,
    stock: stock ?? this.stock,
    rating: rating,
    reviewCount: reviewCount,
    imageUrl: imageUrl,
    active: active ?? this.active,
    createdAt: createdAt,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'sku': sku,
    'name': name,
    'description': description,
    'categoryId': categoryId,
    'brand': brand,
    'priceCents': priceCents,
    'originalPriceCents': originalPriceCents,
    'stock': stock,
    'rating': rating,
    'reviewCount': reviewCount,
    'imageUrl': imageUrl,
    'active': active,
    'createdAt': createdAt.toIso8601String(),
  };
  factory Product.fromJson(Map<String, dynamic> j) => Product(
    id: j['id'] as String,
    sku: j['sku'] as String,
    name: j['name'] as String,
    description: j['description'] as String,
    categoryId: j['categoryId'] as String,
    brand: j['brand'] as String,
    priceCents: (j['priceCents'] as num).toInt(),
    originalPriceCents: (j['originalPriceCents'] as num?)?.toInt(),
    stock: (j['stock'] as num).toInt(),
    rating: (j['rating'] as num?)?.toDouble() ?? 0,
    reviewCount: (j['reviewCount'] as num?)?.toInt() ?? 0,
    imageUrl: j['imageUrl'] as String? ?? '',
    active: j['active'] as bool? ?? true,
    createdAt: DateTime.parse(j['createdAt'] as String),
  );
}

class CartLine {
  const CartLine({
    required this.productId,
    required this.quantity,
    this.selected = true,
  });
  final String productId;
  final int quantity;
  final bool selected;
  CartLine copyWith({int? quantity, bool? selected}) => CartLine(
    productId: productId,
    quantity: quantity ?? this.quantity,
    selected: selected ?? this.selected,
  );
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'quantity': quantity,
    'selected': selected,
  };
  factory CartLine.fromJson(Map<String, dynamic> j) => CartLine(
    productId: j['productId'] as String,
    quantity: (j['quantity'] as num).toInt(),
    selected: j['selected'] as bool? ?? true,
  );
}

class Address {
  const Address({
    required this.id,
    required this.recipientName,
    required this.phone,
    required this.city,
    required this.district,
    required this.ward,
    required this.detail,
    this.note = '',
    this.isDefault = false,
  });
  final String id, recipientName, phone, city, district, ward, detail, note;
  final bool isDefault;
  Address copyWith({
    String? recipientName,
    String? phone,
    String? city,
    String? district,
    String? ward,
    String? detail,
    String? note,
    bool? isDefault,
  }) => Address(
    id: id,
    recipientName: recipientName ?? this.recipientName,
    phone: phone ?? this.phone,
    city: city ?? this.city,
    district: district ?? this.district,
    ward: ward ?? this.ward,
    detail: detail ?? this.detail,
    note: note ?? this.note,
    isDefault: isDefault ?? this.isDefault,
  );
  String get oneLine => '$detail, $ward, $district, $city';
  Map<String, dynamic> toJson() => {
    'id': id,
    'recipientName': recipientName,
    'phone': phone,
    'city': city,
    'district': district,
    'ward': ward,
    'detail': detail,
    'note': note,
    'isDefault': isDefault,
  };
  factory Address.fromJson(Map<String, dynamic> j) => Address(
    id: j['id'] as String,
    recipientName: j['recipientName'] as String,
    phone: j['phone'] as String,
    city: j['city'] as String,
    district: j['district'] as String,
    ward: j['ward'] as String,
    detail: j['detail'] as String,
    note: j['note'] as String? ?? '',
    isDefault: j['isDefault'] as bool? ?? false,
  );
}

class Coupon {
  const Coupon({
    required this.code,
    required this.type,
    required this.value,
    required this.minimumOrderCents,
    this.maximumDiscountCents,
    required this.startsAt,
    required this.endsAt,
    this.usageLimit = 0,
    this.usedCount = 0,
    this.active = true,
  });
  final String code;
  final CouponType type;
  final int value;
  final int minimumOrderCents;
  final int? maximumDiscountCents;
  final DateTime startsAt, endsAt;
  final int usageLimit, usedCount;
  final bool active;
  Map<String, dynamic> toJson() => {
    'code': code,
    'type': enumName(type),
    'value': value,
    'minimumOrderCents': minimumOrderCents,
    'maximumDiscountCents': maximumDiscountCents,
    'startsAt': startsAt.toIso8601String(),
    'endsAt': endsAt.toIso8601String(),
    'usageLimit': usageLimit,
    'usedCount': usedCount,
    'active': active,
  };
  factory Coupon.fromJson(Map<String, dynamic> j) => Coupon(
    code: j['code'] as String,
    type: enumValue(
      CouponType.values,
      j['type'] as String? ?? 'fixed',
      CouponType.fixed,
    ),
    value: (j['value'] as num).toInt(),
    minimumOrderCents: (j['minimumOrderCents'] as num).toInt(),
    maximumDiscountCents: (j['maximumDiscountCents'] as num?)?.toInt(),
    startsAt: DateTime.parse(j['startsAt'] as String),
    endsAt: DateTime.parse(j['endsAt'] as String),
    usageLimit: (j['usageLimit'] as num?)?.toInt() ?? 0,
    usedCount: (j['usedCount'] as num?)?.toInt() ?? 0,
    active: j['active'] as bool? ?? true,
  );
}

class OrderItem {
  const OrderItem({
    required this.productId,
    required this.nameSnapshot,
    required this.skuSnapshot,
    required this.unitPriceCents,
    required this.quantity,
  });
  final String productId, nameSnapshot, skuSnapshot;
  final int unitPriceCents, quantity;
  int get totalCents => unitPriceCents * quantity;
  Map<String, dynamic> toJson() => {
    'productId': productId,
    'nameSnapshot': nameSnapshot,
    'skuSnapshot': skuSnapshot,
    'unitPriceCents': unitPriceCents,
    'quantity': quantity,
  };
  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    productId: j['productId'] as String,
    nameSnapshot: j['nameSnapshot'] as String,
    skuSnapshot: j['skuSnapshot'] as String,
    unitPriceCents: (j['unitPriceCents'] as num).toInt(),
    quantity: (j['quantity'] as num).toInt(),
  );
}

class Order {
  const Order({
    required this.id,
    required this.code,
    required this.userId,
    required this.items,
    required this.addressSnapshot,
    required this.subtotalCents,
    required this.discountCents,
    required this.shippingCents,
    required this.totalCents,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
    this.couponCode,
  });
  final String id, code, userId;
  final List<OrderItem> items;
  final Address addressSnapshot;
  final int subtotalCents, discountCents, shippingCents, totalCents;
  final PaymentMethod paymentMethod;
  final PaymentStatus paymentStatus;
  final OrderStatus status;
  final DateTime createdAt, updatedAt;
  final String? couponCode;
  Order copyWith({
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? updatedAt,
  }) => Order(
    id: id,
    code: code,
    userId: userId,
    items: items,
    addressSnapshot: addressSnapshot,
    subtotalCents: subtotalCents,
    discountCents: discountCents,
    shippingCents: shippingCents,
    totalCents: totalCents,
    paymentMethod: paymentMethod,
    paymentStatus: paymentStatus ?? this.paymentStatus,
    status: status ?? this.status,
    createdAt: createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
    couponCode: couponCode,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'code': code,
    'userId': userId,
    'items': items.map((e) => e.toJson()).toList(),
    'addressSnapshot': addressSnapshot.toJson(),
    'subtotalCents': subtotalCents,
    'discountCents': discountCents,
    'shippingCents': shippingCents,
    'totalCents': totalCents,
    'paymentMethod': enumName(paymentMethod),
    'paymentStatus': enumName(paymentStatus),
    'status': enumName(status),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'couponCode': couponCode,
  };
  factory Order.fromJson(Map<String, dynamic> j) => Order(
    id: j['id'] as String,
    code: j['code'] as String,
    userId: j['userId'] as String,
    items: (j['items'] as List)
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
    addressSnapshot: Address.fromJson(
      Map<String, dynamic>.from(j['addressSnapshot'] as Map),
    ),
    subtotalCents: (j['subtotalCents'] as num).toInt(),
    discountCents: (j['discountCents'] as num).toInt(),
    shippingCents: (j['shippingCents'] as num).toInt(),
    totalCents: (j['totalCents'] as num).toInt(),
    paymentMethod: enumValue(
      PaymentMethod.values,
      j['paymentMethod'] as String? ?? 'cod',
      PaymentMethod.cod,
    ),
    paymentStatus: enumValue(
      PaymentStatus.values,
      j['paymentStatus'] as String? ?? 'pending',
      PaymentStatus.pending,
    ),
    status: enumValue(
      OrderStatus.values,
      j['status'] as String? ?? 'pending',
      OrderStatus.pending,
    ),
    createdAt: DateTime.parse(j['createdAt'] as String),
    updatedAt: DateTime.parse(j['updatedAt'] as String),
    couponCode: j['couponCode'] as String?,
  );
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.createdAt,
    this.read = false,
  });
  final String id, title, message;
  final DateTime createdAt;
  final bool read;
  AppNotification copyWith({bool? read}) => AppNotification(
    id: id,
    title: title,
    message: message,
    createdAt: createdAt,
    read: read ?? this.read,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
    'read': read,
  };
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: j['id'] as String,
    title: j['title'] as String,
    message: j['message'] as String,
    createdAt: DateTime.parse(j['createdAt'] as String),
    read: j['read'] as bool? ?? false,
  );
}

String encodeList<T>(
  Iterable<T> values,
  Map<String, dynamic> Function(T) mapper,
) => jsonEncode(values.map(mapper).toList());
