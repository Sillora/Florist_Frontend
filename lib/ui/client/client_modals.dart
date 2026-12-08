import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/status_mapper.dart';
import '../../data/models/order.dart';
import '../../data/services/order_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../core/services/feedback_service.dart';
import '../shared/violet_widgets.dart';
import '../shared/charts.dart';
import '../shared/order_bits.dart';
import '../shared/feedback.dart';

String formatSlot(DateTime d) =>
    '${sameDay(d, DateTime.now()) ? 'Hari ini' : 'Besok'} · ${fmtT(d)}';

// ================= CHECKOUT =================
Future<void> showCheckoutModal(BuildContext c) => showDialog(
      context: c,
      barrierColor: const Color(0x8C140C26),
      builder: (_) => const _Checkout(),
    );

class _Checkout extends StatefulWidget {
  const _Checkout();
  @override
  State<_Checkout> createState() => _CheckoutState();
}

class _CheckoutState extends State<_Checkout> {
  late final _name = TextEditingController(text: context.read<AuthProvider>().user?.name ?? '');
  late final _phone = TextEditingController(text: context.read<AuthProvider>().user?.phone ?? '');
  late final _addr = TextEditingController(text: context.read<SettingsProvider>().defaultAddress);
  final _card = TextEditingController();
  int _slot = 0;
  String _pay = 'WALLET';
  bool busy = false;

  static const _slots = [
    'Hari ini · 15.00–17.00',
    'Hari ini · 17.00–19.00',
    'Besok · 09.00–11.00',
    'Besok · 13.00–15.00',
  ];

  DateTime _slotDate() {
    final now = DateTime.now();
    switch (_slot) {
      case 0: return DateTime(now.year, now.month, now.day, 15);
      case 1: return DateTime(now.year, now.month, now.day, 17);
      case 2: return DateTime(now.year, now.month, now.day + 1, 9);
      default: return DateTime(now.year, now.month, now.day + 1, 13);
    }
  }

