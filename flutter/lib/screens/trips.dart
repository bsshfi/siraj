import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../avatars.dart';
import '../data.dart';
import '../family.dart';
import '../learn.dart';
import '../theme.dart';
import '../widgets/game_card.dart';
import '../widgets/common.dart';
import '../widgets/scene.dart';
import 'kid_editor.dart';
import '../widgets/stk.dart';

/// رحلات حول العالم (trips.js): كل الرحلات تطلع من مطار الملك خالد الدولي بالرياض وترجع له
class Trips {
  static const days = ['', 'يوم واحد', 'يومين', '٣ أيام', '٤ أيام', '٥ أيام', '٦ أيام', 'أسبوع كامل'];
  static const dayN = ['', 'الأول', 'الثاني', 'الثالث', 'الرابع', 'الخامس', 'السادس', 'السابع'];
  static const saudi = {'c': 'SA', 'n': 'السعودية', 'cap': 'الرياض', 'r': 'gcc', 'sc': 'desert'};
  static const rest = ['يوم راحة في الفندق والمسبح', 'home', '🏨'];
  static const months = ['يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو', 'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر'];

  static Map<String, dynamic>? byCode(String c) {
    if (c == 'SA') return saudi;
    for (final x in Learn.countries) {
      if (x['c'] == c) return x;
    }
    return null;
  }

  static String date(num t, {bool year = false}) {
    final d = DateTime.fromMillisecondsSinceEpoch(t.toInt());
    return '${Learn.ar(d.day)} ${months[d.month - 1]}${year ? ' ${Learn.ar(d.year)}' : ''}';
  }

  static Kid kidOf(Map p) => Kid((p['n'] ?? p['name'] ?? '').toString(), p['g'] == 'f' ? 'f' : 'm', av: p['av'] is Map ? Map<String, dynamic>.from(p['av'] as Map) : null);

  /// العائلة + الشخصيات المضافة
  static List<Map<String, dynamic>> people() {
    final f = Family.I;
    return [
      if (f.kids.isNotEmpty) {'id': 'dad', 'n': f.dad, 'g': 'm', 'av': f.parentAv('dad', ArtOpts.allDefaults), 'parent': true},
      if (f.kids.isNotEmpty) {'id': 'mom', 'n': f.mom, 'g': 'f', 'av': f.parentAv('mom', ArtOpts.allDefaults), 'parent': true},
      for (final k in f.kidMaps) {'id': k['id'], 'n': k['name'], 'g': k['g'] == 'f' ? 'f' : 'm', 'av': k['av'] ?? ArtOpts.defaults(k['g'] == 'f' ? 'f' : 'm')},
      if (f.kids.isEmpty) {'id': 'me', 'n': currentHeroes().first.name, 'g': currentHeroes().first.gender, 'av': ArtOpts.defaults(currentHeroes().first.gender)},
      ...f.tripPeople,
    ];
  }

  static Map<String, dynamic> preset(String k) {
    final m = ArtOpts.defaults('m'), w = ArtOpts.defaults('f');
    return switch (k) {
      'girl' => w,
      'man' => {...m, 'outfit': 'thobe', 'head': 'shmagh'},
      'woman' => {...w, 'head': 'hijab', 'outfit': 'dress', 'shirt': 5},
      _ => m,
    };
  }

  /// أنشطة الدولة: معالمها + أكلها + أنشطة عامة
  static List<List<String>> options(Map cn) {
    final inf = Learn.info(cn['c'].toString());
    final sc = cn['sc'].toString();
    final nat = sc == 'desert'
        ? ['رحلة في الصحراء', 'desert', '🐪']
        : sc == 'sea'
            ? ['يوم على الشاطئ', 'sea', '🏖️']
            : sc == 'mountain'
                ? ['نطلع الجبال', 'mountain', '⛰️']
                : ['نتمشى في الطبيعة', 'garden', '🌳'];
    final gen = [
      ['جولة في العاصمة ${cn['cap']}', sc == 'sea' ? 'sea' : 'road', '🏙️'], nat, ['نزور المتحف الوطني', 'road', '🏛️'], ['نتسوّق من السوق الشعبي', 'souq', '🛍️'],
      ['نصلي في أكبر مساجد البلد', 'mosque', '🕌'], ['نلعب في حديقة ألعاب', 'park', '🎢'], ['نزور حديقة الحيوان', 'garden', '🦁'],
    ];
    final food = ['نجرّب ${inf?['food'] ?? 'أكل البلد'}', 'market', '🍽️'];
    final sights = ((inf?['sights'] as List?) ?? []).map((s) => (s as List).map((x) => x.toString()).toList()).toList();
    return inf != null ? [...sights, food, ...gen.sublist(1)] : [gen[0], food, ...gen.sublist(1)];
  }

  static List<Kid> heroes(List people) => people.map((p) => kidOf(p as Map)).toList();
}

/* ======================= تبويب الرحلات ======================= */
class TripsSection extends StatefulWidget {
  const TripsSection({super.key});
  @override
  State<TripsSection> createState() => _TripsSectionState();
}

