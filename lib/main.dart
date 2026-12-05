import 'package:flutter/material.dart';

import 'core/app_state.dart';
import 'core/repository.dart';
import 'features/shop/shop_screens.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final repository = await AppRepository.create();
  final state = AppState(repository);
  await state.init();
  runApp(ShopApp(state: state));
}
