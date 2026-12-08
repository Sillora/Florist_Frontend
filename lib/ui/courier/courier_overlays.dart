import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/env.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/status_mapper.dart';
import '../../data/models/order.dart';
import '../../data/services/order_service.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/wallet_provider.dart';
import '../../providers/courier_provider.dart';
import '../../core/services/feedback_service.dart';
import '../shared/violet_widgets.dart';
import '../shared/charts.dart';
import '../shared/order_bits.dart';
import '../shared/feedback.dart';

Future<void> showCourierDrawer(BuildContext context, String id) async {
  OrderModel? full;
  try { full = await OrderService().detail(id); } catch (_) {}
  if (!context.mounted) return;
  final o = full ?? context.read<OrdersProvider>().find(id);
  if (o == null) return;
  await showModalBottomSheet(context: context, isScrollControlled: true,
    backgroundColor: Colors.transparent, builder: (_) => _Drawer(order: o));
}

class _Drawer extends StatelessWidget {
  final OrderModel order;
  const _Drawer({required this.order});
  Future<void> _tel(String ph) async { final u = Uri.parse('tel:$ph'); if (await canLaunchUrl(u)) launchUrl(u); }
  Future<void> _maps(String a) async {
    final u = Uri.parse('https://www.google.com/maps/search/?api=1&query=${Uri.encodeComponent(a)}');
    if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
  }
  @override
  Widget build(BuildContext context) {
    final p = context.v; final st = order.courierUi;
    final o = context.read<OrdersProvider>(); final s = context.read<SettingsProvider>();
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: sheetDeco(context),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(context),
        Padding(padding: const EdgeInsets.fromLTRB(18, 8, 18, 12), child: Row(children: [
          Expanded(child: Text(order.orderNo, style: AppTheme.disp(size: 19, color: p.ink))),
          VStatusChip(status: st), const SizedBox(width: 10),
          GestureDetector(onTap: () => Navigator.pop(context), child: Container(width: 32, height: 32,
            decoration: BoxDecoration(color: p.slateSoft, borderRadius: BorderRadius.circular(11)),
            child: Icon(Icons.close, size: 16, color: p.slateInk))),
        ])),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 12), children: [
          if (order.issue != null && order.issue!.resolvedAt == null)
            Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(color: p.issueBg, borderRadius: BorderRadius.circular(14)),
              child: Row(children: [Icon(Icons.warning_amber, size: 17, color: p.issueInk), const SizedBox(width: 10),
                Expanded(child: Text('Kendala: ${order.issue!.type}${order.issue!.note != null ? ' — ${order.issue!.note}' : ''}',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.issueInk)))])),
          _card(p, RoutePainter(km: order.distanceKm ?? 0)),
          _card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _head(p, Icons.storefront, p.vSoft, p.vInk, order.store?.name ?? 'Florist', 'OWNER / PICKUP'),
            Text(order.store?.address ?? '-', style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
            _contact(p, () => _tel(order.store?.phone ?? ''), () => _maps(order.store?.address ?? '')),
          ])),
          _card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _head(p, Icons.person_outline, p.roseSoft, p.roseInk, order.recipientName, 'CLIENT / DROP'),
            Text(order.recipientAddress, style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
            if (order.addressNote != null && order.addressNote!.isNotEmpty)
              Container(margin: const EdgeInsets.only(top: 9), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(10)),
                child: Text(order.addressNote!, style: TextStyle(fontSize: 12, height: 1.45, fontWeight: FontWeight.w700, color: p.goldInk))),
            _contact(p, () => _tel(order.recipientPhone), () => _maps(order.recipientAddress)),
          ])),
          _card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _head(p, Icons.local_florist, p.goldSoft, p.goldInk, order.productName, ''),
            Container(margin: const EdgeInsets.only(top: 2), padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(10)),
              child: Text('Jaga rangkaian tetap tegak & hindari panas langsung. Serah terima memakai kode ${order.code}.',
                style: TextStyle(fontSize: 12, height: 1.45, fontWeight: FontWeight.w700, color: p.goldInk))),
          ])),
          _card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _head(p, Icons.account_balance_wallet, p.vSoft, p.vInk, 'Rincian Fee', ''),
            const SizedBox(height: 8),
            FeeRows(rows: [('Ongkir dasar', rp(order.shippingFee)),
              if (order.courierBonus > 0) ('Bonus', rp(order.courierBonus))], total: ('Total diterima', order.earn)),
          ])),
          _card(p, Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _head(p, Icons.schedule, p.vSoft, p.vInk, 'Perjalanan Pesanan', ''),
            const SizedBox(height: 10),
            VTimeline(steps: [('Client memesan bunga', order.createdAt),
              ('Florist menerima & merangkai', order.confirmedAt),
              ('Pesanan dioper ke kurir', order.arrangedAt ?? order.confirmedAt),
              ('Kurir menerima operan', order.arrangedAt),
              ('Diambil di toko Florist', order.pickedAt),
              ('Selesai diantar ke client', order.deliveredAt)],
              cancelReason: order.cancelReason, cancelledAt: order.cancelledAt),
          ])),
        ])),
        Container(padding: EdgeInsets.fromLTRB(18, 12, 18, 16 + MediaQuery.of(context).padding.bottom),
          decoration: BoxDecoration(color: p.paper, border: Border(top: BorderSide(color: p.line))),
          child: _footer(context, p, st, o, s)),
      ]));
  }
  Widget _footer(BuildContext c, Violet p, UiStatus st, OrdersProvider o, SettingsProvider s) {
    switch (st) {
      case UiStatus.offer:
        return Row(children: [
          Expanded(child: VButton(label: 'Tolak', variant: VBtn.ghost, onPressed: () async {
            await o.decline(order.id); if (c.mounted) { Navigator.pop(c); Toast.show(c, 'Operan ditolak'); } })),
          const SizedBox(width: 9),
          Expanded(flex: 2, child: VButton(label: 'Terima Operan', icon: Icons.check, onPressed: () async {
            await o.accept(order.id); s.feedback.play(FbKind.success);
            if (c.mounted) { Navigator.pop(c); Toast.show(c, 'Operan diterima', type: ToastType.success); } })),
        ]);
      case UiStatus.pickup:
        return Column(children: [
          VButton(label: 'Konfirmasi Ambil di Florist', icon: Icons.storefront, block: true, onPressed: () => showPickupModal(c, order)),
          const SizedBox(height: 9),
          Row(children: [
            Expanded(child: VButton(label: 'Scan Kode', icon: Icons.qr_code_scanner, variant: VBtn.soft, small: true, onPressed: () => showScannerModal(c, order))),
            const SizedBox(width: 8),
            Expanded(child: VButton(label: 'Lapor', icon: Icons.warning_amber, variant: VBtn.ghost, small: true, onPressed: () => showIssueModal(c, order))),
            const SizedBox(width: 8),
            Expanded(child: VButton(label: 'Batalkan', icon: Icons.close, variant: VBtn.ghost, small: true, onPressed: () => _cancel(c, o))),
          ]),
        ]);
      case UiStatus.deliver:
        return Column(children: [
          VButton(label: 'Selesaikan Pengantaran', icon: Icons.check, block: true, bg: p.rose, onPressed: () => showPodModal(c, order)),
          const SizedBox(height: 9),
          Row(children: [
            Expanded(child: VButton(label: 'Lapor Kendala', icon: Icons.warning_amber, variant: VBtn.ghost, small: true, onPressed: () => showIssueModal(c, order))),
            const SizedBox(width: 8),
            Expanded(child: VButton(label: 'Batalkan', icon: Icons.close, variant: VBtn.ghost, small: true, onPressed: () => _cancel(c, o))),
          ]),
        ]);
      case UiStatus.done:
        return Container(padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.greenSoft, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [Icon(Icons.check, color: p.greenInk), const SizedBox(width: 12),
            Expanded(child: Text('Diterima oleh ${order.receiverName ?? 'Client'} · ${fmtT(order.deliveredAt)} · +${rp(order.earn)}',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.greenInk)))]));
      default:
        return Container(padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: p.slateSoft, borderRadius: BorderRadius.circular(16)),
          child: Row(children: [Icon(Icons.close, color: p.slateInk), const SizedBox(width: 12),
            Expanded(child: Text(order.cancelReason ?? 'Pesanan dibatalkan',
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.slateInk)))]));
    }
  }
  Future<void> _cancel(BuildContext c, OrdersProvider o) async {
    final ok = await showConfirm(c, title: 'Batalkan tugas?',
      msg: 'Pesanan ${order.orderNo} akan dibatalkan dan dikembalikan ke Florist.', label: 'Ya, Batalkan', danger: true);
    if (!ok || !c.mounted) return;
    try { await o.cancel(order.id, 'Dibatalkan kurir');
      if (c.mounted) { Navigator.pop(c); Toast.show(c, 'Tugas dibatalkan'); } }
    catch (e) { if (c.mounted) Toast.show(c, e.toString(), type: ToastType.error); }
  }
  Widget _card(Violet p, Widget c) => Container(margin: const EdgeInsets.only(bottom: 12), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow), child: c);
  Widget _head(Violet p, IconData ic, Color bg, Color fg, String t, String tag) => Padding(padding: const EdgeInsets.only(bottom: 8),
    child: Row(children: [
      Container(width: 34, height: 34, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(11)), child: Icon(ic, size: 18, color: fg)),
      const SizedBox(width: 9),
      Expanded(child: Text(t, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: p.ink))),
      if (tag.isNotEmpty) Text(tag, style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1, color: p.muted)),
    ]));
  Widget _contact(Violet p, VoidCallback call, VoidCallback maps) => Padding(padding: const EdgeInsets.only(top: 11),
    child: Row(children: [
      Expanded(child: VButton(label: 'Hubungi', icon: Icons.phone, variant: VBtn.soft, small: true, onPressed: call)),
      const SizedBox(width: 8),
      Expanded(child: VButton(label: 'Maps', icon: Icons.map_outlined, variant: VBtn.soft, small: true, onPressed: maps)),
    ]));
}

