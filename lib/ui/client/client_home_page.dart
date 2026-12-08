import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/catalog.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/catalog_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/wallet_provider.dart';
import '../shared/violet_widgets.dart';
import '../shared/feedback.dart';
import 'client_sheets.dart';
import 'client_modals.dart';

class ClientHomePage extends StatelessWidget {
  final void Function(int) onNav;
  const ClientHomePage({super.key, required this.onNav});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final auth = context.watch<AuthProvider>();
    final s = context.watch<SettingsProvider>();
    final cat = context.watch<CatalogProvider>();
    final ord = context.watch<OrdersProvider>();
    final wal = context.watch<WalletProvider>();
    final name = auth.user?.name ?? 'Andi';
    final act = ord.clientActives;
    final q = cat.query.toLowerCase();
    final list = q.isEmpty ? cat.bestSellers
        : cat.products.where((x) => (x.name + x.categoryName + (x.description ?? '')).toLowerCase().contains(q)).toList();
    final lastDone = ord.orders.where((o) => o.clientUi.name == 'done').toList()
      ..sort((a, b) => (b.deliveredAt ?? b.createdAt).compareTo(a.deliveredAt ?? a.createdAt));

    return Column(children: [
      VHeader(child: Column(children: [
        Row(children: [
          Container(width: 36, height: 36, decoration: BoxDecoration(color: Colors.white.withOpacity(.12), borderRadius: BorderRadius.circular(12)),
            child: Icon(Icons.local_florist, size: 20, color: p.gold)),
          const SizedBox(width: 9),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Florist', style: AppTheme.disp(size: 23, style: FontStyle.italic, color: p.hdrInk)),
            Text('BUNGA & HADIAH', style: TextStyle(fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 2.6, color: p.v300)),
          ]),
          const Spacer(),
          HBtn(icon: s.sound ? Icons.volume_up : Icons.volume_off, onTap: () => s.setSound(!s.sound)),
          const SizedBox(width: 10),
          HBtn(icon: Icons.notifications_none, onTap: () => showNotifsSheet(context)),
          const SizedBox(width: 10),
          VAvatar(text: initials(name), onTap: () => onNav(3)),
        ]),
        const SizedBox(height: 16),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Halo, ${name.split(' ').first}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: p.v300)),
            const SizedBox(height: 2),
            Text(act.isNotEmpty ? '${act.length} pesanan sedang diproses' : 'Mau kirim bunga ke siapa hari ini?',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: p.hdrInk)),
          ])),
          GestureDetector(onTap: () => showWalletSheet(context),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text('FLORIST PAY', style: TextStyle(fontSize: 10, letterSpacing: 1.4, fontWeight: FontWeight.w700, color: p.v300)),
              const SizedBox(height: 2),
              Text(rp(wal.balance), style: AppTheme.disp(size: 22, color: p.hdrInk)),
            ])),
        ]),
      ])),
      Expanded(child: RefreshIndicator(color: p.v600,
        onRefresh: () async { await cat.fetch(); await ord.fetch(); await wal.fetch(); },
        child: ListView(padding: const EdgeInsets.fromLTRB(16, 16, 16, 64), children: [
          VQuickMenu(items: const [('catalog', Icons.grid_view, 'Katalog'), ('orders', Icons.inventory_2_outlined, 'Pesanan'),
            ('wallet', Icons.account_balance_wallet_outlined, 'Dompet'), ('help', Icons.help_outline, 'Panduan')],
            onTap: (t) { if (t == 'catalog') onNav(1); else if (t == 'orders') onNav(2);
              else if (t == 'wallet') showWalletSheet(context); else showClientHelp(context); }),
          const SizedBox(height: 14),
          Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.hdrB, p.v600]),
              borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
            child: Row(children: [
              Container(width: 40, height: 40, decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(13)),
                child: Icon(Icons.local_offer, size: 20, color: p.gold)),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('Gratis Ongkir', style: AppTheme.disp(size: 15, color: Colors.white)),
                Text('Min. belanja Rp150.000 · kartu ucapan gratis di setiap pesanan',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.v300)),
              ])),
            ])),
          const SizedBox(height: 14),
          VSearch(hint: 'Cari mawar, buket wisuda, bunga papan...', value: cat.query, onChanged: cat.setQuery),
          const SizedBox(height: 16),
          if (act.isNotEmpty) GestureDetector(onTap: () => showClientOrderDrawer(context, act.first.id),
            child: Container(margin: const EdgeInsets.only(bottom: 14), padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
              decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
              child: Row(children: [
                Container(width: 36, height: 36, decoration: BoxDecoration(color: p.deliverBg, borderRadius: BorderRadius.circular(12)),
                  child: Icon(Icons.pedal_bike, size: 18, color: p.deliverInk)),
                const SizedBox(width: 11),
                Expanded(child: Text.rich(TextSpan(children: [
                  TextSpan(text: act.first.orderNo, style: TextStyle(fontWeight: FontWeight.w700, color: p.vInk, fontSize: 12.5)),
                  TextSpan(text: ' · lacak pesanan aktif', style: TextStyle(fontWeight: FontWeight.w700, color: p.ink, fontSize: 12.5)),
                ]))),
                Icon(Icons.chevron_right, color: p.muted),
              ]))),
          SectionHead(title: q.isEmpty ? 'Terlaris Minggu Ini' : 'Hasil Pencarian',
            sub: q.isNotEmpty ? '(${list.length})' : null, link: 'Semua', onLink: () => onNav(1)),
          if (list.isEmpty)
            const VEmpty(icon: Icons.search, title: 'Tidak ditemukan', msg: 'Coba kata kunci lain, misalnya "mawar", "wisuda", atau "papan".')
          else GridView.builder(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2,
              crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: .78),
            itemCount: list.length, itemBuilder: (_, i) => ProductCard(p: list[i])),
          if (lastDone.isNotEmpty) ...[
            const SizedBox(height: 16),
            GestureDetector(onTap: () => _reorder(context, lastDone.first),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
                child: Row(children: [
                  Container(width: 36, height: 36, decoration: BoxDecoration(color: p.greenSoft, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.refresh, size: 18, color: p.greenInk)),
                  const SizedBox(width: 11),
                  Expanded(child: Text.rich(TextSpan(children: [
                    const TextSpan(text: 'Pesan lagi? ', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5)),
                    TextSpan(text: '${lastDone.first.productName} · ${ago(lastDone.first.deliveredAt)}',
                      style: TextStyle(fontWeight: FontWeight.w700, color: p.ink, fontSize: 12.5)),
                  ]))),
                  Icon(Icons.chevron_right, color: p.muted),
                ]))),
          ],
        ]))),
    ]);
  }
  Future<void> _reorder(BuildContext context, dynamic order) async {
    final cart = context.read<CartProvider>();
    for (final it in order.items) {
      if (it.productId != null) {
        try { await cart.add(it.productId!, it.productId!, it.qty); } catch (_) {}
      }
    }
    if (context.mounted) { showCartSheet(context); Toast.show(context, 'Item dari ${order.orderNo} masuk ke keranjang', type: ToastType.success); }
  }
}