  InputDecoration _dec(Violet p, {String? hint}) => InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: p.muted, fontSize: 13),
        filled: true,
        fillColor: p.paper,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
      );

  Widget _f(Violet p, String l, TextEditingController c) => Padding(
        padding: const EdgeInsets.only(bottom: 13),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          TextField(controller: c, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink), decoration: _dec(p)),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final cart = context.watch<CartProvider>().cart;
    final w = context.watch<WalletProvider>();
    return Center(
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 380,
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Checkout', style: AppTheme.disp(size: 19, color: p.ink)),
              const SizedBox(height: 5),
              Text('Lengkapi data penerima. Ubah bila bunga dikirim sebagai hadiah untuk orang lain.',
                  style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
              const SizedBox(height: 15),
              _f(p, 'NAMA PENERIMA', _name),
              _f(p, 'TELEPON PENERIMA', _phone),
              Text('ALAMAT PENGANTARAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
              const SizedBox(height: 6),
              TextField(controller: _addr, maxLines: 2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink), decoration: _dec(p)),
              const SizedBox(height: 13),
              Text('JADWAL PENGANTARAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(13), border: Border.all(color: p.line, width: 1.5)),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<int>(
                    value: _slot, isExpanded: true, dropdownColor: p.card,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
                    items: [for (var i = 0; i < _slots.length; i++) DropdownMenuItem(value: i, child: Text(_slots[i]))],
                    onChanged: (v) => setState(() => _slot = v ?? 0),
                  ),
                ),
              ),
              const SizedBox(height: 13),
              Text('KARTU UCAPAN (GRATIS)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
              const SizedBox(height: 6),
              TextField(controller: _card, maxLines: 2, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
                  decoration: _dec(p, hint: 'Contoh: Selamat ulang tahun! Semoga bahagia selalu.')),
              const SizedBox(height: 13),
              Text('METODE PEMBAYARAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
              const SizedBox(height: 6),
              Wrap(spacing: 8, children: [
                for (final e in [('WALLET', 'Florist Pay'), ('QRIS', 'QRIS'), ('COD', 'COD')])
                  GestureDetector(
                    onTap: () => setState(() => _pay = e.$1),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                      decoration: BoxDecoration(
                        color: _pay == e.$1 ? p.v600 : p.paper,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: _pay == e.$1 ? p.v600 : p.line, width: 1.5),
                      ),
                      child: Text(e.$2, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: _pay == e.$1 ? Colors.white : p.muted)),
                    ),
                  ),
              ]),
              const SizedBox(height: 7),
              Text(
                _pay == 'WALLET' ? 'Saldo Anda ${rp(w.balance)}'
                    : _pay == 'QRIS' ? 'Pembayaran QRIS diproses instan.'
                    : 'Bayar tunai kepada kurir saat pesanan tiba.',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted),
              ),
              const SizedBox(height: 12),
              FeeRows(rows: [
                ('Subtotal (${cart.count} item)', rp(cart.subtotal)),
                ('Ongkir', cart.shipping > 0 ? rp(cart.shipping) : 'GRATIS'),
              ], total: ('Total', cart.total)),
              const SizedBox(height: 16),
              VButton(
                block: true,
                label: busy ? 'Memproses...' : '${_pay == 'COD' ? 'Buat Pesanan' : 'Bayar & Pesan'} · ${rp(cart.total)}',
                onPressed: busy ? null : _submit,
              ),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final cart = context.read<CartProvider>();
    final w = context.read<WalletProvider>();
    final o = context.read<OrdersProvider>();
    final s = context.read<SettingsProvider>();
    if (_name.text.trim().length < 2) { Toast.show(context, 'Nama penerima belum lengkap', type: ToastType.warn); return; }
    if (_phone.text.replaceAll(RegExp(r'\D'), '').length < 8) { Toast.show(context, 'Nomor telepon penerima tidak valid', type: ToastType.warn); return; }
    if (_addr.text.trim().length < 10) { Toast.show(context, 'Alamat pengantaran terlalu singkat', type: ToastType.warn); return; }
    if (_pay == 'WALLET' && cart.cart.total > w.balance) { Toast.show(context, 'Saldo tidak cukup — isi saldo atau pilih metode lain', type: ToastType.error); return; }
    setState(() => busy = true);
    try {
      final ord = await o.checkout({
        'name': _name.text.trim(), 'phone': _phone.text.trim(), 'addr': _addr.text.trim(),
        'slot': _slotDate(), 'card': _card.text.trim(), 'pay': _pay,
      });
      await cart.fetch();
      await w.fetch();
      s.feedback.play(FbKind.success);
      if (mounted) {
        Navigator.pop(context);
        PetalBurst.fire(context);
        Toast.show(context, 'Pesanan ${ord.orderNo} berhasil dibuat!', type: ToastType.success,
            action: 'Lacak', onAction: () => showClientOrderDrawer(context, ord.id));
      }
    } catch (e) {
      if (mounted) Toast.show(context, e.toString(), type: ToastType.error);
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }
}

// ================= ORDER DRAWER =================
Future<void> showClientOrderDrawer(BuildContext c, String id) async {
  OrderModel? full;
  try { full = await OrderService().detail(id); } catch (_) {}
  if (!c.mounted) return;
  final o = full ?? c.read<OrdersProvider>().find(id);
  if (o == null) return;
  await showModalBottomSheet(
    context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
    builder: (_) => _Drawer(order: o),
  );
}

class _Drawer extends StatelessWidget {
  final OrderModel order;
  const _Drawer({required this.order});

  Future<void> _tel(String ph) async {
    final u = Uri.parse('tel:$ph');
    if (await canLaunchUrl(u)) launchUrl(u);
  }