// ---------- PICKUP ----------
Future<void> showPickupModal(BuildContext c, OrderModel o) =>
  showDialog(context: c, barrierColor: const Color(0x8C140C26), builder: (_) => _Pickup(order: o));

class _Pickup extends StatefulWidget {
  final OrderModel order; const _Pickup({required this.order});
  @override
  State<_Pickup> createState() => _PickupState();
}
class _PickupState extends State<_Pickup> {
  bool c1 = false, c2 = false, busy = false;
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
      child: Container(width: 360, padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Ambil di Florist', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
          Text('Tunjukkan kode ini ke owner Florist, atau scan QR serah terima.',
            style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
          const SizedBox(height: 15),
          Container(width: double.infinity, padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(16)),
            child: Column(children: [
              Text('KODE SERAH TERIMA', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.4, color: p.vInk)),
              const SizedBox(height: 6),
              Text(widget.order.code, style: AppTheme.disp(size: 32, color: p.v600, ls: 3)),
              const SizedBox(height: 10),
              VButton(label: 'Salin Kode', icon: Icons.copy, variant: VBtn.soft, small: true, onPressed: () {
                Clipboard.setData(ClipboardData(text: widget.order.code));
                Toast.show(context, 'Kode ${widget.order.code} disalin', type: ToastType.success);
              }),
            ])),
          const SizedBox(height: 14),
          _chk(p, 'Rangkaian sesuai pesanan client', c1, (v) => setState(() => c1 = v)),
          _chk(p, 'Kondisi bunga baik & kemasan aman', c2, (v) => setState(() => c2 = v)),
          const SizedBox(height: 7),
          Row(children: [
            Expanded(child: VButton(label: 'Scan', icon: Icons.qr_code_scanner, variant: VBtn.ghost,
              onPressed: () { Navigator.pop(context); showScannerModal(context, widget.order); })),
            const SizedBox(width: 9),
            Expanded(child: VButton(label: busy ? 'Memproses...' : 'Konfirmasi Ambil',
              onPressed: (c1 && c2 && !busy) ? _go : null)),
          ]),
        ]))));
  }
  Future<void> _go() async {
    setState(() => busy = true);
    final o = context.read<OrdersProvider>(); final s = context.read<SettingsProvider>();
    try { await o.pickup(widget.order.id); s.feedback.play(FbKind.success);
      if (mounted) { Navigator.pop(context); Toast.show(context, 'Bunga diambil dari Florist — antar ke ${widget.order.recipientName}', type: ToastType.success); } }
    catch (e) { if (mounted) Toast.show(context, e.toString(), type: ToastType.error); }
    finally { if (mounted) setState(() => busy = false); }
  }
  Widget _chk(Violet p, String l, bool v, ValueChanged<bool> on) => GestureDetector(onTap: () => on(!v),
    child: Container(margin: const EdgeInsets.only(bottom: 9), padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 11),
      decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(13), border: Border.all(color: p.line, width: 1.5)),
      child: Row(children: [
        Icon(v ? Icons.check_box : Icons.check_box_outline_blank, size: 20, color: v ? p.v600 : p.muted),
        const SizedBox(width: 10),
        Expanded(child: Text(l, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: p.ink))),
      ])));
}

