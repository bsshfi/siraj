import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../family.dart';
import '../learn.dart';
import '../theme.dart';
import '../tts.dart';
import '../widgets/common.dart';
import '../widgets/game_card.dart';
import 'sounds.dart';

/// أذكار النوم: نص الذكر + العدد بالضغط + قراءة بالصوت
class AdhkarScreen extends StatefulWidget {
  final Kid kid;
  const AdhkarScreen({super.key, required this.kid});
  @override
  State<AdhkarScreen> createState() => _AdhkarScreenState();
}

class _AdhkarScreenState extends State<AdhkarScreen> {
  int i = 0, c = 0, tb = 0;
  bool _logged = false;

  List<Map<String, dynamic>> get _a => Learn.adhkar;
  int _n(Map d) => int.tryParse('${d['n']}') ?? 1;
  List<List<dynamic>>? _tsb(Map d) {
    final x = d['tasbih'];
    if (x is List && x.isNotEmpty) return x.map((e) => e as List<dynamic>).toList();
    return null;
  }

  // نفس Night.tap في الويب
  void _tap() {
    final d = i < _a.length ? _a[i] : null;
    if (d == null) return;
    final ts = _tsb(d);
    HapticFeedback.lightImpact();
    setState(() {
      if (ts != null) {
        c++;
        if (c >= (ts[tb][1] as num)) {
          tb++;
          c = 0;
          if (tb >= ts.length) {
            i++;
            tb = 0;
          }
        }
      } else {
        c++;
        if (c >= _n(d)) {
          i++;
          c = 0;
        }
      }
    });
    Voice.stop();
    if (i >= _a.length && !_logged) {
      _logged = true;
      HapticFeedback.mediumImpact();
      Family.I.logAct('adhkar', who: [widget.kid]);
    }
  }

  @override
  void dispose() {
    Voice.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (i >= _a.length) {
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 20),
        const Text('🤲', textAlign: TextAlign.center, style: TextStyle(fontSize: 64)),
        const Text('أحسنتم! خلّصتوا أذكار النوم', textAlign: TextAlign.center, style: h2),
        const Text('تصبحون على خير، الله يحفظكم 🌙', textAlign: TextAlign.center, style: muted),
        const SizedBox(height: 12),
        row2(
          BigButton(label: '🌧️ أصوات النوم', fontSize: 18, onTap: () => Navigator.of(context).pushReplacement(cardRoute(const SoundsScreen()))),
          AltButton(label: 'إغلاق', onTap: () => Navigator.pop(context)),
        ),
      ]);
    }
    final d = _a[i], ts = _tsb(d), n = _n(d);
    Widget body;
    if (ts != null) {
      final w = ts[tb][0].toString(), max = (ts[tb][1] as num).toInt();
      body = Column(children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: const Color(0xFFFFFBF2), borderRadius: BorderRadius.circular(16)),
          child: Text(w, textAlign: TextAlign.center, style: const TextStyle(fontSize: 30, height: 2.1, color: C.ink)),
        ),
        GestureDetector(
          onTap: _tap,
          child: Container(
            width: 150,
            height: 150,
            margin: const EdgeInsets.symmetric(vertical: 8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(center: Alignment(-.3, -.4), colors: [Color(0xFFFFC37A), Color(0xFFF2851E)]),
              boxShadow: [BoxShadow(color: Color(0x55F2851E), blurRadius: 24, offset: Offset(0, 10))],
            ),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(Learn.ar(c), style: const TextStyle(fontSize: 46, color: Colors.white, fontWeight: FontWeight.w800, height: 1)),
              Text('من ${Learn.ar(max)}', style: const TextStyle(fontSize: 14, color: Color(0xE6FFFFFF))),
            ]),
          ),
        ),
        Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
          for (var k = 0; k < ts.length; k++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: k < tb ? const Color(0xFFDDF5E5) : k == tb ? const Color(0xFFFFF0E0) : const Color(0xFFF2EFFA), borderRadius: BorderRadius.circular(999)),
              child: Text('${ts[k][0]} ${Learn.ar((ts[k][1] as num).toInt())}', style: TextStyle(fontSize: 13, color: k < tb ? const Color(0xFF1E8E4A) : k == tb ? const Color(0xFFC9650C) : C.soft)),
            ),
        ]),
      ]);
    } else {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          margin: const EdgeInsets.symmetric(vertical: 10),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(color: const Color(0xFFFFFBF2), borderRadius: BorderRadius.circular(16)),
          child: Text(d['x'].toString().replaceAll('\n\n', '\n'), textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, height: 2.1, color: C.ink)),
        ),
        if (n > 1) Text('${Learn.ar(math.min(c + 1, n))} من ${Learn.ar(n)} مرات', textAlign: TextAlign.center, style: muted),
        row2(
          AltButton(label: '🔊 اسمع', onTap: () => Voice.speak(d['x'].toString().replaceAll(RegExp('[۝ۚۖۗ]'), '،'), .4)),
          BigButton(label: n > 1 && c + 1 < n ? 'مرة ثانية ✓' : 'تم ✓', fontSize: 19, onTap: _tap),
        ),
      ]);
    }
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 4),
      Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var k = 0; k < _a.length; k++)
          Container(
            width: 22,
            height: 6,
            margin: const EdgeInsets.symmetric(horizontal: 2.5),
            decoration: BoxDecoration(color: k < i ? const Color(0xFF4CD97B) : k == i ? C.orange : const Color(0xFFE6E0F5), borderRadius: BorderRadius.circular(6)),
          ),
      ]),
      const SizedBox(height: 8),
      Text(d['t'].toString(), textAlign: TextAlign.center, style: h2),
      Text(d['why'].toString(), textAlign: TextAlign.center, style: muted),
      body,
      const SizedBox(height: 10),
      Text('📚 ${d['src']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: C.soft)),
    ]);
  }
}
