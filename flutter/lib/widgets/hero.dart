import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../family.dart';
import '../nav.dart';
import '../screens/settings.dart';
import '../theme.dart';
import '../tonight_logic.dart';
import 'moon_reader.dart';
import 'pin.dart';
import 'stk.dart';

/// رأس سراج (نفس الويب في كل التبويبات): الاسم والقمر اللي يقرأ وزر الضبط، والتاريخ والفصل، ووضع وليّ الأمر
class HeroHead extends StatefulWidget {
  const HeroHead({super.key});
  @override
  State<HeroHead> createState() => _HeroHeadState();
}

class _HeroHeadState extends State<HeroHead> {
  final f = Family.I;

  @override
  void initState() {
    super.initState();
    f.addListener(_r);
  }

  @override
  void dispose() {
    f.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  Future<void> _settings({String? jump}) async {
    if (!await askPin(context)) return;
    if (!mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen(jump: jump)));
    _r();
  }

  static const _days = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

  (String, String) _seasonIcon(DateTime d) {
    final v = d.month * 100 + d.day;
    return v >= 320 && v < 621 ? ('فصل الربيع', 'spring') : v >= 621 && v < 923 ? ('فصل الصيف', 'summer') : v >= 923 && v < 1221 ? ('فصل الخريف', 'autumn') : ('فصل الشتاء', 'winter');
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top;
    final now = DateTime.now();
    final shown = f.kids.isNotEmpty ? f.myKids : currentHeroes();
    final greet = now.hour >= 17 || now.hour < 4 ? 'مساء الخير' : 'أهلًا';
    final own = f.isChild && f.devKids.isNotEmpty && shown.length < f.kids.length;
    final parent = f.isParent;
    final dayNames = _days[now.weekday - 1];
    final se = _seasonIcon(now);
    return Stack(clipBehavior: Clip.none, children: [
      const Positioned(top: 0, left: 0, right: 0, child: SkyFx(height: 330)),
      Padding(
        padding: EdgeInsets.fromLTRB(16, top + 20, 16, 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 2, top: 4),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(top: 22),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      const Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('سراج', style: TextStyle(fontSize: 46, fontWeight: FontWeight.w800, color: Color(0xFF2E2A6B), height: 1.05)),
                        ),
                      ),
                      const SizedBox(width: 10),
                      DecoratedBox(
                        decoration: BoxDecoration(borderRadius: BorderRadius.circular(13), boxShadow: const [BoxShadow(color: Color(0x24000000), blurRadius: 10, offset: Offset(0, 4))]),
                        child: ClipRRect(borderRadius: BorderRadius.circular(13), child: Image.asset('assets/brand/icon.png', width: 44, height: 44)),
                      ),
                    ]),
                    const SizedBox(height: 6),
                    Text(own ? '$greet يا ${shown.map((k) => k.name).join(' و')} 🌙' : '$greet، جاهزين للحكاية؟ 🌙',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF2E3A5C))),
                  ]),
                ),
              ),
              const SizedBox(width: 10),
              Transform.translate(
                offset: const Offset(-6, 0),
                child: SizedBox(
                  width: 158,
                  height: 136,
                  child: Stack(clipBehavior: Clip.none, children: [
                    Positioned.fill(child: GestureDetector(onTap: () => Nav.go(2, explore: 1), child: const MoonReader(width: 158))),
                    Positioned(
                      top: -2,
                      left: -4,
                      child: GestureDetector(
                        onTap: _settings,
                        child: Container(
                          width: 44,
                          height: 44,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Color(0x33284688), blurRadius: 16, offset: Offset(0, 6))]),
                          child: const StkIcon('tune', size: 22),
                        ),
                      ),
                    ),
                  ]),
                ),
              ),
            ]),
          ),
          const SizedBox(height: 8),
          Row(children: [
            Expanded(
              child: _hpill([
                StkIcon('cal', size: 24, day: '${now.day}', outline: 1.2),
                const SizedBox(width: 6),
                Text(dayNames, maxLines: 1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: C.ink)),
                const SizedBox(width: 6),
                Text('${now.day}/${now.month}/${now.year}',
                    textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF2E2A6B))),
              ]),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _hpill([
                StkIcon(se.$2, size: 24, outline: 1.2),
                const SizedBox(width: 6),
                Text(se.$1, maxLines: 1, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: C.ink)),
              ]),
            ),
          ]),
          if (parent) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xF2FFFFFF)),
                boxShadow: const [BoxShadow(color: Color(0x1F3A5A8A), blurRadius: 16, offset: Offset(0, 6))],
              ),
              child: Row(children: [
                for (final m in const [('view', 'search', 'معاينة'), ('kids', 'book', 'أقرأ مع العيال')])
                  Expanded(child: _modeBtn(m.$1, m.$2, m.$3)),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(0, 3, 0, 8),
              child: Text(f.parentMode == 'kids' ? 'القصص والألعاب تنحسب للأبطال المختارين ⭐' : 'تتصفح بس، وما ينحسب شي على العيال',
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 12, color: Color(0xFF6B7290))),
            ),
          ] else
            const SizedBox(height: 12),
        ]),
      ),
    ]);
  }

  /// .hpill في الويب
  Widget _hpill(List<Widget> children) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF6EA),
          borderRadius: BorderRadius.circular(999),
          boxShadow: const [BoxShadow(color: Color(0x293C5096), blurRadius: 20, offset: Offset(0, 8))],
        ),
        child: FittedBox(fit: BoxFit.scaleDown, child: Row(mainAxisSize: MainAxisSize.min, children: children)),
      );

  /// زر وضع وليّ الأمر (.modebar button)
  Widget _modeBtn(String mode, String icon, String label) {
    final on = f.parentMode == mode;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () {
        if (on) return;
        HapticFeedback.selectionClick();
        f.setParentMode(mode);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        height: 38,
        decoration: BoxDecoration(
          gradient: on ? const LinearGradient(colors: [C.orange2, C.orange], begin: Alignment.topCenter, end: Alignment.bottomCenter) : null,
          borderRadius: BorderRadius.circular(13),
          boxShadow: on ? const [BoxShadow(color: Color(0x44F2851E), blurRadius: 10, offset: Offset(0, 4))] : null,
        ),
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          StkIcon(icon, size: 19, outline: on ? 1.2 : 0),
          const SizedBox(width: 6),
          Flexible(child: Text(label, maxLines: 1, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: on ? Colors.white : const Color(0xFF5A6180)))),
        ]),
      ),
    );
  }
}
