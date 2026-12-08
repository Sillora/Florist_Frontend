import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/env.dart';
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
import '../shared/order_bits.dart';
import '../shared/feedback.dart';
import 'client_modals.dart';

// ---------- PRODUCT SHEET ----------
Future<void> showProductSheet(BuildContext c, ProductModel p) => showModalBottomSheet(
  context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
  builder: (_) => _ProductSheet(product: p));

class _ProductSheet extends StatefulWidget {
  final ProductModel product; const _ProductSheet({required this.product});
  @override
  State<_ProductSheet> createState() => _ProductSheetState();
}
class _ProductSheetState extends State<_ProductSheet> {
  int vi = 0, qty = 1;
  @override
  Widget build(BuildContext context) {
    final p = context.v; final prod = widget.product;
    final vs = prod.variants;
    final unit = prod.basePrice + (vs.isNotEmpty ? vs[vi].priceDelta : 0);
    final fav = context.watch<CatalogProvider>().favorites.contains(prod.id);
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: sheetDeco(context),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(context), sheetHead(context, 'Detail Produk'),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
          Container(height: 120, decoration: BoxDecoration(borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(colors: [p.vSoft, p.roseSoft])),
            child: prod.imageUrl != null ? ClipRRect(borderRadius: BorderRadius.circular(16),
              child: Image.network(prod.imageUrl!, fit: BoxFit.cover, width: double.infinity))
              : Center(child: Icon(Icons.local_florist, size: 58, color: p.v600))),
          const SizedBox(height: 12),
          Row(children: [
            Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line)),
              child: Text(prod.categoryName.toUpperCase(), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: p.vInk))),
            const SizedBox(width: 9),
            Icon(Icons.star, size: 13, color: p.gold), const SizedBox(width: 3),
            Text(prod.ratingAvg.toStringAsFixed(1), style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.muted)),
            const SizedBox(width: 9),
            Text('${prod.soldCount} terjual', style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700, color: p.muted)),
            const Spacer(),
            GestureDetector(onTap: () => context.read<CatalogProvider>().toggleFav(prod.id),
              child: Icon(fav ? Icons.favorite : Icons.favorite_border, size: 20, color: fav ? p.rose : p.muted)),
          ]),
          const SizedBox(height: 8),
          Text(prod.name, style: AppTheme.disp(size: 20, color: p.ink)),
          const SizedBox(height: 4),
          Text(prod.description ?? '', style: TextStyle(fontSize: 12.5, height: 1.55, fontWeight: FontWeight.w600, color: p.muted)),
          const SizedBox(height: 14),
          if (vs.isNotEmpty) ...[
            Text('PILIH VARIAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
            const SizedBox(height: 6),
            Wrap(spacing: 8, runSpacing: 8, children: [for (var i = 0; i < vs.length; i++)
              GestureDetector(onTap: () => setState(() => vi = i),
                child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                  decoration: BoxDecoration(color: i == vi ? p.v600 : p.paper, borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: i == vi ? p.v600 : p.line, width: 1.5)),
                  child: Text('${vs[i].name}${vs[i].priceDelta > 0 ? ' · +${rp(vs[i].priceDelta)}' : ''}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: i == vi ? Colors.white : p.muted))))]),
            const SizedBox(height: 13),
          ],
          Text('JUMLAH', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          Row(children: [
            _qbtn(p, Icons.remove, () => setState(() => qty = qty > 1 ? qty - 1 : 1)),
            SizedBox(width: 40, child: Text('$qty', textAlign: TextAlign.center, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: p.ink))),
            _qbtn(p, Icons.add, () => setState(() => qty = qty < 20 ? qty + 1 : 20)),
          ]),
          const SizedBox(height: 13),
          Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(13)),
            child: Text('Kartu ucapan gratis disertakan pada setiap pesanan — tulis pesan Anda saat checkout.',
              style: TextStyle(fontSize: 12, height: 1.55, fontWeight: FontWeight.w700, color: p.goldInk))),
          const SizedBox(height: 14),
          VButton(block: true, icon: Icons.shopping_cart, label: 'Tambah ke Keranjang · ${rp(unit * qty)}', onPressed: () async {
            if (vs.isEmpty) { Toast.show(context, 'Produk belum punya varian', type: ToastType.warn); return; }
            await context.read<CartProvider>().add(prod.id, vs[vi].id, qty);
            if (context.mounted) { Navigator.pop(context);
              Toast.show(context, 'Ditambahkan ke keranjang', type: ToastType.success, action: 'Lihat', onAction: () => showCartSheet(context)); }
          }),
        ])),
      ]));
  }
  Widget _qbtn(Violet p, IconData ic, VoidCallback on) => GestureDetector(onTap: on,
    child: Container(width: 34, height: 34, decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(11)),
      child: Icon(ic, size: 16, color: p.vInk)));
}

