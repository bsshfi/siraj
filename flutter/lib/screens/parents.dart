import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../avatars.dart';
import '../data.dart';
import '../family.dart';
import '../learn.dart';
import '../theme.dart';
import '../tonight_logic.dart';
import '../widgets/common.dart';
import '../widgets/pin.dart';
import '../widgets/stk.dart';
import '../nav.dart';
import 'sky_screen.dart';
import '../sky.dart';
import 'link.dart';
import 'settings.dart';
import 'setup.dart';

/// تبويب "للوالدين" (جوال وليّ الأمر): لوحة المتابعة — نفس renderDash في الويب
class ParentsScreen extends StatefulWidget {
  const ParentsScreen({super.key});
  @override
  State<ParentsScreen> createState() => _ParentsScreenState();
}

class _ParentsScreenState extends State<ParentsScreen> {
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

  String _ago(num t) {
    final m = ((DateTime.now().millisecondsSinceEpoch - t) / 60000).round();
    if (m < 2) return 'الآن';
    if (m < 60) return 'قبل ${Learn.ar(m)} دقيقة';
    final h = (m / 60).round();
    if (h < 24) return 'قبل ${Learn.ar(h)} ساعة';
    final d = (h / 24).round();
    return d == 1 ? 'أمس' : 'قبل ${Learn.ar(d)} أيام';
  }

  Future<void> _settings({String? jump}) async {
    if (!await askPin(context)) return;
    if (mounted) Navigator.of(context).push(MaterialPageRoute(builder: (_) => SettingsScreen(jump: jump)));
  }

