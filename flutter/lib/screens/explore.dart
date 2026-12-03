import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';

import '../family.dart';
import '../learn.dart';
import '../nav.dart';
import '../theme.dart';
import '../tts.dart';
import '../widgets/common.dart';
import '../widgets/scene.dart';
import 'library.dart';
import 'trips.dart';

/// تبويب "اكتشف": رحلات حول العالم + الفضاء
class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  int get _sec => Nav.explore.value;
  String _region = 'all';
  String _q = '';

  @override
  void initState() {
    super.initState();
    Family.I.addListener(_r);
    Nav.explore.addListener(_r);
  }

  @override
  void dispose() {
    Family.I.removeListener(_r);
    Nav.explore.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'اكتشف',
      id: 'explore',
      children: [
        SubNav(items: const ['رحلاتي', 'الكواكب والقمر', 'مكتبة القصص'], icons: const ['plane', 'planet', 'books'], index: _sec, onTap: (i) => Nav.explore.value = i),
        const SizedBox(height: 12),
        if (_sec == 0) ..._trips(context),
        if (_sec == 1) ..._space(context),
        if (_sec == 2) const MyLibrary(),
      ],
    );
  }

  /* ---------------- الرحلات ---------------- */
  List<Widget> _trips(BuildContext context) => const [TripsSection()];

  /* ---------------- الفضاء (نفس space.js في الويب) ---------------- */
  String _spSec = 'moon';

  /// رسمة القمر حسب عمره (moonSVG في الويب)
  static String moonSvg(double age, {bool glow = true}) {
    const r = 44.0;
    final p = age / Learn.syn, k = math.cos(2 * math.pi * p), rx = k.abs() * r, wax = p < .5;
    final outer = wax ? 'M50 ${50 - r} A$r $r 0 0 1 50 ${50 + r}' : 'M50 ${50 - r} A$r $r 0 0 0 50 ${50 + r}';
    final sweep = wax ? (k > 0 ? 0 : 1) : (k > 0 ? 1 : 0);
    final lit = '$outer A${rx.toStringAsFixed(2)} $r 0 0 $sweep 50 ${50 - r}Z';
    const cr = [[36, 34, 7], [62, 56, 9], [44, 66, 5.5], [66, 32, 4], [28, 54, 4.5], [54, 78, 3.5], [74, 70, 3], [48, 24, 3], [24, 40, 2.5], [70, 46, 2.5], [38, 50, 2], [58, 40, 2.2], [32, 72, 2.4], [78, 56, 2]];
    String craters(String fill) => cr.map((c) => '<circle cx="${c[0]}" cy="${c[1]}" r="${c[2]}" fill="$fill"/>').join();
    final gr = r * (1.1 + Learn.illum(age) / 160);
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100"><defs>'
        '<radialGradient id="l" cx=".42" cy=".38" r=".72"><stop offset="0" stop-color="#FFFBEA"/><stop offset=".6" stop-color="#F7E7B0"/><stop offset="1" stop-color="#E6CD84"/></radialGradient>'
        '<radialGradient id="d" cx=".45" cy=".4" r=".7"><stop offset="0" stop-color="#454C72"/><stop offset="1" stop-color="#262B47"/></radialGradient>'
        '<radialGradient id="c" cx=".4" cy=".35" r=".7"><stop offset="0" stop-color="#C9AE66" stop-opacity=".55"/><stop offset="1" stop-color="#B89A55" stop-opacity=".15"/></radialGradient>'
        '<radialGradient id="g" cx=".5" cy=".5" r=".5"><stop offset=".6" stop-color="#FFF1B8" stop-opacity=".35"/><stop offset="1" stop-color="#FFF1B8" stop-opacity="0"/></radialGradient>'
        '<clipPath id="k"><path d="$lit"/></clipPath></defs>'
        '${glow ? '<circle cx="50" cy="50" r="$gr" fill="url(#g)"/>' : ''}'
        '<circle cx="50" cy="50" r="$r" fill="url(#d)"/><g opacity=".22">${craters('#1C2038')}</g>'
        '<path d="$lit" fill="url(#l)"/><g clip-path="url(#k)"><g fill="#D9BE78" opacity=".35"><path d="M30 30 q10 -8 20 0 q6 8 -4 14 q-12 4 -16 -6z"/><path d="M52 50 q12 -6 18 6 q2 12 -10 12 q-12 -2 -8 -18z"/><path d="M34 60 q6 -4 10 2 q0 6 -6 6 q-6 -2 -4 -8z"/></g>${craters('url(#c)')}</g>'
        '<circle cx="50" cy="50" r="$r" fill="none" stroke="#ffffff" stroke-opacity=".08"/></svg>';
  }

  /// رسمة الكوكب (planetSVG في الويب)
  static String planetSvg(Map<String, dynamic> p) {
    const R = 40.0;
    final c = ((p['c'] as List?) ?? ['#cccccc', '#888888']).map((x) => x.toString()).toList();
    final ring = p['ring'] != null && p['ring'] != 0;
    final ringBack = ring ? '<g transform="rotate(-18 50 50)"><ellipse cx="50" cy="50" rx="${R * 1.55}" ry="${R * .38}" fill="none" stroke="#C9A35E" stroke-width="7"/></g>' : '';
    final ringFront = ring ? '<g clip-path="url(#f)"><g transform="rotate(-18 50 50)"><ellipse cx="50" cy="50" rx="${R * 1.55}" ry="${R * .38}" fill="none" stroke="#F4DB9F" stroke-width="7"/></g></g>' : '';
    final bands = p['bands'] != null && p['bands'] != 0
        ? '<g opacity=".55"><rect x="10" y="34" width="80" height="6" fill="#B5764A"/><rect x="10" y="52" width="80" height="8" fill="#D9A273"/><rect x="10" y="66" width="80" height="5" fill="#B5764A"/></g><ellipse cx="62" cy="62" rx="8" ry="5" fill="#C8553A"/>'
        : '';
    final land = p['land'] != null && p['land'] != 0
        ? '<g fill="#4FBF6A"><path d="M30 34 q10 -8 18 2 q4 10 -6 14 q-10 2 -12 -6z"/><path d="M58 56 q12 -4 16 8 q-2 12 -14 10 q-8 -6 -2 -18z"/><path d="M40 70 q6 -2 8 4 q-4 6 -8 -4z"/></g><g fill="#fff" opacity=".7"><ellipse cx="62" cy="30" rx="12" ry="3"/><ellipse cx="34" cy="60" rx="10" ry="2.5"/></g>'
        : '';
    return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-20 -10 140 120"><defs><radialGradient id="u" cx=".35" cy=".3" r=".8"><stop offset="0" stop-color="${c[0]}"/><stop offset="1" stop-color="${c[1]}"/></radialGradient>'
        '<clipPath id="cc"><circle cx="50" cy="50" r="$R"/></clipPath><clipPath id="f"><rect x="-40" y="50" width="180" height="60"/></clipPath></defs>'
        '$ringBack<circle cx="50" cy="50" r="$R" fill="url(#u)"/><g clip-path="url(#cc)">$bands$land<circle cx="72" cy="66" r="$R" fill="#000" opacity=".14"/></g>$ringFront</svg>';
  }

  List<Widget> _space(BuildContext context) {
    final age = Learn.moonAge();
    final (pn, pd) = Learn.phase(age);
    final man = Learn.mansions;
    final mi = Learn.mansionIdx();
    final m = man.isNotEmpty ? man[mi] : const ['', '', ''];
    final planets = Learn.planets;
    const lav = Color(0xFFC9C4FF), gold = Color(0xFFFFE9A8);
    Widget stat(String b, String l) => Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 4),
            decoration: BoxDecoration(color: Colors.white.withValues(alpha: .08), borderRadius: BorderRadius.circular(12)),
            child: Column(children: [
              FittedBox(fit: BoxFit.scaleDown, child: Text(b, style: const TextStyle(color: gold, fontSize: 16, fontWeight: FontWeight.w700, height: 1.7))),
              Text(l, maxLines: 1, style: const TextStyle(color: lav, fontSize: 10.5)),
            ]),
          ),
        );
    Widget body;
    if (_spSec == 'moon') {
      const steps = [0.0, 3.7, 7.4, 11.1, 14.8, 18.5, 22.1, 25.8];
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('القمر يمرّ كل شهر على ٢٨ منزلة في السماء، وينزل كل ليلة في منزلة. اضغط أي منزلة 👇', style: TextStyle(color: C.soft, fontSize: 15)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment(-.34, -1), end: Alignment(.34, 1), colors: [Color(0xFF1E2350), Color(0xFF3B2F7A)]), borderRadius: BorderRadius.circular(18)),
          child: GridView.count(
            crossAxisCount: 4,
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 2,
            childAspectRatio: 75 / 63,
            children: [
              for (final a in steps)
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
                  decoration: BoxDecoration(color: (a - age).abs() < 1.9 || (a == 0 && age > 27.6) ? const Color(0x22FFFFFF) : null, borderRadius: BorderRadius.circular(12)),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    SvgPicture.string(moonSvg(a, glow: false), width: 34, height: 34),
                    const SizedBox(height: 2),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(Learn.phase(a).$1, style: const TextStyle(color: lav, fontSize: 11))),
                  ]),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        // .mgrid: ٤ أعمدة، منزلة الليلة مميّزة
        LayoutBuilder(builder: (_, box) {
          final w = (box.maxWidth - 21) / 4;
          return Wrap(spacing: 7, runSpacing: 7, children: [
            for (var i = 0; i < man.length; i++)
              GestureDetector(
                onTap: () => _sheet(context, '🌙 ${man[i][0]}', 'معناها: ${man[i][1]}\n\n${man[i][2]}'),
                child: Container(
                  width: w,
                  constraints: BoxConstraints(minHeight: i == mi ? 83 : 63),
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                  decoration: BoxDecoration(
                    color: i == mi ? const Color(0xFFFFF4E8) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: i == mi ? C.orange : const Color(0xFFF2EEE6), width: 2),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Text(Learn.ar(i + 1), style: const TextStyle(color: C.soft, fontSize: 11, height: 1.5)),
                    Text(man[i][0], textAlign: TextAlign.center, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, height: 1.6)),
                    if (i == mi)
                      Container(
                        margin: const EdgeInsets.only(top: 2),
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(color: C.orange, borderRadius: BorderRadius.circular(8)),
                        child: const Text('🌙 الليلة', style: TextStyle(color: Colors.white, fontSize: 10.5, height: 1.6)),
                      ),
                  ]),
                ),
              ),
          ]);
        }),
        const SizedBox(height: 14),
        const Text('﴿وَالْقَمَرَ قَدَّرْنَاهُ مَنَازِلَ حَتَّىٰ عَادَ كَالْعُرْجُونِ الْقَدِيمِ﴾', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, height: 1.9)),
        const Text('سورة يس ٣٩', textAlign: TextAlign.center, style: TextStyle(color: C.soft, fontSize: 12)),
      ]);
    } else if (_spSec == 'planets') {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('٨ كواكب تدور حول الشمس. اضغط أي كوكب وتعرّف عليه 👇', style: TextStyle(color: C.soft, fontSize: 15)),
        const SizedBox(height: 12),
        // .solar: الشمس على اليسار والكواكب بالترتيب
        Directionality(
          textDirection: TextDirection.ltr,
          child: Container(
            height: 112,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
            decoration: BoxDecoration(gradient: const LinearGradient(colors: [Color(0xFF141838), Color(0xFF2D2A66)]), borderRadius: BorderRadius.circular(18)),
            clipBehavior: Clip.antiAlias,
            child: ListView(scrollDirection: Axis.horizontal, children: [
              Transform.translate(
                offset: const Offset(-8, 0),
                child: Container(
                  width: 46,
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.horizontal(right: Radius.circular(92)),
                    gradient: RadialGradient(center: Alignment.centerLeft, radius: 1.6, colors: [Color(0xFFFFF3B0), Color(0xFFFFB43B), Color(0xFFFF8A1E)], stops: [0, .6, 1]),
                    boxShadow: [BoxShadow(color: Color(0x88FFB43B), blurRadius: 24)],
                  ),
                ),
              ),
              for (var i = 0; i < planets.length; i++)
                GestureDetector(
                  onTap: () => _planet(context, planets[i], const []),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 1),
                    child: Center(child: SvgPicture.string(planetSvg(planets[i]), width: (((planets[i]['s'] as num?) ?? 30) * 1.25).roundToDouble())),
                  ),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < planets.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _wcard(
              onTap: () => _planet(context, planets[i], const []),
              child: Row(children: [
                SvgPicture.string(planetSvg(planets[i]), width: 64),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text.rich(TextSpan(children: [
                      TextSpan(text: '${planets[i]['n']}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                      TextSpan(text: '  ${planets[i]['e']}', style: const TextStyle(fontSize: 12, color: C.soft)),
                    ])),
                    Text('${((planets[i]['f'] as List?) ?? const [''])[0]}', style: const TextStyle(fontSize: 13, color: C.soft, height: 1.5)),
                  ]),
                ),
              ]),
            ),
          ),
      ]);
    } else if (_spSec == 'stars') {
      body = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('نجوم وأشياء جميلة تقدر تدوّر عليها في السماء مع أهلك ✨', style: TextStyle(color: C.soft, fontSize: 15)),
        const SizedBox(height: 12),
        for (final st in Learn.stars)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: _wcard(
              onTap: () => _sheet(context, '${st[0]} ${st[1]}', st[2]),
              child: Row(children: [
                Text(st[0], style: const TextStyle(fontSize: 34)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(st[1], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                    Text(st[2], style: const TextStyle(fontSize: 13, color: C.soft, height: 1.55)),
                  ]),
                ),
              ]),
            ),
          ),
      ]);
    } else {
      body = Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(children: [
          const Text('🚀', style: TextStyle(fontSize: 64)),
          const Text('اختبار رواد الفضاء', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, height: 1.8)),
          const Text('٥ أسئلة عن القمر والكواكب والنجوم', style: TextStyle(color: C.soft, fontSize: 15)),
          const SizedBox(height: 14),
          BigButton(
            label: 'ابدأ الاختبار 🧠',
            fontSize: 19,
            onTap: () {
              final qs = [...Learn.spaceQuiz]..shuffle();
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => QuizScreen(
                        title: 'اختبار رواد الفضاء',
                        colors: const [C.night1, Color(0xFF3A3F78), Color(0xFF8C86C9)],
                        questions: qs.take(5).map((r) => QuizQ(prompt: r[0], answer: r[1], wrong: r.sublist(2), big: '🪐')).toList(),
                        onDone: (s, n) => Family.I.logAct('space', s: 'quiz', score: s),
                      )));
            },
          ),
        ]),
      );
    }
    return [
      // .card.mooncard
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment(-.34, -1), end: Alignment(.34, 1), colors: [Color(0xFF1E2350), Color(0xFF3B2F7A)]),
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [BoxShadow(color: Color(0x1C50628A), blurRadius: 28, offset: Offset(0, 10))],
        ),
        child: Column(children: [
          SizedBox(width: 170, height: 182, child: Center(child: SvgPicture.string(moonSvg(age), width: 170, height: 170))),
          const SizedBox(height: 12),
          const Text('قمر الليلة', style: TextStyle(color: lav, fontSize: 13.3, fontWeight: FontWeight.w700)),
          Text(pn, textAlign: TextAlign.center, style: const TextStyle(color: gold, fontSize: 28, fontWeight: FontWeight.w700, height: 1.7)),
          const SizedBox(height: 2),
          Text(pd, textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFFE4E0FF), fontSize: 14, height: 1.6)),
          const SizedBox(height: 8),
          SizedBox(
            width: 229,
            child: Row(children: [
              stat(Learn.ar(math.max(1, age.round())), 'عمره بالأيام'),
              const SizedBox(width: 6),
              stat('${Learn.ar(Learn.illum(age))}٪', 'مضيء'),
              const SizedBox(width: 6),
              stat(m[0], 'منزلته الليلة'),
            ]),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: () {
              HapticFeedback.lightImpact();
              Voice.stop().then((_) => Voice.speak('قمر الليلة $pn. $pd. والقمر الليلة في منزلة ${m[0]}، ومعناها ${m[1]}. ${m[2]}', .45));
            },
            child: Container(
              width: 229,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFF6E3CF)),
                boxShadow: const [BoxShadow(color: Color(0x1A50628A), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: const Text('🔊 احكِ لي عن قمر الليلة', textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFC9650C), fontSize: 16, fontWeight: FontWeight.w700)),
            ),
          ),
        ]),
      ),
      const SizedBox(height: 16),
      // .ensub.spsub
      SizedBox(
        height: 39,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          for (final c in const [('moon', '🌙 منازل القمر'), ('planets', '🪐 الكواكب'), ('stars', '⭐ النجوم'), ('quiz', '🧠 اختبار')])
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.selectionClick();
                  setState(() => _spSec = c.$1);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _spSec == c.$1 ? C.orange : const Color(0xB0FFFFFF),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _spSec == c.$1 ? C.orange : const Color(0xF2FFFFFF), width: 1.5),
                  ),
                  child: Text(c.$2, style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700, color: _spSec == c.$1 ? Colors.white : C.soft)),
                ),
              ),
            ),
        ]),
      ),
      const SizedBox(height: 10),
      SoftCard(padding: const EdgeInsets.all(18), child: body),
    ];
  }

  /// بطاقة بيضا بحدّ (.pcard/.scard في الويب)
  Widget _wcard({required Widget child, VoidCallback? onTap}) => Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18), side: const BorderSide(color: Color(0xFFF2EEE6), width: 2)),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 10), child: child),
        ),
      );

  void _planet(BuildContext context, Map<String, dynamic> p, List<Color> cs) {
    HapticFeedback.lightImpact();
    Family.I.logAct('space', s: p['e'].toString());
    final facts = ((p['f'] as List?) ?? []).map((x) => x.toString()).toList();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: .75,
        maxChildSize: .92,
        builder: (_, sc) => ListView(controller: sc, padding: const EdgeInsets.fromLTRB(22, 18, 22, 30), children: [
          Center(child: SvgPicture.string(planetSvg(p), width: 130)),
          const SizedBox(height: 10),
          Text('${p['n']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800)),
          Text('${p['e']}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: C.soft, fontWeight: FontWeight.w700)),
          const SizedBox(height: 12),
          for (final row in [
            ('☀️', 'بُعده عن الشمس', p['d']),
            ('📏', 'حجمه', p['sz']),
            ('🕐', 'طول اليوم', p['day']),
            ('📅', 'طول السنة', '${Learn.ar(p['yr'] ?? '')} يومًا من أيامنا'),
            ('🌙', 'أقماره', p['mo']),
            ('🌡️', 'الحرارة', p['t']),
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(children: [
                Text(row.$1, style: const TextStyle(fontSize: 22)),
                const SizedBox(width: 10),
                Text('${row.$2}: ', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                Expanded(child: Text('${row.$3 ?? ''}', style: const TextStyle(fontSize: 16, color: C.soft, fontWeight: FontWeight.w600))),
              ]),
            ),
          const SizedBox(height: 6),
          for (final f in facts)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFF3EEFF), borderRadius: BorderRadius.circular(16)),
              child: Text('✨ $f', style: const TextStyle(fontSize: 16, height: 1.6, fontWeight: FontWeight.w600)),
            ),
          const SizedBox(height: 6),
          BigButton(label: 'اقرأ لي', icon: Icons.record_voice_over_rounded, onTap: () => Voice.stop().then((_) => Voice.speak('${p['n']}. ${facts.join(' ')}', .45))),
        ]),
      ),
    ).whenComplete(Voice.stop);
  }

  void _sheet(BuildContext context, String title, String body) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 20, 24, 30),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text(title, style: const TextStyle(fontSize: 19.5, fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          Text(body, textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, height: 1.6, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          SpeakButton('$title. $body'.replaceAll('🌙', '')),
        ]),
      ),
    ).whenComplete(Voice.stop);
  }
}
