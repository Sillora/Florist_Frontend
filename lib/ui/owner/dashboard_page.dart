import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/owner_provider.dart';
import 'owner_widgets.dart';
import 'owner_order_sheet.dart';

class DashboardPage extends StatelessWidget {
  final void Function(int) onNav;
  const DashboardPage({super.key, required this.onNav});

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OwnerProvider>();
    final auth = context.watch<AuthProvider>();
    final d = o.dashboard;
    return Column(children: [
      // ===== Header putih rounded-b =====
      Container(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 12),
        decoration: const BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)), boxShadow: B.shadow),
        child: Column(children: [
          Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(ownerDate().toUpperCase(), style: bSans(size: 10, w: FontWeight.w600, color: B.g400, ls: 1.2)),
              const SizedBox(height: 4),
              Text('Halo, ${auth.user?.name.split(' ').first ?? 'Admin'}! 🌸',
                style: bSerif(size: 24, style: FontStyle.italic)),
            ])),
            Stack(clipBehavior: Clip.none, children: [
              CircleAvatar(radius: 18, backgroundColor: B.light,
                backgroundImage: auth.user?.avatarUrl != null ? NetworkImage(auth.user!.avatarUrl!) : null,
                child: auth.user?.avatarUrl == null
                  ? Text(initials(auth.user?.name ?? 'A'), style: bSans(size: 12, w: FontWeight.w700, color: B.dark)) : null),
              Positioned(bottom: -2, right: -2,
                child: GestureDetector(onTap: () => auth.logout(),
                  child: Container(width: 16, height: 16, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: B.shadow),
                    child: const Icon(Icons.power_settings_new, size: 8, color: B.g500)))),
            ]),
          ]),
          const SizedBox(height: 12),
          BloomSearch(hint: 'Cari pesanan, pelanggan, atau produk...', onChanged: o.setProductQuery),
        ])),
      // ===== Body =====
      Expanded(child: RefreshIndicator(color: B.dark,
        onRefresh: () async { await o.refreshDashboard(); await o.refreshOrders(); },
        child: ListView(padding: const EdgeInsets.fromLTRB(24, 16, 24, 110), children: [
          // Kartu pendapatan gradient
          Container(padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [B.dark, B.dark2]),
              borderRadius: BorderRadius.circular(16),
              boxShadow: const [BoxShadow(color: Color(0x332E1065), blurRadius: 16, offset: Offset(0, 8))]),
            child: Stack(children: [
              Positioned(right: -40, top: -40,
                child: Container(width: 128, height: 128, decoration: BoxDecoration(color: Colors.white.withOpacity(.05), shape: BoxShape.circle))),
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('TOTAL PENDAPATAN (BULAN INI)', style: bSans(size: 10, w: FontWeight.w500, color: B.light, ls: 1.5)),
                const SizedBox(height: 6),
                Text(rpSp(d.revenueTotal), style: bSerif(size: 30, color: Colors.white)),
                const SizedBox(height: 8),
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.green.withOpacity(.2), borderRadius: BorderRadius.circular(6)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.trending_up, size: 11, color: B.green300), const SizedBox(width: 4),
                    Text('${d.growthPct >= 0 ? '+' : ''}${d.growthPct}%', style: bSans(size: 10, w: FontWeight.w700, color: B.green300)),
                  ])),
              ]),
            ])),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _stat('PESANAN BARU', '${d.newOrders}', null)),
            const SizedBox(width: 16),
            Expanded(child: _stat('PRODUK AKTIF', '${d.activeProducts}',
              d.lowStock > 0 ? '${d.lowStock} stok menipis' : null)),
          ]),
          const SizedBox(height: 24),
          Row(children: [
            Text('Pesanan', style: bSerif(size: 18)),
            const Spacer(),
            GestureDetector(onTap: () => onNav(1),
              child: Text('LIHAT SEMUA', style: bSans(size: 10, w: FontWeight.w700, color: B.g500, ls: .5))),
          ]),
          const SizedBox(height: 12),
          SizedBox(height: 34, child: ListView(scrollDirection: Axis.horizontal, padding: EdgeInsets.zero, children: [
            for (final f in [('all', 'Semua'), ('new', 'Baru (${o.countNew})'), ('process', 'Diproses'), ('ship', 'Dikirim')])
              Padding(padding: const EdgeInsets.only(right: 8),
                child: BloomChip(label: f.$2, on: o.orderFilter == f.$1, onTap: () => o.setOrderFilter(f.$1))),
          ])),
          const SizedBox(height: 12),
          if (o.filteredOrders.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Column(children: [
                const Icon(Icons.receipt_long_outlined, size: 40, color: B.g300),
                const SizedBox(height: 8),
                Text('Belum ada pesanan', style: bSans(size: 12, color: B.g500)),
              ])))
          else
            ...o.filteredOrders.take(5).map((ord) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: BloomOrderCard(o: ord, onTap: () => showOwnerOrderSheet(context, ord.id)))),
        ]))),
    ]);
  }

  Widget _stat(String label, String value, String? warn) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
      border: Border.all(color: B.g100), boxShadow: B.shadow),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: bSans(size: 10, w: FontWeight.w700, color: B.g500, ls: .8)),
      const SizedBox(height: 4),
      Text(value, style: bSerif(size: 24)),
      if (warn != null) Padding(padding: const EdgeInsets.only(top: 4),
        child: Row(children: [
          const Icon(Icons.warning_amber_rounded, size: 10, color: B.orange), const SizedBox(width: 4),
          Text(warn, style: bSans(size: 9, w: FontWeight.w700, color: B.orange)),
        ])),
    ]));
}