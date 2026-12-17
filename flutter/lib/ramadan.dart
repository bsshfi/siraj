import 'dart:convert';

import 'package:hijri/hijri_calendar.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data.dart';
import 'family.dart';
import 'tonight_logic.dart';

/// ركن رمضان: قصة لكل ليلة، وصيامي بالنجوم، والعدّ التنازلي
class Ramadan {
  /// قصص الليالي الثلاثين (m = قصص رمضان الجديدة، o = قصص المناسبة، s = قصص بقيم تناسب رمضان)
  static const nights = [
    'o005', 's016', 'm01', 's026', 's018', 'm02', 's040', 's009', 'm03', 's062', //
    's025', 'm04', 's044', 's014', 'o006', 's087', 's015', 'm05', 's070', 's069', //
    'o007', 's078', 's045', 'm06', 's083', 's057', 'm07', 's030', 'm08', 's042',
  ];

  static HijriCalendar? _h(DateTime d) {
    try {
      return HijriCalendar.fromDate(DateTime(d.year, d.month, d.day));
    } catch (_) {
      return null;
    }
  }

  /// رقم ليلة رمضان (١-٣٠): ليلة رمضان تسبق يومها (ليلة ١ = ليلة الرؤية)، وبعد منتصف الليل لين الفجر تبقى نفس الليلة
  static int? nightOf(DateTime now) {
    final d = now.hour < 5 ? now : now.add(const Duration(days: 1));
    final h = _h(d);
    return h != null && h.hMonth == 9 ? h.hDay : null;
  }

  /// يوم الصيام اليوم (١-٣٠) أو null
  static int? fastDay([DateTime? now]) {
    final h = _h(now ?? DateTime.now());
    return h != null && h.hMonth == 9 ? h.hDay : null;
  }

  /// السنة الهجرية لرمضان الحالي أو الجاي
  static int year([DateTime? now]) {
    final s = start(now);
    return _h(s)?.hYear ?? 0;
  }

  /// أول يوم رمضان (الحالي أو الجاي)
  static String _sk = '';
  static DateTime? _sv;
  static DateTime start([DateTime? now]) {
    final t = now ?? DateTime.now();
    final k = '${t.year}-${t.month}-${t.day}';
    if (k == _sk && _sv != null) return _sv!;
    _sk = k;
    return _sv = _start(t);
  }

  static DateTime _start(DateTime t) {
    var d = DateTime(t.year, t.month, t.day);
    final h = _h(d);
    if (h != null && h.hMonth == 9) return d.subtract(Duration(days: h.hDay - 1));
    for (var i = 0; i < 400; i++) {
      final x = _h(d);
      if (x != null && x.hMonth == 9 && x.hDay == 1) return d;
      d = d.add(const Duration(days: 1));
    }
    return d;
  }

  /// كم يوم باقي على رمضان (٠ = رمضان الحين)
  static int daysLeft([DateTime? now]) {
    final t = now ?? DateTime.now();
    if (fastDay(t) != null) return 0;
    return start(t).difference(DateTime(t.year, t.month, t.day)).inDays;
  }

  /// عدد أيام رمضان هذي السنة (٢٩ أو ٣٠)
  static int length([DateTime? now]) {
    final s = start(now);
    final h = _h(s.add(const Duration(days: 29)));
    return h != null && h.hMonth == 9 ? 30 : 29;
  }

  /// نظهر الركن: في رمضان، وقبله بـ ٦٠ يوم
  static bool get visible {
    final l = daysLeft();
    return l == 0 || l <= 60;
  }

  static Story? story(int night) {
    if (night < 1 || night > nights.length) return null;
    return Tonight.byId(nights[night - 1]);
  }

  /* ---------------- صيامي ---------------- */
  static Map<String, dynamic> _fast = {};
  static Set<String> _starred = {};
  static bool _loaded = false;

  static Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final p = await SharedPreferences.getInstance();
      _fast = Map<String, dynamic>.from(jsonDecode(p.getString('siraj-fast') ?? '{}') as Map);
      _starred = ((jsonDecode(p.getString('siraj-fast-star') ?? '[]') as List)).map((e) => e.toString()).toSet();
    } catch (_) {}
  }

  static String _key(Kid k, int day) => '${k.id.isEmpty ? k.name : k.id}|${year()}|$day';

  /// ٠ ما صام، ١ نص يوم (صيام العصافير)، ٢ يوم كامل
  static int fast(Kid k, int day) => ((_fast[_key(k, day)] as num?) ?? 0).toInt();

  static Future<void> setFast(Kid k, int day, int v) async {
    final key = _key(k, day);
    v == 0 ? _fast.remove(key) : _fast[key] = v;
    // نجمة في السماء لأول مرة يتسجّل فيها اليوم
    if (v > 0 && _starred.add(key)) Family.I.logAct('fast', s: 'r${year()}-$day', score: v, who: [k]);
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('siraj-fast', jsonEncode(_fast));
      await p.setString('siraj-fast-star', jsonEncode(_starred.toList()));
    } catch (_) {}
  }

  static (int, int) totals(Kid k) {
    var full = 0, half = 0;
    for (var d = 1; d <= 30; d++) {
      final v = fast(k, d);
      if (v == 2) full++;
      if (v == 1) half++;
    }
    return (full, half);
  }
}
