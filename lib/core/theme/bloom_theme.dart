import 'package:flutter/material.dart';
import 'app_theme.dart';

/// Palet BloomManage (persis tailwind.config di HTML Owner)
class B {
  static const dark = Color(0xFF2E1065);
  static const dark2 = Color(0xFF4C1D95);
  static const cream = Color(0xFFF8F6F4);
  static const light = Color(0xFFEDE9FE);
  static const gray = Color(0xFF8E8A93);
  static const g50 = Color(0xFFF9FAFB);
  static const g100 = Color(0xFFF3F4F6);
  static const g200 = Color(0xFFE5E7EB);
  static const g300 = Color(0xFFD1D5DB);
  static const g400 = Color(0xFF9CA3AF);
  static const g500 = Color(0xFF6B7280);
  static const g600 = Color(0xFF4B5563);
  static const g800 = Color(0xFF1F2937);
  static const orange = Color(0xFFF97316);
  static const orange50 = Color(0xFFFFF7ED);
  static const orange100 = Color(0xFFFFEDD5);
  static const orange600 = Color(0xFFEA580C);
  static const blue100 = Color(0xFFDBEAFE);
  static const blue600 = Color(0xFF2563EB);
  static const green50 = Color(0xFFF0FDF4);
  static const green100 = Color(0xFFDCFCE7);
  static const green300 = Color(0xFF86EFAC);
  static const green600 = Color(0xFF16A34A);
  static const red100 = Color(0xFFFEE2E2);
  static const red500 = Color(0xFFEF4444);
  static const shadow = [
    BoxShadow(color: Color(0x0A000000), blurRadius: 8, offset: Offset(0, 2))
  ];
}

TextStyle bSerif({
  double size = 16,
  FontWeight w = FontWeight.w700,
  FontStyle style = FontStyle.normal,
  Color color = B.dark,
  double ls = 0,
}) =>
    AppTheme.disp(size: size, w: w, style: style, color: color, ls: ls);

TextStyle bSans({
  double size = 12,
  FontWeight w = FontWeight.w500,
  Color color = B.g800,
  double ls = 0,
}) =>
    AppTheme.bloom(size: size, w: w, color: color, ls: ls);

enum BloomStyle { dark, red, gray, outlineDark, outlineGreen }

class BloomButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final BloomStyle style;
  final double radius;
  final double ls;
  final IconData? icon;
  final bool block;

  const BloomButton({
    super.key,
    required this.label,
    this.onTap,
    this.style = BloomStyle.dark,
    this.radius = 12,
    this.ls = 2,
    this.icon,
    this.block = true,
  });

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    BorderSide? side;

    switch (style) {
      case BloomStyle.dark:
        bg = B.dark;
        fg = Colors.white;
        break;
      case BloomStyle.red:
        bg = B.red500;
        fg = Colors.white;
        break;
      case BloomStyle.gray:
        bg = B.g100;
        fg = B.g600;
        break;
      case BloomStyle.outlineDark:
        bg = Colors.white;
        fg = B.dark;
        side = const BorderSide(color: B.dark);
        break;
      case BloomStyle.outlineGreen:
        bg = Colors.white;
        fg = B.green600;
        side = const BorderSide(color: B.green600);
        break;
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: block ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(radius),
          border: side != null
              ? Border.all(color: side.color, width: side.width)
              : null,
          boxShadow: style == BloomStyle.dark
              ? [
                  const BoxShadow(
                    color: Color(0x332E1065),
                    blurRadius: 16,
                    offset: Offset(0, 8),
                  )
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: block ? MainAxisSize.max : MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: fg),
              const SizedBox(width: 8),
            ],
            Text(
              label,
              style: bSans(size: 11, w: FontWeight.w700, color: fg, ls: ls),
            ),
          ],
        ),
      ),
    );
  }
}

class BloomChip extends StatelessWidget {
  final String label;
  final bool on;
  final VoidCallback onTap;

  const BloomChip({
    super.key,
    required this.label,
    required this.on,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: on ? B.dark : Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: on ? B.dark : B.g200),
            boxShadow: on
                ? const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 4,
                      offset: Offset(0, 1),
                    )
                  ]
                : null,
          ),
          child: Text(
            label,
            style: bSans(
              size: 10,
              w: FontWeight.w700,
              color: on ? Colors.white : B.g600,
            ),
          ),
        ),
      );
}

class BloomSearch extends StatelessWidget {
  final String hint;
  final ValueChanged<String>? onChanged;
  final TextEditingController? controller;

  const BloomSearch({
    super.key,
    required this.hint,
    this.onChanged,
    this.controller,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
        decoration: BoxDecoration(
          color: B.g50,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: B.g100),
        ),
        child: Row(
          children: [
            const Icon(Icons.search, size: 15, color: B.g400),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: controller,
                onChanged: onChanged,
                style: bSans(size: 11, w: FontWeight.w500, color: B.dark),
                decoration: InputDecoration(
                  hintText: hint,
                  isDense: true,
                  border: InputBorder.none,
                  hintStyle: bSans(size: 11, color: B.g400),
                ),
              ),
            ),
          ],
        ),
      );
}

class BloomField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final bool number;
  final int? maxLines;

  const BloomField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.number = false,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: bSans(
              size: 10,
              w: FontWeight.w700,
              color: B.g500,
              ls: 1.5,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: controller,
            keyboardType: number ? TextInputType.number : TextInputType.text,
            maxLines: maxLines,
            style: bSerif(size: 14, color: B.dark),
            decoration: InputDecoration(
              hintText: hint,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(vertical: 8),
              hintStyle: bSerif(size: 14, color: B.g300),
              enabledBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: B.g300),
              ),
              focusedBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: B.dark, width: 2),
              ),
            ),
          ),
        ],
      );
}

Future<bool> showBloomConfirm(
  BuildContext c, {
  required String title,
  required String msg,
  String label = 'Hapus',
}) async {
  final r = await showDialog<bool>(
    context: c,
    barrierColor: Colors.black54,
    builder: (c) => Center(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 280,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: B.red100,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.warning_amber_rounded,
                  size: 22,
                  color: B.red500,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: bSans(size: 16, w: FontWeight.w700, color: B.g800),
              ),
              const SizedBox(height: 4),
              Text(
                msg,
                textAlign: TextAlign.center,
                style: bSans(size: 11, color: B.g500),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: BloomButton(
                      label: 'Batal',
                      style: BloomStyle.gray,
                      radius: 8,
                      ls: 0,
                      block: true,
                      onTap: () => Navigator.pop(c, false),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: BloomButton(
                      label: label,
                      style: BloomStyle.red,
                      radius: 8,
                      ls: 0,
                      block: true,
                      onTap: () => Navigator.pop(c, true),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return r ?? false;
}

void bloomToast(BuildContext c, String msg, {bool error = false}) =>
    ScaffoldMessenger.of(c).showSnackBar(
      SnackBar(
        backgroundColor: error ? B.red500 : B.dark,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        content: Text(
          msg,
          style: bSans(size: 12, w: FontWeight.w700, color: Colors.white),
        ),
      ),
    );