// ---------- CART SHEET ----------
Future<void> showCartSheet(BuildContext c) async {
  await c.read<CartProvider>().fetch();
  if (!c.mounted) return;
  await showModalBottomSheet(context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
    builder: (_) => const _CartSheet());
}

class _CartSheet extends StatelessWidget {
  const _CartSheet();
  @override
  Widget build(BuildContext context) {
    final p = context.v; final cart = context.watch<CartProvider>().cart;
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: sheetDeco(context),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(context),
        sheetHead(context, 'Keranjang', trailing: cart.isEmpty ? null :
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: p.deliverBg, borderRadius: BorderRadius.circular(999)),
            child: Text('${cart.count} ITEM', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, color: p.deliverInk)))),
        Flexible(child: cart.isEmpty
          ? ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
              VEmpty(icon: Icons.shopping_cart_outlined, title: 'Keranjang masih kosong',
                msg: 'Yuk, pilih rangkaian bunga favorit Anda dari katalog.', action: 'Mulai Belanja',
                onAction: () => Navigator.pop(context))])
          : ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
              ...cart.items.map((it) => Container(margin: const EdgeInsets.only(bottom: 9),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(14), boxShadow: p.shadow),
                child: Row(children: [
                  Container(width: 40, height: 40, decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(12)),
                    child: Icon(Icons.local_florist, size: 18, color: p.vInk)),
                  const SizedBox(width: 11),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(it.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: p.ink)),
                    Text('${it.variantName} · ${rp(it.unitPrice)}', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: p.muted)),
                    const SizedBox(height: 6),
                    Row(children: [
                      _mini(p, Icons.remove, () async {
                        if (it.qty <= 1) { await context.read<CartProvider>().remove(it.id); }
                        else { await context.read<CartProvider>().setQty(it.id, it.qty - 1); }
                      }),
                      SizedBox(width: 26, child: Text('${it.qty}', textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.ink))),
                      _mini(p, Icons.add, () => context.read<CartProvider>().setQty(it.id, it.qty + 1)),
                      const SizedBox(width: 4),
                      GestureDetector(onTap: () => context.read<CartProvider>().remove(it.id),
                        child: Icon(Icons.delete_outline, size: 18, color: p.muted)),
                    ]),
                  ])),
                  Text(rp(it.lineTotal), style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: p.v600)),
                ]))),
              if (cart.shipping > 0) Container(margin: const EdgeInsets.only(top: 3), padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(13)),
                child: Text('Tambah ${rp(Env.freeShipMin - cart.subtotal)} lagi untuk mendapatkan GRATIS ongkir.',
                  style: TextStyle(fontSize: 12, height: 1.5, fontWeight: FontWeight.w700, color: p.goldInk))),
              const SizedBox(height: 12),
              Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
                child: FeeRows(rows: [('Subtotal', rp(cart.subtotal)), ('Ongkir', cart.shipping > 0 ? rp(cart.shipping) : 'GRATIS')],
                  total: ('Total', cart.total))),
              const SizedBox(height: 12),
              VButton(block: true, icon: Icons.arrow_forward, label: 'Lanjut ke Checkout',
                onPressed: () { Navigator.pop(context); showCheckoutModal(context); }),
            ])),
      ]));
  }
  Widget _mini(Violet p, IconData ic, VoidCallback on) => GestureDetector(onTap: on,
    child: Container(width: 26, height: 26, decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(9)),
      child: Icon(ic, size: 14, color: p.vInk)));
}

// ---------- WALLET (FLORIST PAY) ----------
Future<void> showWalletSheet(BuildContext c) async {
  await c.read<WalletProvider>().fetch();
  if (!c.mounted) return;
  await showModalBottomSheet(context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
    builder: (_) => const _WalletSheet());
}

