import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/theme/bloom_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';

({String label, Color bg, Color fg}) statusBadge(String s) {
  switch (s) {
    case 'PENDING_PAYMENT': case 'PENDING_OWNER': return (label: 'BARU', bg: B.orange100, fg: B.orange600);
    case 'ARRANGING': case 'READY_FOR_PICKUP': return (label: 'DIPROSES', bg: B.blue100, fg: B.blue600);
    case 'OUT_FOR_DELIVERY': return (label: 'DIKIRIM', bg: B.light, fg: B.dark);
    case 'COMPLETED': return (label: 'SELESAI', bg: B.green100, fg: B.green600);
    default: return (label: 'BATAL', bg: B.red100, fg: B.red500);
  }
}

({String label, Color bg, Color fg}) payBadge(String s) =>
    s == 'paid' ? (label: 'LUNAS', bg: B.green50, fg: B.green600)
                : (label: 'BELUM DIBAYAR', bg: B.orange50, fg: B.orange);

String slotLabel(DateTime? s) {
  if (s == null) return '-';
  final now = DateTime.now();
  final day = sameDay(s, now) ? 'Hari ini'
      : sameDay(s, now.add(const Duration(days: 1))) ? 'Besok'
      : DateFormat('d MMM', 'id_ID').format(s);
  return '$day, ${DateFormat('HH.mm').format(s)}';
}

Future<void> launchWa(String phone) async {
  final d = phone.replaceAll(RegExp(r'\D'), '');
  final intl = d.startsWith('0') ? '62${d.substring(1)}' : d;
  final u = Uri.parse('https://wa.me/$intl');
  if (await canLaunchUrl(u)) launchUrl(u, mode: LaunchMode.externalApplication);
}

class BloomOrderCard extends StatelessWidget {
  final OrderModel o; final VoidCallback onTap;
  const BloomOrderCard({super.key, required this.o, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final st = statusBadge(o.status); final py = payBadge(o.paymentStatus);
    return GestureDetector(onTap: onTap,
      child: Container(padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16),
          border: Border.all(color: B.g100), boxShadow: B.shadow),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          ClipRRect(borderRadius: BorderRadius.circular(12),
            child: SizedBox(width: 48, height: 48,
              child: o.productImage != null
                ? Image.network(o.productImage!, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const _Ph())
                : const _Ph())),
          const SizedBox(width: 12),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Text('#${o.orderNo}', style: bSans(size: 11, w: FontWeight.w700, color: B.dark)),
              const Spacer(),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: st.bg, borderRadius: BorderRadius.circular(4)),
                child: Text(st.label, style: bSans(size: 8, w: FontWeight.w700, color: st.fg))),
            ]),
            const SizedBox(height: 2),
            Text('${o.recipientName} - ${o.productName}', maxLines: 1, overflow: TextOverflow.ellipsis,
              style: bSans(size: 10, w: FontWeight.w500, color: B.g600)),
            const SizedBox(height: 4),
            Row(children: [
              Icon(o.scheduleSlot != null ? Icons.calendar_today_outlined : Icons.schedule, size: 10, color: B.g500),
              const SizedBox(width: 4),
              Text(slotLabel(o.scheduleSlot), style: bSans(size: 9, color: B.g500)),
              const SizedBox(width: 8),
              Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: py.bg, borderRadius: BorderRadius.circular(4)),
                child: Text(py.label, style: bSans(size: 9, w: FontWeight.w700, color: py.fg))),
            ]),
            const SizedBox(height: 4),
            Text(rpSp(o.total), style: bSans(size: 12, w: FontWeight.w700, color: B.g800)),
          ])),
          const SizedBox(width: 8),
          GestureDetector(onTap: () => launchWa(o.recipientPhone),
            child: Container(width: 32, height: 32, decoration: const BoxDecoration(color: B.green50, shape: BoxShape.circle),
              child: const Icon(Icons.chat_bubble_outline, size: 15, color: B.green600))),
        ])));
  }
}

class _Ph extends StatelessWidget {
  const _Ph();
  @override
  Widget build(BuildContext context) => Container(color: B.g100,
    child: const Icon(Icons.local_florist, size: 20, color: B.gray));
}