  void _code() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('🔑', style: TextStyle(fontSize: 46)),
          const Text('رمز عائلتك', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(f.code, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, letterSpacing: 2, fontFamily: 'monospace', color: C.purple)),
          const SizedBox(height: 8),
          const Text('في التابلت: افتح سراج ← «جهاز طفل» ← أدخل الرمز.', textAlign: TextAlign.center, style: TextStyle(color: C.soft)),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              Clipboard.setData(ClipboardData(text: f.code));
              Navigator.pop(ctx);
              toast(context, 'تم نسخ الرمز ✓');
            },
            style: FilledButton.styleFrom(backgroundColor: C.orange),
            child: const Text('نسخ الرمز', style: TextStyle(fontWeight: FontWeight.w800)),
          ),
        ]),
      ),
    );
  }

  /// تقرير الأسبوع (آخر ٧ أيام مقارنة بالأسبوع اللي قبله)
  void _report() {
    final now = DateTime.now().millisecondsSinceEpoch, from = now - 7 * 86400000, prev = from - 7 * 86400000;
    final kids = f.kids;
    final out = Sky.titlesFor(kids, from).$1;
    final r = f.fam['reward'];
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .85,
        builder: (_, sc) => ListView(controller: sc, padding: const EdgeInsets.all(18), children: [
          const Text('📊 تقرير الأسبوع', textAlign: TextAlign.center, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
          const Text('آخر ٧ أيام', textAlign: TextAlign.center, style: TextStyle(color: C.soft)),
          for (final k in kids)
            () {
              final s = Sky.stats(k, from), p = Sky.stats(k, prev, from), diff = (s['nights'] as int) - (p['nights'] as int);
              final last = (s['logs'] as List).take(3).map((e) => Tonight.byId(e['s'].toString())).whereType<Story>().map((st) => '«${fillTemplate(st.title, k)}»').toList();
              Widget cell(Object n, String l) => Expanded(
                    child: Column(children: [Text(Learn.ar(n), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800)), FittedBox(child: Text(l, style: const TextStyle(fontSize: 11.5, color: C.soft)))]),
                  );
              return Container(
                margin: const EdgeInsets.only(top: 14),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: const Color(0xFFF7F9FD), borderRadius: BorderRadius.circular(20)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Row(children: [
                    KidFace(kid: k, size: 46),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(k.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
                        Wrap(spacing: 6, children: [for (final t in out[k.id] ?? []) Text('${t.$1} ${t.$2}', style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, color: C.purple))]),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  Row(children: [
                    cell(s['nights'], 'ليالي قراءة'),
                    cell(s['stories'], 'قصة'),
                    cell(s['adhkar'], 'أذكار'),
                    cell(s['en'], 'إنجليزي'),
                    cell((s['space'] as int) + (s['play'] as int), 'فضاء وألعاب'),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                      '${diff > 0 ? '📈 أحسن من الأسبوع اللي قبله بـ${Learn.ar(diff)} ${diff == 1 ? 'ليلة' : 'ليالٍ'}' : diff < 0 ? '📉 أقل من الأسبوع اللي قبله، شجّعهم 💪' : '➖ نفس الأسبوع اللي قبله'} · 🔥 ${Learn.ar(f.streakOf(k))} متتالية',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  if (last.isNotEmpty) Text('آخر القصص: ${last.join('، ')}', style: const TextStyle(color: C.soft, fontSize: 12.5)),
                ]),
              );
            }(),
          if (r is Map && r['text'] != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text('🎁 مكافأة الأسبوع: ${r['text']} (${Learn.ar(r['stars'] ?? 5)} نجوم)', style: const TextStyle(color: C.soft))),
          const SizedBox(height: 14),
          BigButton(label: 'تمام', onTap: () => Navigator.pop(ctx)),
        ]),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (f.kids.isEmpty) {
      return TabPage(title: 'للوالدين', subtitle: 'ما فيه عائلة على هالجهاز', children: [
        SoftCard(
          padding: const EdgeInsets.all(20),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('👨‍👩‍👧', textAlign: TextAlign.center, style: TextStyle(fontSize: 50)),
            const Text('أنشئ عائلتك أو اربط الجهاز', textAlign: TextAlign.center, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800)),
            const SizedBox(height: 14),
            BigButton(label: 'أنا وليّ الأمر — أنشئ عائلتي', onTap: () async {
              await f.startParent();
              if (context.mounted) await Navigator.of(context).push(MaterialPageRoute(builder: (_) => const ParentSetupScreen()));
            }),
            const SizedBox(height: 8),
            OutlinedButton(onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const JoinScreen(as: 'parent'))), child: const Text('عندي رمز عائلة 🔑', style: TextStyle(fontWeight: FontWeight.w800))),
          ]),
        ),
      ]);
    }
    final byId = {for (final s in Library.stories) s.id: s};
    final logs = f.allLogs, acts = f.allActs;
    final now = DateTime.now();
    final week = List.generate(7, (i) => Family.dateKey(now.subtract(Duration(days: 6 - i))));
    const dn = ['إثن', 'ثلا', 'أرب', 'خمي', 'جمع', 'سبت', 'أحد'];
    final devs = f.devices;
    String names(List ids) => ids.map((id) => f.kidById(id.toString())?.name).whereType<String>().join(' و');

    // .pgrid في الويب: أربع بطاقات صغيرة بأيقونة ٤٠
    Widget quick(String ic, String t, VoidCallback onTap) => Expanded(
          child: SizedBox(
            height: 91,
            child: SoftCard(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 2),
              onTap: onTap,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                StkIcon(ic, size: 40),
                const SizedBox(height: 3),
                FittedBox(fit: BoxFit.scaleDown, child: Text(t, maxLines: 1, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5))),
              ]),
            ),
          ),
        );

    // .rpbtn في الويب: زر عريض بتدرّج وردي
    Widget rp(String ic, String t, String sub, VoidCallback onTap) => Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(26),
              onTap: onTap,
              child: Ink(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFFFF1DE), Color(0xFFFFE3EF)]),
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(color: const Color(0xF2FFFFFF)),
                  boxShadow: const [BoxShadow(color: Color(0x1C50628A), blurRadius: 28, offset: Offset(0, 10))],
                ),
                child: Row(children: [
                  StkIcon(ic, size: 40),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(t, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.6)),
                      Text(sub, style: const TextStyle(fontSize: 12.5, color: C.soft, height: 1.6)),
                    ]),
                  ),
                  const SizedBox(width: 10),
                  const Text('←', style: TextStyle(fontSize: 20, color: C.orange)),
                ]),
              ),
            ),
          ),
        );

    return TabPage(
      title: 'للوالدين',
      id: 'dash',
      children: [
        Row(children: [
          quick('gear', 'الإعدادات', _settings),
          const SizedBox(width: 8),
          quick('letter', 'رسالة للعيال', () => _settings(jump: 'msg')),
          const SizedBox(width: 8),
          quick('gift', 'المكافأة', () => _settings(jump: 'reward')),
          const SizedBox(width: 8),
          quick('refresh', 'حدّث أجهزتهم', () {
            HapticFeedback.lightImpact();
            f.refreshAll();
            toast(context, 'أرسلت أمر التحديث لأجهزة العيال 📲 يوصلهم خلال دقائق');
          }),
        ]),
        const SizedBox(height: 12),
        rp('plane', 'رحلات العيال', '${Learn.ar(f.allTrips.length)} رحلة حول العالم · شوف وين سافروا', () => Nav.go(2, explore: 0)),
        const MeScreen(part: 'family'),
        const SizedBox(height: 16),
        rp('chart', 'تقرير الأسبوع', 'وش سوّوا العيال آخر ٧ أيام · يوصلك إشعار كل جمعة', _report),
        const MeScreen(part: 'honor'),
        const SizedBox(height: 16),
        if (!f.linked) ...[
          const SoftCard(padding: EdgeInsets.all(18), child: Text('اربط جهاز الطفل بعائلتك عشان تشوف قراءته هنا.', style: TextStyle(color: C.soft, fontSize: 15))),
          const SizedBox(height: 16),
        ],
        // .card.dk لكل طفل
        for (final k in f.kids) () {
          final mine = logs.where((e) => ((e['k'] as List?) ?? []).contains(k.id)).toList();
          final days = mine.map((e) => e['d'].toString()).toSet();
          final last = mine.isNotEmpty ? mine.first : null;
          final lastSt = last != null ? byId[last['s']] : null;
          final a = acts.where((x) => ((x['k'] as List?) ?? []).contains(k.id)).toList();
          int cnt(String t) => a.where((x) => x['a'] == t).length;
          final best = a.where((x) => x['a'] == 'quiz').fold<int>(0, (m, x) => ((x['sc'] as num?) ?? 0).toInt() > m ? ((x['sc'] as num?) ?? 0).toInt() : m);
          final sk = Sky.info(k);
          final kd = devs.where((d) => d['role'] == 'child' && ((d['kids'] as List?) ?? []).contains(k.id)).toList();
          final g = k.isGirl;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: SoftCard(
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [
                  KidFace(kid: k, size: 54),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(k.name, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.6)),
                      Text(last != null ? 'آخر قصة ${_ago((last['t'] as num?) ?? 0)}' : (g ? 'ما قرأت بعد' : 'ما قرأ بعد'), style: const TextStyle(color: C.soft, fontSize: 15)),
                    ]),
                  ),
                ]),
                const SizedBox(height: 12),
                Row(children: [
                  for (final (i, st) in [(Learn.ar(mine.map((e) => e['s']).toSet().length), 'قصة'), ('${Learn.ar(f.streakOf(k))} 🔥', 'أيام متتالية'), (Learn.ar(mine.length), 'مرة قراءة')].indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                        decoration: BoxDecoration(color: const Color(0xFFF6F3FF), borderRadius: BorderRadius.circular(14)),
                        child: Column(children: [
                          Text(st.$1, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: C.orange, height: 1.7)),
                          Text(st.$2, style: const TextStyle(fontSize: 13, color: C.soft)),
                        ]),
                      ),
                    ),
                  ],
                ]),
                const SizedBox(height: 8),
                Row(children: [
                  for (final (i, d) in week.indexed) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(color: days.contains(d) ? const Color(0xFF4CD97B) : const Color(0xFFF2EFFC), borderRadius: BorderRadius.circular(10)),
                        child: Text(dn[DateTime.parse(d).weekday - 1], textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 12, fontWeight: days.contains(d) ? FontWeight.w700 : FontWeight.w400, color: days.contains(d) ? Colors.white : C.soft)),
                      ),
                    ),
                  ],
                ]),
                if (lastSt != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text('آخر قصة: «${fillTemplate(lastSt.title, k, dad: f.dad, mom: f.mom)}»', style: const TextStyle(color: C.soft, fontSize: 15))),
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text('⭐ ${Learn.ar(sk.$1)} نجمة · ✨ ${Learn.ar(sk.$2)} كوكبة${a.isNotEmpty ? ' · 🎨 ${Learn.ar(cnt('color'))} · 🧩 ${Learn.ar(cnt('puzzle'))} · ❓ ${Learn.ar(cnt('quiz'))}${best > 0 ? ' (أفضل ${Learn.ar(best)}/٣)' : ''}' : ''}',
                      style: const TextStyle(color: C.soft, fontSize: 15)),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  onTap: kd.isNotEmpty ? null : _code,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(color: kd.isNotEmpty ? const Color(0xFFE5FBEA) : const Color(0xFFF2EFFC), borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      kd.isNotEmpty
                          ? '📱 سراج مثبّت على ${kd.first['plat'] ?? 'جهاز'}${kd.length > 1 ? ' و${Learn.ar(kd.length - 1)} غيره' : ''} · آخر فتح ${_ago((kd.first['last'] as num?) ?? 0)}'
                          : '⚪ ما فيه جهاز مربوط ل${g ? 'ها' : 'ه'}، اربط جهاز${g ? 'ها' : 'ه'} ←',
                      style: TextStyle(fontWeight: FontWeight.w700, color: kd.isNotEmpty ? const Color(0xFF1E8E4A) : C.soft, fontSize: 14),
                    ),
                  ),
                ),
              ]),
            ),
          );
        }(),
        // الأجهزة المربوطة
        SoftCard(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('الأجهزة المربوطة 📱', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.6)),
            const SizedBox(height: 8),
            if (devs.isEmpty)
              const Text('ما فيه أجهزة مربوطة غير هذا الجوال.', style: TextStyle(color: C.soft, fontSize: 15))
            else
              for (final d in devs)
                _li(
                  lead: Container(
                    width: 10,
                    height: 10,
                    margin: const EdgeInsetsDirectional.only(end: 2),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: DateTime.now().millisecondsSinceEpoch - ((d['last'] as num?) ?? 0) < 3 * 86400000 ? const Color(0xFF4CD97B) : const Color(0xFFD5D9E4)),
                  ),
                  title: d['role'] == 'parent' ? 'وليّ أمر' : names((d['kids'] as List?) ?? []).isNotEmpty ? names(d['kids'] as List) : 'جهاز طفل (ما اختار اسمه بعد)',
                  sub: '${d['plat'] ?? 'جهاز'} · آخر فتح ${_ago((d['last'] as num?) ?? 0)}${d['ver'] != null ? ' · v${d['ver']}' : ''}${d['notif'] == true ? ' · 🔔' : ''}',
                  trail: GestureDetector(
                    onTap: () => f.hideDevice(d['dev'].toString()),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFFFE5E5), borderRadius: BorderRadius.circular(12)),
                      child: const Text('إزالة', style: TextStyle(color: Color(0xFFDD3333), fontWeight: FontWeight.w700, fontSize: 15)),
                    ),
                  ),
                ),
            const SizedBox(height: 10),
            _alt('+ ربط جهاز جديد', _code),
          ]),
        ),
        const SizedBox(height: 16),
        // آخر النشاط
        SoftCard(
          padding: const EdgeInsets.all(18),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('آخر النشاط', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.6)),
            const SizedBox(height: 8),
            if (logs.isEmpty)
              const Text('ما فيه نشاط بعد', style: TextStyle(color: C.soft, fontSize: 15))
            else
              for (final m in logs.take(12))
                () {
                  final ks = ((m['k'] as List?) ?? []).map((id) => f.kidById(id.toString())).whereType<Kid>().toList();
                  final st = byId[m['s']];
                  if (st == null) return const SizedBox.shrink();
                  final t = DateTime.fromMillisecondsSinceEpoch(((m['t'] as num?) ?? 0).toInt());
                  const wd = ['الاثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];
                  final hh = t.hour % 12 == 0 ? 12 : t.hour % 12;
                  final when = '${wd[t.weekday - 1]}، ${t.day} ${Sky.months[t.month - 1]} $hh:${t.minute.toString().padLeft(2, '0')} ${t.hour < 12 ? 'ص' : 'م'}';
                  return _li(
                    title: ks.isNotEmpty ? fillTemplate(st.title, ks.first, friends: ks.sublist(1), dad: f.dad, mom: f.mom) : st.title.replaceAll('{n}', '…'),
                    sub: '${ks.isEmpty ? '—' : ks.map((k) => k.name).join(' و')} · $when · ${m['role'] == 'child' ? 'جهاز الطفل' : 'جوال وليّ الأمر'}',
                  );
                }(),
          ]),
        ),
        if (f.log.isNotEmpty || f.act.isNotEmpty) ...[
          const SizedBox(height: 16),
          SoftCard(
            padding: const EdgeInsets.all(18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Text('قراءات هذا الجوال', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.6)),
              const SizedBox(height: 8),
              Text('قصص وألعاب انحسبت من جوالك (${Learn.ar(f.log.length)} قصة · ${Learn.ar(f.act.length)} لعبة). لو كنت تتصفح بس، امسحها عشان ما تنحسب على العيال.',
                  style: const TextStyle(color: C.soft, height: 1.6, fontSize: 15)),
              const SizedBox(height: 12),
              _alt('مسح قراءات هذا الجوال', f.clearMine),
            ]),
          ),
        ],
      ],
    );
  }

  /// .li في الويب: سطر بعنوان عريض وتحته وصف، وخط فاصل
  Widget _li({Widget? lead, required String title, required String sub, Widget? trail}) => Container(
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEEEEEE)))),
        child: Row(children: [
          if (lead != null) ...[lead, const SizedBox(width: 12)],
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, height: 1.6)),
              Text(sub, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.soft, height: 1.6)),
            ]),
          ),
          if (trail != null) ...[const SizedBox(width: 12), trail],
        ]),
      );

  /// .btn.alt في الويب
  Widget _alt(String t, VoidCallback onTap) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFF6E3CF))),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
            child: Text(t, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFC9650C), fontSize: 19, fontWeight: FontWeight.w700)),
          ),
        ),
      );
}