// ---------- POD ----------
Future<void> showPodModal(BuildContext c, OrderModel o) =>
  showDialog(context: c, barrierColor: const Color(0x8C140C26), builder: (_) => _Pod(order: o));

class _Pod extends StatefulWidget {
  final OrderModel order; const _Pod({required this.order});
  @override
  State<_Pod> createState() => _PodState();
}
class _PodState extends State<_Pod> {
  String? recv; File? photo; final _note = TextEditingController(); bool busy = false;
  static const _recvs = ['Client langsung', 'Keluarga', 'Resepsionis', 'Security'];
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
      child: Container(width: 360, padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Bukti Pengiriman', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
          Text('Pesanan ${widget.order.orderNo} untuk ${widget.order.recipientName}. Pilih penerima & ambil foto serah terima.',
            style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
          const SizedBox(height: 15),
          Text('PENERIMA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: _recvs.map((r) {
            final on = recv == r;
            return GestureDetector(onTap: () => setState(() => recv = r),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(color: on ? p.v600 : p.paper, borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: on ? p.v600 : p.line, width: 1.5)),
                child: Text(r, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.white : p.muted))));
          }).toList()),
          const SizedBox(height: 13),
          GestureDetector(onTap: () async {
            final x = await ImagePicker().pickImage(source: ImageSource.camera, imageQuality: 80);
            if (x != null) setState(() => photo = File(x.path));
          }, child: Container(height: 110, width: double.infinity,
            decoration: BoxDecoration(color: photo != null ? p.vSoft : p.paper, borderRadius: BorderRadius.circular(14),
              border: Border.all(color: photo != null ? p.green : p.line, width: 1.5)),
            child: photo != null ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(photo!, fit: BoxFit.cover))
              : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.camera_alt, size: 26, color: p.muted), const SizedBox(height: 6),
                  Text('Ketuk untuk ambil foto serah terima', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.muted))]))),
          const SizedBox(height: 13),
          Text('CATATAN (OPSIONAL)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          TextField(controller: _note, maxLines: 3, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
            decoration: InputDecoration(hintText: 'Contoh: dititipkan ke resepsionis, rangkaian utuh.',
              hintStyle: TextStyle(color: p.muted, fontSize: 13), filled: true, fillColor: p.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)))),
          const SizedBox(height: 16),
          VButton(block: true, label: busy ? 'Mengirim...' : 'Selesaikan Pengantaran · +${rp(widget.order.earn)}',
            onPressed: (recv != null && !busy) ? _go : null),
        ])))));
  }
  Future<void> _go() async {
    setState(() => busy = true);
    final o = context.read<OrdersProvider>(); final s = context.read<SettingsProvider>(); final w = context.read<WalletProvider>();
    try { await o.pod(widget.order.id, receiver: recv!, note: _note.text, photo: photo); await w.fetch();
      s.feedback.play(FbKind.success);
      if (mounted) { Navigator.pop(context); PetalBurst.fire(context);
        Toast.show(context, 'Selesai! +${rp(widget.order.earn)} masuk ke Dompet', type: ToastType.success); } }
    catch (e) { if (mounted) Toast.show(context, e.toString(), type: ToastType.error); }
    finally { if (mounted) setState(() => busy = false); }
  }
}

