import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/palettes.dart';
import '../../core/utils/status_mapper.dart';

class VHeader extends StatelessWidget {
  final Widget child; final IconData wm;
  const VHeader({super.key, required this.child, this.wm = Icons.local_florist});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [p.hdrA, p.hdrB, p.hdrC], stops: const [0, .55, 1]),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(26))),
      clipBehavior: Clip.antiAlias,
      child: Stack(children: [
        Positioned(right: -26, top: -30, child: Icon(wm, size: 150, color: p.hdrInk.withOpacity(.07))),
        Padding(padding: const EdgeInsets.fromLTRB(18, 16, 18, 18), child: child),
      ]),
    );
  }
}

class HBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const HBtn({super.key, required this.icon, required this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap,
    child: Container(width: 36, height: 36,
      decoration: BoxDecoration(color: Colors.white.withOpacity(.12), borderRadius: BorderRadius.circular(12)),
      child: Icon(icon, size: 19, color: context.v.hdrInk)));
}

class VAvatar extends StatelessWidget {
  final String text; final double size; final VoidCallback? onTap;
  const VAvatar({super.key, required this.text, this.size = 36, this.onTap});
  @override
  Widget build(BuildContext context) => GestureDetector(onTap: onTap,
    child: Container(width: size, height: size, alignment: Alignment.center,
      decoration: BoxDecoration(color: context.v.gold, shape: BoxShape.circle,
        border: Border.all(color: Colors.white.withOpacity(.35), width: size > 40 ? 3 : 2)),
      child: Text(text, style: TextStyle(color: const Color(0xFF3D2E00),
        fontWeight: FontWeight.w800, fontSize: size > 40 ? 20 : 13))));
}

class SectionHead extends StatelessWidget {
  final String title; final String? sub; final String? link; final VoidCallback? onLink;
  const SectionHead({super.key, required this.title, this.sub, this.link, this.onLink});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Padding(padding: const EdgeInsets.fromLTRB(2, 4, 2, 10),
      child: Row(children: [
        Text(title, style: AppTheme.disp(size: 18, color: p.ink)),
        if (sub != null) ...[const SizedBox(width: 8),
          Text(sub!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: p.muted))],
        const Spacer(),
        if (link != null) GestureDetector(onTap: onLink,
          child: Row(children: [
            Text(link!, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: p.v600)),
            Icon(Icons.chevron_right, size: 18, color: p.v600)])),
      ]));
  }
}

class VSearch extends StatelessWidget {
  final String hint, value; final ValueChanged<String> onChanged;
  const VSearch({super.key, required this.hint, required this.onChanged, this.value = ''});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(999),
        border: Border.all(color: p.line), boxShadow: p.shadow),
      child: Row(children: [
        Icon(Icons.search, size: 18, color: p.muted), const SizedBox(width: 9),
        Expanded(child: TextField(
          controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
          onChanged: onChanged,
          style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600, color: p.ink),
          decoration: InputDecoration(hintText: hint, border: InputBorder.none, isDense: true,
            hintStyle: TextStyle(color: p.muted, fontSize: 13, fontWeight: FontWeight.w500)))),
      ]));
  }
}

class VStatusChip extends StatelessWidget {
  final UiStatus status;
  const VStatusChip({super.key, required this.status});
  @override
  Widget build(BuildContext context) {
    final p = context.v; final m = statusMeta[status]!;
    return Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(color: m.bg(p), borderRadius: BorderRadius.circular(999)),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(m.icon, size: 13, color: m.ink(p)), const SizedBox(width: 5),
        Text(m.label.toUpperCase(), style: TextStyle(fontSize: 10.5,
          fontWeight: FontWeight.w800, letterSpacing: .4, color: m.ink(p))),
      ]));
  }
}

class VFilterChip extends StatelessWidget {
  final String label; final int? count; final bool on; final VoidCallback onTap;
  const VFilterChip({super.key, required this.label, this.count, required this.on, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return GestureDetector(onTap: onTap,
      child: AnimatedContainer(duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(color: on ? p.v600 : p.card, borderRadius: BorderRadius.circular(999),
          border: Border.all(color: on ? p.v600 : p.line)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: on ? Colors.white : p.muted)),
          if (count != null) ...[const SizedBox(width: 3),
            Text('$count', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
              color: (on ? Colors.white : p.muted).withOpacity(.75)))],
        ])));
  }
}

