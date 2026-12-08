// users_page.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../core/utils/formatters.dart';
import '../../providers/owner_provider.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});
  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final Set<String> _off = {};
  @override
  Widget build(BuildContext context) {
    final o = context.watch<OwnerProvider>();
    return Column(children: [
      Container(width: double.infinity, padding: const EdgeInsets.fromLTRB(24, 20, 24, 16),
        decoration: const BoxDecoration(color: Colors.white,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(32)), boxShadow: B.shadow),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Kelola User', style: bSerif(size: 26, style: FontStyle.italic)),
          const SizedBox(height: 4),
          Text('${o.users.length} pengguna terdaftar', style: bSans(size: 11, color: B.g500)),
        ])),
      Expanded(child: ListView.separated(padding: const EdgeInsets.fromLTRB(24, 16, 24, 110),
        itemCount: o.users.length, separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, i) {
          final u = o.users[i];
          final off = _off.contains(u.id);
          return Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: B.g100), boxShadow: B.shadow),
            child: Row(children: [
              CircleAvatar(radius: 20, backgroundColor: B.light,
                child: Text(initials(u.name), style: bSans(size: 12, w: FontWeight.w700, color: B.dark))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(u.name, style: bSans(size: 13, w: FontWeight.w700, color: B.dark)),
                Text('${u.phone} · ${u.email ?? '-'}', style: bSans(size: 10, color: B.g500)),
              ])),
              DropdownButton<String>(value: u.role, dropdownColor: Colors.white, underline: const SizedBox(),
                style: bSans(size: 10, w: FontWeight.w700, color: B.dark),
                items: const [DropdownMenuItem(value: 'OWNER', child: Text('OWNER')),
                  DropdownMenuItem(value: 'KURIR', child: Text('KURIR')),
                  DropdownMenuItem(value: 'CLIENT', child: Text('CLIENT'))],
                onChanged: (r) async { if (r != null) { await o.setUserRole(u.id, r);
                  if (context.mounted) bloomToast(context, 'Role diperbarui'); } }),
              Switch(value: !off, activeColor: B.green600, onChanged: (v) async {
                setState(() => v ? _off.remove(u.id) : _off.add(u.id));
                await o.setUserActive(u.id, v);
              }),
            ]));
        })),
    ]);
  }
}