// ---------- SCANNER ----------
Future<void> showScannerModal(BuildContext c, OrderModel? o) =>
  showDialog(context: c, barrierColor: const Color(0x8C140C26), builder: (_) => _Scanner(order: o));

class _Scanner extends StatefulWidget {
  final OrderModel? order; const _Scanner({this.order});
  @override
  State<_Scanner> createState() => _ScannerState();
}
class _ScannerState extends State<_Scanner> with SingleTickerProviderStateMixin {
  final _code = TextEditingController();
  late final _laser = AnimationController(vsync: this, duration: const Duration(milliseconds: 2200))..repeat(reverse: true);
  bool busy = false;
  @override
  void dispose() { _laser.dispose(); _code.dispose(); super.dispose(); }
  Future<void> _go(String code) async {
    final c = code.trim().toUpperCase(); if (c.isEmpty) return;
    setState(() => busy = true);
    final o = context.read<OrdersProvider>(); final s = context.read<SettingsProvider>();
    OrderModel? t = widget.order;
    if (t == null || t.code.toUpperCase() != c) {
      t = o.orders.cast<OrderModel?>().firstWhere((x) => x!.code.toUpperCase() == c, orElse: () => null);
    }
    try {
      if (t != null) { await o.verifyCode(t.id, c); s.feedback.play(FbKind.success);
        if (mounted) { Navigator.pop(context);
          if (t.courierUi == UiStatus.pickup) showPickupModal(context, t);
          else Toast.show(context, 'Paket sudah diambil — lanjut antar ke client'); } }
      else { s.feedback.play(FbKind.error);
        if (mounted) Toast.show(context, 'Kode tidak dikenali. Periksa kode pada detail tugas.', type: ToastType.error); }
    } catch (e) { s.feedback.play(FbKind.error); if (mounted) Toast.show(context, e.toString(), type: ToastType.error); }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(child: Material(color: const Color(0xFF171226), borderRadius: BorderRadius.circular(22),
      child: Container(width: 360, padding: const EdgeInsets.all(20),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Scan Serah Terima', style: AppTheme.disp(size: 19, color: Colors.white)), const SizedBox(height: 5),
          const Text('Arahkan kamera ke QR dari Florist, atau ketik kode manual.',
            style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: Color(0xFFADA4C6))),
          const SizedBox(height: 14),
          Container(height: 190, decoration: BoxDecoration(color: const Color(0xFF0F0B1C), borderRadius: BorderRadius.circular(16)),
            child: Stack(children: [
              const Center(child: Icon(Icons.local_florist, size: 64, color: Color(0xFF3B2364))),
              ..._corners(p),
              AnimatedBuilder(animation: _laser, builder: (_, __) => Positioned(left: 22, right: 22,
                top: 24 + _laser.value * 138,
                child: Container(height: 2, decoration: BoxDecoration(color: p.v300,
                  boxShadow: [BoxShadow(color: p.v300.withOpacity(.7), blurRadius: 14, spreadRadius: 2)])))),
            ])),
          const SizedBox(height: 14),
          const Text('KODE MANUAL', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: Color(0xFFADA4C6))),
          const SizedBox(height: 6),
          TextField(controller: _code, textCapitalization: TextCapitalization.characters, textAlign: TextAlign.center, maxLength: 7,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, letterSpacing: 2, fontSize: 16),
            decoration: InputDecoration(counterText: '', hintText: 'FL-XXXX',
              hintStyle: const TextStyle(color: Color(0xFF5B4A80)), filled: true, fillColor: const Color(0xFF0F0B1C),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFF3B2364), width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: const BorderSide(color: Color(0xFF3B2364), width: 1.5)))),
          const SizedBox(height: 10),
          Row(children: [
            Expanded(child: VButton(label: 'Scan Otomatis', icon: Icons.bolt, variant: VBtn.soft, onPressed: () {
              final o = widget.order ?? context.read<OrdersProvider>().orders.cast<OrderModel?>()
                .firstWhere((x) => x!.courierUi == UiStatus.pickup, orElse: () => null);
              if (o == null) { Toast.show(context, 'Tidak ada tugas pada tahap ambil'); return; }
              _code.text = o.code; Future.delayed(const Duration(milliseconds: 550), () => _go(o.code));
            })),
            const SizedBox(width: 9),
            Expanded(child: VButton(label: busy ? '...' : 'Proses Kode', onPressed: busy ? null : () => _go(_code.text))),
          ]),
        ]))));
  }
  List<Widget> _corners(Violet p) {
    Widget c({double? top, double? bottom, double? left, double? right, required bool tl, tr, bl, br}) =>
      Positioned(top: top, bottom: bottom, left: left, right: right,
        child: Container(width: 26, height: 26, decoration: BoxDecoration(
          border: Border(
            top: (tl || tr) ? BorderSide(color: p.v300, width: 3) : BorderSide.none,
            bottom: (bl || br) ? BorderSide(color: p.v300, width: 3) : BorderSide.none,
            left: (tl || bl) ? BorderSide(color: p.v300, width: 3) : BorderSide.none,
            right: (tr || br) ? BorderSide(color: p.v300, width: 3) : BorderSide.none),
          borderRadius: BorderRadius.only(
            topLeft: tl ? const Radius.circular(8) : Radius.zero,
            topRight: tr ? const Radius.circular(8) : Radius.zero,
            bottomLeft: bl ? const Radius.circular(8) : Radius.zero,
            bottomRight: br ? const Radius.circular(8) : Radius.zero))));
    return [c(top: 14, left: 14, tl: true, tr: false, bl: false, br: false),
      c(top: 14, right: 14, tl: false, tr: true, bl: false, br: false),
      c(bottom: 14, left: 14, tl: false, tr: false, bl: true, br: false),
      c(bottom: 14, right: 14, tl: false, tr: false, bl: false, br: true)];
  }
}

