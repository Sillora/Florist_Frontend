// account_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/auth_provider.dart';

class AccountPage extends StatelessWidget {
  const AccountPage({super.key});
  @override
  Widget build(BuildContext context) {
    final u = context.watch<AuthProvider>().user;
    final auth = context.read<AuthProvider>();
    return ListView(padding: const EdgeInsets.fromLTRB(24, 24, 24, 110), children: [
      Text('Akun', style: bSerif(size: 26, style: FontStyle.italic)),
      const SizedBox(height: 16),
      Container(padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: B.g100), boxShadow: B.shadow),
        child: Row(children: [
          CircleAvatar(radius: 28, backgroundColor: B.light,
            child: Text(initials(u?.name ?? 'A'), style: bSans(size: 16, w: FontWeight.w700, color: B.dark))),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(u?.name ?? '-', style: bSerif(size: 18)),
            const SizedBox(height: 2),
            Text(u?.email ?? '-', style: bSans(size: 11, color: B.g500)),
            Text(u?.phone ?? '-', style: bSans(size: 11, color: B.g500)),
          ])),
          Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: B.light, borderRadius: BorderRadius.circular(6)),
            child: Text('OWNER', style: bSans(size: 9, w: FontWeight.w700, color: B.dark, ls: 1))),
        ])),
      const SizedBox(height: 20),
      BloomButton(label: 'KELUAR', style: BloomStyle.red, radius: 12, ls: 2,
        onTap: () async {
          final ok = await showBloomConfirm(context, title: 'Keluar dari sesi?',
            msg: 'Anda perlu login kembali untuk mengakses dashboard.', label: 'Keluar');
          if (ok && context.mounted) auth.logout();
        }),
      const SizedBox(height: 16),
      Center(child: Text('BloomManage · Florist Boutique Edition', style: bSans(size: 10, color: B.g400))),
    ]);
  }
}