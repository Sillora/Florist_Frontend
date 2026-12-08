import 'package:flutter/material.dart';

/// Elegant Violet — dipakai modul KURIR & CLIENT (light + dark), persis CSS vars HTML.
@immutable
class Violet extends ThemeExtension<Violet> {
  final Color v900, v800, v700, v600, v500, v300;
  final Color gold, goldDeep, rose, blue, green, slate, danger;
  final Color paper, card, ink, muted, line;
  final Color hdrA, hdrB, hdrC, hdrInk;
  final Color offerBg, offerInk, pickupBg, pickupInk, deliverBg, deliverInk;
  final Color doneBg, doneInk, cancelBg, cancelInk, issueBg, issueInk;
  final Color goldSoft, goldInk, blueSoft, blueInk, greenSoft, greenInk;
  final Color vSoft, vInk, slateSoft, slateInk, roseSoft, roseInk, dangerSoft;
  final List<BoxShadow> shadow, shadowLg;

  const Violet({
    required this.v900, required this.v800, required this.v700, required this.v600,
    required this.v500, required this.v300, required this.gold, required this.goldDeep,
    required this.rose, required this.blue, required this.green, required this.slate,
    required this.danger, required this.paper, required this.card, required this.ink,
    required this.muted, required this.line, required this.hdrA, required this.hdrB,
    required this.hdrC, required this.hdrInk, required this.offerBg, required this.offerInk,
    required this.pickupBg, required this.pickupInk, required this.deliverBg,
    required this.deliverInk, required this.doneBg, required this.doneInk,
    required this.cancelBg, required this.cancelInk, required this.issueBg,
    required this.issueInk, required this.goldSoft, required this.goldInk,
    required this.blueSoft, required this.blueInk, required this.greenSoft,
    required this.greenInk, required this.vSoft, required this.vInk,
    required this.slateSoft, required this.slateInk, required this.roseSoft,
    required this.roseInk, required this.dangerSoft, required this.shadow,
    required this.shadowLg,
  });

  static const light = Violet(
    v900: Color(0xFF2A1B4A), v800: Color(0xFF3B2364), v700: Color(0xFF5B2FA8),
    v600: Color(0xFF6D28D9), v500: Color(0xFF7C3AED), v300: Color(0xFFB79CF0),
    gold: Color(0xFFC9A227), goldDeep: Color(0xFF8F6400), rose: Color(0xFFB03A66),
    blue: Color(0xFF3D5FC0), green: Color(0xFF1F7A52), slate: Color(0xFF6E6A80),
    danger: Color(0xFFC43D5B), paper: Color(0xFFF6F4FA), card: Color(0xFFFFFFFF),
    ink: Color(0xFF221A33), muted: Color(0xFF726A88), line: Color(0xFFE7E2F0),
    hdrA: Color(0xFF241640), hdrB: Color(0xFF3B2364), hdrC: Color(0xFF4C2E80),
    hdrInk: Color(0xFFF3EFFA),
    offerBg: Color(0xFFE9D9A8), offerInk: Color(0xFF5C4400),
    pickupBg: Color(0xFFE3E9FA), pickupInk: Color(0xFF2C479A),
    deliverBg: Color(0xFFEDE6FB), deliverInk: Color(0xFF5B2FA8),
    doneBg: Color(0xFFE1F0E8), doneInk: Color(0xFF1F7A52),
    cancelBg: Color(0xFFECEAF1), cancelInk: Color(0xFF55516A),
    issueBg: Color(0xFFF9E4EA), issueInk: Color(0xFFA93350),
    goldSoft: Color(0xFFE9D9A8), goldInk: Color(0xFF5C4400),
    blueSoft: Color(0xFFE3E9FA), blueInk: Color(0xFF2C479A),
    greenSoft: Color(0xFFE1F0E8), greenInk: Color(0xFF1F7A52),
    vSoft: Color(0xFFEDE6FB), vInk: Color(0xFF5B2FA8),
    slateSoft: Color(0xFFECEAF1), slateInk: Color(0xFF55516A),
    roseSoft: Color(0xFFF6E3EB), roseInk: Color(0xFFB03A66),
    dangerSoft: Color(0xFFF9E4EA),
    shadow: [BoxShadow(color: Color(0x142A1B4A), blurRadius: 18, offset: Offset(0, 6))],
    shadowLg: [BoxShadow(color: Color(0x292A1B4A), blurRadius: 34, offset: Offset(0, 14))],
  );

