import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';
import 'violet_widgets.dart';

class VTimeline extends StatelessWidget {
  final List<(String, DateTime?)> steps;
  final String? cancelReason; final DateTime? cancelledAt;
  const VTimeline({super.key, required this.steps, this.cancelReason, this.cancelledAt});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final items = <Widget>[
      for (var i = 0; i < steps.length; i++)
        _row(p, steps[i].$1, steps[i].$2, steps[i].$2 != null, false, i == steps.length - 1 && cancelledAt == null),
      if (cancelledAt != null) _row(p, 'Dibatalkan', cancelledAt, true, true, true, sub: cancelReason),
    ];
    return Column(children: items);
  }
  Widget _row(Violet p, String label, DateTime? t, bool done, bool bad, bool last, {String? sub}) =>
    IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(width: 26, child: Column(children: [
        Container(width: 26, height: 26,
          decoration: BoxDecoration(color: bad ? p.danger : done ? p.v600 : p.slateSoft, shape: BoxShape.circle),
          child: Icon(bad ? Icons.close : done ? Icons.check : Icons.schedule,
            size: 13, color: done || bad ? Colors.white : p.muted)),
        if (!last) Expanded(child: Container(width: 2, color: done ? p.v300 : p.line)),
      ])),
      const SizedBox(width: 12),
      Expanded(child: Padding(padding: EdgeInsets.only(bottom: last ? 2 : 16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: done ? p.ink : p.muted)),
          Text(t != null ? '${fmtT(t)} · ${ago(t)}${sub != null && sub.isNotEmpty ? ' · $sub' : ''}' : (sub ?? 'Menunggu'),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: p.muted)),
        ]))),
    ]));
}

class FeeRows extends StatelessWidget {
  final List<(String, String)> rows; final (String, int)? total;
  const FeeRows({super.key, required this.rows, this.total});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Column(children: [
      ...rows.map((r) => Padding(padding: const EdgeInsets.only(bottom: 7),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Expanded(child: Text(r.$1, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.muted))),
          Text(r.$2, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.muted)),
        ]))),
      if (total != null) Container(margin: const EdgeInsets.only(top: 3), padding: const EdgeInsets.only(top: 9),
        decoration: BoxDecoration(border: Border(top: BorderSide(color: p.line))),
        child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(total!.$1, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: p.ink)),
          Text(rp(total!.$2), style: AppTheme.disp(size: 18, color: p.v600)),
        ])),
    ]);
  }
}

Future<bool> showConfirm(BuildContext context, {required String title, required String msg,
    String label = 'Ya, Lanjutkan', bool danger = false}) async {
  final r = await showDialog<bool>(context: context, barrierColor: const Color(0x8C140C26),
    builder: (c) {
      final p = c.v;
      return Center(child: Material(color: p.card, borderRadius: BorderRadius.circular(22),
        child: Container(width: 340, padding: const EdgeInsets.all(20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: AppTheme.disp(size: 19, color: p.ink)), const SizedBox(height: 5),
            Text(msg, style: TextStyle(fontSize: 12.5, height: 1.5, fontWeight: FontWeight.w600, color: p.muted)),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(child: VButton(label: 'Batal', variant: VBtn.ghost, onPressed: () => Navigator.pop(c, false))),
              const SizedBox(width: 9),
              Expanded(child: VButton(label: label, variant: danger ? VBtn.danger : VBtn.primary,
                onPressed: () => Navigator.pop(c, true))),
            ]),
          ]))));
    });
  return r ?? false;
}