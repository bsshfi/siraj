import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter/services.dart';

import '../family.dart';
import '../learn.dart';
import '../nav.dart';
import '../theme.dart';
import '../widgets/game_card.dart';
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
                onTap: () => openCard(context, SpaceCard('m', i)),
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
                  onTap: () => openCard(context, SpaceCard('p', i)),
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
              onTap: () => openCard(context, SpaceCard('p', i)),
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
              onTap: () => openCard(context, SpaceCard('s', Learn.stars.indexOf(st))),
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
              openCard(
                  context,
                  QuizScreen(
                        title: '🧠 اختبار الفضاء',
                        colors: const [C.night1, Color(0xFF3A3F78), Color(0xFF8C86C9)],
                        questions: qs.take(5).map((r) => QuizQ(prompt: r[0], answer: r[1], wrong: r.sublist(2), big: '🪐')).toList(),
                        onDone: (s, n) => Family.I.logAct('space', s: 'quiz', score: s),
                      ));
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
}

/// بطاقات الفضاء (Space.mansion / planet / star في الويب) مع السابق والتالي
class SpaceCard extends StatefulWidget {
  final String kind; // m منزلة · p كوكب · s نجم
  final int i;
  const SpaceCard(this.kind, this.i, {super.key});
  @override
  State<SpaceCard> createState() => _SpaceCardState();
}