// ---------- ISSUE ----------
Future<void> showIssueModal(BuildContext c, OrderModel o) =>
  showDialog(context: c, barrierColor: const Color(0x8C140C26), builder: (_) => _Issue(order: o));

class _Issue extends StatefulWidget {
  final OrderModel order; const _Issue({required this.order});
  @override
  State<_Issue> createState() => _IssueState();
}
class _IssueState extends State<_Issue> {
  String? type; final _note = TextEditingController(); bool busy = false;
  static const _types = {'Florist belum siap': 'toko_belum_siap', 'Client tidak di tempat': 'client_tidak_di_tempat',
    'Alamat tidak ditemukan': 'alamat_tidak_ditemukan', 'Rangkaian rusak': 'rangkaian_rusak'};
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
      child: Container(width: 360, padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Lapor Kendala', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
          Text('Laporan tercatat pada pesanan dan dapat ditandai teratasi.',
            style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
          const SizedBox(height: 15),
          Text('JENIS KENDALA', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          Wrap(spacing: 8, runSpacing: 8, children: _types.keys.map((t) {
            final on = type == t;
            return GestureDetector(onTap: () => setState(() => type = t),
              child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
                decoration: BoxDecoration(color: on ? p.v600 : p.paper, borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: on ? p.v600 : p.line, width: 1.5)),
                child: Text(t, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: on ? Colors.white : p.muted))));
          }).toList()),
          const SizedBox(height: 13),
          TextField(controller: _note, maxLines: 3, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
            decoration: InputDecoration(hintText: 'Jelaskan singkat kendala di lapangan...',
              hintStyle: TextStyle(color: p.muted, fontSize: 13), filled: true, fillColor: p.paper,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(13), borderSide: BorderSide(color: p.line, width: 1.5)))),
          const SizedBox(height: 16),
          VButton(label: busy ? 'Mengirim...' : 'Kirim Laporan', block: true, onPressed: (type != null && !busy) ? _go : null),
        ])))));
  }
  Future<void> _go() async {
    setState(() => busy = true);
    try { await context.read<OrdersProvider>().issue(widget.order.id, _types[type]!, _note.text);
      context.read<SettingsProvider>().feedback.play(FbKind.error);
      if (mounted) { Navigator.pop(context); Toast.show(context, 'Kendala tercatat pada ${widget.order.orderNo}', type: ToastType.warn); } }
    catch (e) { if (mounted) Toast.show(context, e.toString(), type: ToastType.error); }
    finally { if (mounted) setState(() => busy = false); }
  }
}