enum VBtn { primary, ghost, soft, danger }

class VButton extends StatelessWidget {
  final String label; final IconData? icon; final VoidCallback? onPressed;
  final VBtn variant; final bool block, small; final Color? bg;
  const VButton({super.key, required this.label, this.icon, this.onPressed,
    this.variant = VBtn.primary, this.block = false, this.small = false, this.bg});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    Color b, f;
    switch (variant) {
      case VBtn.primary: b = bg ?? p.v600; f = Colors.white; break;
      case VBtn.ghost: b = p.slateSoft; f = p.slateInk; break;
      case VBtn.soft: b = p.vSoft; f = p.vInk; break;
      case VBtn.danger: b = p.danger; f = Colors.white; break;
    }
    return Opacity(opacity: onPressed == null ? .45 : 1,
      child: Material(color: b, borderRadius: BorderRadius.circular(small ? 12 : 14),
        child: InkWell(borderRadius: BorderRadius.circular(small ? 12 : 14), onTap: onPressed,
          child: Container(width: block ? double.infinity : null,
            padding: EdgeInsets.symmetric(horizontal: small ? 13 : 16, vertical: small ? 9 : 12),
            child: Row(mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, size: small ? 15 : 18, color: f), const SizedBox(width: 7)],
                Flexible(child: Text(label, overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: f, fontSize: small ? 12.5 : 13.5, fontWeight: FontWeight.w800))),
              ])))));
  }
}

class VEmpty extends StatelessWidget {
  final IconData icon; final String title, msg; final String? action; final VoidCallback? onAction;
  const VEmpty({super.key, required this.icon, required this.title, required this.msg, this.action, this.onAction});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Container(width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
      decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(18), boxShadow: p.shadow),
      child: Column(children: [
        Icon(icon, size: 40, color: p.muted.withOpacity(.4)), const SizedBox(height: 10),
        Text(title, style: AppTheme.disp(size: 17, color: p.ink)), const SizedBox(height: 5),
        Text(msg, textAlign: TextAlign.center,
          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: p.muted, height: 1.5)),
        if (action != null) ...[const SizedBox(height: 14),
          VButton(label: action!, variant: VBtn.soft, small: true, onPressed: onAction)],
      ]));
  }
}

Widget sheetHandle(BuildContext c) => Container(width: 44, height: 5,
  margin: const EdgeInsets.only(top: 10, bottom: 4),
  decoration: BoxDecoration(color: c.v.line, borderRadius: BorderRadius.circular(99)));

Widget sheetHead(BuildContext c, String title, {Widget? trailing}) => Padding(
  padding: const EdgeInsets.fromLTRB(18, 8, 18, 12),
  child: Row(children: [
    Expanded(child: Text(title, style: AppTheme.disp(size: 19, color: c.v.ink))),
    if (trailing != null) ...[trailing!, const SizedBox(width: 10)],
    GestureDetector(onTap: () => Navigator.pop(c),
      child: Container(width: 32, height: 32,
        decoration: BoxDecoration(color: c.v.slateSoft, borderRadius: BorderRadius.circular(11)),
        child: Icon(Icons.close, size: 16, color: c.v.slateInk))),
  ]));

BoxDecoration sheetDeco(BuildContext c) => BoxDecoration(color: c.v.paper,
  borderRadius: const BorderRadius.vertical(top: Radius.circular(26)));

class VQuickMenu extends StatelessWidget {
  final List<(String, IconData, String)> items; final void Function(String) onTap;
  const VQuickMenu({super.key, required this.items, required this.onTap});
  @override
  Widget build(BuildContext context) {
    final p = context.v;
    return Row(children: [
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0) const SizedBox(width: 10),
        Expanded(child: GestureDetector(onTap: () => onTap(items[i].$1),
          child: Container(padding: const EdgeInsets.fromLTRB(6, 12, 6, 10),
            decoration: BoxDecoration(color: p.card, borderRadius: BorderRadius.circular(16), boxShadow: p.shadow),
            child: Column(children: [
              Container(width: 40, height: 40,
                decoration: BoxDecoration(color: p.vSoft, borderRadius: BorderRadius.circular(13)),
                child: Icon(items[i].$2, size: 20, color: p.vInk)),
              const SizedBox(height: 7),
              Text(items[i].$3, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: p.muted)),
            ])))),
      ],
    ]);
  }
}