class _TripsSectionState extends State<TripsSection> {
  void _game(String kind) {
    final f = Family.I, r = math.Random();
    final visited = f.allTrips.map((t) => t['c']).toSet();
    final all = Learn.countries;
    final easy = all.where((x) => Learn.info(x['c'].toString()) != null || visited.contains(x['c']) || x['r'] == 'gcc' || x['r'] == 'arab').toList()..shuffle(r);
    final hard = all.where((x) => !easy.contains(x)).toList()..shuffle(r);
    final pool = [...easy.take(7), ...hard.take(3)];
    final qs = pool.map((a) {
      final wrong = (all.where((x) => x['c'] != a['c'] && (x['r'] == a['r'] || r.nextDouble() < .3)).toList()..shuffle(r)).take(3);
      return QuizQ(
        prompt: kind == 'flag' ? 'علم أي دولة؟' : 'وش عاصمة ${a['n']}؟',
        answer: (kind == 'flag' ? a['n'] : a['cap']).toString(),
        wrong: wrong.map((x) => (kind == 'flag' ? x['n'] : x['cap']).toString()).toList(),
        big: Learn.flag(a['c'].toString()),
      );
    }).toList();
    openCard(context, QuizScreen(title: kind == 'flag' ? '🚩 لعبة الأعلام' : '🏛️ لعبة العواصم', questions: qs, onDone: (s, _) => Family.I.logAct('flags', s: 'flags-$kind', score: s)));
  }

  @override
  Widget build(BuildContext context) {
    final f = Family.I;
    final list = f.allTrips;
    final visited = {...list.map((t) => t['c'].toString()), ...f.passport};
    // .trstats في الويب: ثلاث بطاقات، أيقونة ٤٠ + رقم/اسم + وصف صغير
    Widget stat(String ic, String b, String s, VoidCallback onTap) => Expanded(
          child: SoftCard(
            padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
            onTap: onTap,
            child: SizedBox(
              height: 92,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                StkIcon(ic, size: 40),
                FittedBox(fit: BoxFit.scaleDown, child: Text(b, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 19, height: 1.7))),
                Text(s, style: const TextStyle(color: C.soft, fontSize: 11.1)),
              ]),
            ),
          ),
        );
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // .card.trhero في الويب: بطاقة فاتحة بتدرّج أزرق خفيف
      Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment(-.34, -1), end: Alignment(.34, 1), colors: [Color(0xFFE8F4FF), Colors.white], stops: [0, .6]),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xF2FFFFFF)),
          boxShadow: const [BoxShadow(color: Color(0x1C50628A), blurRadius: 28, offset: Offset(0, 10))],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const SizedBox(height: 117, child: Center(child: Text('✈️', style: TextStyle(fontSize: 54)))),
          const Text('رحلات حول العالم', textAlign: TextAlign.center, style: TextStyle(color: C.ink, fontSize: 22, fontWeight: FontWeight.w700, height: 1.6)),
          const SizedBox(height: 4),
          Text(f.isParent ? 'هنا كل الرحلات اللي سافرها العيال مع العائلة 🌍' : 'اختر مين يسافر معك، وين تروحون، وكم يوم… ويلا! 🌍',
              textAlign: TextAlign.center, style: const TextStyle(color: C.soft, fontSize: 16)),
          const SizedBox(height: 4),
          const Text('🛫 كل الرحلات تطلع من مطار الملك خالد الدولي بالرياض', textAlign: TextAlign.center, style: TextStyle(color: C.soft, fontSize: 13.3)),
          const SizedBox(height: 12),
          BigButton(
            label: '✈️ رحلة جديدة',
            fontSize: 19,
            onTap: () async {
              await openCard(context, const TripWizard());
              if (mounted) setState(() {});
            },
          ),
        ]),
      ),
      const SizedBox(height: 16),
      Row(children: [
        stat('passport', Learn.ar(visited.length), 'جوازي · ختم', () => openCard(context, const PassportScreen())),
        const SizedBox(width: 10),
        stat('flag', 'الأعلام', 'لعبة', () => _game('flag')),
        const SizedBox(width: 10),
        stat('landmark', 'العواصم', 'لعبة', () => _game('cap')),
      ]),
      const SizedBox(height: 12),
      SoftCard(
        padding: const EdgeInsets.all(18),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: '🧳 ${f.isParent ? 'سجل رحلات العيال' : 'رحلاتي'} '),
            TextSpan(text: '${Learn.ar(list.length)} رحلة', style: const TextStyle(fontSize: 15.6)),
          ]), style: const TextStyle(fontSize: 18.7, fontWeight: FontWeight.w700)),
          const SizedBox(height: 18),
          if (list.isEmpty)
            const Padding(padding: EdgeInsets.only(bottom: 12), child: Text('ما فيه رحلات للحين… أول رحلة وين بتكون؟ 🤔', textAlign: TextAlign.center, style: TextStyle(color: C.soft, fontSize: 15)))
          else
            for (final t in list.take(40))
              () {
                final cn = Trips.byCode(t['c'].toString()) ?? {'n': t['c']};
                final ret = t['ret'] == 1 || t['ret'] == true;
                final fr = ret ? (Trips.byCode(t['from'].toString()) ?? {'n': t['from']}) : null;
                final who = ((t['k'] as List?) ?? []).map((id) => f.kidById(id.toString())?.name).whereType<String>().toList();
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  onTap: () => openCard(context, AlbumScreen(trip: t)),
                  leading: Text(Learn.flag(t['c'].toString()), style: const TextStyle(fontSize: 32)),
                  title: Text(ret ? 'العودة للسعودية 💚' : cn['n'].toString(), style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(
                      '${ret ? 'من ${fr!['n']} ${Learn.flag(t['from'].toString())}' : Trips.days[((t['days'] as num?) ?? 0).toInt().clamp(0, 7)]} · ${Trips.date((t['at'] as num?) ?? 0)}${who.isNotEmpty && f.isParent ? ' · رحلة ${who.join(' و')}' : ''}'),
                  trailing: SizedBox(
                    width: 70,
                    height: 40,
                    child: Stack(children: [
                      for (var i = 0; i < math.min(3, ((t['people'] as List?) ?? []).length); i++)
                        Positioned(left: i * 18.0, child: KidFace(kid: Trips.kidOf((t['people'] as List)[i] as Map), size: 32)),
                    ]),
                  ),
                );
              }(),
        ]),
      ),
    ]);
  }
}

