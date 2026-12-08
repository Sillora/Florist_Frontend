import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/config/env.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import '../../providers/orders_provider.dart';
import '../../providers/courier_provider.dart';
import '../shared/violet_widgets.dart';
import '../shared/charts.dart';
import '../shared/feedback.dart';

class CourierStatsPage extends StatelessWidget {
  const CourierStatsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final o = context.watch<OrdersProvider>();
    final st = context.watch<CourierProvider>().stats;
    final days = o.weekDays(); final we = o.weekEarn;
    final pct = (we / Env.weeklyTarget * 100).clamp(0, 100).toDouble();
    final counts = {'done': o.countBy('done'), 'deliver': o.countBy('deliver'),
      'pickup': o.countBy('pickup'), 'offer': o.countBy('offer'), 'cancelled': o.countBy('cancelled')};
    final colors = {'done': p.green, 'deliver': p.v500, 'pickup': p.blue, 'offer': p.gold, 'cancelled': p.slate};
    final labels = {'done': 'Selesai', 'deliver': 'Diantar', 'pickup': 'Ambil', 'offer': 'Operan', 'cancelled': 'Batal'};
    final total = o.orders.length;
    return Column(children: [
      VHeader(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('PERFORMA MINGGU INI', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
        const SizedBox(height: 4),
        CountUp(value: we, fmt: rp, style: AppTheme.disp(size: 34, color: p.hdrInk)),
        const SizedBox(height: 4),
        Text('Hari ini ${rp(o.todayEarn)} · ${o.todayDone.length} pengantaran',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.v300)),
      ])),
      Expanded(child: ListView(padding: const EdgeInsets.all(16), children: [
        _card(p, 'Target Mingguan', '${rp(Env.weeklyTarget)} per minggu', Row(children: [
          RingChart(percent: pct), const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${rp(we)} terkumpul', style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: p.ink, height: 1.5)),
            Text(pct >= 100 ? 'Target tercapai — luar biasa!' : 'Kurang ${rp(Env.weeklyTarget - we)} lagi menuju target.',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.muted)),
          ])),
        ])),
        _card(p, 'Pendapatan 7 Hari', 'Total fee + bonus antar bunga', WeekBars(days: days)),
        _card(p, 'Distribusi Pesanan', '$total pesanan tercatat', Row(children: [
          DonutChart(counts: counts, colors: colors, total: total), const SizedBox(width: 16),
          Expanded(child: Column(children: counts.keys.map((k) => Padding(padding: const EdgeInsets.only(bottom: 8),
            child: Row(children: [
              Container(width: 11, height: 11, decoration: BoxDecoration(color: colors[k], borderRadius: BorderRadius.circular(4))),
              const SizedBox(width: 8),
              Text(labels[k]!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink)),
              const Spacer(),
              Text('${counts[k]}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.muted)),
              const SizedBox(width: 8),
              SizedBox(width: 38, child: Text(total > 0 ? '${(counts[k]! / total * 100).round()}%' : '0%',
                textAlign: TextAlign.right, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.ink))),
            ]))).toList())),
        ])),
        GridView.count(shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
          crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12, childAspectRatio: 1.35, children: [
          _tile(p, Icons.star, p.goldSoft, p.goldInk, st.rating.toStringAsFixed(1), 'Rating kurir'),
          _tile(p, Icons.bolt, p.greenSoft, p.greenInk, '${o.countBy('offer')}', 'Operan menunggu'),
          _tile(p, Icons.schedule, p.blueSoft, p.blueInk, '${st.onTimePct.round()}%', 'Tepat waktu'),
          _tile(p, Icons.check, p.vSoft, p.vInk, '${counts['done']}', 'Total selesai'),
        ]),
        const SizedBox(height: 48),
      ])),
    ]);
  }
  Widget _card(Violet p, String t, String s, Widget c) => Container(margin: const EdgeInsets.only(bottom: 14),
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(t, style: AppTheme.disp(size: 16, color: p.ink)), const SizedBox(height: 4),
      Text(s, style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600, color: p.muted)),
      const SizedBox(height: 14), c,
    ]));
  Widget _tile(Violet p, IconData ic, Color bg, Color fg, String v, String l) => Container(
    padding: const EdgeInsets.all(15),
    decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(13)),
        child: Icon(ic, size: 19, color: fg)),
      const Spacer(),
      Text(v, style: AppTheme.disp(size: 26, color: p.ink)), const SizedBox(height: 5),
      Text(l, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.muted)),
    ]));
}