// ---------- WALLET & WITHDRAW ----------
Future<void> showCourierWallet(BuildContext c) async {
  await c.read<WalletProvider>().fetch();
  if (!c.mounted) return;
  await showModalBottomSheet(context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
    builder: (_) => const _WalletSheet());
}

class _WalletSheet extends StatelessWidget {
  const _WalletSheet();
  @override
  Widget build(BuildContext context) {
    final p = context.v; final w = context.watch<WalletProvider>(); final o = context.watch<OrdersProvider>();
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .88),
      decoration: sheetDeco(context),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(context), sheetHead(context, 'Dompet Kurir'),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(18, 0, 18, 26), children: [
          Container(padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(gradient: LinearGradient(colors: [p.hdrA, p.hdrC]), borderRadius: BorderRadius.circular(18)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('SALDO TERSEDIA', style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.6, color: p.v300)),
              const SizedBox(height: 6),
              CountUp(value: w.balance, fmt: rp, style: AppTheme.disp(size: 34, color: p.hdrInk)),
              const SizedBox(height: 4),
              Text('Hari ini +${rp(o.todayEarn)} dari ${o.todayDone.length} pengantaran',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
            ])),
          const SizedBox(height: 14),
          VButton(label: 'Tarik Saldo', icon: Icons.account_balance_wallet, block: true, onPressed: () => _withdraw(context)),
          const SizedBox(height: 14),
          ...w.txs.take(8).map((t) {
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
  Future<void> _withdraw(BuildContext context) async {
    final p = context.v; final w = context.read<WalletProvider>();
    final ctrl = TextEditingController();
    final ok = await showDialog<bool>(context: context, barrierColor: const Color(0x8C140C26),
      builder: (c) => Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
        child: Container(width: 360, padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Tarik Saldo', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
            Text('Saldo tersedia ${rp(w.balance)}. Minimum penarikan Rp20.000.',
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
              _pill(p, 'Semua', () => ctrl.text = '${w.balance}'),
            ]),
            const SizedBox(height: 16),
            VButton(label: 'Tarik Sekarang', block: true, onPressed: () => Navigator.pop(c, true)),
          ])))));
    if (ok != true || !context.mounted) return;
    final amt = int.tryParse(ctrl.text.replaceAll(RegExp(r'\D'), '')) ?? 0;
    if (amt < Env.minWithdraw) { Toast.show(context, 'Minimum penarikan Rp20.000', type: ToastType.warn); return; }
    if (amt > w.balance) { Toast.show(context, 'Saldo tidak mencukupi', type: ToastType.error); return; }
    try { await w.withdraw(amt);
      context.read<SettingsProvider>().feedback.play(FbKind.success);
      if (context.mounted) Toast.show(context, 'Penarikan ${rp(amt)} diproses', type: ToastType.success); }
    catch (e) { if (context.mounted) Toast.show(context, e.toString(), type: ToastType.error); }
  }
  Widget _pill(Violet p, String l, VoidCallback on) => GestureDetector(onTap: on,
    child: Container(padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 9),
      decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(999), border: Border.all(color: p.line, width: 1.5)),
      child: Text(l, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.muted))));
}

