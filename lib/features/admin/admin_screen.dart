// ignore_for_file: curly_braces_in_flow_control_structures, deprecated_member_use
import 'package:flutter/material.dart';

import '../../core/app_state.dart';
import '../../core/business_rules.dart';
import '../../core/models.dart';
import '../shop/shop_screens.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final revenue = s.repository.orders
        .where(
          (o) =>
              o.status != OrderStatus.cancelled &&
              o.status != OrderStatus.refunded,
        )
        .fold(0, (sum, o) => sum + o.totalCents);
    final pending = s.repository.orders
        .where((o) => o.status == OrderStatus.pending)
        .length;
    final low = s.products.where((p) => p.stock <= 5).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Quản trị cửa hàng'),
        actions: [
          IconButton(
            tooltip: 'Làm mới',
            onPressed: s.refresh,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Xin chào, ${s.currentUser!.name}',
            style: const TextStyle(color: Colors.blueGrey),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.55,
            children: [
              _Metric(
                title: 'Doanh thu',
                value: formatMoney(revenue),
                icon: Icons.payments_outlined,
                color: green,
              ),
              _Metric(
                title: 'Đơn hàng',
                value: '${s.repository.orders.length}',
                icon: Icons.receipt_long_outlined,
                color: brand,
              ),
              _Metric(
                title: 'Khách hàng',
                value:
                    '${s.repository.users.where((u) => u.role == UserRole.customer).length}',
                icon: Icons.people_outline,
                color: Colors.orange,
              ),
              _Metric(
                title: 'Sắp hết hàng',
                value: '$low sản phẩm',
                icon: Icons.inventory_2_outlined,
                color: Colors.red,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'Đơn hàng cần xử lý',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  trailing: Badge(label: Text('$pending')),
                ),
                if (pending == 0)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Không có đơn hàng chờ xử lý'),
                  )
                else
                  ...s.repository.orders
                      .where((o) => o.status == OrderStatus.pending)
                      .take(4)
                      .map(
                        (o) => ListTile(
                          title: Text(o.code),
                          subtitle: Text(
                            '${formatMoney(o.totalCents)} • ${o.addressSnapshot.recipientName}',
                          ),
                          trailing: TextButton(
                            onPressed: () => _advance(context, s, o),
                            child: const Text('Xác nhận'),
                          ),
                        ),
                      ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text(
                    'Quản lý dữ liệu',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: const Text('Sản phẩm'),
                  subtitle: Text('${s.products.length} sản phẩm'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminProductsScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.people_outline),
                  title: const Text('Khách hàng'),
                  subtitle: Text(
                    '${s.repository.users.where((u) => u.role == UserRole.customer).length} tài khoản',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminCustomersScreen(),
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: const Text('Tất cả đơn hàng'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const AdminOrdersScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _advance(BuildContext context, AppState s, Order o) async {
    final ok = await s.transitionOrder(o.id, OrderStatus.confirmed);
    if (context.mounted && !ok)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.errorMessage ?? 'Không thể cập nhật')),
      );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });
  final String title, value;
  final IconData icon;
  final Color color;
  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color),
          Text(title, style: const TextStyle(color: Colors.blueGrey)),
          FittedBox(
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 17,
                color: ink,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class AdminProductsScreen extends StatelessWidget {
  const AdminProductsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý sản phẩm')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const ProductEditorScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Thêm'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final p in s.products)
            Card(
              child: ListTile(
                leading: ProductImage(url: p.imageUrl, size: 54),
                title: Text(p.name),
                subtitle: Text(
                  '${p.sku} • ${formatMoney(p.priceCents)} • Tồn ${p.stock}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (v) {
                    if (v == 'edit')
                      Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => ProductEditorScreen(product: p),
                        ),
                      );
                    if (v == 'toggle')
                      s.saveProduct(
                        id: p.id,
                        sku: p.sku,
                        name: p.name,
                        description: p.description,
                        categoryId: p.categoryId,
                        brand: p.brand,
                        priceCents: p.priceCents,
                        originalPriceCents: p.originalPriceCents,
                        stock: p.stock,
                        active: !p.active,
                      );
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Chỉnh sửa'),
                    ),
                    PopupMenuItem(
                      value: 'toggle',
                      child: Text(p.active ? 'Ẩn sản phẩm' : 'Hiện sản phẩm'),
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

class ProductEditorScreen extends StatefulWidget {
  const ProductEditorScreen({super.key, this.product});
  final Product? product;
  @override
  State<ProductEditorScreen> createState() => _ProductEditorScreenState();
}

class _ProductEditorScreenState extends State<ProductEditorScreen> {
  final formKey = GlobalKey<FormState>();
  late final TextEditingController sku,
      name,
      desc,
      brandName,
      price,
      original,
      stock;
  String? category;
  @override
  void initState() {
    super.initState();
    final p = widget.product;
    sku = TextEditingController(text: p?.sku);
    name = TextEditingController(text: p?.name);
    desc = TextEditingController(text: p?.description);
    brandName = TextEditingController(text: p?.brand);
    price = TextEditingController(
      text: p == null ? '' : '${p.priceCents ~/ 100}',
    );
    original = TextEditingController(
      text: p?.originalPriceCents == null
          ? ''
          : '${p!.originalPriceCents! ~/ 100}',
    );
    stock = TextEditingController(text: p == null ? '' : '${p.stock}');
    category = p?.categoryId;
  }

  @override
  void dispose() {
    for (final c in [sku, name, desc, brandName, price, original, stock]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    category ??= s.categories.first.id;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Thêm sản phẩm' : 'Sửa sản phẩm'),
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            for (final pair in [
              (sku, 'SKU'),
              (name, 'Tên sản phẩm'),
              (brandName, 'Thương hiệu'),
              (price, 'Giá (VNĐ)'),
              (original, 'Giá gốc (không bắt buộc)'),
              (stock, 'Tồn kho'),
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: pair.$1,
                  keyboardType: pair.$2.contains('Giá') || pair.$2 == 'Tồn kho'
                      ? TextInputType.number
                      : null,
                  decoration: InputDecoration(labelText: pair.$2),
                  validator: (v) => requiredText(v, pair.$2),
                ),
              ),
            DropdownButtonFormField<String>(
              value: category,
              decoration: const InputDecoration(labelText: 'Danh mục'),
              items: [
                for (final c in s.categories)
                  DropdownMenuItem(value: c.id, child: Text(c.name)),
              ],
              onChanged: (v) => setState(() => category = v),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: desc,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Mô tả'),
              validator: (v) => requiredText(v, 'mô tả'),
            ),
            const SizedBox(height: 22),
            ElevatedButton(
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final ok = await s.saveProduct(
                  id: widget.product?.id,
                  sku: sku.text,
                  name: name.text,
                  description: desc.text,
                  categoryId: category!,
                  brand: brandName.text,
                  priceCents: int.parse(price.text) * 100,
                  originalPriceCents: original.text.isEmpty
                      ? null
                      : int.parse(original.text) * 100,
                  stock: int.parse(stock.text),
                );
                if (context.mounted) {
                  if (ok)
                    Navigator.pop(context);
                  else
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(s.errorMessage ?? 'Không thể lưu'),
                      ),
                    );
                }
              },
              child: const Text('Lưu sản phẩm'),
            ),
          ],
        ),
      ),
    );
  }
}

