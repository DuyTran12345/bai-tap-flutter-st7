// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use, unnecessary_underscores
import 'package:flutter/material.dart';

import '../admin/admin_screen.dart';

import '../../core/app_state.dart';
import '../../core/business_rules.dart';
import '../../core/models.dart';

const ink = Color(0xff172b4d),
    brand = Color(0xff2357d5),
    canvas = Color(0xfff5f7fb),
    green = Color(0xff17825d);

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
    : super(notifier: state);
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

class ShopApp extends StatelessWidget {
  const ShopApp({super.key, required this.state});
  final AppState state;
  @override
  Widget build(BuildContext context) => AppScope(
    state: state,
    child: MaterialApp(
      title: 'Mac Store',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: brand,
          primary: brand,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: canvas,
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: canvas,
          foregroundColor: ink,
          elevation: 0,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xfff4f6fa),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: brand),
          ),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: brand,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const Gate(),
    ),
  );
}

class Gate extends StatelessWidget {
  const Gate({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    if (!s.initialized)
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    return s.currentUser == null ? const AuthScreen() : const StoreShell();
  }
}

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});
  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _key = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _register = false, _busy = false;
  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    final s = AppScope.of(context);
    final ok = _register
        ? await s.register(_name.text, _email.text, _phone.text, _password.text)
        : await s.login(_email.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.errorMessage ?? 'Không thể đăng nhập')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _key,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: brand,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: const Icon(
                        Icons.shopping_bag_rounded,
                        color: Colors.white,
                        size: 34,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      _register ? 'Tạo tài khoản' : 'Chào mừng trở lại',
                      style: Theme.of(context).textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w800, color: ink),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _register
                          ? 'Đăng ký để bắt đầu mua sắm'
                          : 'Đăng nhập vào Mộc Store',
                      style: const TextStyle(color: Colors.blueGrey),
                    ),
                    const SizedBox(height: 28),
                    if (_register) ...[
                      TextFormField(
                        controller: _name,
                        decoration: const InputDecoration(
                          labelText: 'Họ và tên',
                          prefixIcon: Icon(Icons.person_outline),
                        ),
                        validator: (v) => requiredText(v, 'họ tên'),
                      ),
                      const SizedBox(height: 14),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: emailValidator,
                    ),
                    if (_register) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _phone,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Số điện thoại',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: phoneValidator,
                      ),
                    ],
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Mật khẩu',
                        prefixIcon: Icon(Icons.lock_outline),
                      ),
                      validator: (v) => _register
                          ? passwordValidator(v)
                          : requiredText(v, 'mật khẩu'),
                    ),
                    if (_register) ...[
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _confirm,
                        obscureText: true,
                        decoration: const InputDecoration(
                          labelText: 'Nhập lại mật khẩu',
                        ),
                        validator: (v) => v != _password.text
                            ? 'Mật khẩu nhập lại không khớp'
                            : null,
                      ),
                    ],
                    const SizedBox(height: 22),
                    ElevatedButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(_register ? 'Đăng ký' : 'Đăng nhập'),
                    ),
                    TextButton(
                      onPressed: () => setState(() => _register = !_register),
                      child: Text(
                        _register
                            ? 'Đã có tài khoản? Đăng nhập'
                            : 'Chưa có tài khoản? Đăng ký',
                      ),
                    ),
                    if (!_register)
                      const Card(
                        child: Padding(
                          padding: EdgeInsets.all(14),
                          child: Text(
                            'Demo khách: customer@example.com / Customer123!\nDemo quản trị: admin@example.com / Admin123!',
                            textAlign: TextAlign.center,
                            style: TextStyle(height: 1.6),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class StoreShell extends StatefulWidget {
  const StoreShell({super.key});
  @override
  State<StoreShell> createState() => _StoreShellState();
}

class _StoreShellState extends State<StoreShell> {
  int _index = 0;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final admin = s.currentUser!.role == UserRole.admin;
    final pages = admin
        ? const [
            HomeScreen(),
            CartScreen(),
            OrdersScreen(),
            AdminScreen(),
            ProfileScreen(),
          ]
        : const [
            HomeScreen(),
            WishlistScreen(),
            CartScreen(),
            OrdersScreen(),
            ProfileScreen(),
          ];
    final labels = admin
        ? const ['Khám phá', 'Giỏ hàng', 'Đơn hàng', 'Quản trị', 'Tài khoản']
        : const ['Trang chủ', 'Yêu thích', 'Giỏ hàng', 'Đơn hàng', 'Tài khoản'];
    final icons = admin
        ? const [
            Icons.home_outlined,
            Icons.shopping_cart_outlined,
            Icons.receipt_long_outlined,
            Icons.dashboard_outlined,
            Icons.person_outline,
          ]
        : const [
            Icons.home_outlined,
            Icons.favorite_border,
            Icons.shopping_cart_outlined,
            Icons.receipt_long_outlined,
            Icons.person_outline,
          ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          for (var i = 0; i < labels.length; i++)
            NavigationDestination(icon: Icon(icons[i]), label: labels[i]),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final cats = s.categories;
    final products = s.visibleProducts;
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.shopping_bag, color: brand),
            SizedBox(width: 9),
            Text('Mộc Store', style: TextStyle(fontWeight: FontWeight.w800)),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Thông báo',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen(),
              ),
            ),
            icon: Badge(
              label: Text('${s.notifications.where((n) => !n.read).length}'),
              isLabelVisible: s.notifications.any((n) => !n.read),
              child: const Icon(Icons.notifications_none),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(66),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: TextField(
              onChanged: (v) => s.setQuery(s.query.copyWith(search: v)),
              decoration: const InputDecoration(
                hintText: 'Tìm tên sản phẩm, SKU, thương hiệu',
                prefixIcon: Icon(Icons.search),
                suffixIcon: Icon(Icons.tune),
              ),
            ),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xff1e4fc5), Color(0xff678cf4)],
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ưu ĐÃI THÁNG NÀY',
                  style: TextStyle(color: Colors.white70, letterSpacing: 1.2),
                ),
                SizedBox(height: 9),
                Text(
                  'Công nghệ cho\ncuộc sống tốt hơn',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Nhập WELCOME10 để giảm 10%*',
                  style: TextStyle(color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 23),
          _SectionHeader(
            title: 'Danh mục',
            action: 'Lọc',
            onTap: () => _showFilters(context, s),
          ),
          SizedBox(
            height: 92,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final c in cats)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: ActionChip(
                      avatar: const Icon(Icons.devices, size: 18, color: brand),
                      label: Text(c.name),
                      onPressed: () =>
                          s.setQuery(s.query.copyWith(categoryId: c.id)),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          _SectionHeader(
            title: 'Sản phẩm nổi bật',
            action: 'Xóa lọc',
            onTap: () => s.setQuery(const CatalogQuery()),
          ),
          if (products.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(28),
                child: Text('Không tìm thấy sản phẩm phù hợp'),
              ),
            ),
          for (final p in products)
            ProductCard(
              product: p,
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => ProductDetailScreen(productId: p.id),
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _showFilters(BuildContext context, AppState s) {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setLocal) => Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Lọc và sắp xếp',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              DropdownButtonFormField<String?>(
                value: s.query.categoryId,
                decoration: const InputDecoration(labelText: 'Danh mục'),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Tất cả'),
                  ),
                  ...s.categories.map(
                    (c) => DropdownMenuItem<String?>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  ),
                ],
                onChanged: (v) => s.setQuery(
                  s.query.copyWith(categoryId: v, clearCategory: v == null),
                ),
              ),
              DropdownButtonFormField<ProductSort>(
                value: s.query.sort,
                decoration: const InputDecoration(labelText: 'Sắp xếp'),
                items: const [
                  DropdownMenuItem(
                    value: ProductSort.newest,
                    child: Text('Mới nhất'),
                  ),
                  DropdownMenuItem(
                    value: ProductSort.priceAsc,
                    child: Text('Giá thấp đến cao'),
                  ),
                  DropdownMenuItem(
                    value: ProductSort.priceDesc,
                    child: Text('Giá cao đến thấp'),
                  ),
                  DropdownMenuItem(
                    value: ProductSort.rating,
                    child: Text('Đánh giá cao'),
                  ),
                ],
                onChanged: (v) => s.setQuery(s.query.copyWith(sort: v)),
              ),
              SwitchListTile(
                title: const Text('Chỉ xem còn hàng'),
                value: s.query.inStockOnly,
                onChanged: (v) => s.setQuery(s.query.copyWith(inStockOnly: v)),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.action,
    required this.onTap,
  });
  final String title, action;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 12),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: ink,
            ),
          ),
        ),
        TextButton(onPressed: onTap, child: Text(action)),
      ],
    ),
  );
}

