import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/env.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/status_mapper.dart';
import '../../data/models/order.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../shared/violet_widgets.dart';
import '../shared/charts.dart';
import '../shared/feedback.dart';
import 'courier_overlays.dart';
import '../../core/services/feedback_service.dart';

class CourierHomePage extends StatelessWidget {
  final void Function(int) onNav;
  const CourierHomePage({super.key, required this.onNav});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final auth = context.watch<AuthProvider>();
    final s = context.watch<SettingsProvider>();
    final o = context.watch<OrdersProvider>();
    final name = auth.user?.name ?? 'Kurir';
    final q = o.query.toLowerCase();
    bool match(OrderModel x) => q.isEmpty || [x.orderNo, x.recipientName, x.productName, x.recipientAddress].join(' ').toLowerCase().contains(q);
    final offers = o.offers.where(match).toList();
    final act = o.courierActives.where(match).toList();

    return Column(children: [
      VHeader(child: Column(children: [
        Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withOpacity(.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.local_florist, size: 20, color: p.gold)),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Florist', style: AppTheme.disp(size: 23, style: FontStyle.italic, color: p.hdrInk)),
            Text('KURIR PENGANTARAN', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 2.6, color: p.v300)),
          ]),
          const Spacer(),
          HBtn(icon: s.sound ? Icons.volume_up : Icons.volume_off, onTap: () => s.setSound(!s.sound)),
          const SizedBox(width: 10),
          HBtn(icon: Icons.notifications_none, onTap: () => onNav(1)),
          const SizedBox(width: 10),
          VAvatar(text: initials(name), onTap: () => onNav(3)),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Halo, ${name.split(' ').first}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.v300)),
            const SizedBox(height: 2),
            Text(s.online ? 'Menerima orderan' : 'Shift nonaktif', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.hdrInk)),
          ]),
          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
            Text('HARI INI', style: TextStyle(fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700, color: p.v300)),
            const SizedBox(height: 2),
            Text(rp(o.todayEarn), style: AppTheme.disp(size: 22, color: p.hdrInk)),
          ]),
        ]),
      ])),
      Expanded(child: RefreshIndicator(color: p.v600, onRefresh: o.fetch,
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 64), children: [
          VQuickMenu(items: const [('orders', Icons.inventory_2_outlined, 'Orders'), ('stats', Icons.bar_chart, 'Stats'),
            ('wallet', Icons.account_balance_wallet_outlined, 'Dompet'), ('help', Icons.help_outline, 'Panduan')],
            onTap: (t) { if (t == 'orders') onNav(1); else if (t == 'stats') onNav(2);
              else if (t == 'wallet') showCourierWallet(context); else showCourierHelp(context); }),
          const SizedBox(height: 14),
          VSearch(hint: 'Cari pesanan, client, atau produk bunga...', value: o.query, onChanged: o.setQuery),
          const SizedBox(height: 16),
          if (!s.online) Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: p.slateSoft, borderRadius: BorderRadius.circular(16)),
            child: Row(children: [
              Icon(Icons.power_settings_new, color: p.slateInk), const SizedBox(width: 12),
              Expanded(child: Text('Shift Anda OFF. Aktifkan untuk menerima operan pesanan bunga dari Florist.',
                style: TextStyle(fontSize: 12.5, height: 1.4, fontWeight: FontWeight.w700, color: p.slateInk))),
              VButton(label: 'Nyalakan', small: true, onPressed: () => s.toggleShift()),
            ])),
          if (offers.isNotEmpty) ...[
            SectionHead(title: 'Operan Masuk', sub: '(${offers.length}) menunggu keputusan Anda'),
            ...offers.map((x) => _OfferCard(order: x)),
            const SizedBox(height: 6),
          ],
          SectionHead(title: 'Tugas Aktif', sub: act.isNotEmpty ? '(${act.length})' : null, link: 'Semua', onLink: () => onNav(1)),
          if (act.isEmpty)
            VEmpty(icon: Icons.local_florist_outlined, title: 'Belum ada tugas aktif',
              msg: s.online ? 'Operan yang Anda terima akan muncul di sini.' : 'Nyalakan shift ON untuk mulai menerima orderan.',
              action: 'Lihat Semua Orders', onAction: () => onNav(1))
          else GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,
              crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .72),
            itemCount: act.length, itemBuilder: (_, i) => _TaskCard(order: act[i])),
          if (o.todayDone.isNotEmpty) ...[
            const SizedBox(height: 16),
            GestureDetector(onTap: () => onNav(2), child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
              child: Row(children: [
                Container(width: 36, height: 36, decoration: BoxDecoration(color: p.greenSoft, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.check, size: 18, color: p.greenInk)),
                const SizedBox(width: 11),
                Expanded(child: Text.rich(TextSpan(children: [
                  TextSpan(text: '${o.todayDone.length} antar selesai', style: TextStyle(fontWeight: FontWeight.w700, color: p.greenInk, fontSize: 12.5)),
                  TextSpan(text: ' hari ini · ${rp(o.todayEarn)}', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink, fontSize: 12.5)),
                ]))),
                Icon(Icons.chevron_right, color: p.muted),
              ]))),
          ],
        ]))),
    ]);
  }
}

