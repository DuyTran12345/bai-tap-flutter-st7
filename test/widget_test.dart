import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bai_tap_du_an/core/app_state.dart';
import 'package:bai_tap_du_an/core/repository.dart';
import 'package:bai_tap_du_an/features/shop/shop_screens.dart';

void main() {
  testWidgets('login screen renders fields and demo credentials', (
    tester,
  ) async {
    final repository = await AppRepository.create(inMemory: true);
    final state = AppState(repository);
    await state.init();
    await tester.pumpWidget(ShopApp(state: state));
    expect(find.byType(TextFormField), findsNWidgets(2));
    expect(find.textContaining('customer@example.com'), findsOneWidget);
  });
}