// ---------- EDIT PROFILE ----------
Future<void> showCourierEditProfile(BuildContext c) =>
  showDialog(context: c, barrierColor: const Color(0x8C140C26), builder: (_) => const _EditProfile());

class _EditProfile extends StatefulWidget {
  const _EditProfile();
  @override
  State<_EditProfile> createState() => _EditProfileState();
}
class _EditProfileState extends State<_EditProfile> {
  late final _name = TextEditingController(text: context.read<AuthProvider>().user?.name ?? '');
  late final _phone = TextEditingController(text: context.read<AuthProvider>().user?.phone ?? '');
  late final _plate = TextEditingController(text: context.read<AuthProvider>().user?.plateNumber ?? '');
  String _vehicle = 'MOTOR'; bool busy = false;
  @override
  void initState() { super.initState(); _vehicle = context.read<AuthProvider>().user?.vehicle ?? 'MOTOR'; }
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
      child: Container(width: 360, padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Edit Profil Kurir', style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 15),
          _f(p, 'NAMA LENGKAP', _name), _f(p, 'TELEPON', _phone),
          Text('KENDARAAN', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .6, color: p.muted)),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(color: p.paper, borderRadius: BorderRadius.circular(13), border: Border.all(color: p.line, width: 1.5)),
            child: DropdownButtonHideUnderline(child: DropdownButton<String>(value: _vehicle, isExpanded: true, dropdownColor: p.card,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: p.ink),
              items: const [DropdownMenuItem(value: 'MOTOR', child: Text('Motor')),
                DropdownMenuItem(value: 'MOBIL', child: Text('Mobil')), DropdownMenuItem(value: 'SEPEDA', child: Text('Sepeda'))],
              onChanged: (v) => setState(() => _vehicle = v ?? 'MOTOR')))),
          const SizedBox(height: 13), _f(p, 'PLAT NOMOR', _plate),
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
    final auth = context.read<AuthProvider>();
    try { await auth.updateMe(name: _name.text.trim(), phone: _phone.text.trim());
      await context.read<CourierProvider>().updateProfile(vehicle: _vehicle, plate: _plate.text.trim());
      auth.patchCourier(vehicle: _vehicle, plateNumber: _plate.text.trim());
      context.read<SettingsProvider>().feedback.play(FbKind.success);
      if (mounted) { Navigator.pop(context); Toast.show(context, 'Profil tersimpan', type: ToastType.success); } }
    catch (e) { if (mounted) Toast.show(context, e.toString(), type: ToastType.error); }
    finally { if (mounted) setState(() => busy = false); }
  }
}

