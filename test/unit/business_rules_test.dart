import 'package:flutter_test/flutter_test.dart';
import 'package:bai_tap_du_an/core/business_rules.dart';
import 'package:bai_tap_du_an/core/models.dart';
import 'package:bai_tap_du_an/core/app_state.dart';
import 'package:bai_tap_du_an/core/repository.dart';

void main() {
  group('Validation and catalog', () {
    test('validates email and phone input', () {
      expect(emailValidator('nope'), isNotNull);
      expect(emailValidator('a@example.com'), isNull);
      expect(phoneValidator('123'), isNotNull);
      expect(phoneValidator('0912345678'), isNull);
    });
    test(
      'search and sort can be combined and match SKU case-insensitively',
      () {
        final a = Product(
          id: 'a',
          sku: 'ABC-1',
          name: 'Phone one',
          description: '',
          categoryId: 'phone',
          brand: 'A',
          priceCents: 500,
          stock: 2,
          createdAt: DateTime(2024),
        );
        final b = Product(
          id: 'b',
          sku: 'XYZ-2',
          name: 'Phone two',
          description: '',
          categoryId: 'phone',
          brand: 'B',
          priceCents: 200,
          stock: 0,
          createdAt: DateTime(2025),
        );
        expect(
          filterProducts(
            [a, b],
            const CatalogQuery(search: 'abc', inStockOnly: true),
          ).map((p) => p.id),
          ['a'],
        );
        expect(
          filterProducts([
            a,
            b,
          ], const CatalogQuery(sort: ProductSort.priceAsc)).first.id,
          'b',
        );
      },
    );
  });
  group('Coupon and order rules', () {
    final now = DateTime(2026, 1, 1);
    final coupon = Coupon(
      code: 'SAVE',
      type: CouponType.percentage,
      value: 20,
      minimumOrderCents: 1000,
      maximumDiscountCents: 300,
      startsAt: now.subtract(const Duration(days: 1)),
      endsAt: now.add(const Duration(days: 1)),
    );
    test('coupon caps discount and rejects below minimum or expired', () {
      expect(couponDiscount(coupon, 5000, now), 300);
      expect(couponDiscount(coupon, 999, now), 0);
      expect(couponDiscount(coupon, 5000, now.add(const Duration(days: 3))), 0);
    });
    test('valid order transitions do not permit skipping steps', () {
      expect(canTransition(OrderStatus.pending, OrderStatus.confirmed), isTrue);
      expect(canTransition(OrderStatus.pending, OrderStatus.shipping), isFalse);
      expect(
        canTransition(OrderStatus.delivered, OrderStatus.completed),
        isTrue,
      );
    });
  });
  test('checkout snapshots item totals, spends stock once and rejects empty checkout', () async {
    final repo = await AppRepository.create(inMemory: true);
    final state = AppState(repo);
    await state.init();
    expect(await state.login('customer@example.com', 'Customer123!'), isTrue);
    final address = Address(
      id: 'a1',
      recipientName: 'Test',
      phone: '0912345678',
      city: 'HCM',
      district: 'Q1',
      ward: 'P1',
      detail: '1 Main',
      isDefault: true,
    );
    await state.saveAddress(address);
    expect(
      await state.checkout(
        addressId: address.id,
        paymentMethod: PaymentMethod.cod,
      ),
      isFalse,
    );
    await state.addToCart('p1');
    final initialStock = state.productById('p1')!.stock;
    expect(
      await state.checkout(
        addressId: address.id,
        paymentMethod: PaymentMethod.cod,
      ),
      isTrue,
    );
    expect(
      state.orders.single.items.single.nameSnapshot,
      'ASUS Vivobook 15 OLED',
    );
    expect(state.productById('p1')!.stock, initialStock - 1);
    expect(state.cart, isEmpty);
  });
  test(
    'duplicate registration and unauthorized admin operations are rejected',
    () async {
      final repo = await AppRepository.create(inMemory: true);
      final state = AppState(repo);
      await state.init();
      expect(
        await state.register(
          'Repeat',
          'customer@example.com',
          '0912345678',
          'Password123!',
        ),
        isFalse,
      );
      expect(await state.login('customer@example.com', 'Customer123!'), isTrue);
      expect(
        await state.saveProduct(
          sku: 'X',
          name: 'X',
          description: 'X',
          categoryId: 'phone',
          brand: 'X',
          priceCents: 100,
          stock: 1,
        ),
        isFalse,
      );
    },
  );
}