  static const dark = Violet(
    v900: Color(0xFF2A1B4A), v800: Color(0xFF3B2364), v700: Color(0xFF5B2FA8),
    v600: Color(0xFF6D28D9), v500: Color(0xFF7C3AED), v300: Color(0xFFB79CF0),
    gold: Color(0xFFD9B84A), goldDeep: Color(0xFFE9D9A8), rose: Color(0xFFB03A66),
    blue: Color(0xFF3D5FC0), green: Color(0xFF1F7A52), slate: Color(0xFF6E6A80),
    danger: Color(0xFFF08AA4), paper: Color(0xFF141021), card: Color(0xFF1E1830),
    ink: Color(0xFFEFEAF7), muted: Color(0xFFADA4C6), line: Color(0xFF2E2745),
    hdrA: Color(0xFF1B1230), hdrB: Color(0xFF2A1B4A), hdrC: Color(0xFF3B2364),
    hdrInk: Color(0xFFF3EFFA),
    offerBg: Color(0xFF3B3218), offerInk: Color(0xFFE9D9A8),
    pickupBg: Color(0xFF20294A), pickupInk: Color(0xFFA9BCF2),
    deliverBg: Color(0xFF2B2148), deliverInk: Color(0xFFC9B4F4),
    doneBg: Color(0xFF1B3328), doneInk: Color(0xFF8FDDB6),
    cancelBg: Color(0xFF2A2737), cancelInk: Color(0xFFB9B5C9),
    issueBg: Color(0xFF3B2029), issueInk: Color(0xFFF0A9BC),
    goldSoft: Color(0xFF3B3218), goldInk: Color(0xFFE9D9A8),
    blueSoft: Color(0xFF20294A), blueInk: Color(0xFFA9BCF2),
    greenSoft: Color(0xFF1B3328), greenInk: Color(0xFF8FDDB6),
    vSoft: Color(0xFF2B2148), vInk: Color(0xFFC9B4F4),
    slateSoft: Color(0xFF2A2737), slateInk: Color(0xFFB9B5C9),
    roseSoft: Color(0xFF3A2130), roseInk: Color(0xFFE79ABB),
    dangerSoft: Color(0xFF3B2029),
    shadow: [BoxShadow(color: Color(0x59000000), blurRadius: 18, offset: Offset(0, 6))],
    shadowLg: [BoxShadow(color: Color(0x80000000), blurRadius: 34, offset: Offset(0, 14))],
  );

  @override
  Violet copyWith() => this;
  @override
  Violet lerp(ThemeExtension<Violet>? other, double t) =>
      other is Violet && t >= 0.5 ? other : this;
}

/// BloomManage — dipakai modul OWNER (cream, persis Tailwind config HTML).
class Bloom {
  static const dark = Color(0xFF2E1065);
  static const dark2 = Color(0xFF4C1D95);
  static const cream = Color(0xFFF8F6F4);
  static const light = Color(0xFFEDE9FE);
  static const gray = Color(0xFF8E8A93);
  static const ink = Color(0xFF1F2937);
  static const line = Color(0xFFE5E7EB);
  static const orange = Color(0xFFF97316);
  static const orangeSoft = Color(0xFFFFEDD5);
  static const green = Color(0xFF16A34A);
  static const greenSoft = Color(0xFFDCFCE7);
  static const blue = Color(0xFF2563EB);
  static const blueSoft = Color(0xFFDBEAFE);
  static const red = Color(0xFFEF4444);
  static const redSoft = Color(0xFFFEE2E2);
  static const shadow = [BoxShadow(color: Color(0x14000000), blurRadius: 10, offset: Offset(0, 2))];
}

extension PaletteX on BuildContext {
  Violet get v => Theme.of(this).extension<Violet>()!;
}