class AdminOrdersScreen extends StatelessWidget {
  const AdminOrdersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý đơn hàng')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final o in s.repository.orders.reversed)
            Card(
              child: ListTile(
                title: Text(o.code),
                subtitle: Text(
                  '${o.addressSnapshot.recipientName} • ${formatMoney(o.totalCents)}\n${orderStatusLabel(o.status)}',
                ),
                isThreeLine: true,
                trailing: PopupMenuButton<OrderStatus>(
                  onSelected: (status) async {
                    final ok = await s.transitionOrder(o.id, status);
                    if (context.mounted && !ok)
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            s.errorMessage ?? 'Trạng thái không hợp lệ',
                          ),
                        ),
                      );
                  },
                  itemBuilder: (_) => [
                    for (final status in OrderStatus.values)
                      PopupMenuItem(
                        value: status,
                        child: Text(orderStatusLabel(status)),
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

class AdminCustomersScreen extends StatelessWidget {
  const AdminCustomersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = AppScope.of(context);
    final users = s.repository.users
        .where((u) => u.role == UserRole.customer)
        .toList();
    return Scaffold(
      appBar: AppBar(title: const Text('Quản lý khách hàng')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          for (final user in users)
            Card(
              child: SwitchListTile(
                value: user.active,
                onChanged: (v) => s.setUserActive(user.id, v),
                title: Text(user.name),
                subtitle: Text('${user.email}\n${user.phone}'),
                isThreeLine: true,
                secondary: const Icon(Icons.person_outline),
              ),
            ),
        ],
      ),
    );
  }
}
