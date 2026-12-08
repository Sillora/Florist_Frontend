import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/palettes.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/courier_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../core/services/feedback_service.dart';
import '../shared/feedback.dart';
import 'courier_home_page.dart';
import 'courier_orders_page.dart';
import 'courier_stats_page.dart';
import 'courier_settings_page.dart';

class CourierShell extends StatefulWidget {
  const CourierShell({super.key});
  @override
  State<CourierShell> createState() => _CourierShellState();
}

class _CourierShellState extends State<CourierShell> {
  int _i = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrdersProvider>().role = 'KURIR';
      context.read<OrdersProvider>().fetch();
      context.read<CourierProvider>().fetchStats();
      context.read<WalletProvider>().fetch();
    });
  }
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final s = context.watch<SettingsProvider>();
    final offers = context.watch<OrdersProvider>().countBy('offer');
    return Scaffold(backgroundColor: p.paper,
      body: SafeArea(bottom: false, child: IndexedStack(index: _i, children: [
        CourierHomePage(onNav: (n) => setState(() => _i = n)),
        const CourierOrdersPage(), const CourierStatsPage(), const CourierSettingsPage(),
      ])),
      bottomNavigationBar: Container(
        height: 82 + MediaQuery.of(context).padding.bottom,
        decoration: BoxDecoration(color: p.card, border: Border(top: BorderSide(color: p.line))),
        child: Stack(clipBehavior: Clip.none, children: [
          Padding(padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.of(context).padding.bottom),
            child: Row(children: [
              _nav(p, Icons.home_outlined, 'Home', 0),
              _nav(p, Icons.inventory_2_outlined, 'Orders', 1, badge: offers),
              const Expanded(flex: 2, child: SizedBox()),
              _nav(p, Icons.bar_chart, 'Stats', 2),
              _nav(p, Icons.settings_outlined, 'Settings', 3),
            ])),
          Positioned(left: 0, right: 0, top: -32, child: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
            GestureDetector(onTap: () async {
              await s.toggleShift();
              s.feedback.play(s.online ? FbKind.success : FbKind.click);
              if (mounted) Toast.show(context, s.online ? 'Shift ON — Anda akan menerima operan dari Florist' : 'Shift OFF — operan baru tidak masuk',
                type: s.online ? ToastType.success : ToastType.info);
            }, child: AnimatedContainer(duration: const Duration(milliseconds: 300),
              width: 66, height: 66,
              decoration: BoxDecoration(shape: BoxShape.circle, color: s.online ? p.v600 : p.slate,
                border: Border.all(color: p.paper, width: 5),
                boxShadow: [BoxShadow(color: s.online ? p.v600.withOpacity(.5) : const Color(0x4D2A1B4A),
                  blurRadius: s.online ? 26 : 20, offset: const Offset(0, 10))]),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.power_settings_new, size: 17, color: Colors.white),
                Text(s.online ? 'ON' : 'OFF', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w800)),
              ]))),
            const SizedBox(height: 3),
            Text('Shift', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: p.muted)),
          ]))),
        ])));
  }
  Widget _nav(Violet p, IconData ic, String label, int n, {int badge = 0}) =>
    Expanded(child: GestureDetector(onTap: () { setState(() => _i = n); if (n == 2) context.read<CourierProvider>().fetchStats(); },
      behavior: HitTestBehavior.opaque,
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