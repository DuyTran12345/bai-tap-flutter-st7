// ignore_for_file: curly_braces_in_flow_control_structures
import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

import 'models.dart';

String hashPassword(String password) =>
    sha256.convert(utf8.encode(password)).toString();
String formatMoney(int cents) =>
    '${(cents / 100).toStringAsFixed(0).replaceAllMapped(RegExp(r'(?=(\d{3})+(?!\d))'), (m) => '.')} đ';
String? requiredText(String? value, String label) =>
    value == null || value.trim().isEmpty ? 'Vui lòng nhập $label' : null;
String? emailValidator(String? value) =>
    requiredText(value, 'email') ??
    (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(value!.trim())
        ? 'Email không hợp lệ'
        : null);
String? phoneValidator(String? value) =>
    requiredText(value, 'số điện thoại') ??
    (!RegExp(r'^[0-9+ ]{9,15}$').hasMatch(value!.trim())
        ? 'Số điện thoại không hợp lệ'
        : null);
String? passwordValidator(String? value) =>
    requiredText(value, 'mật khẩu') ??
    (value!.length < 8 ? 'Mật khẩu cần ít nhất 8 ký tự' : null);

class CatalogQuery {
  const CatalogQuery({
    this.search = '',
    this.categoryId,
    this.brand,
    this.maxPriceCents,
    this.inStockOnly = false,
    this.sort = ProductSort.newest,
  });
  final String search;
  final String? categoryId, brand;
  final int? maxPriceCents;
  final bool inStockOnly;
  final ProductSort sort;
  CatalogQuery copyWith({
    String? search,
    String? categoryId,
    String? brand,
    int? maxPriceCents,
    bool? inStockOnly,
    ProductSort? sort,
    bool clearCategory = false,
    bool clearBrand = false,
    bool clearMaxPrice = false,
  }) => CatalogQuery(
    search: search ?? this.search,
    categoryId: clearCategory ? null : categoryId ?? this.categoryId,
    brand: clearBrand ? null : brand ?? this.brand,
    maxPriceCents: clearMaxPrice ? null : maxPriceCents ?? this.maxPriceCents,
    inStockOnly: inStockOnly ?? this.inStockOnly,
    sort: sort ?? this.sort,
  );
}

List<Product> filterProducts(Iterable<Product> source, CatalogQuery query) {
  final search = query.search.trim().toLowerCase();
  final result = source.where((p) {
    if (!p.active) return false;
    if (search.isNotEmpty &&
        !('${p.name} ${p.sku} ${p.brand}'.toLowerCase().contains(search)))
      return false;
    if (query.categoryId != null && p.categoryId != query.categoryId)
      return false;
    if (query.brand != null && p.brand != query.brand) return false;
    if (query.maxPriceCents != null && p.priceCents > query.maxPriceCents!)
      return false;
    if (query.inStockOnly && p.stock <= 0) return false;
    return true;
  }).toList();
  result.sort((a, b) {
    switch (query.sort) {
      case ProductSort.priceAsc:
        return a.priceCents.compareTo(b.priceCents);
      case ProductSort.priceDesc:
        return b.priceCents.compareTo(a.priceCents);
      case ProductSort.rating:
        return b.rating.compareTo(a.rating);
      case ProductSort.newest:
        return b.createdAt.compareTo(a.createdAt);
    }
  });
  return result;
}

int couponDiscount(Coupon coupon, int subtotalCents, DateTime now) {
  if (!coupon.active ||
      now.isBefore(coupon.startsAt) ||
      now.isAfter(coupon.endsAt))
    return 0;
  if (subtotalCents < coupon.minimumOrderCents) return 0;
  if (coupon.usageLimit > 0 && coupon.usedCount >= coupon.usageLimit) return 0;
  final value = coupon.type == CouponType.fixed
      ? coupon.value
      : (subtotalCents * coupon.value / 100).round();
  return min(subtotalCents, min(value, coupon.maximumDiscountCents ?? value));
}

bool canTransition(OrderStatus from, OrderStatus to) {
  const transitions = <OrderStatus, Set<OrderStatus>>{
    OrderStatus.pending: {OrderStatus.confirmed, OrderStatus.cancelled},
    OrderStatus.confirmed: {OrderStatus.processing, OrderStatus.cancelled},
    OrderStatus.processing: {OrderStatus.shipping, OrderStatus.cancelled},
    OrderStatus.shipping: {OrderStatus.delivered},
    OrderStatus.delivered: {OrderStatus.completed},
    OrderStatus.completed: {OrderStatus.refunded},
    OrderStatus.cancelled: {OrderStatus.refunded},
    OrderStatus.refunded: {},
  };
  return transitions[from]!.contains(to);
}

String newId(String prefix) =>
    '$prefix-${DateTime.now().microsecondsSinceEpoch}-${Random().nextInt(9999)}';