class _SpaceCardState extends State<SpaceCard> with SingleTickerProviderStateMixin {
  late int i = widget.i;
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 18))..repeat();

  @override
  void initState() {
    super.initState();
    _say();
  }

  @override
  void dispose() {
    _spin.dispose();
    Voice.stop();
    super.dispose();
  }

  void _say() {
    String t;
    if (widget.kind == 'm') {
      final m = Learn.mansions[i];
      t = '${m[0]}. معنى اسمها ${m[1]}. ${m[2]}';
    } else if (widget.kind == 's') {
      final s = Learn.stars[i];
      t = '${s[1]}. ${s[2]}';
    } else {
      final p = Learn.planets[i];
      t = '${p['n']}. ${((p['f'] as List?) ?? []).join(' ')}';
    }
    if (Family.I.voice) Voice.stop().then((_) => Voice.speak(t, .45));
    Family.I.logAct('space', s: widget.kind == 'p' ? '${Learn.planets[i]['e']}' : '${widget.kind}$i');
  }

  void _go(int d) {
    final n = widget.kind == 'm' ? 28 : widget.kind == 'p' ? 8 : Learn.stars.length;
    HapticFeedback.selectionClick();
    setState(() => i = (i + d + n) % n);
    _say();
  }

  Widget _nav(String a, String b) => Padding(padding: const EdgeInsets.only(top: 10), child: row2(AltButton(label: '→ $a', onTap: () => _go(-1)), AltButton(label: '$b ←', onTap: () => _go(1))));

  Widget _gq(String t) => GqBox(Text(t, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: C.ink, height: 1.6)));

  @override
  Widget build(BuildContext context) {
    if (widget.kind == 'm') {
      final m = Learn.mansions[i];
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 14),
        Text(i == Learn.mansionIdx() ? '🌙' : '✨', textAlign: TextAlign.center, style: const TextStyle(fontSize: 60, height: 1.2)),
        Text(m[0], textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.ink, height: 1.5)),
        Text('المنزلة رقم ${Learn.ar(i + 1)} · معنى اسمها: ${m[1]}', textAlign: TextAlign.center, style: muted),
        const SizedBox(height: 6),
        _gq(m[2]),
        _nav('السابقة', 'التالية'),
      ]);
    }
    if (widget.kind == 's') {
      final s = Learn.stars[i];
      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 14),
        Text(s[0], textAlign: TextAlign.center, style: const TextStyle(fontSize: 90, height: 1.15)),
        Text(s[1], textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.ink, height: 1.5)),
        _gq(s[2]),
      ]);
    }
    final p = Learn.planets[i], e = Learn.planets[2];
    final facts = ((p['f'] as List?) ?? []).map((x) => x.toString()).toList();
    final yr = (p['yr'] as num).toInt(), r = (p['r'] as num?)?.toDouble() ?? 1;
    final hs = currentHeroes();
    final age = hs.isNotEmpty && hs.first.age > 0 ? ([4, 7, 10][(hs.first.age - 1).clamp(0, 2)]) : 10;
    String there = '';
    if (yr != 365) {
      final v = age * 365 / yr;
      there = v >= 1 ? 'عمرك هناك تقريبًا ${Learn.ar((v * 10).round() / 10)} سنة' : 'ما كمّلت سنة وحدة هناك! 😄 (${Learn.ar((v * 100).round())}٪ من سنة)';
    }
    final pw = r > 1 ? 110.0 : (80 * r).roundToDouble(), ew = r > 1 ? math.max(8.0, (110 / r).roundToDouble()) : 80.0;
    Widget ball(double w, Map q) {
      final c = (q['c'] as List).map((x) => hexColor(x.toString())).toList();
      return Container(width: w, height: w, decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(center: const Alignment(-.3, -.4), colors: c)));
    }

    Widget stat(String l, String v) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 7),
          decoration: BoxDecoration(color: const Color(0xFFF4F1FF), borderRadius: BorderRadius.circular(12)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l, style: const TextStyle(fontSize: 13, color: C.soft, height: 1.4)),
            Text(v, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: C.ink, height: 1.4)),
          ]),
        );
    final stats = [
      ('📏 الحجم', '${p['sz']}'),
      ('☀️ البعد عن الشمس', '${p['d']}'),
      ('🌗 طول اليوم', '${p['day']}'),
      ('🗓️ طول السنة', yr == 365 ? '٣٦٥ يومًا' : yr < 1000 ? '${Learn.ar(yr)} يومًا' : 'حوالي ${Learn.ar((yr / 365).round())} سنة من سنواتنا'),
      ('🌙 الأقمار', '${p['mo']}'),
      ('🌡️ الحرارة', '${p['t']}'),
    ];
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 8),
      Center(child: RotationTransition(turns: _spin, child: SvgPicture.string(_ExploreScreenState.planetSvg(p), width: 160))),
      Text.rich(
        TextSpan(children: [
          TextSpan(text: '${p['n']} '),
          TextSpan(text: '${p['e']}', style: const TextStyle(fontSize: 15, color: C.soft, fontWeight: FontWeight.w600)),
        ]),
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: C.ink, height: 1.5),
      ),
      Text('الكوكب رقم ${Learn.ar(i + 1)} من الشمس', textAlign: TextAlign.center, style: muted),
      if (r != 1) ...[
        Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF1E2350), Color(0xFF3B2F7A)]), borderRadius: BorderRadius.circular(16)),
          child: Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.end, children: [
            Column(children: [ball(pw, p), const SizedBox(height: 4), Text('${p['n']}', style: const TextStyle(color: Color(0xFFE4E0FF), fontSize: 12.5))]),
            const SizedBox(width: 18),
            Column(children: [ball(ew, e), const SizedBox(height: 4), const Text('الأرض', style: TextStyle(color: Color(0xFFE4E0FF), fontSize: 12.5))]),
          ]),
        ),
        const Padding(padding: EdgeInsets.only(top: 4), child: Text('الحجم الحقيقي بالمقارنة 👆', textAlign: TextAlign.center, style: TextStyle(fontSize: 12, color: C.soft))),
      ],
      const SizedBox(height: 8),
      GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
        childAspectRatio: 2.6,
        padding: EdgeInsets.zero,
        children: [for (final s in stats) stat(s.$1, s.$2)],
      ),
      if (there.isNotEmpty)
        Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: const Color(0xFFFFF0E0), borderRadius: BorderRadius.circular(12)),
          child: Text('🎂 لو عمرك ${Learn.ar(age)} سنين على الأرض، $there', style: const TextStyle(fontSize: 14.5, color: Color(0xFF9A4D08), fontWeight: FontWeight.w700)),
        ),
      for (final f in facts)
        Container(
          margin: const EdgeInsets.only(top: 6),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(color: const Color(0xFFFFF7EC), borderRadius: BorderRadius.circular(12)),
          child: Text('💡 $f', style: const TextStyle(fontSize: 15, height: 1.7, color: C.ink)),
        ),
      _nav('السابق', 'التالي'),
    ]);
  }
}