/* ======================= معالج الرحلة ======================= */
class TripWizard extends StatefulWidget {
  const TripWizard({super.key});
  @override
  State<TripWizard> createState() => _TripWizardState();
}

class _TripWizardState extends State<TripWizard> {
  // mode → 0 people → 1 place → 2 days → 3 airport → 4 arrive → 5 day → 6 home → 7 welcome
  int step = -1, nDays = 3, d = 0;
  bool ret = false, flying = false, postcard = false;
  String? c;
  final sel = <String>{};
  final picks = <List<String>>[];
  List<List<String>> ops = [];
  String region = 'all', q = '', say = '';
  Map<String, dynamic>? saved;
  bool first = false;

  @override
  void initState() {
    super.initState();
    if (Family.I.isChild) sel.addAll(Family.I.myKids.map((k) => k.id));
  }

  List<Map<String, dynamic>> get travelers => Trips.people().where((p) => sel.contains(p['id'])).toList();
  List<Kid> get hs => Trips.heroes(travelers);
  Map<String, dynamic> get cn => Trips.byCode(c ?? 'SA')!;

  void go(int n) => setState(() {
        step = n;
        postcard = false;
        if (n == 5) _prepDay();
      });

  void _prepDay() {
    final used = picks.map((p) => p[0]).toSet();
    var o = Trips.options(cn).where((x) => !used.contains(x[0])).toList();
    if (o.isEmpty) o = Trips.options(cn);
    ops = [...o.take(6), Trips.rest];
  }

  Future<void> _fly() async {
    setState(() => flying = true);
    final says = ret ? ['الطيارة طارت فوق ${cn['cap']} 🌆', 'فوق الغيوم ☁️☁️', 'بانت أنوار الرياض! 👀'] : ['الطيارة طارت فوق الرياض 🌆', 'فوق الغيوم ☁️☁️', 'شوي ونوصل… 👀'];
    for (final s in says) {
      await Future.delayed(const Duration(milliseconds: 900));
      if (!mounted) return;
      setState(() => say = s);
    }
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;
    flying = false;
    if (ret) {
      _save();
      go(7);
    } else {
      d = 1;
      go(4);
    }
  }

  void _save() {
    final f = Family.I;
    final kidsIn = travelers.where((p) => p['parent'] != true && !p['id'].toString().startsWith('x')).map((p) => p['id']).toList();
    final k = f.isChild ? f.myKids.map((x) => x.id).toList() : kidsIn;
    first = !f.allTrips.any((t) => t['c'] == (ret ? 'SA' : c));
    final t = <String, dynamic>{
      'id': 't${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}',
      'c': ret ? 'SA' : c,
      if (ret) 'from': c,
      if (ret) 'ret': 1,
      'days': ret ? 0 : picks.length,
      'at': DateTime.now().millisecondsSinceEpoch,
      'k': k,
      'people': travelers.map((p) => {'n': p['n'], 'g': p['g'], 'av': p['av']}).toList(),
      'picks': picks,
    };
    saved = t;
    f.addTrip(t);
    f.logAct('trip', s: 'trip-${t['c']}', who: f.kids.where((x) => k.contains(x.id)).toList());
    HapticFeedback.mediumImpact();
  }