class ProductCard extends StatelessWidget {
  const ProductCard({super.key, required this.product, required this.onTap});
  final Product product;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              ProductImage(url: product.imageUrl, size: 92),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      '${product.brand} • ${product.sku}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.blueGrey,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.star,
                          size: 15,
                          color: Color(0xffffb300),
                        ),
                        Text(
                          ' ${product.rating} (${product.reviewCount})',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatMoney(product.priceCents),
                      style: const TextStyle(
                        color: brand,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    if (product.discounted)
                      Text(
                        formatMoney(product.originalPriceCents!),
                        style: const TextStyle(
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    Text(
                      product.stock > 0
                          ? 'Còn ${product.stock} sản phẩm'
                          : 'Tạm hết hàng',
                      style: TextStyle(
                        color: product.stock > 0 ? green : Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                children: [
                  IconButton(
                    tooltip: 'Yêu thích',
                    onPressed: () => s.toggleWishlist(product.id),
                    icon: Icon(
                      s.wishlist.contains(product.id)
                          ? Icons.favorite
                          : Icons.favorite_border,
                      color: Colors.pink,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Thêm vào giỏ',
                    onPressed: product.stock == 0
                        ? null
                        : () async {
                            final ok = await s.addToCart(product.id);
                            if (context.mounted)
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    ok
                                        ? 'Đã thêm vào giỏ hàng'
                                        : s.errorMessage ??
                                              'Không thể thêm sản phẩm',
                                  ),
                                ),
                              );
                          },
                    icon: const Icon(Icons.add_shopping_cart, color: brand),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProductImage extends StatelessWidget {
  const ProductImage({super.key, required this.url, this.size = 150});
  final String url;
  final double size;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(14),
    child: Container(
      width: size,
      height: size,
      color: const Color(0xffedf1f8),
      child: url.isEmpty
          ? const Icon(Icons.devices, size: 40, color: brand)
          : Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) =>
                  const Icon(Icons.devices, size: 40, color: brand),
            ),
    ),
  );
}

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({super.key, required this.productId});
  final String productId;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.productById(productId);
    if (p == null)
      return const Scaffold(
        body: Center(child: Text('Không tìm thấy sản phẩm')),
      );
    final category =
        s.categories.where((c) => c.id == p.categoryId).firstOrNull?.name ??
        'Khác';
    return Scaffold(
      appBar: AppBar(title: const Text('Chi tiết sản phẩm')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(child: ProductImage(url: p.imageUrl, size: 260)),
          const SizedBox(height: 20),
          Text(
            p.name,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          Text(
            '${p.brand} • $category • SKU ${p.sku}',
            style: const TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 10),
          Text(
            '★ ${p.rating} • ${p.reviewCount} đánh giá',
            style: const TextStyle(color: Color(0xffba8300)),
          ),
          const SizedBox(height: 14),
          Text(
            formatMoney(p.priceCents),
            style: const TextStyle(
              color: brand,
              fontWeight: FontWeight.bold,
              fontSize: 25,
            ),
          ),
          if (p.discounted)
            Text(
              formatMoney(p.originalPriceCents!),
              style: const TextStyle(
                decoration: TextDecoration.lineThrough,
                color: Colors.grey,
              ),
            ),
          const SizedBox(height: 10),
          Text(p.stock > 0 ? 'Còn ${p.stock} sản phẩm' : 'Tạm hết hàng'),
          const SizedBox(height: 20),
          const Text(
            'Mô tả sản phẩm',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 8),
          Text(p.description),
          const SizedBox(height: 28),
          ElevatedButton.icon(
            onPressed: p.stock == 0
                ? null
                : () async {
                    final ok = await s.addToCart(p.id);
                    if (context.mounted)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            ok ? 'Đã thêm vào giỏ' : s.errorMessage ?? 'Lỗi',
                          ),
                        ),
                      );
                  },
            icon: const Icon(Icons.shopping_cart_outlined),
            label: const Text('Thêm vào giỏ'),
          ),
        ],
      ),
    );
  }
}

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final lines = s.cart;
    return Scaffold(
      appBar: AppBar(title: Text('Giỏ hàng (${s.cartCount})')),
      body: lines.isEmpty
          ? const _EmptyState(
              icon: Icons.shopping_cart_outlined,
              title: 'Giỏ hàng đang trống',
              message: 'Khám phá sản phẩm và thêm món bạn yêu thích.',
            )
          : Column(
              children: [
                CheckboxListTile(
                  value: lines.every((l) => l.selected),
                  onChanged: (v) => s.selectAllCart(v ?? false),
                  title: const Text('Chọn tất cả'),
                ),
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [for (final line in lines) _CartTile(line: line)],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xffe9edf4))),
                  ),
                  child: SafeArea(
                    top: false,
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Text('Tạm tính sản phẩm chọn'),
                              Text(
                                formatMoney(s.cartSubtotal),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  color: brand,
                                  fontSize: 20,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: lines.any((l) => l.selected)
                              ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute<void>(
                                    builder: (_) => const CheckoutScreen(),
                                  ),
                                )
                              : null,
                          child: const Text('Thanh toán'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class _CartTile extends StatelessWidget {
  const _CartTile({required this.line});
  final CartLine line;
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final p = s.productById(line.productId);
    if (p == null) return const SizedBox.shrink();
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Checkbox(
              value: line.selected,
              onChanged: (_) => s.toggleCartSelection(p.id),
            ),
            ProductImage(url: p.imageUrl, size: 74),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    formatMoney(p.priceCents),
                    style: const TextStyle(
                      color: brand,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Giảm số lượng',
                        onPressed: () => s.updateCart(p.id, line.quantity - 1),
                        icon: const Icon(Icons.remove_circle_outline),
                      ),
                      Text('${line.quantity}'),
                      IconButton(
                        tooltip: 'Tăng số lượng',
                        onPressed: () => s.updateCart(p.id, line.quantity + 1),
                        icon: const Icon(Icons.add_circle_outline),
                      ),
                      IconButton(
                        tooltip: 'Xóa khỏi giỏ',
                        onPressed: () => s.updateCart(p.id, 0),
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  PaymentMethod method = PaymentMethod.cod;
  String? addressId, coupon;
  bool busy = false;
  final couponController = TextEditingController();
  @override
  void dispose() {
    couponController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final addresses = s.addresses;
    addressId ??=
        addresses.where((a) => a.isDefault).firstOrNull?.id ??
        addresses.firstOrNull?.id;
    return Scaffold(
      appBar: AppBar(title: const Text('Thanh toán')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Địa chỉ giao hàng',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (addresses.isEmpty)
            OutlinedButton.icon(
              onPressed: () async {
                final result = await Navigator.push<Address>(
                  context,
                  MaterialPageRoute(builder: (_) => const AddressFormScreen()),
                );
                if (result != null && context.mounted)
                  setState(() => addressId = result.id);
              },
              icon: const Icon(Icons.add),
              label: const Text('Thêm địa chỉ'),
            )
          else
            ...addresses.map(
              (a) => RadioListTile<String>(
                value: a.id,
                groupValue: addressId,
                onChanged: (v) => setState(() => addressId = v),
                title: Text(a.recipientName),
                subtitle: Text('${a.phone}\n${a.oneLine}'),
              ),
            ),
          const SizedBox(height: 16),
          const Text(
            'Mã giảm giá',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: couponController,
                  decoration: const InputDecoration(hintText: 'Nhập mã coupon'),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => coupon = couponController.text),
                child: const Text('Áp dụng'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Phương thức thanh toán',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.cod,
            groupValue: method,
            onChanged: (v) => setState(() => method = v!),
            title: const Text('Thanh toán khi nhận hàng (COD)'),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.bankTransfer,
            groupValue: method,
            onChanged: (v) => setState(() => method = v!),
            title: const Text('Chuyển khoản mô phỏng'),
            subtitle: const Text('Không chuyển tiền thật'),
          ),
          RadioListTile<PaymentMethod>(
            value: PaymentMethod.online,
            groupValue: method,
            onChanged: (v) => setState(() => method = v!),
            title: const Text('Thanh toán online mô phỏng'),
            subtitle: const Text('Không kết nối cổng thanh toán'),
          ),
          const Divider(),
          _PriceRow(label: 'Tạm tính', value: s.cartSubtotal),
          _PriceRow(
            label: 'Phí giao hàng',
            value: s.cartSubtotal >= 10000000 ? 0 : 30000,
          ),
          if (coupon != null) Text('Mã đã nhập: $coupon'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: busy
                ? null
                : () async {
                    setState(() => busy = true);
                    final ok = await s.checkout(
                      addressId: addressId ?? '',
                      paymentMethod: method,
                      couponCode: coupon?.trim().isEmpty ?? true
                          ? null
                          : coupon,
                    );
                    if (!context.mounted) return;
                    setState(() => busy = false);
                    if (ok) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Đặt hàng thành công!')),
                      );
                      Navigator.pop(context);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            s.errorMessage ?? 'Không thể tạo đơn hàng',
                          ),
                        ),
                      );
                    }
                  },
            child: Text(busy ? 'Đang xử lý' : 'Xác nhận đặt hàng'),
          ),
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({required this.label, required this.value});
  final String label;
  final int value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 5),
    child: Row(
      children: [
        Expanded(child: Text(label)),
        Text(
          formatMoney(value),
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
  );
}

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final products = s.products
        .where((p) => s.wishlist.contains(p.id))
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Sản phẩm yêu thích')),
      body: products.isEmpty
          ? const _EmptyState(
              icon: Icons.favorite_border,
              title: 'Chưa có sản phẩm yêu thích',
              message: 'Nhấn biểu tượng trái tim ở sản phẩm để lưu lại.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final p in products)
                  ProductCard(
                    product: p,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ProductDetailScreen(productId: p.id),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final orders = s.orders;
    return Scaffold(
      appBar: AppBar(title: const Text('Đơn hàng của tôi')),
      body: orders.isEmpty
          ? const _EmptyState(
              icon: Icons.receipt_long_outlined,
              title: 'Chưa có đơn hàng',
              message: 'Đơn hàng của bạn sẽ xuất hiện tại đây.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final order in orders)
                  Card(
                    child: ExpansionTile(
                      title: Text(
                        order.code,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${orderStatusLabel(order.status)} • ${formatMoney(order.totalCents)}',
                      ),
                      childrenPadding: const EdgeInsets.all(16),
                      children: [
                        for (final item in order.items)
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(item.nameSnapshot),
                            subtitle: Text(
                              '${item.skuSnapshot} • ${item.quantity}',
                            ),
                            trailing: Text(formatMoney(item.totalCents)),
                          ),
                        ListTile(
                          leading: const Icon(Icons.location_on_outlined),
                          title: Text(order.addressSnapshot.recipientName),
                          subtitle: Text(
                            '${order.addressSnapshot.oneLine}\n${order.addressSnapshot.phone}',
                          ),
                        ),
                        Text(
                          'Thanh toán: ${paymentLabel(order.paymentMethod)} • ${paymentStatusLabel(order.paymentStatus)}',
                        ),
                        Text('Ngày đặt: ${order.createdAt.toLocal()}'),
                        if (s.currentUser?.role == UserRole.customer &&
                            order.status == OrderStatus.pending)
                          TextButton(
                            onPressed: () async {
                              final ok = await s.cancelOrder(order.id);
                              if (context.mounted && !ok)
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      s.errorMessage ?? 'Không thể hủy',
                                    ),
                                  ),
                                );
                            },
                            child: const Text('Hủy đơn'),
                          ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

String paymentLabel(PaymentMethod p) => const {
  PaymentMethod.cod: 'COD',
  PaymentMethod.bankTransfer: 'Chuyển khoản mô phỏng',
  PaymentMethod.online: 'Thanh toán online mô phỏng',
}[p]!;
String paymentStatusLabel(PaymentStatus p) => const {
  PaymentStatus.pending: 'Chờ thanh toán',
  PaymentStatus.success: 'Đã thanh toán mô phỏng',
  PaymentStatus.failed: 'Thất bại',
  PaymentStatus.refunded: 'Đã hoàn tiền',
}[p]!;

class AddressFormScreen extends StatefulWidget {
  const AddressFormScreen({super.key});
  @override
  State<AddressFormScreen> createState() => _AddressFormScreenState();
}

class _AddressFormScreenState extends State<AddressFormScreen> {
  final keyForm = GlobalKey<FormState>();
  final controllers = List.generate(7, (_) => TextEditingController());
  bool isDefault = true;
  @override
  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const labels = [
      'Người nhận',
      'Số điện thoại',
      'Tỉnh / Thành phố',
      'Quận / Huyện',
      'Phường / Xã',
      'Địa chỉ chi tiết',
      'Ghi chú giao hàng',
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Thêm địa chỉ')),
      body: Form(
        key: keyForm,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: controllers[i],
                  decoration: InputDecoration(labelText: labels[i]),
                  validator: i == 6 ? null : (v) => requiredText(v, labels[i]),
                ),
              ),
            SwitchListTile(
              value: isDefault,
              onChanged: (v) => setState(() => isDefault = v),
              title: const Text('Đặt làm địa chỉ mặc định'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (!keyForm.currentState!.validate()) return;
                if (phoneValidator(controllers[1].text) != null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Số điện thoại không hợp lệ')),
                  );
                  return;
                }
                final a = Address(
                  id: newId('address'),
                  recipientName: controllers[0].text.trim(),
                  phone: controllers[1].text.trim(),
                  city: controllers[2].text.trim(),
                  district: controllers[3].text.trim(),
                  ward: controllers[4].text.trim(),
                  detail: controllers[5].text.trim(),
                  note: controllers[6].text.trim(),
                  isDefault: isDefault,
                );
                await AppScope.of(context).saveAddress(a);
                if (context.mounted) Navigator.pop(context, a);
              },
              child: const Text('Lưu địa chỉ'),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final user = s.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Tài khoản')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          CircleAvatar(
            radius: 42,
            backgroundColor: const Color(0xffe5ecff),
            child: Text(
              user.name.characters.first.toUpperCase(),
              style: const TextStyle(fontSize: 30, color: brand),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              user.name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
            ),
          ),
          Center(
            child: Text(
              user.email,
              style: const TextStyle(color: Colors.blueGrey),
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: const Text('S? địa chỉ'),
                  subtitle: Text('${s.addresses.length} địa chỉ'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AddressBookScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Thông báo'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                ),
                const ListTile(
                  leading: Icon(Icons.privacy_tip_outlined),
                  title: Text('Bảo mật'),
                  subtitle: Text(
                    'Demo local; không dùng mật khẩu cho dịch vụ thật',
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () => s.logout(),
            icon: const Icon(Icons.logout),
            label: const Text('Đăng xuất'),
          ),
        ],
      ),
    );
  }
}

class AddressBookScreen extends StatelessWidget {
  const AddressBookScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('S? địa chỉ')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<Address>(builder: (_) => const AddressFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Thêm địa chỉ'),
      ),
      body: s.addresses.isEmpty
          ? const _EmptyState(
              icon: Icons.location_off_outlined,
              title: 'Chưa có địa chỉ',
              message: 'Thêm địa chỉ giao hàng của bạn.',
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                for (final a in s.addresses)
                  Card(
                    child: ListTile(
                      leading: Icon(
                        a.isDefault ? Icons.home : Icons.location_on_outlined,
                        color: brand,
                      ),
                      title: Text(
                        '${a.recipientName}${a.isDefault ? ' • Mặc định' : ''}',
                      ),
                      subtitle: Text('${a.phone}\n${a.oneLine}'),
                      trailing: IconButton(
                        tooltip: 'Xóa địa chỉ',
                        onPressed: () => s.removeAddress(a.id),
                        icon: const Icon(Icons.delete_outline),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }
}

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Thông báo'),
        actions: [
          TextButton(
            onPressed: s.markNotificationsRead,
            child: const Text('Đọc tất cả'),
          ),
        ],
      ),
      body: s.notifications.isEmpty
          ? const _EmptyState(
              icon: Icons.notifications_none,
              title: 'Chưa có thông báo',
              message: 'Cập nhật đơn hàng và ưu đãi sẽ hiển thị ở đây.',
            )
          : ListView(
              children: [
                for (final n in s.notifications.reversed)
                  ListTile(
                    leading: Icon(
                      n.read
                          ? Icons.notifications_none
                          : Icons.notifications_active,
                      color: brand,
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(
                        fontWeight: n.read
                            ? FontWeight.normal
                            : FontWeight.bold,
                      ),
                    ),
                    subtitle: Text('${n.message}\n${n.createdAt.toLocal()}'),
                  ),
              ],
            ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });
  final IconData icon;
  final String title, message;
  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 58, color: Colors.blueGrey.shade300),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),
          const SizedBox(height: 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.blueGrey),
          ),
        ],
      ),
    ),
  );
}
