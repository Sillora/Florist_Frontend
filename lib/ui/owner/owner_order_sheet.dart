import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/bloom_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';
import '../../providers/owner_provider.dart';
import 'owner_widgets.dart';

Future<void> showOwnerOrderSheet(BuildContext context, String id) => showModalBottomSheet(
  context: context, isScrollControlled: true, backgroundColor: Colors.transparent,
  builder: (_) => _Sheet(orderId: id));

class _Sheet extends StatelessWidget {
  final String orderId;
  const _Sheet({required this.orderId});

  static const _next = {
    'PENDING_PAYMENT': ('PENDING_OWNER', 'KONFIRMASI PEMBAYARAN'),
    'PENDING_OWNER': ('ARRANGING', 'KONFIRMASI PESANAN'),
    'ARRANGING': ('READY_FOR_PICKUP', 'MULAI MERANGKAI'),
    'READY_FOR_PICKUP': ('OUT_FOR_DELIVERY', 'OPER KE KURIR'),
    'OUT_FOR_DELIVERY': ('COMPLETED', 'SELESAIKAN PESANAN'),
  };

  @override
  Widget build(BuildContext context) {
    final o = context.watch<OwnerProvider>();
    final ord = o.orders.firstWhere((x) => x.id == orderId, orElse: () => o.orders.first);
    final st = statusBadge(ord.status); final py = payBadge(ord.paymentStatus);
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * .86),
      decoration: const BoxDecoration(color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 40, height: 4, margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(color: B.g200, borderRadius: BorderRadius.circular(99))),
        Padding(padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
          child: Row(children: [
            Text('#${ord.orderNo}', style: bSerif(size: 20)),
            const SizedBox(width: 8),
            Container(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: st.bg, borderRadius: BorderRadius.circular(4)),
              child: Text(st.label, style: bSans(size: 8, w: FontWeight.w700, color: st.fg))),
            const Spacer(),
            GestureDetector(onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, size: 18, color: B.g400)),
          ])),
        Flexible(child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 20), children: [
          _box('PENERIMA', '${ord.recipientName}\n${ord.recipientPhone}\n${ord.recipientAddress}\nJadwal: ${slotLabel(ord.scheduleSlot)}'),
          _box('ITEM PESANAN', ord.items.map((i) => '${i.qty}× ${i.productName} (${i.variantName}) — ${rpSp(i.lineTotal)}').join('\n')),
          if (ord.cardMessage != null && ord.cardMessage!.isNotEmpty) _box('KARTU UCAPAN', ord.cardMessage!),
          _box('PEMBAYARAN', '${ord.payLabel} · ${py.label}\nSubtotal ${rpSp(ord.subtotal)} · Ongkir ${rpSp(ord.shippingFee)}\nTotal ${rpSp(ord.total)}'),
          _box('KURIR', ord.courier?.name ?? 'Belum ditugaskan'),
          const SizedBox(height: 8),
          if (_next.containsKey(ord.status))
            BloomButton(label: _next[ord.status]!.$2,
              onTap: () async { await o.setOrderStatus(ord.id, _next[ord.status]!.$1);
                if (context.mounted) bloomToast(context, 'Status diperbarui'); }),
          const SizedBox(height: 10),
          Row(children: [
            if (ord.paymentStatus != 'paid') ...[
              Expanded(child: BloomButton(label: 'TANDAI LUNAS', style: BloomStyle.outlineGreen, radius: 10, ls: 1,
                onTap: () async { await o.setPayment(ord.id, 'paid');
                  if (context.mounted) bloomToast(context, 'Ditandai lunas'); })),
              const SizedBox(width: 10),
            ],
            Expanded(child: BloomButton(label: 'TUGASKAN KURIR', style: BloomStyle.outlineDark, radius: 10, ls: 1,
              onTap: () => _assign(context, o, ord))),
          ]),
          const SizedBox(height: 10),
          BloomButton(label: 'HUBUNGI PELANGGAN (WA)', style: BloomStyle.gray, radius: 10, ls: 1,
            icon: Icons.chat_bubble_outline, onTap: () => launchWa(ord.recipientPhone)),
        ])),
      ]));
  }

  Widget _box(String title, String body) => Container(
    margin: const EdgeInsets.only(bottom: 10), padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(color: B.g50, borderRadius: BorderRadius.circular(12), border: Border.all(color: B.g100)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(title, style: bSans(size: 9, w: FontWeight.w700, color: B.g500, ls: 1.2)),
      const SizedBox(height: 6),
      Text(body, style: bSans(size: 11, w: FontWeight.w500, color: B.g800, )),
    ]));

  Future<void> _assign(BuildContext context, OwnerProvider o, OrderModel ord) async {
    final cs = o.couriers;
    if (cs.isEmpty) { bloomToast(context, 'Belum ada user ber-role KURIR', error: true); return; }
    final pick = await showModalBottomSheet<String>(context: context, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (c) => ListView(shrinkWrap: true, padding: const EdgeInsets.all(20), children: [
        Text('Pilih Kurir', style: bSerif(size: 18)),
        const SizedBox(height: 8),
        ...cs.map((u) => ListTile(contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(backgroundColor: B.light, child: Text(initials(u.name), style: bSans(size: 11, w: FontWeight.w700, color: B.dark))),
          title: Text(u.name, style: bSans(size: 13, w: FontWeight.w600)),
          subtitle: Text(u.phone, style: bSans(size: 10, color: B.g500)),
          onTap: () => Navigator.pop(c, u.id))),
      ]));
    if (pick != null) { await o.assignCourier(ord.id, pick);
      if (context.mounted) bloomToast(context, 'Kurir ditugaskan'); }
  }
}