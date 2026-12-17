import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../family.dart';
import '../learn.dart';
import '../ramadan.dart';
import '../sky.dart';
import '../theme.dart';
import 'reader.dart';

/// بطاقة ركن رمضان في «الليلة» (قبل رمضان بشهرين، وطول رمضان)
class RamadanCard extends StatelessWidget {
  final VoidCallback? onBack;
  const RamadanCard({super.key, this.onBack});

  @override
  Widget build(BuildContext context) {
    final left = Ramadan.daysLeft(), day = Ramadan.fastDay();
    final night = Ramadan.nightOf(DateTime.now());
    final sub = day != null
        ? 'اليوم ${Learn.ar(day)} من رمضان · سجّل صيامك ⭐'
        : night != null
            ? 'الليلة أول ليلة من رمضان! 🎉'
            : 'باقي ${Learn.ar(left)} ${left <= 10 ? 'أيام' : 'يوم'} على رمضان';
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(26),
        onTap: () {
          HapticFeedback.lightImpact();
          Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RamadanScreen())).then((_) => onBack?.call());
        },
        child: Ink(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
            gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF2B2466), Color(0xFF4A3B8F), Color(0xFF6C4FB0)]),
            borderRadius: BorderRadius.circular(26),
            boxShadow: const [BoxShadow(color: Color(0x332B2466), blurRadius: 22, offset: Offset(0, 10))],
          ),
          child: Row(children: [
            const Text('🌙', style: TextStyle(fontSize: 40)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('ركن رمضان', style: TextStyle(color: Color(0xFFFFD86B), fontSize: 18, fontWeight: FontWeight.w800)),
                Text(sub, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700, height: 1.5)),
                const Text('قصة لكل ليلة · صيامي بالنجوم', style: TextStyle(color: Colors.white60, fontSize: 12.5, fontWeight: FontWeight.w600)),
              ]),
            ),
            if (day == null && left > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(color: Colors.white12, borderRadius: BorderRadius.circular(16)),
                child: Column(children: [
                  Text(Learn.ar(left), style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, height: 1.2)),
                  const Text('يوم', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w700)),
                ]),
              )
            else
              const Icon(Icons.chevron_left_rounded, color: Colors.white70, size: 30),
          ]),
        ),
      ),
    );
  }
}

class RamadanScreen extends StatefulWidget {
  const RamadanScreen({super.key});
  @override
  State<RamadanScreen> createState() => _RamadanScreenState();
}

class _RamadanScreenState extends State<RamadanScreen> {
  final f = Family.I;
  static const _wd = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

  List<Kid> get _kids {
    final k = f.kids.isNotEmpty ? f.myKids : currentHeroes();
    return k.isEmpty ? const [Kid('بطلنا', 'm')] : k;
  }

