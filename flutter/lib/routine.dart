import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'family.dart';
import 'theme.dart';

/// روتين النوم قبل القصة: فرشاة، وضوء، أذكار ← «القصة جاهزة!»
class Routine extends ChangeNotifier {
  static final Routine I = Routine._();
  Routine._();

  static const items = [('teeth', '🪥', 'فرّشت أسناني'), ('wudu', '💧', 'توضّأت'), ('adhkar', '🤲', 'أذكار النوم')];
  static Map<String, dynamic> _d = {};

  static Future<void> load() async {
    try {
      final p = await SharedPreferences.getInstance();
      _d = Map<String, dynamic>.from(jsonDecode(p.getString('siraj-routine') ?? '{}') as Map);
    } catch (_) {}
  }

  static String get _day => Family.I.nightKey;
  static List<String> get _today => _d['d'] == _day ? ((_d['x'] as List?) ?? []).map((e) => e.toString()).toList() : <String>[];

  static bool done(String id) => id == 'adhkar' ? (_today.contains(id) || Family.I.adkDay == Family.dateKey(DateTime.now()) || Family.I.adkDay == _day) : _today.contains(id);
  static int get count => items.where((x) => done(x.$1)).length;
  static bool get ready => count == items.length;

  static Future<void> toggle(String id, {bool add = false}) async {
    final t = _today;
    if (t.contains(id)) {
      if (add) return;
      t.remove(id);
    } else {
      t.add(id);
    }
    _d = {'d': _day, 'x': t, 's': _d['d'] == _day ? _d['s'] : null};
    // نجمة مرة وحدة بالليلة لما يكتمل الروتين
    if (ready && _d['s'] == null) {
      _d['s'] = 1;
      Family.I.logAct('routine');
    }
    I.notifyListeners();
    try {
      final p = await SharedPreferences.getInstance();
      await p.setString('siraj-routine', jsonEncode(_d));
    } catch (_) {}
  }

  /// لما تنقال الأذكار من شاشتها نعلّمها هنا بعد
  static void adhkarDone() {
    final f = Family.I;
    if (f.adkDay == Family.dateKey(DateTime.now()) || f.adkDay == _day) toggle('adhkar', add: true);
  }
}

/// بطاقة روتين النوم في «الليلة»
class RoutineCard extends StatelessWidget {
  final VoidCallback onAdhkar;
  const RoutineCard({super.key, required this.onAdhkar});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Routine.I,
      builder: (context, _) {
        final ready = Routine.ready;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: ready ? const [Color(0xFFE5FBEA), Color(0xFFD3F5DD)] : const [Colors.white, Color(0xFFF3ECFF)],
            ),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [BoxShadow(color: Color(0x1C50628A), blurRadius: 24, offset: Offset(0, 10))],
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [
              Expanded(
                child: Text(ready ? '✨ القصة جاهزة!' : '✅ روتين النوم',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: ready ? const Color(0xFF1E8E4A) : const Color(0xFF3B2E8C))),
              ),
              Text(ready ? 'أحسنت! ⭐' : '${Routine.count}/${Routine.items.length}', style: TextStyle(fontWeight: FontWeight.w800, color: ready ? const Color(0xFF1E8E4A) : C.soft)),
            ]),
            if (!ready) const Text('قبل القصة… خلّصوا الروتين 👇', style: TextStyle(fontSize: 12.5, color: C.soft, fontWeight: FontWeight.w600)),
            const SizedBox(height: 10),
            Row(children: [
              for (var i = 0; i < Routine.items.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(child: _chip(context, Routine.items[i])),
              ],
            ]),
          ]),
        );
      },
    );
  }

  Widget _chip(BuildContext context, (String, String, String) x) {
    final on = Routine.done(x.$1);
    return Material(
      color: on ? const Color(0xFF22A35A) : Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () {
          HapticFeedback.lightImpact();
          if (x.$1 == 'adhkar' && !on) {
            onAdhkar();
          } else {
            Routine.toggle(x.$1);
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: on ? const Color(0xFF22A35A) : const Color(0xFFE4DDF7), width: 1.5)),
          child: Column(children: [
            Text(on ? '✅' : x.$2, style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 2),
            FittedBox(fit: BoxFit.scaleDown, child: Text(x.$3, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: on ? Colors.white : C.ink))),
          ]),
        ),
      ),
    );
  }
}
