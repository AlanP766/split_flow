String money(double v) {
  final neg = v < -0.004;
  final abs = v.abs();
  final isInt = (abs - abs.roundToDouble()).abs() < 0.005;
  final s = isInt ? abs.round().toString() : abs.toStringAsFixed(2);
  final parts = s.split('.');
  final ip = parts[0];
  final buf = StringBuffer();
  for (int i = 0; i < ip.length; i++) {
    if (i > 0 && (ip.length - i) % 3 == 0) buf.write(',');
    buf.write(ip[i]);
  }
  final decimals = parts.length > 1 ? '.${parts[1]}' : '';
  final res = '\$${buf.toString()}$decimals';
  return neg ? '-$res' : res;
}

String signedMoney(double v) => v > 0.004 ? '+${money(v)}' : money(v);

const _months = [
  'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
  'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic'
];

String monthShort(int month) => _months[(month - 1) % 12];

String fmtDate(DateTime d) => '${d.day} ${monthShort(d.month)} ${d.year}';

String timeAgo(DateTime d) {
  final diff = DateTime.now().difference(d);
  if (diff.inMinutes < 1) return 'Ahora';
  if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
  if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
  if (diff.inDays < 7) return 'Hace ${diff.inDays} d';
  return fmtDate(d);
}

String initialsOf(String name) {
  final p = name.trim().split(RegExp(r'\s+'));
  if (p.isEmpty || p.first.isEmpty) return '?';
  if (p.length == 1) return p.first[0].toUpperCase();
  return (p.first[0] + p.last[0]).toUpperCase();
}

double parseNum(String s) =>
    double.tryParse(s.trim().replaceAll(',', '.')) ?? 0;
