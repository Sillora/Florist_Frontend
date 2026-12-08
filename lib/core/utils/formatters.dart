import 'package:intl/intl.dart';

final _f = NumberFormat('#,###', 'id_ID');
String rp(num n) => 'Rp${_f.format(n.round())}';
String rpSp(num n) => 'Rp ${_f.format(n.round())}'; // gaya Owner "Rp 150.000"
String rk(num n) => n >= 1000 ? '${(n / 1000).round()}k' : '$n';
String fmtT(DateTime? t) => t == null ? '' : DateFormat('HH.mm').format(t.toLocal());
String ago(DateTime? t) {
  if (t == null) return '';
  final d = DateTime.now().difference(t.toLocal());
  if (d.inSeconds < 60) return 'baru saja';
  if (d.inMinutes < 60) return '${d.inMinutes}m lalu';
  if (d.inHours < 24) return '${d.inHours}j lalu';
  return DateFormat('d MMM', 'id_ID').format(t.toLocal());
}
String initials(String n) => n.trim().split(RegExp(r'\s+')).take(2)
    .map((w) => w.isEmpty ? '' : w[0]).join().toUpperCase();
bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;
String countdown(int ms) {
  final m = ms ~/ 60000, s = (ms % 60000) ~/ 1000;
  return '$m:${s.toString().padLeft(2, '0')}';
}
String ownerDate() => DateFormat('EEEE, d MMM yyyy', 'id_ID').format(DateTime.now());