import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';
import '../../providers/orders_provider.dart';
import '../../providers/settings_provider.dart';
import '../shared/violet_widgets.dart';
import '../shared/order_bits.dart';
import '../shared/feedback.dart';
import 'client_sheets.dart';

class ClientAccountPage extends StatelessWidget {
  const ClientAccountPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final auth = context.watch<AuthProvider>();
    final s = context.watch<SettingsProvider>();
    final u = auth.user;
    return Column(children: [
      VHeader(wm: Icons.spa_outlined, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Akun', style: AppTheme.disp(size: 26, color: p.hdrInk)),
        const SizedBox(height: 14),
        Row(children: [
          VAvatar(text: initials(u?.name ?? 'A'), size: 58), const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u?.name ?? '—', style: AppTheme.disp(size: 21, color: p.hdrInk)),
            const SizedBox(height: 3),
            Text(u?.phone ?? '—', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
            decoration: BoxDecoration(color: Colors.white.withOpacity(.14), borderRadius: BorderRadius.circular(12)),
            child: Row(children: [Icon(Icons.local_offer, size: 15, color: p.gold), const SizedBox(width: 6),
              Text('${u?.points ?? 0} Poin', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: p.hdrInk))])),
        ]),
      ])),
      Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
        _group(p, 'PREFERENSI', [
          _sw(p, Icons.volume_up, 'Suara Notifikasi', 'Nada lembut saat status pesanan berubah', s.sound, s.setSound),
          _sw(p, Icons.vibration, 'Getar', 'Getaran perangkat saat notifikasi', s.vibrate, s.setVibrate),
          _sw(p, Icons.dark_mode_outlined, 'Mode Gelap', 'Tema violet malam yang elegan', s.isDark, s.setDark),
        ]),
        _group(p, 'AKUN & BANTUAN', [
          _row(p, Icons.edit_outlined, 'Edit Profil & Alamat', 'Nama, telepon, alamat pengantaran default', () => showClientEditProfile(context)),
          _row(p, Icons.account_balance_wallet_outlined, 'Florist Pay', 'Saldo, isi ulang, riwayat transaksi', () => showWalletSheet(context)),
          _row(p, Icons.help_outline, 'Panduan Belanja', 'Pilih bunga → checkout → florist → kurir → tiba', () => showClientHelp(context)),
        ]),
        _group(p, 'DATA', [
          _row(p, Icons.refresh, 'Sinkronkan Pesanan', 'Muat status terbaru dari server', () async {
            await context.read<OrdersProvider>().fetch(); await auth.refreshMe();
            if (context.mounted) Toast.show(context, 'Data disinkronkan', type: ToastType.success);
          }),
        ]),
        _group(p, '', [
          _row(p, Icons.logout, 'Keluar', 'Akhiri sesi belanja', () async {
            final ok = await showConfirm(context, title: 'Keluar dari sesi?', msg: 'Anda perlu login kembali.', label: 'Keluar', danger: true);
            if (ok && context.mounted) auth.logout();
          }, danger: true),
        ]),
        Padding(padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text('Florist Client v1.0 · Elegant Violet Edition', textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted))),
        const SizedBox(height: 48),
      ])),
    ]);
  }
  Widget _group(Violet p, String t, List<Widget> rows) => Container(margin: const EdgeInsets.only(bottom: 14),
    decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
    clipBehavior: Clip.antiAlias,
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (t.isNotEmpty) Padding(padding: const EdgeInsets.fromLTRB(16, 13, 16, 7),
        child: Text(t, style: TextStyle(fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 1.6, color: p.muted))),
      ...rows,
    ]));
  Widget _row(Violet p, IconData ic, String t, String s, VoidCallback onTap, {bool danger = false}) =>
    GestureDetector(onTap: onTap, child: Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: danger ? p.dangerSoft : p.vSoft, borderRadius: BorderRadius.circular(12)),
          child: Icon(ic, size: 18, color: danger ? p.danger : p.vInk)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: danger ? p.danger : p.ink)),
          Text(s, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted)),
        ])),
        Icon(Icons.chevron_right, size: 20, color: p.muted),
      ])));
  Widget _sw(Violet p, IconData ic, String t, String s, bool v, Future<void> Function(bool) on) =>
    Container(padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
      child: Row(children: [
        Container(width: 36, height: 36, decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(12)),
          child: Icon(ic, size: 18, color: p.vInk)),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(t, style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: p.ink)),
          Text(s, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted)),
        ])),
        Switch(value: v, onChanged: on, activeColor: p.v600),
      ]));
}