class _OfferCard extends StatelessWidget {
  final OrderModel order;
  const _OfferCard({required this.order});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final o = context.read<OrdersProvider>();
    final s = context.read<SettingsProvider>();
    return Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: p.offerBg, borderRadius: BorderRadius.circular(999)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.bolt, size: 14, color: p.offerInk), const SizedBox(width: 5),
              Text('OPERAN MASUK', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: .4, color: p.offerInk)),
            ])),
          CountdownRing(expiresAt: order.createdAt.add(const Duration(seconds: Env.offerTtlSeconds)), ttl: Env.offerTtlSeconds),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.storefront, size: 17, color: p.muted), const SizedBox(width: 8),
          Text(order.store?.name ?? 'Florist', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
          const SizedBox(width: 8), Icon(Icons.arrow_forward, size: 16, color: p.muted), const SizedBox(width: 8),
          Expanded(child: Text(order.recipientName, overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.muted))),
        ]),
        const SizedBox(height: 10),
        Container(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(13)),
          child: Row(children: [
            Container(width: 34, height: 34, decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(11)),
              child: Icon(Icons.local_florist, size: 19, color: p.v600)),
            const SizedBox(width: 9),
            Expanded(child: Text(order.productName, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.ink, height: 1.3))),
          ])),
        const SizedBox(height: 10),
        Row(children: [
          Icon(Icons.place, size: 15, color: p.muted), const SizedBox(width: 4),
          Text('${(order.distanceKm ?? 0).toStringAsFixed(1)} km', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.muted)),
          if (order.courierBonus > 0) ...[const SizedBox(width: 10),
            Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(999)),
              child: Text('+${rp(order.courierBonus)} bonus', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: p.goldInk)))],
          const Spacer(),
          Text(rp(order.earn), style: AppTheme.disp(size: 20, color: p.v600)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: VButton(label: 'Tolak', variant: VBtn.ghost, onPressed: () async {
            await o.decline(order.id); s.feedback.play(FbKind.click);
            if (context.mounted) Toast.show(context, 'Operan ditolak');
          })),
          const SizedBox(width: 9),
          Expanded(flex: 2, child: VButton(label: 'Terima Operan', icon: Icons.check, onPressed: () async {
            try { await o.accept(order.id); s.feedback.play(FbKind.success);
              if (context.mounted) Toast.show(context, 'Operan diterima: ${order.productName}', type: ToastType.success);
            } catch (e) { if (context.mounted) Toast.show(context, e.toString(), type: ToastType.error); }
          })),
        ]),
      ]));
  }
}

class _TaskCard extends StatelessWidget {
  final OrderModel order;
  const _TaskCard({required this.order});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final st = order.courierUi; final deliver = st == UiStatus.deliver;
    return Container(decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(onTap: () => showCourierDrawer(context, order.id),
          child: Container(padding: const EdgeInsets.all(12), color: p.vSoft,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                VStatusChip(status: st),
                Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999)),
                  child: Text('${(order.distanceKm ?? 0).toStringAsFixed(1)} km', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: p.vInk))),
              ]),
              const SizedBox(height: 8),
              Text(order.productName, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.ink, height: 1.35)),
            ]))),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(order.orderNo, style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: .6, color: p.muted)),
            const SizedBox(height: 3),
            Text(order.recipientName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
            const SizedBox(height: 2),
            Text(order.recipientAddress, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted)),
            const Spacer(),
            Row(children: [
              Text(rp(order.earn), style: AppTheme.disp(size: 16, color: p.v600)),
              const Spacer(),
              Text(ago(deliver ? order.pickedAt : order.arrangedAt ?? order.confirmedAt),
                style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w700, color: p.muted)),
            ]),
          ]))),
        GestureDetector(onTap: () { if (deliver) showPodModal(context, order); else showPickupModal(context, order); },
          child: Container(color: deliver ? p.rose : p.v600, padding: const EdgeInsets.symmetric(vertical: 11),
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(deliver ? 'Antar ke Client' : 'Ambil di Florist',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: .4)),
              const SizedBox(width: 6), const Icon(Icons.arrow_forward, size: 15, color: Colors.white),
            ]))),
      ]));
  }
}