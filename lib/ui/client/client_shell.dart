import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/palettes.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/wallet_provider.dart';
import 'client_home_page.dart';
import 'client_catalog_page.dart';
import 'client_orders_page.dart';
import 'client_account_page.dart';
import 'client_sheets.dart';

class ClientShell extends StatefulWidget {
  const ClientShell({super.key});
  @override
  State<ClientShell> createState() => _ClientShellState();
}

class _ClientShellState extends State<ClientShell> {
  int _i = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().role = 'CLIENT';
      context.read<OrdersProvider>().fetch();
      context.read<CatalogProvider>().loadFavorites();
      context.read<CatalogProvider>().fetch();
      context.read<CartProvider>().fetch();
      context.read<WalletProvider>().fetch();
    });
  }
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final cartCount = context.watch<CartProvider>().cart.count;
    final activeCount = context.watch<OrdersProvider>().clientActives.length;
    final items = [(Icons.home_outlined, 'Beranda'), (Icons.grid_view, 'Katalog'),
      (Icons.inventory_2_outlined, 'Pesanan'), (Icons.settings_outlined, 'Akun')];
    final idxMap = [0, 1, 3, 4]; // posisi nav (2 = cart FAB)
    return Scaffold(backgroundColor: p.paper,
      body: SafeArea(bottom: false, child: IndexedStack(index: _i, children: [
        ClientHomePage(onNav: (n) => setState(() => _i = n)),
        const ClientCatalogPage(), const ClientOrdersPage(), const ClientAccountPage(),
      ])),
      bottomNavigationBar: Container(
        height: 82 + MediaQuery.of(context).padding.bottom,
        decoration: BoxDecoration(color: p.card, border: Border(top: BorderSide(color: p.line))),
        child: Stack(clipBehavior: Clip.none, children: [
          Padding(padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.of(context).padding.bottom),
            child: Row(children: [
              _nav(p, items[0].$1, items[0].$2, 0),
              _nav(p, items[1].$1, items[1].$2, 1),
              const Expanded(flex: 2, child: SizedBox()),
              _nav(p, items[2].$1, items[2].$2, 2, badge: activeCount),
              _nav(p, items[3].$1, items[3].$2, 3),
            ])),
          Positioned(left: 0, right: 0, top: -32, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(onTap: () => showCartSheet(context),
              child: Stack(clipBehavior: Clip.none, children: [
                Container(width: 66, height: 66,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: p.v600,
                    border: Border.all(color: p.paper, width: 5),
                    boxShadow: [BoxShadow(color: p.v600.withOpacity(.5), blurRadius: 26, offset: const Offset(0, 10))]),
                  child: const Icon(Icons.shopping_cart, size: 24, color: Colors.white)),
                if (cartCount > 0) Positioned(top: -3, right: -3, child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6), constraints: const BoxConstraints(minWidth: 21, minHeight: 21),
                  decoration: BoxDecoration(color: p.gold, borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: p.paper, width: 2)), alignment: Alignment.center,
                  child: Text('$cartCount', style: const TextStyle(color: Color(0xFF3D2E00), fontSize: 10.5, fontWeight: FontWeight.w800)))),
              ])),
            const SizedBox(height: 3),
            Text('Keranjang', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: p.muted)),
          ]))),
        ])));
  }
  Widget _nav(Violet p, IconData ic, String label, int n, {int badge = 0}) =>
    Expanded(child: GestureDetector(onTap: () => setState(() => _i = n), behavior: HitTestBehavior.opaque,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Stack(clipBehavior: Clip.none, children: [
          Icon(ic, size: 22, color: _i == n ? p.v600 : p.muted),
          if (badge > 0) Positioned(top: -4, right: -10, child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 5), constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
            decoration: BoxDecoration(color: p.v600, borderRadius: BorderRadius.circular(999)), alignment: Alignment.center,
            child: Text('$badge', style: const TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w800)))),
        ]),
        const SizedBox(height: 4),
        Text(label, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: _i == n ? p.v600 : p.muted)),
      ])));
}