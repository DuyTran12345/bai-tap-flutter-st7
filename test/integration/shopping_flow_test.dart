import 'package:flutter_test/flutter_test.dart';
import 'package:bai_tap_du_an/core/app_state.dart';
import 'package:bai_tap_du_an/core/models.dart';
import 'package:bai_tap_du_an/core/repository.dart';

void main() {
  test(
    'customer shopping flow, checkout, admin processing and role guard',
    () async {
      final repository = await AppRepository.create(inMemory: true);
      final state = AppState(repository);
      await state.init();
      expect(await state.login('customer@example.com', 'Customer123!'), isTrue);
      expect(await state.addToCart('p2'), isTrue);
      final address = Address(
        id: 'home',
        recipientName: 'Demo',
        phone: '0912345678',
        city: 'Hồ Chí Minh',
        district: 'Quận 1',
        ward: 'Bến Nghé',
        detail: '1 Nguyễn Huệ',
        isDefault: true,
      );
      await state.saveAddress(address);
      expect(
        await state.checkout(
          addressId: address.id,
          paymentMethod: PaymentMethod.online,
          couponCode: 'WELCOME10',
        ),
        isTrue,
      );
      final order = state.orders.single;
      expect(order.paymentStatus, PaymentStatus.success);
      expect(state.productById('p2')!.stock, 7);
      expect(
        await state.transitionOrder(order.id, OrderStatus.confirmed),
        isFalse,
      );
      await state.logout();
      expect(await state.login('admin@example.com', 'Admin123!'), isTrue);
      expect(
        await state.transitionOrder(order.id, OrderStatus.confirmed),
        isTrue,
      );
      expect(state.orders.single.status, OrderStatus.confirmed);
    },
  );
}