  Widget _dots() => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        for (var i = 0; i < 4; i++)
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, color: i <= math.min(step, 3) ? const Color(0xFFFFE9D6) : const Color(0x73F2EFFC)),
            child: Opacity(opacity: i <= math.min(step, 3) ? 1 : .45, child: Text(['👨‍👩‍👧‍👦', '🌍', '🗓️', '🛫'][i], style: const TextStyle(fontSize: 18))),
          ),
      ]);

  Widget _h(String t, [String? s]) => Column(children: [
        Text(t, textAlign: TextAlign.center, style: h2),
        if (s != null) Text(s, textAlign: TextAlign.center, style: muted),
        const SizedBox(height: 12),
      ]);

  Widget _pass({bool back = false}) {
    final inf = Learn.info(c!);
    final tr = travelers;
    final fromC = back ? Learn.flag(c!) : 'RUH', fromN = back ? '${cn['cap']}، ${cn['n']}' : 'الرياض 🇸🇦';
    final toC = back ? 'RUH' : Learn.flag(c!), toN = back ? 'الرياض 🇸🇦' : '${cn['cap']}، ${cn['n']}';
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFCFC6F3), width: 2)),
      child: Column(children: [
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: Row(children: [
            Text('✈️ سراج للطيران', style: TextStyle(color: C.orange, fontWeight: FontWeight.w700, fontSize: 14)),
            Spacer(),
            Text('بطاقة صعود', style: TextStyle(color: C.orange, fontWeight: FontWeight.w700, fontSize: 14)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(children: [
            Row(children: [
              Expanded(child: Column(children: [const Text('من', style: TextStyle(color: C.soft)), Text(fromC, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)), Text(fromN, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5))])),
              const Text('- - ✈️ - -', style: TextStyle(color: C.soft)),
              Expanded(child: Column(children: [const Text('إلى', style: TextStyle(color: C.soft)), Text(toC, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800)), Text(toN, textAlign: TextAlign.center, style: const TextStyle(fontSize: 12.5))])),
            ]),
            const Divider(height: 22),
            Wrap(spacing: 10, runSpacing: 6, alignment: WrapAlignment.center, children: [
              if (!back) Text('🗓️ ${Trips.days[nDays]}', style: const TextStyle(fontWeight: FontWeight.w700)),
              if (inf?['h'] != null) Text('⏱️ ${Learn.ar(inf!['h']).replaceAll('.', '٫')} ساعة طيران تقريبًا', style: const TextStyle(fontWeight: FontWeight.w700)),
              Text('👥 ${Learn.ar(tr.length)} ${tr.length == 1 ? 'مسافر' : 'مسافرين'}', style: const TextStyle(fontWeight: FontWeight.w700)),
            ]),
            const SizedBox(height: 10),
            Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
              for (final p in tr) Column(children: [KidFace(kid: Trips.kidOf(p), size: 40), Text(p['n'].toString(), style: const TextStyle(fontSize: 12))]),
            ]),
          ]),
        ),
      ]),
    );
  }

  Future<void> _addPerson() async {
    final name = TextEditingController();
    var type = 'boy';
    await openCard(
      context,
      StatefulBuilder(
        builder: (ctx, ss) => Padding(
          padding: const EdgeInsets.only(top: 6),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text('➕ شخصية جديدة', textAlign: TextAlign.center, style: h2),
            const Text('جدّو، تيتة، خالو، صديق…', textAlign: TextAlign.center, style: muted),
            const SizedBox(height: 10),
            TextField(
              controller: name,
              maxLength: 16,
              decoration: InputDecoration(counterText: '', hintText: 'الاسم', filled: true, fillColor: const Color(0xFFF4F7FC), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none)),
            ),
            const SizedBox(height: 10),
            Row(children: [
              for (final t in [('boy', 'ولد'), ('girl', 'بنت'), ('man', 'رجل'), ('woman', 'امرأة')])
                Expanded(
                  child: GestureDetector(
                    onTap: () => ss(() => type = t.$1),
                    child: Container(
                      margin: const EdgeInsets.all(3),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(color: type == t.$1 ? const Color(0xFFFFF1E6) : const Color(0xFFF6F3FF), borderRadius: BorderRadius.circular(18), border: Border.all(color: type == t.$1 ? C.orange : Colors.transparent, width: 3)),
                      child: Column(children: [
                        SizedBox(height: 70, child: KidAvatar(kid: Kid(t.$2, RegExp('girl|woman').hasMatch(t.$1) ? 'f' : 'm', av: Trips.preset(t.$1)))),
                        Text(t.$2, style: const TextStyle(fontWeight: FontWeight.w800)),
                      ]),
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: 12),
            BigButton(
              fontSize: 19,
              label: 'أضفها ✓',
              onTap: () {
                final n = name.text.trim();
                if (n.isEmpty) return;
                final p = {'id': 'x${DateTime.now().millisecondsSinceEpoch.toRadixString(36)}', 'n': n, 'g': RegExp('girl|woman').hasMatch(type) ? 'f' : 'm', 'av': Trips.preset(type)};
                Family.I.saveTripPeople([...Family.I.tripPeople, p]);
                sel.add(p['id'].toString());
                Navigator.pop(ctx);
              },
            ),
          ]),
        ),
      ),
    );
    if (mounted) setState(() {});
  }

  Widget _body() {
    switch (step) {
      case -1:
        Widget m(String e, String t, String s, bool r) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Material(
                color: r ? const Color(0xFFEAF8EE) : Colors.white,
                borderRadius: BorderRadius.circular(22),
                child: InkWell(
                  borderRadius: BorderRadius.circular(22),
                  onTap: () {
                    ret = r;
                    go(0);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
                    child: Column(children: [
                      Text(e, style: const TextStyle(fontSize: 44, height: 1.2)),
                      const SizedBox(height: 6),
                      Text(t, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: C.ink)),
                      Text(s, style: const TextStyle(color: C.soft, fontSize: 14)),
                    ]),
                  ),
                ),
              ),
            );
        return Column(children: [
          _h('وش نوع الرحلة؟ ✈️', 'اختر وحدة'),
          m('🛫', 'رحلة من الرياض', 'نسافر لأي دولة في العالم 🌍', false),
          m('🇸🇦', 'راجعين للسعودية', 'كنا مسافرين برّا… ونرجع لبلدنا 💚', true),
        ]);
      case 0:
        final ps = Trips.people();
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _dots(),
          const SizedBox(height: 10),
          _h('مين بيسافر؟ 🧳', 'اختر المسافرين (تقدر تضيف شخصيات)'),
          Wrap(spacing: 10, runSpacing: 10, alignment: WrapAlignment.center, children: [
            for (final p in ps)
              GestureDetector(
                onTap: () => setState(() => sel.contains(p['id']) ? sel.remove(p['id']) : sel.add(p['id'].toString())),
                child: Container(
                  width: 92,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: sel.contains(p['id']) ? const Color(0xFFFFF1E6) : const Color(0xFFF6F3FF),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: sel.contains(p['id']) ? C.orange : Colors.transparent, width: 3),
                  ),
                  child: Stack(children: [
                    Column(children: [
                      SizedBox(height: 86, child: KidAvatar(kid: Trips.kidOf(p))),
                      FittedBox(fit: BoxFit.scaleDown, child: Text(p['n'].toString(), style: const TextStyle(fontWeight: FontWeight.w800))),
                    ]),
                    if (p['id'].toString().startsWith('x'))
                      Positioned(
                        top: 0,
                        left: 0,
                        child: GestureDetector(
                          onTap: () {
                            Family.I.saveTripPeople(Family.I.tripPeople.where((x) => x['id'] != p['id']).toList());
                            setState(() => sel.remove(p['id']));
                          },
                          child: const Text('✕', style: TextStyle(color: Color(0xFFD33A3A), fontWeight: FontWeight.w800)),
                        ),
                      ),
                  ]),
                ),
              ),
            GestureDetector(
              onTap: _addPerson,
              child: Container(
                width: 92,
                height: 118,
                decoration: BoxDecoration(color: const Color(0xFFF6F3FF), borderRadius: BorderRadius.circular(18)),
                child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('➕', style: TextStyle(fontSize: 30)), Text('شخصية', style: TextStyle(fontWeight: FontWeight.w800))]),
              ),
            ),
          ]),
          const SizedBox(height: 16),
          Opacity(opacity: sel.isEmpty ? .5 : 1, child: BigButton(label: 'التالي: وين نروح؟ 🌍', onTap: () {
            if (sel.isNotEmpty) go(1);
          })),
        ]);
      case 1:
        final qq = q.trim();
        final list = Learn.countries.where((x) => (region == 'all' || x['r'] == region) && (qq.isEmpty || x['n'].toString().contains(qq) || x['cap'].toString().contains(qq))).toList()
          ..sort((a, b) => (Learn.info(b['c'].toString()) != null ? 1 : 0) - (Learn.info(a['c'].toString()) != null ? 1 : 0));
        final regs = Learn.regions;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _dots(),
          const SizedBox(height: 10),
          _h(ret ? 'من وين راجعين؟ 🌍' : 'وين نروح؟ 🌍'),
          TextField(
            onChanged: (v) => setState(() => q = v),
            decoration: InputDecoration(
              hintText: '🔍 دوّر على دولة…',
              hintStyle: const TextStyle(color: Color(0xFFB3BBCB)),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE4DEF7), width: 1.5)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFFE4DEF7), width: 1.5)),
            ),
          ),
          const SizedBox(height: 8),
          Pills(items: regs.map((r) => r[1]).toList(), index: math.max(0, regs.indexWhere((r) => r[0] == region)), onTap: (i) => setState(() => region = regs[i][0])),
          const SizedBox(height: 10),
          GridView.count(
            crossAxisCount: 3,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: .95,
            children: [
              for (final x in list)
                Material(
                  color: const Color(0xFFF6F3FF),
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () {
                      c = x['c'].toString();
                      go(2);
                    },
                    child: Stack(children: [
                      Center(
                        child: Column(mainAxisSize: MainAxisSize.min, children: [
                          Text(Learn.flag(x['c'].toString()), style: const TextStyle(fontSize: 36)),
                          Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: Text(x['n'].toString(), textAlign: TextAlign.center, maxLines: 2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5))),
                        ]),
                      ),
                      if (Learn.info(x['c'].toString()) != null) const Positioned(top: 4, left: 6, child: Text('⭐', style: TextStyle(fontSize: 12))),
                    ]),
                  ),
                ),
            ],
          ),
          if (list.isEmpty) const Text('ما لقيت شي 🤔', textAlign: TextAlign.center, style: muted),
          const SizedBox(height: 12),
          AltButton(label: '→ رجوع', onTap: () => go(0)),
        ]);
      case 2:
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _dots(),
          const SizedBox(height: 10),
          if (ret) _h('بطاقة العودة 🇸🇦', 'راجعين لبلدنا 💚') else _h('كم يوم؟ 🗓️'),
          if (!ret)
            Wrap(alignment: WrapAlignment.center, spacing: 6, runSpacing: 6, children: [
              for (var n = 1; n <= 7; n++)
                GestureDetector(
                  onTap: () => setState(() => nDays = n),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: nDays == n ? C.orange : const Color(0xFFF2EFFC), shape: BoxShape.circle),
                    child: Text(Learn.ar(n), style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: nDays == n ? Colors.white : C.ink)),
                  ),
                ),
            ]),
          const SizedBox(height: 12),
          _pass(back: ret),
          const SizedBox(height: 14),
          row2(BigButton(label: 'للمطار 🛫', fontSize: 19, onTap: () => go(3)), AltButton(label: 'غيّر الدولة', onTap: () => go(1))),
        ]);
      case 3:
        final no = Learn.ar(100 + (ret ? (c!.codeUnitAt(1) * 7 + c!.codeUnitAt(0)) : (c!.codeUnitAt(0) * 7 + c!.codeUnitAt(1))) % 900);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _h(ret ? '🛫 مطار ${cn['cap']}' : '🛫 مطار الملك خالد الدولي', ret ? '${cn['n']} · رحلة رقم SJ$no إلى الرياض' : 'الرياض · رحلة رقم SJ$no إلى ${cn['n']}'),
          SceneArt(scene: 'road', prop: '🛫', heroes: hs, radius: 22),
          const SizedBox(height: 16),
          LayoutBuilder(builder: (_, box) {
            return SizedBox(
              height: 70,
              child: Stack(children: [
                Positioned(left: 30, right: 30, top: 18, child: Container(height: 3, color: const Color(0xFFCFC6F3))),
                Positioned(right: 0, top: 6, child: Column(children: [Text(ret ? Learn.flag(c!) : '🇸🇦', style: const TextStyle(fontSize: 26)), Text(ret ? cn['cap'].toString() : 'الرياض', style: const TextStyle(fontSize: 12))])),
                Positioned(left: 0, top: 6, child: Column(children: [Text(ret ? '🇸🇦' : Learn.flag(c!), style: const TextStyle(fontSize: 26)), Text(ret ? 'الرياض' : cn['cap'].toString(), style: const TextStyle(fontSize: 12))])),
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 3400),
                  curve: Curves.easeInOut,
                  right: flying ? box.maxWidth - 80 : 40,
                  top: flying ? 0 : 14,
                  child: Transform.flip(flipX: true, child: const Text('✈️', style: TextStyle(fontSize: 30))),
                ),
              ]),
            );
          }),
          const SizedBox(height: 10),
          Text(say.isEmpty ? (ret ? 'اربطوا الأحزمة… راجعين لبلدنا 💚' : 'اربطوا الأحزمة… ونقول دعاء السفر 🤲') : say,
              textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: C.orange)),
          const SizedBox(height: 14),
          Opacity(opacity: flying ? .5 : 1, child: BigButton(label: 'انطلق ✈️', onTap: () {
            if (!flying) _fly();
          })),
        ]);
      case 4:
        final inf = Learn.info(c!);
        Widget fact(String e, String l, String v) => Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: const Color(0xFFF6F3FF), borderRadius: BorderRadius.circular(14)),
              child: Column(children: [Text(e, style: const TextStyle(fontSize: 24)), Text(l, style: const TextStyle(color: C.soft, fontSize: 12)), Text(v, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w800))]),
            );
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(Learn.flag(c!), textAlign: TextAlign.center, style: const TextStyle(fontSize: 80)),
          _h('وصلنا ${cn['n']}! 🎉', inf != null ? 'يقولون هنا: ${inf['hi']}' : null),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 8,
            crossAxisSpacing: 8,
            childAspectRatio: 1.6,
            children: [
              fact('🏛️', 'العاصمة', cn['cap'].toString()),
              if (inf != null) ...[fact('🗣️', 'اللغة', inf['lang'].toString()), fact('💰', 'العملة', inf['cur'].toString()), fact('🍽️', 'أكلة مشهورة', inf['food'].toString())]
              else fact('🌍', 'القارة', Learn.regions.firstWhere((r) => r[0] == cn['r'], orElse: () => ['', '']).elementAt(1)),
            ],
          ),
          if (inf?['fact'] != null)
            Container(
              margin: const EdgeInsets.only(top: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFFFF6D6), borderRadius: BorderRadius.circular(16)),
              child: Text('💡 هل تعرف؟ ${inf!['fact']}', style: const TextStyle(fontWeight: FontWeight.w600, height: 1.6)),
            ),
          const SizedBox(height: 14),
          BigButton(label: 'نبدأ اليوم ${Trips.dayN[1]} ☀️', onTap: () => go(5)),
        ]);
      case 5:
        if (postcard) {
          final o = picks.last, last = d >= nDays;
          return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Stack(children: [
              SceneArt(scene: o[1], prop: o[2], heroes: hs, radius: 22),
              Positioned(top: 8, left: 10, child: Transform.rotate(angle: -.2, child: Text(Learn.flag(c!), style: const TextStyle(fontSize: 34)))),
            ]),
            const SizedBox(height: 10),
            SoftCard(
              padding: const EdgeInsets.all(14),
              child: Column(children: [
                Text('اليوم ${Trips.dayN[d]}: ${o[0]} ${o[2]}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
                Text('${travelers.map((p) => p['n']).join(' و')} · ${cn['n']}', style: const TextStyle(color: C.soft)),
              ]),
            ),
            const SizedBox(height: 14),
            BigButton(
              label: last ? 'نرجع الرياض 🛬🇸🇦' : 'اليوم ${Trips.dayN[d + 1]} ☀️',
              onTap: () {
                if (last) {
                  _save();
                  go(6);
                } else {
                  d++;
                  go(5);
                }
              },
            ),
            if (!last)
              TextButton(
                onPressed: () {
                  nDays = picks.length;
                  _save();
                  go(6);
                },
                child: const Text('🛬 نرجع الرياض الحين', style: TextStyle(fontWeight: FontWeight.w800)),
              ),
          ]);
        }
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          _h('☀️ اليوم ${Trips.dayN[d]} في ${cn['n']}', 'وش نسوي اليوم؟ (باقي ${Learn.ar(nDays - d + 1)} ${nDays - d + 1 == 1 ? 'يوم' : 'أيام'})'),
          for (final o in ops)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: o == Trips.rest ? const Color(0xFFEAF7EE) : const Color(0xFFF6F3FF),
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () {
                    HapticFeedback.selectionClick();
                    setState(() {
                      picks.add(o);
                      postcard = true;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(children: [Text(o[2], style: const TextStyle(fontSize: 32)), const SizedBox(width: 12), Expanded(child: Text(o[0], style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17, color: C.ink)))]),
                  ),
                ),
              ),
            ),
          if (d > 1)
            TextButton(
              onPressed: () {
                nDays = picks.length;
                _save();
                go(6);
              },
              child: const Text('🛬 نرجع الرياض الحين', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
        ]);
      case 6:
      case 7:
        final home = step == 6;
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!home) const Text('🇸🇦', textAlign: TextAlign.center, style: TextStyle(fontSize: 70)),
          SceneArt(scene: home ? 'road' : 'desert', prop: home ? '🛬' : '🇸🇦', heroes: hs, radius: 22),
          const SizedBox(height: 12),
          _h(home ? 'الحمد لله على السلامة 🇸🇦' : 'أهلًا بكم في بلدكم 💚', home ? 'رجعنا الرياض من ${cn['n']} ${Learn.flag(c!)}' : 'الحمد لله على السلامة، رجعنا من ${cn['n']} ${Learn.flag(c!)}'),
          Center(
            child: Transform.rotate(
              angle: -.08,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(border: Border.all(color: home ? const Color(0xFFD33A3A) : const Color(0xFF1E8E4A), width: 3), borderRadius: BorderRadius.circular(14), color: Colors.white),
                child: Column(children: [
                  Text(home ? Learn.flag(c!) : '🇸🇦', style: const TextStyle(fontSize: 34)),
                  Text(home ? cn['n'].toString() : 'السعودية', style: const TextStyle(fontWeight: FontWeight.w800)),
                  Text(Trips.date(DateTime.now().millisecondsSinceEpoch, year: true), style: const TextStyle(fontSize: 12, color: C.soft)),
                ]),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text('${first ? (home ? 'ختم جديد في جوازك! 📕' : 'ختم السعودية دخل جوازك! 📕') : 'ختم جديد في جوازك 📕'} وانحفظت الرحلة في سجل الرحلات 🧳', textAlign: TextAlign.center, style: const TextStyle(color: Color(0xFF34406E))),
          const SizedBox(height: 14),
          if (home && saved != null)
            BigButton(label: '📸 ألبوم الرحلة', onTap: () => Navigator.of(context).pushReplacement(cardRoute(AlbumScreen(trip: saved!)))),
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('تمام 💚', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
        ]);
    }
    return const SizedBox();
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 4),
        child: AnimatedSwitcher(duration: const Duration(milliseconds: 300), child: KeyedSubtree(key: ValueKey('$step$postcard$d'), child: _body())),
      );
}

