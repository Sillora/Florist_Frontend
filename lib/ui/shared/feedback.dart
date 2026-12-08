import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../core/theme/palettes.dart';

enum ToastType { success, error, warn, info }

class Toast {
  static OverlayEntry? _cur;
  static void show(BuildContext context, String msg,
      {ToastType type = ToastType.info, String? action, VoidCallback? onAction,
      Duration dur = const Duration(milliseconds: 4200)}) {
    _cur?.remove();
    final p = context.v;
    IconData ic; Color col;
    switch (type) {
      case ToastType.success: ic = Icons.check; col = const Color(0xFF8FDDB6); break;
      case ToastType.error: ic = Icons.warning_amber; col = const Color(0xFFF08AA4); break;
      case ToastType.warn: ic = Icons.warning_amber; col = const Color(0xFFE9D9A8); break;
      case ToastType.info: ic = Icons.local_florist; col = p.v300; break;
    }
    late OverlayEntry e;
    e = OverlayEntry(builder: (_) => Positioned(left: 14, right: 14, bottom: 104,
      child: _Toast(msg: msg, icon: ic, color: col, action: action,
        onAction: () { onAction?.call(); e.remove(); }, onClose: () => e.remove())));
    _cur = e;
    Overlay.of(context).insert(e);
    Future.delayed(dur, () { if (e.mounted) e.remove(); });
  }
}

class _Toast extends StatelessWidget {
  final String msg; final IconData icon; final Color color;
  final String? action; final VoidCallback? onAction; final VoidCallback onClose;
  const _Toast({required this.msg, required this.icon, required this.color, this.action, this.onAction, required this.onClose});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Material(color: p.v900, borderRadius: BorderRadius.circular(15), elevation: 8,
      child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(children: [
          Icon(icon, size: 18, color: color), const SizedBox(width: 10),
          Expanded(child: Text(msg, style: const TextStyle(color: Color(0xFFF3EFFA), fontSize: 12.5, fontWeight: FontWeight.w700, height: 1.4))),
          if (action != null) ...[
            const SizedBox(width: 8),
            GestureDetector(onTap: onAction, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
              decoration: BoxDecoration(color: p.v600, borderRadius: BorderRadius.circular(9)),
              child: Text(action!, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w800)))),
          ],
          const SizedBox(width: 6),
          GestureDetector(onTap: onClose, child: const Icon(Icons.close, size: 18, color: Color(0xFFADA4C6))),
        ])));
  }
}

class PetalBurst {
  static void fire(BuildContext context) {
    late OverlayEntry e;
    e = OverlayEntry(builder: (_) => _Petals(done: () => e.remove()));
    Overlay.of(context).insert(e);
  }
}

class _Petals extends StatefulWidget {
  final VoidCallback done; const _Petals({required this.done});
  @override
  State<_Petals> createState() => _PetalsState();
}

class _PetalsState extends State<_Petals> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1300))..forward();
  final _r = math.Random();
  late final List<List<double>> _p;
  late final List<Color> _cols;

  @override
  void initState() {
    super.initState();
    const cs = [Color(0xFFB79CF0), Color(0xFF7C3AED), Color(0xFFB03A66), Color(0xFFC9A227), Colors.white];
    _p = List.generate(18, (_) => [_r.nextDouble() * 260 - 130, 60 + _r.nextDouble() * 160, (_r.nextDouble() * 520 - 260) * math.pi / 180, _r.nextDouble() * .12]);
    _cols = List.generate(18, (_) => cs[_r.nextInt(cs.length)]);
    _c.addStatusListener((s) { if (s == AnimationStatus.completed) widget.done(); });
  }

  @override
  void dispose() { _c.dispose(); super.dispose(); }

  Widget _petal(int i, Size sz) {
    final t = ((_c.value - _p[i][3]) / (1 - _p[i][3])).clamp(0.0, 1.0);
    final e = Curves.easeOut.transform(t);
    return Positioned(
      left: sz.width / 2 + _p[i][0] * e,
      top: sz.height * .34 + _p[i][1] * e,
      child: Opacity(opacity: (1 - t).clamp(0.0, 1.0),
        child: Transform.rotate(angle: _p[i][2] * e,
          child: Transform.scale(scale: 1 - .5 * e,
            child: Container(width: 11, height: 11,
              decoration: BoxDecoration(color: _cols[i],
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(11), bottomRight: Radius.circular(11))))))),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sz = MediaQuery.of(context).size;
    return IgnorePointer(
      child: AnimatedBuilder(animation: _c,
        builder: (_, __) => Stack(children: [for (var i = 0; i < 18; i++) _petal(i, sz)])),
    );
  }
}

class CountUp extends StatelessWidget {
  final int value; final String Function(int) fmt; final TextStyle style;
  const CountUp({super.key, required this.value, required this.fmt, required this.style});
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: value.toDouble()),
    duration: const Duration(milliseconds: 700), curve: Curves.easeOutCubic,
    builder: (_, v, __) => Text(fmt(v.round()), style: style));
}