  @override
  Widget build(BuildContext context) {
    final top = MediaQuery.of(context).padding.top, bottom = MediaQuery.of(context).padding.bottom;
    final left = Ramadan.daysLeft(), day = Ramadan.fastDay(), st = Ramadan.start(), len = Ramadan.length();
    final night = Ramadan.nightOf(DateTime.now());
    final eid = day != null ? len - day + 1 : 0;
    return Scaffold(
      backgroundColor: const Color(0xFF1E1A4A),
      body: Container(
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF2B2466), Color(0xFF1E1A4A), Color(0xFF14112F)])),
        child: ListView(padding: EdgeInsets.fromLTRB(16, top + 8, 16, bottom + 30), children: [
          Row(children: [
            IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close_rounded, color: Colors.white), style: IconButton.styleFrom(backgroundColor: Colors.white12)),
            const Spacer(),
            const Text('ركن رمضان 🌙', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            const Spacer(),
            const SizedBox(width: 48),
          ]),
          const SizedBox(height: 14),
          // ===== العدّ التنازلي =====
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(26), border: Border.all(color: Colors.white12)),
            child: Column(children: [
              const Text('🏮🌙🏮', style: TextStyle(fontSize: 34)),
              const SizedBox(height: 6),
              if (day == null && left > 0) ...[
                const Text('باقي على رمضان', style: TextStyle(color: Colors.white70, fontSize: 15, fontWeight: FontWeight.w700)),
                Text(Learn.ar(left), style: const TextStyle(color: Color(0xFFFFD86B), fontSize: 56, fontWeight: FontWeight.w900, height: 1.2)),
                Text(left == 1 ? 'يوم واحد بس! 🎉' : left == 2 ? 'يومين بس!' : left <= 10 ? 'أيام' : 'يوم', style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('أول يوم صيام تقريبًا: ${_wd[st.weekday - 1]} ${Learn.ar(st.day)} ${Sky.months[st.month - 1]}', style: const TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w600)),
                const Text('(حسب تقويم أم القرى، والإعلان الرسمي بالرؤية)', style: TextStyle(color: Colors.white38, fontSize: 11.5)),
              ] else ...[
                Text(day != null ? 'اليوم ${Learn.ar(day)} من رمضان' : 'الليلة أول ليلة من رمضان! 🎉', style: const TextStyle(color: Color(0xFFFFD86B), fontSize: 24, fontWeight: FontWeight.w900)),
                if (day != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(eid <= 1 ? 'العيد على الأبواب! 🎉' : 'باقي ${Learn.ar(eid)} ${eid <= 10 ? 'أيام' : 'يوم'} على العيد تقريبًا', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700)),
                  ),
              ],
            ]),
          ),
          const SizedBox(height: 18),
          // ===== صيامي =====
          const Text('⭐ صيامي', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
          const Padding(
            padding: EdgeInsets.only(top: 2, bottom: 8),
            child: Text('اضغط على اليوم: مرة ⭐ يوم كامل، ومرتين 🌟 صيام العصافير (نص يوم)', style: TextStyle(color: Colors.white60, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ),
          for (final k in _kids) _fastCard(k, day, len),
          const SizedBox(height: 10),
          // ===== قصص الليالي =====
          const Text('📖 قصة لكل ليلة', style: TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
          Padding(
            padding: const EdgeInsets.only(top: 2, bottom: 8),
            child: Text(night != null ? 'قصة الليلة تطلع لكم في «الليلة» تلقائيًا ✨' : 'تنفتح كل ليلة قصة جديدة من أول ليلة في رمضان', style: const TextStyle(color: Colors.white60, fontSize: 12.5, fontWeight: FontWeight.w600)),
          ),
          for (var n = 1; n <= Ramadan.nights.length; n++) _nightRow(n, night),
        ]),
      ),
    );
  }

  Widget _fastCard(Kid k, int? day, int len) {
    final (full, half) = Ramadan.totals(k);
    final open = day != null;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(24)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Text('${k.isGirl ? '👧' : '👦'} ${k.name}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: C.ink)),
          const Spacer(),
          Text('⭐ ${Learn.ar(full)}  ·  🌟 ${Learn.ar(half)}', style: const TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF5B4BDB))),
        ]),
        const SizedBox(height: 10),
        LayoutBuilder(builder: (_, c) {
          const gap = 6.0;
          final w = ((c.maxWidth - gap * 9) / 10).floorToDouble();
          return Wrap(spacing: gap, runSpacing: gap, children: [
            for (var d = 1; d <= len; d++) _dayDot(k, d, w, open && d <= day),
          ]);
        }),
        if (!open)
          const Padding(
            padding: EdgeInsets.only(top: 10),
            child: Text('🔒 يفتح مع أول يوم في رمضان', textAlign: TextAlign.center, style: TextStyle(color: C.soft, fontWeight: FontWeight.w700, fontSize: 13)),
          ),
        if (open && full + half > 0)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text(
              full >= 20 ? 'ما شاء الله! ${k.isGirl ? 'بطلة' : 'بطل'} رمضان 🏆' : full >= 10 ? 'ما شاء الله، ${k.isGirl ? 'مستمرة' : 'مستمر'} 💪' : 'بداية حلوة، كمّل${k.isGirl ? 'ي' : ''} 🌙',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF1E8E4A), fontWeight: FontWeight.w800),
            ),
          ),
      ]),
    );
  }

  Widget _dayDot(Kid k, int d, double w, bool can) {
    final v = Ramadan.fast(k, d);
    final bg = v == 2 ? const Color(0xFFFFD86B) : v == 1 ? const Color(0xFFFFEFC2) : can ? const Color(0xFFF1EDFF) : const Color(0xFFF4F4F7);
    return GestureDetector(
      onTap: can
          ? () async {
              HapticFeedback.selectionClick();
              await Ramadan.setFast(k, d, v == 0 ? 2 : v == 2 ? 1 : 0);
              if (mounted) setState(() {});
            }
          : null,
      child: Container(
        width: w,
        height: w + 10,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12)),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Text(v == 2 ? '⭐' : v == 1 ? '🌟' : '', style: TextStyle(fontSize: w * .42, height: 1.1)),
          Text(Learn.ar(d), style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: can || v > 0 ? C.ink : const Color(0xFFB9BCC8))),
        ]),
      ),
    );
  }

  Widget _nightRow(int n, int? night) {
    final s = Ramadan.story(n);
    if (s == null) return const SizedBox.shrink();
    final k = _kids.first;
    final open = (night != null && n <= night) || (Ramadan.fastDay() != null && n <= (Ramadan.fastDay() ?? 0)) || f.isParent;
    final today = night == n;
    final read = f.allLogs.any((e) => e['s'] == s.id && ((e['k'] as List?) ?? []).contains(k.id));
    final title = fillTemplate(s.title, k, dad: f.dad, mom: f.mom);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: today ? const Color(0xFFFFF4D6) : Colors.white.withValues(alpha: open ? 1 : .55),
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () {
            if (!open) {
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('تنفتح ليلة ${Learn.ar(n)} من رمضان 🌙')));
              return;
            }
            openStory(context, s, heroes: currentHeroes()).then((_) => mounted ? setState(() {}) : null);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Row(children: [
              Container(
                width: 40,
                height: 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: today ? const Color(0xFFF2851E) : const Color(0xFF5B4BDB), borderRadius: BorderRadius.circular(13)),
                child: Text(Learn.ar(n), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 16)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: C.ink)),
                  Text(today ? 'قصة الليلة ✨' : s.value, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12.5, color: C.soft, fontWeight: FontWeight.w600)),
                ]),
              ),
              Text(read ? '✅' : open ? '📖' : '🔒', style: const TextStyle(fontSize: 20)),
            ]),
          ),
        ),
      ),
    );
  }
}