class _WalletSheet extends StatelessWidget {
  const _WalletSheet();
  @override
  Widget build(BuildContext context) {
    final p = context.v; final w = context.watch<WalletProvider>();
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: sheetDeco(context),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(context), sheetHead(context, 'Florist Pay'),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
          Container(padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.hdrA, p.hdrC]), borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('SALDO TERSEDIA', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.6, color: p.v300)),
              const SizedBox(height: 6),
              CountUp(value: w.balance, fmt: rp, style: AppTheme.disp(size: 34, color: p.hdrInk)),
              const SizedBox(height: 4),
              Text('Bayar pesanan bunga lebih cepat tanpa input ulang.', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
            ])),
          const SizedBox(height: 14),
          VButton(label: 'Isi Saldo', icon: Icons.add, block: true, onPressed: () => _topup(context)),
          const SizedBox(height: 14),
          if (w.txs.isEmpty) const VEmpty(icon: Icons.receipt_long, title: 'Belum ada transaksi', msg: 'Isi saldo untuk mulai bertransaksi.')
          else ...w.txs.take(8).map((t) {
            final isIn = t.direction == 'in';
            return Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
              decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(13), boxShadow: p.shadow),
              child: Row(children: [
                Container(width: 32, height: 32, decoration: BoxDecoration(color: isIn ? p.greenSoft : p.roseSoft, borderRadius: BorderRadius.circular(10)),
                  child: Icon(isIn ? Icons.add : Icons.arrow_forward, size: 16, color: isIn ? p.greenInk : p.roseInk)),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(t.description, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink)),
                  Text(ago(t.createdAt), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: p.muted)),
                ])),
                Text('${isIn ? '+' : '−'}${rp(t.amount)}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: isIn ? p.greenInk : p.roseInk)),
              ]));
          }),
        ])),
      ]));
  }
  Future<void> _topup(BuildContext context) async {
    final p = context.v; final w = context.read<WalletProvider>();
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(context: context, barrierColor: const Color(0x8C140C26),
      builder: (c) => Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
        child: Container(width: 360, padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Isi Saldo', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
            Text('Saldo saat ini ${rp(w.balance)}. Minimum pengisian Rp10.000.',
              style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
            const SizedBox(height: 15),
            TextField(controller: ctrl, keyboardType: TextInputType.number,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
              decoration: InputDecoration(hintText: '0', filled: true, fillColor: p.paper,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)))),
            const SizedBox(height: 10),
            Wrap(spacing: 8, children: [
              _pill(p, 'Rp50.000', () => ctrl.text = '50000'),
              _pill(p, 'Rp100.000', () => ctrl.text = '100000'),
              _pill(p, 'Rp200.000', () => ctrl.text = '200000'),
            ]),
            const SizedBox(height: 16),
            VButton(label: 'Isi Sekarang', block: true, onPressed: () => Navigator.pop(c, true)),
          ])))));
    if (ok != true || !context.mounted) return;
    final amt = int.tryParse(ctrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    if (amt < Env.minTopup) { Toast.show(context, 'Minimum pengisian Rp10.000', type: ToastType.warn); return; }
    try { await w.topup(amt);
      if (context.mounted) Toast.show(context, 'Saldo bertambah ${rp(amt)}', type: ToastType.success); }
    catch (e) { if (context.mounted) Toast.show(context, e.toString(), type: ToastType.error); }
  }
  Widget _pill(Violet p, String l, VoidCallback on) => GestureDetector(onTap: on,
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line, width: 1.5)),
      child: Text(l, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.muted))));
}

// ---------- NOTIFS ----------
Future<void> showNotifsSheet(BuildContext c) => showModalBottomSheet(
  context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
  builder: (ctx) {
    final p = ctx.v; final o = ctx.read<OrdersProvider>();
    final notifs = o.orders.take(10).map((x) {
      final st = x.clientUi;
      final txt = st.name == 'deliver' ? 'Kurir sedang mengantar pesanan ${x.orderNo}.'
        : st.name == 'done' ? 'Pesanan ${x.orderNo} selesai diantar. Beri rating untuk Florist.'
        : st.name == 'cancelled' ? 'Pesanan ${x.orderNo} dibatalkan.'
        : 'Pesanan ${x.orderNo} · ${statusMetaLabel(st)}.';
      return (txt, x.deliveredAt ?? x.createdAt);
    }).toList();
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .8),
      decoration: sheetDeco(ctx),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(ctx), sheetHead(ctx, 'Notifikasi'),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
          if (notifs.isEmpty) const VEmpty(icon: Icons.notifications_none, title: 'Belum ada notifikasi', msg: 'Perkembangan pesanan Anda akan muncul di sini.')
          else ...notifs.map((n) => Container(margin: const EdgeInsets.only(bottom: 9),
            padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(13), boxShadow: p.shadow),
            child: Row(children: [
              Container(width: 32, height: 32, decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(10)),
                child: Icon(Icons.local_florist, size: 16, color: p.vInk)),
              const SizedBox(width: 11),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(n.$1, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink, height: 1.4)),
                Text(ago(n.$2), style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600, color: p.muted)),
              ])),
            ]))),
        ])),
      ]));
  });