// ---------- HELP ----------
Future<void> showCourierHelp(BuildContext c) => showModalBottomSheet(
  context: c, isScrollControlled: true, backgroundColor: Colors.transparent,
  builder: (ctx) {
    final p = ctx.v;
    final steps = [(Icons.person_outline, '1 · Client memesan bunga', 'Pesanan masuk ke toko Florist melalui katalog atau WhatsApp.'),
      (Icons.storefront, '2 · Florist accept & merangkai', 'Owner menyetujui pesanan, merangkai bunga, lalu mengoper pesanan ke kurir.'),
      (Icons.bolt, '3 · Kurir menerima operan', 'Saat shift ON, operan masuk dengan hitung mundur. Tekan Terima Operan sebelum kedaluwarsa.'),
      (Icons.pedal_bike, '4 · Ambil di Florist, antar ke client', 'Tunjukkan kode serah terima (FL-XXXX) atau scan, cek kondisi rangkaian, lalu antar & selesaikan dengan bukti kirim.')];
    return Container(constraints: BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * .88),
      decoration: sheetDeco(ctx),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        sheetHandle(ctx), sheetHead(ctx, 'Panduan Alur Florist'),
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
          Container(padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(color: p.goldSoft, borderRadius: BorderRadius.circular(13)),
            child: Text('Kurir hanya mengantar — tidak membeli atau membayar barang. Seluruh pembayaran produk diurus antara client dan Florist. Fee antar masuk otomatis ke Dompet setelah pesanan selesai.',
              style: TextStyle(fontSize: 12, height: 1.55, fontWeight: FontWeight.w700, color: p.goldInk))),
          const SizedBox(height: 14),
          VButton(label: 'Mengerti', block: true, onPressed: () => Navigator.pop(ctx)),
        ])),
      ]));
  });