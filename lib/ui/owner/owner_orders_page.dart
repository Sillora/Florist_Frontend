// lib/ui/owner/owner_orders_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../providers/owner_provider.dart';
import 'owner_widgets.dart';
import 'owner_order_sheet.dart';

class OwnerOrdersPage extends StatelessWidget {
  const OwnerOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OwnerProvider>();
    const chips = [
      ('all', 'Semua'),
      ('new', 'Baru'),
      ('process', 'Diproses'),
      ('ship', 'Dikirim'),
      ('done', 'Selesai'),
      ('cancel', 'Batal'),
    ];
    return Column(children: [
      Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)),
          boxShadow: B.shadow,
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Pesanan', style: bSerif(size: 26, style: FontStyle.italic)),
          const SizedBox(height: 4),
          Text('${o.orders.length} pesanan masuk ke toko Anda',
              style: bSans(size: 11, color: B.g500)),
          const SizedBox(height: 12),
          SizedBox(
            height: 30,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final c in chips)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: BloomChip(
                      label: c.$2,
                      on: o.orderFilter == c.$1,
                      onTap: () => o.setOrderFilter(c.$1),
                    ),
                  ),
              ],
            ),
          ),
        ]),
      ),
      Expanded(
        child: RefreshIndicator(
          color: B.dark,
          onRefresh: o.refreshOrders,
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
            itemCount: o.filteredOrders.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) => BloomOrderCard(
              o: o.filteredOrders[i],
              onTap: () => showOwnerOrderSheet(context, o.filteredOrders[i].id),
            ),
          ),
        ),
      ),
    ]);
  }
}