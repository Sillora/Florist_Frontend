import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/status_mapper.dart';
import '../../providers/orders_provider.dart';
import '../shared/violet_widgets.dart';
import 'client_modals.dart';

class ClientOrdersPage extends StatelessWidget {
  const ClientOrdersPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final o = context.watch<OrdersProvider>();
    const filters = [('all', 'Semua'), ('pending', 'Menunggu'), ('arrange', 'Dirangkai'),
      ('deliver', 'Diantar'), ('done', 'Selesai'), ('cancelled', 'Batal')];
    final list = o.filtered;
    return Column(children: [
      VHeader(wm: Icons.local_florist_outlined, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Pesanan Saya', style: AppTheme.disp(size: 26, color: p.hdrInk)),
        const SizedBox(height: 4),
        Text('${o.orders.length} pesanan · ${o.clientActives.length} aktif',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
      ])),
      Padding(padding: const EdgeInsets.fromLTRB(16, 14, 16, 0), child: Column(children: [
        VSearch(hint: 'Cari ID, penerima, produk...', value: o.query, onChanged: o.setQuery),
        const SizedBox(height: 11),
        SizedBox(height: 40, child: ListView.separated(scrollDirection: Axis.horizontal,
          itemCount: filters.length, separatorBuilder: (_, __) => const SizedBox(width: 8),
          itemBuilder: (_, i) => VFilterChip(label: filters[i].$2, count: o.countBy(filters[i].$1),
            on: o.filter == filters[i].$1, onTap: () => o.setFilter(filters[i].$1)))),
      ])),
      Expanded(child: RefreshIndicator(color: p.v600, onRefresh: o.fetch,
        child: list.isEmpty
          ? ListView(padding: const EdgeInsets.all(16), children: const [VEmpty(icon: Icons.search, title: 'Tidak ada hasil', msg: 'Coba ubah kata kunci atau filter status.')])
          : ListView.separated(padding: const EdgeInsets.fromLTRB(16, 8, 16, 64),
              itemCount: list.length, separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final x = list[i]; final st = x.clientUi; final m = statusMeta[st]!;
                return Opacity(opacity: st == UiStatus.cancelled ? .72 : 1,
                  child: GestureDetector(onTap: () => showClientOrderDrawer(context, x.id),
                    child: Container(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
                      child: Row(children: [
                        Container(width: 42, height: 42, decoration: BoxDecoration(color: m.bg(p), borderRadius: BorderRadius.circular(14)),
                          child: Icon(m.icon, size: 20, color: m.ink(p))),
                        const SizedBox(width: 12),
                        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Row(children: [
                            Text(x.orderNo, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: .5, color: p.muted)),
                            const SizedBox(width: 7), VStatusChip(status: st),
                          ]),
                          const SizedBox(height: 2),
                          Text(x.productName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
                          const SizedBox(height: 2),
                          Text('Untuk ${x.recipientName} · ${x.itemCount} item', maxLines: 1, overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted)),
                        ])),
                        const SizedBox(width: 10),
                        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                          Text(rp(x.total), style: AppTheme.disp(size: 15, color: p.v600)),
                          const SizedBox(height: 3),
                          Text(ago(x.deliveredAt ?? x.cancelledAt ?? x.createdAt), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: p.muted)),
                        ]),
                      ]))));
              }))),
    ]);
  }
}