/* ======================= الألبوم والجواز (نوافذ عائمة مثل الويب) ======================= */
class AlbumScreen extends StatelessWidget {
  final Map<String, dynamic> trip;
  const AlbumScreen({super.key, required this.trip});
  @override
  Widget build(BuildContext context) {
    final t = trip;
    final ret = t['ret'] == 1 || t['ret'] == true;
    final cn = Trips.byCode(t['c'].toString()) ?? {'n': t['c']};
    final ppl = (t['people'] as List?) ?? [];
    final hs = Trips.heroes(ppl);
    final picks = ((t['picks'] as List?) ?? []).map((p) => (p as List).map((x) => x.toString()).toList()).toList();
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 6),
      Text(ret ? '🇸🇦 العودة للسعودية' : '${Learn.flag(t['c'].toString())} رحلة ${cn['n']}', textAlign: TextAlign.center, style: h2),
      Text('${ret ? 'من ${(Trips.byCode(t['from'].toString()) ?? {'n': t['from']})['n']} ${Learn.flag(t['from'].toString())}' : Trips.days[((t['days'] as num?) ?? 0).toInt().clamp(0, 7)]} · ${Trips.date((t['at'] as num?) ?? 0, year: true)}',
          textAlign: TextAlign.center, style: muted),
      const SizedBox(height: 4),
      Wrap(spacing: 6, runSpacing: 6, alignment: WrapAlignment.center, children: [
        for (final p in ppl) Column(children: [KidFace(kid: Trips.kidOf(p as Map), size: 38), Text(p['n'].toString(), style: const TextStyle(fontSize: 12, color: C.ink))]),
      ]),
      const SizedBox(height: 12),
      if (ret)
        _card(SceneArt(scene: 'desert', prop: '🇸🇦', heroes: hs, radius: 18), 'أهلًا بكم في بلدكم 💚', '', '🇸🇦', 0)
      else
        for (var i = 0; i < picks.length; i++) _card(SceneArt(scene: picks[i][1], prop: picks[i][2], heroes: hs, radius: 18), 'اليوم ${i + 1 < Trips.dayN.length ? Trips.dayN[i + 1] : Learn.ar(i + 1)}:', ' ${picks[i][0]} ${picks[i][2]}', null, i),
      AltButton(label: 'إغلاق', onTap: () => Navigator.pop(context)),
    ]);
  }

  // .postcard: أبيض، مايل شوي، وختم دائري منقّط
  Widget _card(Widget art, String b, String rest, String? stamp, int i) => Transform.rotate(
        angle: (i.isEven ? -1 : 1) * math.pi / 180,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x222B2350), blurRadius: 18, offset: Offset(0, 6))]),
          child: Column(children: [
            Stack(children: [
              art,
              if (stamp != null)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Transform.rotate(
                    angle: -12 * math.pi / 180,
                    child: Container(width: 52, height: 52, alignment: Alignment.center, decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, border: Border.all(color: C.orange, width: 3)), child: Text(stamp, style: const TextStyle(fontSize: 30))),
                  ),
                ),
            ]),
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 2),
              child: Text.rich(TextSpan(children: [TextSpan(text: b, style: const TextStyle(fontWeight: FontWeight.w800)), TextSpan(text: rest)]), textAlign: TextAlign.center, style: const TextStyle(fontSize: 17, color: C.ink)),
            ),
          ]),
        ),
      );
}