/// Kartu produk dipakai Home & Catalog (persis .task HTML client).
class ProductCard extends StatelessWidget {
  final ProductModel p;
  const ProductCard({super.key, required this.p});
  @override
  Widget build(BuildContext context) {
    final v = context.v;
    final cat = context.read<CatalogProvider>();
    final cart = context.read<CartProvider>();
    final fav = context.watch<CatalogProvider>().favorites.contains(p.id);
    return Container(decoration: BoxDecoration(color: v.card, borderRadius: BorderRadius.circular(18), boxShadow: v.shadow),
      clipBehavior: Clip.antiAlias,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        GestureDetector(onTap: () => showProductSheet(context, p),
          child: Container(padding: const EdgeInsets.all(12), color: v.vSoft,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: v.card, borderRadius: BorderRadius.circular(999)),
                  child: Text(p.categoryName.toUpperCase(), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: .4, color: v.vInk))),
                GestureDetector(onTap: () => cat.toggleFav(p.id),
                  child: Container(width: 28, height: 28, decoration: BoxDecoration(color: v.card, borderRadius: BorderRadius.circular(9)),
                    child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 15, color: fav ? v.rose : v.muted))),
              ]),
              const SizedBox(height: 8),
              if (p.imageUrl != null) ClipRRect(borderRadius: BorderRadius.circular(10),
                child: Image.network(p.imageUrl!, height: 64, width: double.infinity, fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Icon(Icons.local_florist, size: 40, color: v.v600.withOpacity(.4))))
              else Icon(Icons.local_florist, size: 40, color: v.v600.withOpacity(.4)),
              const SizedBox(height: 6),
              Text(p.name, maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: v.ink, height: 1.35)),
            ]))),
        Expanded(child: Padding(padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
          child: Row(children: [
            Text(rp(p.basePrice), style: AppTheme.disp(size: 15.5, color: v.v600)),
            const Spacer(),
            Icon(Icons.star, size: 12, color: v.gold), const SizedBox(width: 3),
            Text('${p.ratingAvg.toStringAsFixed(1)} · ${p.soldCount}',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: v.muted)),
          ]))),
        GestureDetector(onTap: () async {
          final vid = p.variants.isNotEmpty ? p.variants.first.id : null;
          if (vid == null) { Toast.show(context, 'Produk belum punya varian', type: ToastType.warn); return; }
          await cart.add(p.id, vid, 1);
          if (context.mounted) Toast.show(context, 'Ditambahkan ke keranjang', type: ToastType.success,
            action: 'Lihat', onAction: () => showCartSheet(context));
        }, child: Container(color: v.v600, padding: const EdgeInsets.symmetric(vertical: 11),
          child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.add, size: 15, color: Colors.white), SizedBox(width: 6),
            Text('Tambah', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: .4)),
          ]))),
      ]));
  }
}