String statusMetaLabel(dynamic st) => st.toString().split('.').last;

// ---------- HELP ----------
Future<void> showClientHelp(BuildContext c) => showModalBottomSheet(
  context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
  builder: (ctx) {
    final p = ctx.v;
    final steps = [(Icons.grid_view, '1 · Pilih bunga & masukkan keranjang', 'Jelajahi katalog, pilih varian dan jumlah. Ketuk ikon hati untuk menyimpan favorit.'),
      (Icons.shopping_cart, '2 · Checkout', 'Isi data penerima, alamat, jadwal pengantaran, dan kartu ucapan gratis. Bayar dengan Florist Pay, QRIS, atau COD.'),
      (Icons.storefront, '3 · Florist konfirmasi & merangkai', 'Pemilik toko menyetujui pesanan, merangkai bunga segar, lalu mengoper pesanan ke kurir.'),
      (Icons.pedal_bike, '4 · Kurir mengantar — lacak realtime', 'Pantau status di halaman Pesanan. Hubungi kurir atau florist langsung dari detail pesanan.')];
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .88),
      decoration: sheetDeco(ctx),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(ctx), sheetHead(ctx, 'Panduan Belanja'),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
          ...steps.map((s) => Padding(padding: const EdgeInsets.only(bottom: 18),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(width: 36, height: 36, decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(13)),
                child: Icon(s.$1, size: 18, color: p.vInk)),
              const SizedBox(width: 13),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.$2, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink)),
                const SizedBox(height: 3),
                Text(s.$3, style: TextStyle(fontSize: 12, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
              ])),
            ]))),
          Container(padding: const EdgeInsets.all(13), decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(13)),
            child: Text('Gratis ongkir untuk belanja minimal Rp150.000. Pembatalan sebelum bunga dioper ke kurir mengembalikan dana Florist Pay secara penuh. Setiap pesanan selesai menambah poin belanja Anda.',
              style: TextStyle(fontSize: 12, height: 1.55, fontWeight: FontWeight.w700, color: p.goldInk))),
          const SizedBox(height: 14),
          VButton(label: 'Mengerti', block: true, onPressed: () => Navigator.pop(ctx)),
        ])),
      ]));
  });

// ---------- EDIT PROFILE ----------
Future<void> showClientEditProfile(BuildContext c) => showDialog(
  context: c, barrierColor: const Color(0x8C140C26), builder: (_) => const _EditProfile());

class _EditProfile extends StatefulWidget {
  const _EditProfile();
  @override
  State<_EditProfile> createState() => _EditProfileState();
}
class _EditProfileState extends State<_EditProfile> {
  late final _name = TextEditingController(text: context.read<AuthProvider>().user?.name ?? '');
  late final _phone = TextEditingController(text: context.read<AuthProvider>().user?.phone ?? '');
  late final _addr = TextEditingController(text: context.read<SettingsProvider>().defaultAddress);
  bool busy = false;
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
      child: Container(width: 360, padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Edit Profil & Alamat', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
          Text('Alamat ini menjadi tujuan pengantaran default saat checkout.',
            style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
          const SizedBox(height: 15),
          _f(p, 'NAMA LENGKAP', _name), _f(p, 'TELEPON', _phone),
          Text('ALAMAT DEFAULT', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          TextField(controller: _addr, maxLines: 3, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
            decoration: InputDecoration(filled: true, fillColor: p.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)))),
          const SizedBox(height: 16),
          VButton(label: busy ? 'Menyimpan...' : 'Simpan Profil', block: true, onPressed: busy ? null : _save),
        ])))));
  }
  Widget _f(Violet p, String l, TextEditingController c) => Padding(padding: const EdgeInsets.only(bottom: 13),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(l, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
      const SizedBox(height: 6),
      TextField(controller: c, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
        decoration: InputDecoration(filled: true, fillColor: p.paper,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)))),
    ]));
  Future<void> _save() async {
    if (_name.text.trim().isEmpty) { Toast.show(context, 'Nama tidak boleh kosong', type: ToastType.warn); return; }
    setState(() => busy = true);
    try {
      await context.read<AuthProvider>().updateMe(name: _name.text.trim(), phone: _phone.text.trim());
      await context.read<SettingsProvider>().setAddress(_addr.text.trim());
      if (mounted) { Navigator.pop(context); Toast.show(context, 'Profil tersimpan', type: ToastType.success); }
    } catch (e) { if (mounted) Toast.show(context, e.toString(), type: ToastType.error); }
    finally { if (mounted) setState(() => busy = false); }
  }
}