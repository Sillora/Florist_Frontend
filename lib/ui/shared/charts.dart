import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/formatters.dart';

class RingChart extends StatelessWidget {
  final double percent; final double size;
  const RingChart({super.key, required this.percent, this.size = 92});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return SizedBox(width: size, height: size, child: Stack(alignment: Alignment.center, children: [
      CustomPaint(size: Size(size, size), painter: _Ring(percent / 100, p.line, p.v500, 8)),
      Text('${percent.round()}%', style: AppTheme.disp(size: 20, color: p.v600)),
    ]));
  }
}

class _Ring extends CustomPainter {
  final double frac; final Color bg, fg; final double w;
  _Ring(this.frac, this.bg, this.fg, this.w);
  @override
  void paint(Canvas c, Size s) {
    final r = s.width / 2 - w / 2 - 2; final ct = Offset(s.width / 2, s.height / 2);
    c.drawCircle(ct, r, Paint()..color = bg..style = PaintingStyle.stroke..strokeWidth = w);
    c.drawArc(Rect.fromCircle(center: ct, radius: r), -math.pi / 2,
      2 * math.pi * frac.clamp(0.0, 1.0), false,
      Paint()..color = fg..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round);
  }
  @override
  bool shouldRepaint(_Ring o) => o.frac != frac;
}

class CountdownRing extends StatefulWidget {
  final DateTime expiresAt; final int ttl;
  const CountdownRing({super.key, required this.expiresAt, required this.ttl});
  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing> {
  Timer? _t; int _rem = 0;
  @override
  void initState() { super.initState(); _tick(); _t = Timer.periodic(const Duration(seconds: 1), (_) => _tick()); }
  void _tick() { if (mounted) setState(() => _rem = math.max(0, widget.expiresAt.difference(DateTime.now()).inMilliseconds)); }
  @override
  void dispose() { _t?.cancel(); super.dispose(); }
  @override
  Widget build(BuildContext context) {
    final p = context.v; final urgent = _rem < 20000;
    final frac = widget.ttl == 0 ? 0.0 : (_rem / (widget.ttl * 1000)).clamp(0.0, 1.0);
    return SizedBox(width: 40, height: 40, child: Stack(alignment: Alignment.center, children: [
      CustomPaint(size: const Size(40, 40), painter: _Ring(frac, p.line, urgent ? p.danger : p.v500, 3)),
      Text(countdown(_rem), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800,
        color: urgent ? p.danger : p.v600)),
    ]));
  }
}

class WeekBars extends StatelessWidget {
  final List<({String label, int sum, bool today})> days;
  const WeekBars({super.key, required this.days});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    final maxV = days.fold<int>(1, (m, d) => math.max(m, d.sum));
    const ramp = [Color(0xFFC4B0F2), Color(0xFFB79CF0), Color(0xFFA688EC), Color(0xFF9573E8), Color(0xFF845EE3), Color(0xFF7C3AED)];
    return SizedBox(height: 150, child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
      for (var i = 0; i < days.length; i++) ...[
        if (i > 0) const SizedBox(width: 8),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
          Text(days[i].sum > 0 ? rk(days[i].sum) : '0',
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: days[i].today ? p.goldDeep : p.muted)),
          const SizedBox(height: 5),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: math.max(3, days[i].sum / maxV * 110)),
            duration: const Duration(milliseconds: 800), curve: Curves.easeOutCubic,
            builder: (_, h, __) => Container(width: 30, height: h,
              decoration: BoxDecoration(color: days[i].today ? p.gold : ramp[i % 6],
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8), bottom: Radius.circular(4))))),
          const SizedBox(height: 7),
          Text(days[i].today ? 'Hari ini' : days[i].label,
            style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: days[i].today ? p.goldDeep : p.muted)),
        ])),
      ],
    ]));
  }
}

class DonutChart extends StatelessWidget {
  final Map<String, int> counts; final Map<String, Color> colors; final int total;
  const DonutChart({super.key, required this.counts, required this.colors, required this.total});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return SizedBox(width: 120, height: 120, child: Stack(alignment: Alignment.center, children: [
      CustomPaint(size: const Size(120, 120), painter: _Donut(counts, colors, total)),
      Column(mainAxisSize: MainAxisSize.min, children: [
        Text('$total', style: AppTheme.disp(size: 24, color: p.ink)),
        Text('PESANAN', style: TextStyle(fontSize: 9.5, fontWeight: FontWeight.w800, letterSpacing: 1, color: p.muted)),
      ]),
    ]));
  }
}

class _Donut extends CustomPainter {
  final Map<String, int> c; final Map<String, Color> col; final int t;
  _Donut(this.c, this.col, this.t);
  @override
  void paint(Canvas cv, Size s) {
    if (t == 0) return;
    final rect = Rect.fromCircle(center: Offset(s.width / 2, s.height / 2), radius: 52);
    double start = -math.pi / 2;
    c.forEach((k, n) {
      if (n == 0) return;
      final sw = 2 * math.pi * n / t;
      cv.drawArc(rect, start, sw, false, Paint()..color = col[k] ?? Colors.grey
        ..style = PaintingStyle.stroke..strokeWidth = 15);
      start += sw;
    });
  }
  @override
  bool shouldRepaint(covariant CustomPainter o) => true;
}

class RoutePainter extends StatelessWidget {
  final double km; final String left, right;
  const RoutePainter({super.key, required this.km, this.left = 'Florist · Pickup', this.right = 'Client · Drop'});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Column(children: [
      SizedBox(height: 64, width: double.infinity, child: CustomPaint(painter: _Route(p))),
      const SizedBox(height: 6),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(left, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: p.muted)),
        Text('${km.toStringAsFixed(1)} km', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: p.muted)),
        Text(right, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: p.muted)),
      ]),
    ]);
  }
}

class _Route extends CustomPainter {
  final Violet p; _Route(this.p);
  @override
  void paint(Canvas c, Size s) {
    final sx = s.width / 300, sy = s.height / 64;
    Offset pt(double x, double y) => Offset(x * sx, y * sy);
    final path = Path()..moveTo(pt(28, 44).dx, pt(28, 44).dy)
      ..cubicTo(pt(90, 12).dx, pt(90, 12).dy, pt(210, 56).dx, pt(210, 56).dy, pt(272, 22).dx, pt(272, 22).dy);
    c.drawPath(path, Paint()..color = p.v300..style = PaintingStyle.stroke..strokeWidth = 2.5..strokeCap = StrokeCap.round);
    void dot(Offset o, Color col) { c.drawCircle(o, 7, Paint()..color = col); c.drawCircle(o, 3, Paint()..color = Colors.white); }
    dot(pt(28, 44), p.v600); dot(pt(272, 22), p.rose);
    final pnt = Paint()..color = p.v600..style = PaintingStyle.stroke..strokeWidth = 2;
    final ct = pt(146, 36);
    c.drawCircle(Offset(ct.dx - 8, ct.dy + 6), 3.4, pnt);
    c.drawCircle(Offset(ct.dx + 8, ct.dy + 6), 3.4, pnt);
    c.drawLine(Offset(ct.dx - 8, ct.dy + 6), Offset(ct.dx - 3, ct.dy - 4), pnt);
    c.drawLine(Offset(ct.dx - 3, ct.dy - 4), Offset(ct.dx + 4, ct.dy - 4), pnt);
    c.drawLine(Offset(ct.dx + 4, ct.dy - 4), Offset(ct.dx + 8, ct.dy + 6), pnt);
  }
  @override
  bool shouldRepaint(covariant CustomPainter o) => false;
}