class PassportScreen extends StatelessWidget {
  const PassportScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final map = <String, (int, num)>{};
    for (final t in Family.I.allTrips) {
      final c = t['c'].toString(), at = (t['at'] as num?) ?? 0;
      final o = map[c];
      map[c] = o == null ? (1, at) : (o.$1 + 1, math.min(o.$2, at));
    }
    for (final c in Family.I.passport) {
      map.putIfAbsent(c, () => (1, 0));
    }
    final codes = map.keys.toList()..sort((a, b) => map[a]!.$2.compareTo(map[b]!.$2));
    final total = Learn.countries.length + 1;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: 44),
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF0E6B3B), Color(0xFF0A4F2C)]), borderRadius: BorderRadius.circular(22)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Text('🇸🇦', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, height: 1.2)),
          const Text('جواز سفر سراج', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white)),
          Text('زرت ${Learn.ar(codes.length)} من ${Learn.ar(total)} دولة', textAlign: TextAlign.center, style: const TextStyle(fontSize: 14, color: Color(0xD9FFFFFF))),
          const SizedBox(height: 8),
          ClipRRect(borderRadius: BorderRadius.circular(9), child: LinearProgressIndicator(value: math.max(.02, codes.length / total), minHeight: 10, color: const Color(0xFFFFD35C), backgroundColor: const Color(0x33FFFFFF))),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: const Color(0xFFFFF9EC), borderRadius: BorderRadius.circular(16)),
            child: codes.isEmpty
                ? const Text('الجواز فاضي… سافر وخذ أول ختم ✈️', textAlign: TextAlign.center, style: muted)
                : GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    padding: EdgeInsets.zero,
                    children: [
                      for (var i = 0; i < codes.length; i++)
                        Transform.rotate(
                          angle: (((i * 37) % 24) - 12) * math.pi / 180,
                          child: Container(
                            decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFC8452B), width: 3)),
                            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              Text(Learn.flag(codes[i]), style: const TextStyle(fontSize: 34, height: 1.1)),
                              FittedBox(fit: BoxFit.scaleDown, child: Text((Trips.byCode(codes[i]) ?? {'n': codes[i]})['n'].toString(), style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: Color(0xFF8A2C1A)))),
                              Text(map[codes[i]]!.$1 > 1 ? '×${Learn.ar(map[codes[i]]!.$1)}' : (map[codes[i]]!.$2 > 0 ? Trips.date(map[codes[i]]!.$2) : ''), style: const TextStyle(fontSize: 11.5, color: Color(0xFF8A2C1A))),
                            ]),
                          ),
                        ),
                    ],
                  ),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      AltButton(label: 'إغلاق', onTap: () => Navigator.pop(context)),
    ]);
  }
}