  Future<void> _maps(String a) async {
    final u = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(a)}');
    if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
  }

  Widget _card(Violet p, Widget child) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
        child: child,
      );

  Widget _head(Violet p, IconData ic, Color bg, Color fg, String t, String tag) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(children: [
          Container(width: 34, height: 34, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)), child: Icon(ic, size: 18, color: fg)),
          const SizedBox(width: 9),
          Expanded(child: Text(t, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink))),
          if (tag.isNotEmpty) Text(tag, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1, color: p.muted)),
        ]),
      );

  Widget _contact(Violet p, VoidCallback call, VoidCallback maps) => Padding(
        padding: const EdgeInsets.only(top: 11),
        child: Row(children: [
          Expanded(child: VButton(label: 'Hubungi', icon: Icons.phone, variant: VBtn.soft, small: true, onPressed: call)),
          const SizedBox(width: 8),
          Expanded(child: VButton(label: 'Maps', icon: Icons.map_outlined, variant: VBtn.soft, small: true, onPressed: maps)),
        ]),
      );

  Widget _banner(Violet p, Color bg, Color fg, IconData ic, String t, String sub) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
        child: Row(children: [
          Icon(ic, size: 17, color: fg),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: fg)),
            Text(sub, style: TextStyle(fontSize: 11.5, height: 1.45, fontWeight: FontWeight.w600, color: fg)),
          ])),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final st = order.clientUi;
    final o = context.read<OrdersProvider>();
    final s = context.read<SettingsProvider>();

    final body = <Widget>[];
    if (st == UiStatus.cancelled) {
      body.add(_banner(p, p.slateSoft, p.slateInk, Icons.close, 'Pesanan dibatalkan', order.cancelReason ?? ''));
    } else if (st == UiStatus.done) {
      body.add(_banner(p, p.doneBg, p.doneInk, Icons.check, 'Pesanan selesai',
          'Diterima ${fmtT(order.deliveredAt)} · ${order.ratingStars != null ? '★' * order.ratingStars! : 'Belum dinilai'}'));
    } else if (st == UiStatus.deliver) {
      body.add(_card(p, RoutePainter(km: order.distanceKm ?? 0, left: 'Florist', right: 'Tujuan')));
    }

    body.add(_card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _head(p, Icons.person_outline, p.roseSoft, p.roseInk, order.recipientName, 'PENERIMA'),
      Text(order.recipientAddress, style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
      _contact(p, () => _tel(order.recipientPhone), () => _maps(order.recipientAddress)),
    ])));

    if (order.courier != null && (st == UiStatus.deliver || st == UiStatus.done)) {
      body.add(_card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _head(p, Icons.pedal_bike, p.goldSoft, p.goldInk, order.courier!.name, 'KURIR'),
        Text('${order.courier!.plate ?? ''} · ${order.courier!.vehicle ?? ''}', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.muted)),
        Padding(padding: const EdgeInsets.only(top: 11),
            child: VButton(label: 'Hubungi Kurir', icon: Icons.phone, variant: VBtn.soft, small: true, block: true, onPressed: () => _tel(order.courier!.phone))),
      ])));
    }

    body.add(_card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _head(p, Icons.local_florist, p.goldSoft, p.goldInk, 'Item Pesanan', '${order.items.length} PRODUK'),
      const SizedBox(height: 8),
      FeeRows(rows: order.items.map((i) => ('${i.qty}× ${i.productName}${i.variantName != 'Standar' ? ' · ${i.variantName}' : ''}', rp(i.lineTotal))).toList()),
      if (order.cardMessage != null && order.cardMessage!.isNotEmpty)
        Container(margin: const EdgeInsets.only(top: 9), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
            decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(10)),
            child: Text('Kartu ucapan: "${order.cardMessage}"', style: TextStyle(fontSize: 12, height: 1.45, fontWeight: FontWeight.w700, color: p.goldInk))),
    ])));

    body.add(_card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _head(p, Icons.calendar_month, p.vSoft, p.vInk, 'Jadwal Pengantaran', ''),
      Text(order.scheduleSlot != null ? formatSlot(order.scheduleSlot!) : '-', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.muted)),
    ])));

    body.add(_card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _head(p, Icons.account_balance_wallet, p.vSoft, p.vInk, 'Pembayaran', ''),
      const SizedBox(height: 8),
      FeeRows(rows: [
        ('Metode', '${order.payLabel} · ${order.paymentStatus == 'paid' ? 'Lunas' : 'Bayar di tempat'}'),
        ('Subtotal', rp(order.subtotal)),
        ('Ongkir', order.shippingFee > 0 ? rp(order.shippingFee) : 'GRATIS'),
      ], total: ('Total', order.total)),
    ])));

    body.add(_card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      _head(p, Icons.schedule, p.vSoft, p.vInk, 'Perjalanan Pesanan', ''),
      const SizedBox(height: 10),
      VTimeline(steps: [
        ('Pesanan dibuat & dibayar', order.createdAt),
        ('Dikonfirmasi Florist', order.confirmedAt),
        ('Dirangkai & dioper ke kurir', order.arrangedAt),
        ('Diambil kurir, menuju lokasi', order.pickedAt),
        ('Tiba di tujuan', order.deliveredAt),
      ], cancelReason: order.cancelReason, cancelledAt: order.cancelledAt),
    ])));

    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: sheetDeco(context),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(context),
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 12), child: Row(children: [
          Expanded(child: Text(order.orderNo, style: AppTheme.disp(size: 19, color: p.ink))),
          VStatusChip(status: st),
          const SizedBox(width: 10),
          GestureDetector(onTap: () => Navigator.pop(context),
              child: Container(width: 32, height: 32, decoration: BoxDecoration(color: p.slateSoft, borderRadius: BorderRadius.circular(11)),
                  child: Icon(Icons.close, size: 16, color: p.slateInk))),
        ])),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 12), children: body)),
        Container(
          padding: EdgeInsets.fromLTRB(18, 12, 18, 16 + MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(color: p.paper, border: Border(top: BorderSide(color: p.line))),
          child: _footer(context, p, st, o, s),
        ),
      ]),
    );
  }

  Widget _footer(BuildContext c, Violet p, UiStatus st, OrdersProvider o, SettingsProvider s) {
    if (st == UiStatus.pending || st == UiStatus.arrange) {
      return Row(children: [
        Expanded(child: VButton(label: 'Florist', icon: Icons.phone, variant: VBtn.soft, onPressed: () => _tel(order.store?.phone ?? ''))),
        const SizedBox(width: 8),
        Expanded(child: VButton(label: 'Batalkan', icon: Icons.close, variant: VBtn.ghost, onPressed: () => _cancel(c, o))),
      ]);
    }
    if (st == UiStatus.deliver) {
      return VButton(label: 'Hubungi Kurir', icon: Icons.phone, block: true, onPressed: () => _tel(order.courier?.phone ?? ''));
    }
    if (st == UiStatus.done) {
      return Row(children: [
        Expanded(child: VButton(label: order.ratingStars != null ? 'Dinilai ${order.ratingStars}/5' : 'Beri Rating',
            icon: Icons.star, variant: VBtn.soft, onPressed: order.ratingStars != null ? null : () => _rate(c, o, s))),
        const SizedBox(width: 8),
        Expanded(child: VButton(label: 'Pesan Lagi', icon: Icons.refresh, onPressed: () => Navigator.pop(c))),
      ]);
    }
    return VButton(label: 'Pesan Lagi', icon: Icons.refresh, block: true, onPressed: () => Navigator.pop(c));
  }

  Future<void> _cancel(BuildContext c, OrdersProvider o) async {
    final ok = await showConfirm(c, title: 'Batalkan pesanan?',
        msg: 'Pesanan ${order.orderNo} akan dibatalkan.${order.paymentMethod == 'WALLET' && order.paymentStatus == 'paid' ? ' Dana ${rp(order.total)} dikembalikan ke saldo Florist Pay.' : ''}',
        label: 'Ya, Batalkan', danger: true);
    if (!ok || !c.mounted) return;
    try {
      await o.cancel(order.id, 'Dibatalkan pengguna');
      if (c.mounted) { Navigator.pop(c); Toast.show(c, 'Pesanan dibatalkan'); }
    } catch (e) {
      if (c.mounted) Toast.show(c, e.toString(), type: ToastType.error);
    }
  }

  Future<void> _rate(BuildContext c, OrdersProvider o, SettingsProvider s) async {
    final stars = await showDialog<int>(context: c, barrierColor: const Color(0x8C140C26), builder: (_) => _Rate(orderNo: order.orderNo));
    if (stars == null || !c.mounted) return;
    try {
      await o.rate(order.id, stars);
      s.feedback.play(FbKind.success);
      if (c.mounted) { PetalBurst.fire(c); Toast.show(c, 'Terima kasih! Penilaian $stars/5 tersimpan', type: ToastType.success); }
    } catch (e) {
      if (c.mounted) Toast.show(c, e.toString(), type: ToastType.error);
    }
  }
}

// ================= RATE =================
class _Rate extends StatefulWidget {
  final String orderNo;
  const _Rate({required this.orderNo});
  @override
  State<_Rate> createState() => _RateState();
}

class _RateState extends State<_Rate> {
  int val = 0;
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(
      child: Material(
        color: p.card,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          width: 340,
          padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('Beri Rating', style: AppTheme.disp(size: 19, color: p.ink)),
            const SizedBox(height: 5),
            Text('Bagaimana kualitas rangkaian & pengantaran pesanan ${widget.orderNo}?',
                textAlign: TextAlign.center, style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
            const SizedBox(height: 10),
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 1; i <= 5; i++)
                GestureDetector(onTap: () => setState(() => val = i),
                    child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Icon(Icons.star, size: 30, color: i <= val ? p.gold : p.line))),
            ]),
            const SizedBox(height: 16),
            VButton(label: 'Kirim Penilaian', block: true, onPressed: val == 0 ? null : () => Navigator.pop(context, val)),
          ]),
        ),
      ),
    );
  }
}