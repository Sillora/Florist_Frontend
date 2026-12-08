import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../providers/owner_provider.dart';
import 'dashboard_page.dart';
import 'owner_orders_page.dart';
import 'products_page.dart';
import 'users_page.dart';
import 'account_page.dart';

class OwnerShell extends StatefulWidget {
  const OwnerShell({super.key});
  @override
  State<OwnerShell> createState() => _OwnerShellState();
}

class _OwnerShellState extends State<OwnerShell> {
  int _i = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => context.read<OwnerProvider>().bootstrap());
  }

  @override
  Widget build(BuildContext context) {
    const items = [
      (Icons.home_outlined, 'HOME'), (Icons.receipt_long_outlined, 'PESANAN'),
      (Icons.spa_outlined, 'PRODUK'), (Icons.group_outlined, 'USER'),
      (Icons.manage_accounts_outlined, 'AKUN'),
    ];
    return Scaffold(
      backgroundColor: B.cream,
      body: SafeArea(bottom: false,
        child: IndexedStack(index: _i, children: [
          DashboardPage(onNav: (n) => setState(() => _i = n)),
          const OwnerOrdersPage(), const ProductsPage(), const UsersPage(), const AccountPage(),
        ])),
      floatingActionButton: _i == 0
        ? FloatingActionButton(
            backgroundColor: B.dark, foregroundColor: Colors.white, elevation: 8,
            onPressed: () => Navigator.pushNamed(context, '/owner/product-form'),
            child: const Icon(Icons.add, size: 22))
        : null,
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(color: Color(0xF2FFFFFF),
          border: Border(top: BorderSide(color: B.g100))),
        padding: EdgeInsets.fromLTRB(12, 8, 12, 8 + MediaQuery.of(context).padding.bottom),
        child: Row(children: [
          for (var n = 0; n < 5; n++) Expanded(child: GestureDetector(
            onTap: () => setState(() => _i = n), behavior: HitTestBehavior.opaque,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Container(width: double.infinity, padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: _i == n ? B.light : Colors.transparent,
                  borderRadius: BorderRadius.circular(12)),
                child: Icon(items[n].$1, size: 17, color: _i == n ? B.dark : B.g400)),
              const SizedBox(height: 3),
              Text(items[n].$2, style: bSans(size: 8,
                w: _i == n ? FontWeight.w700 : FontWeight.w600,
                color: _i == n ? B.dark : B.g400, ls: .8)),
            ]))),
        ])),
    );
  }
}