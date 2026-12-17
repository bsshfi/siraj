import 'dart:convert';
import 'dart:async';
import 'dart:math';
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'avatars.dart';
import 'data.dart';
import 'family.dart';
import 'parent_voice.dart';
import 'ramadan.dart';
import 'routine.dart';
import 'learn.dart';
import 'nav.dart';
import 'widgets/common.dart';
import 'notify.dart';
import 'remote.dart';
import 'sky.dart';
import 'screens/kid_editor.dart';
import 'screens/sounds.dart';
import 'widgets/pin.dart';
import 'screens/explore.dart';
import 'screens/reader.dart';
import 'screens/link.dart';
import 'screens/settings.dart';
import 'screens/info.dart';
import 'screens/me.dart';
import 'screens/story_games.dart';
import 'screens/trips.dart';
import 'screens/english.dart';
import 'screens/sky_screen.dart';
import 'screens/parents.dart';
import 'screens/play_learn.dart';
import 'screens/setup.dart';
import 'screens/tonight.dart';
import 'theme.dart';
import 'widgets/game_card.dart';
import 'widgets/stk.dart';
import 'wamd_stats.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // عدّاد الاستخدام المجهول (لوحة الإدارة): متصل الآن، النسخة (APK أو Google Play)، الإصدار
  if (!const bool.fromEnvironment('DEMO')) WamdStats.start('siraj');
  // شريط الحالة شفاف فوق، وأزرار الجوال تحت مخفية (تظهر بالسحب)
  hideNavBar();
  // إذا سحب من تحت وطلعت أزرار النظام، نخفيها بعد ٣ ثواني (مثل الألعاب)
  SystemChrome.setSystemUIChangeCallback((_) async {
    if (DateTime.now().millisecondsSinceEpoch - _navHidAt < 1500) return;
    _navT?.cancel();
    _navT = Timer(const Duration(seconds: 3), hideNavBar);
  });
  // بدون تحديد ألوان الأشرطة (أندرويد ١٥ يرسم من حافة لحافة، وتحديدها صار قديم)
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(statusBarIconBrightness: Brightness.light));
  if (Family.demo) await _seedDemo();
  await Future.wait([Library.load(), Profile.load(), Family.I.load(), Learn.load(), ArtOpts.load(), Sky.load(), Stk.load(), Ramadan.load(), Routine.load(), ParentVoice.load()]);
  runApp(const SirajApp());
}

/// بيانات عرض ثابتة للقطات الشاشة الآلية (--dart-define=DEMO=true فقط)
Future<void> _seedDemo() async {
  final p = await SharedPreferences.getInstance();
  if (p.getString('family_v1') != null) return;
  await p.setBool('notifAsked', true);
  await p.setString('family_v1', jsonEncode({
    'role': 'parent', 'code': 'DEMO0-DEMO0', 'dev': 'demo1234', 'sel': ['k1'], 'tourDone': true, 'parentMode': 'view',
    // نفس بيانات صفحة المقارنة في الويب: ٩ ليالي قراءة لنورة (وخالد معها كل ثالث ليلة)
    'log': [
      for (var i = 0; i < 9; i++)
        () {
          final t = DateTime.now().subtract(Duration(days: i, hours: 2));
          return {
            's': 's00${1 + i % 9}',
            'd': '${t.year}-${t.month.toString().padLeft(2, '0')}-${t.day.toString().padLeft(2, '0')}',
            'k': i % 3 == 2 ? ['k1', 'k2'] : ['k1'],
            't': t.millisecondsSinceEpoch,
          };
        }(),
    ],
    'fam': {
      'kids': [
        {'id': 'k1', 'name': 'نورة', 'g': 'f', 'age': 7, 'av': {}},
        {'id': 'k2', 'name': 'خالد', 'g': 'm', 'age': 6, 'av': {}},
        {'id': 'k3', 'name': 'فهد', 'g': 'm', 'age': 4, 'av': {}},
      ],
      'pin': '1234', 'dad': 'بابا', 'mom': 'ماما', 'bedtime': '20:30', 'remind': true, 'perNight': 2, 'shortKids': true, 'lockOn': false, 'lock': '21:30',
    },
  }));
}

class SirajApp extends StatelessWidget {
  const SirajApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سراج | Siraj',
      debugShowCheckedModeBanner: false,
      theme: sirajTheme(),
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      // محرّك رسم الشخصيات (مخفي) — نفس رسّام نسخة الويب
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        final w = mq.size.width;
        // الخطوط بنفس مقاسات الويب بالضبط (px = dp) مثل سراج على الآيفون: نتجاهل تكبير خط الجوال، ونصغّر شوي على الجوالات الضيقة جدًا
        final sys = mq.textScaler.scale(1).clamp(.85, 1.0);
        final fit = w < 360 ? .92 : 1.0;
        // التابلت: المحتوى في عمود بعرض مريح في النص (مثل نسخة الويب)
        const maxW = 720.0;
        final wide = w > maxW + 40;
        Widget app = MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(sys * fit), size: wide ? Size(maxW, mq.size.height) : mq.size),
          child: child ?? const SizedBox(),
        );
        if (wide) {
          app = DecoratedBox(
            decoration: const BoxDecoration(gradient: SkyBg.gradient),
            child: Center(child: SizedBox(width: maxW, child: ClipRect(child: app))),
          );
        }
        return Stack(children: [
          Positioned(left: 0, top: 0, child: Avatars.host()),
          Positioned.fill(child: app),
        ]);
      },
      home: Profile.hero == null && !Family.I.linked ? const WelcomeScreen() : const Shell(),
      navigatorKey: Shell.nav,
    );
  }
}

/// الهيكل الرئيسي: نفس تبويبات الويب
class Shell extends StatefulWidget {
  const Shell({super.key});
  static final nav = GlobalKey<NavigatorState>();
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int get _tab => Nav.tab.value;
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Nav.tab.addListener(_r);
    Family.I.addListener(_r);
    Sounds.I.addListener(_r);
    // وليّ الأمر طلب تحديث كل أجهزة العيال
    Family.I.onForceUpdate = () {
      final c = Shell.nav.currentContext;
      if (c != null) Remote.check(c, manual: true);
    };
    _tick = Timer.periodic(const Duration(seconds: 30), (_) => _r());
    if (Family.demo) _demoTour();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (Family.demo) return;
      if (mounted) Remote.check(context);
      Family.I.syncNow();
      _tour().then((_) async {
        // نطلب إذن الإشعارات أول ما يدخل (وليّ أمر أو طفل)، ومرة وحدة بس
        await Notify.askOnce();
        Notify.schedule();
      });
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    Nav.tab.removeListener(_r);
    Family.I.removeListener(_r);
    Sounds.I.removeListener(_r);
    _tick?.cancel();
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  /// نسخة العرض: نتنقّل بين الصفحات ونكتب «SIRAJSHOT اسم» عشان المحاكي يصوّر (للمقارنة مع الويب)
  Future<void> _demoTour() async {
    await Future.delayed(const Duration(seconds: 12));
    Future<void> shot(String n) async {
      await Future.delayed(const Duration(milliseconds: 2500));
      // ignore: avoid_print
      print('SIRAJSHOT $n');
      await Future.delayed(const Duration(milliseconds: 1800));
    }

    Future<void> page(String n, int tab, {int? explore, int? learn, String? key}) async {
      Nav.go(tab, explore: explore, learn: learn);
      await Future.delayed(const Duration(milliseconds: 600));
      final c = TabPage.ctl[key ?? ''];
      for (var i = 0; i < 8; i++) {
        if (c != null && c.hasClients) {
          final y = i * 640.0;
          if (i > 0 && y > c.position.maxScrollExtent + 300) break;
          c.jumpTo(y.clamp(0, c.position.maxScrollExtent));
        } else if (i > 0) {
          break;
        }
        await shot('$n-$i');
      }
      if (c != null && c.hasClients) c.jumpTo(0);
    }

    await page('tonight', 0);
    await page('me', 1, key: 'me');
    await page('trips', 2, explore: 0, key: 'explore');
    await page('space', 2, explore: 1, key: 'explore');
    await page('lib', 2, explore: 2, key: 'explore');
    await page('eng', 3, learn: 1, key: 'learn');
    await page('games', 3, learn: 0, key: 'learn');
    await page('dash', 4, key: 'dash');
    Nav.go(0);
    await Future.delayed(const Duration(seconds: 1));
    await _innerTour(shot);
    // ignore: avoid_print
    print('SIRAJSHOT done');
  }

  /// أكبر قائمة قابلة للتمرير في أعلى صفحة/نافذة مفتوحة
  ScrollableState? _topScroll() {
    ScrollableState? best;
    void walk(Element e) {
      if (e is StatefulElement && e.state is ScrollableState) {
        final s = e.state as ScrollableState;
        if (s.position.axis == Axis.vertical && s.position.hasContentDimensions && s.position.maxScrollExtent > 0) best = s;
      }
      e.visitChildren(walk);
    }

    final c = Shell.nav.currentState?.overlay?.context;
    if (c != null) (c as Element).visitChildren(walk);
    return best;
  }

  /// الصفحات الداخلية للمقارنة مع الويب
  Future<void> _innerTour(Future<void> Function(String) shot) async {
    final nav = Shell.nav.currentState!;
    BuildContext ctx() => nav.overlay!.context;
    Future<void> scrolled(String n, {int max = 3}) async {
      await Future.delayed(const Duration(milliseconds: 900));
      for (var i = 0; i < max; i++) {
        final s = _topScroll();
        if (i > 0) {
          if (s == null || i * 640.0 > s.position.maxScrollExtent + 300) break;
          s.position.jumpTo((i * 640.0).clamp(0, s.position.maxScrollExtent));
        }
        await shot('$n-$i');
      }
    }

    Future<void> open(String n, Future<void> Function() o, {int max = 3}) async {
      o();
      await scrolled(n, max: max);
      nav.popUntil((r) => r.isFirst);
      await Future.delayed(const Duration(milliseconds: 700));
    }

    // القارئ
    openStory(ctx(), Library.stories.first);
    await shot('i-reader-0');
    readerDemoJump.value = 5;
    await shot('i-reader-1');
    readerDemoJump.value = 99;
    await shot('i-reader-2');
    readerDemoJump.value = -1;
    nav.popUntil((r) => r.isFirst);
    await Future.delayed(const Duration(milliseconds: 700));
    final c = ctx;
    final demos = <(String, Future<void> Function(), int)>[
      ('i-settings', () => nav.push(MaterialPageRoute(builder: (_) => const SettingsScreen())), 4),
      ('i-kid', () => nav.push(MaterialPageRoute(builder: (_) => KidEditor(kid: Family.I.kidMaps.isNotEmpty ? Family.I.kidMaps.first : null))), 2),
      ('i-who', () => nav.push(MaterialPageRoute(builder: (_) => const WhoScreen())), 1),
      ('i-pin', () => askPin(c()), 1),
      ('i-en-game', () => openCard(c(), EnGame.words(Learn.words.keys.first)), 1),
      ('i-en-reading', () => openCard(c(), const ReadingScreen(i: 0)), 2),
      ('i-en-dialog', () => openCard(c(), const DialogScreen(i: 0)), 2),
      ('i-en-phon', () => openCard(c(), const PhonicsScreen()), 2),
      ('i-en-trace', () => openCard(c(), const TraceScreen()), 1),
      ('i-en-fam', () => openCard(c(), const FamiliesScreen()), 2),
      ('i-en-sight', () => openCard(c(), const SightScreen()), 1),
      ('i-trip', () => openCard(c(), const TripWizard()), 1),
      ('i-sp-mansion', () => openCard(c(), const SpaceCard('m', 3)), 1),
      ('i-sp-planet', () => openCard(c(), const SpaceCard('p', 2)), 2),
      ('i-sp-star', () => openCard(c(), const SpaceCard('s', 1)), 1),
      ('i-quiz', () => openCard(c(), QuizScreen(title: '🧠 اختبار الفضاء', questions: [for (final r in Learn.spaceQuiz.take(5)) QuizQ(prompt: r[0], answer: r[1], wrong: r.sublist(2))])), 1),
      ('i-flag', () => openCard(c(), QuizScreen(title: '🚩 لعبة الأعلام', questions: [QuizQ(prompt: 'علم أي دولة؟', answer: 'تنزانيا', wrong: const ['توفالو', 'الجزائر', 'باربادوس'], big: '🇹🇿')])), 1),
      ('i-puzzle', () => openCard(c(), PuzzleScreen(story: StoryGames.story(), heroes: currentHeroes()), maxWidth: 560), 1),
      ('i-adhkar', () => openCard(c(), AdhkarScreen(kid: currentHeroes().first)), 1),
      ('i-sounds', () => openCard(c(), const SoundsScreen()), 1),
      ('i-about', () => openCard(c(), const AboutScreen()), 2),
      ('i-passport', () => openCard(c(), const PassportScreen()), 1),
    ];
    for (final x in demos) {
      await open(x.$1, x.$2, max: x.$3);
    }
  }

  /// جولة سريعة أول مرة على جهاز الطفل
  Future<void> _tour() async {
    final f = Family.I;
    if (f.tourDone || !f.isChild) return;
    final n = f.myKids.map((k) => k.name).join(' و');
    final steps = [
      ('🌙', 'هلا $n!', 'كل ليلة لك قصة جديدة باسمك، وأنت البطل فيها'),
      ('⭐', 'اجمع النجوم', 'كل قصة تخلصها = نجمة، والشارات تنفتح لك في «أنا»'),
      ('🌍', 'اكتشف العالم', 'سافر لكل الدول، واعرف الكواكب والقمر'),
      ('🧩', 'العب وتعلّم', 'إنجليزي وألعاب وأسئلة على قدّك'),
    ];
    for (var i = 0; i < steps.length; i++) {
      if (!mounted) return;
      final go = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (ctx) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
          content: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(steps[i].$1, style: const TextStyle(fontSize: 60)),
            Text(steps[i].$2, textAlign: TextAlign.center, style: const TextStyle(fontSize: 19.5, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(steps[i].$3, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16.5, color: C.soft, height: 1.6, fontWeight: FontWeight.w600)),
            const SizedBox(height: 16),
            BigButton(label: i == steps.length - 1 ? 'يلا نبدأ! 🚀' : 'التالي', onTap: () => Navigator.pop(ctx, true)),
            if (i < steps.length - 1) TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('تخطي', style: TextStyle(color: C.soft))),
          ]),
        ),
      );
      if (go != true) break;
    }
    f.setTourDone();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      hideNavBar();
      Family.I.syncNow();
      if (mounted) Remote.check(context);
    }
  }

  static const _tabs = [
    ('الليلة', 'navTonight'),
    ('أنا', 'navMe'),
    ('اكتشف', 'navExplore'),
    ('العب وتعلّم', 'navLearn'),
    ('للوالدين', 'navParents'),
  ];

  @override
  Widget build(BuildContext context) {
    final f = Family.I;
    // جهاز الطفل: بدون تبويب الوالدين (الإعدادات من ⚙️ برمز وليّ الأمر)
    final shown = [0, 1, 2, 3, if (!f.isChild) 4];
    if (!shown.contains(_tab)) Nav.tab.value = 0;
    final pages = <Widget>[
      const TonightScreen(),
      const MeScreen(),
      const ExploreScreen(),
      const PlayLearnScreen(),
      f.isChild ? const SizedBox() : const ParentsScreen(),
    ];
    if (f.isLocked) return const _LockScreen();
    // زر الرجوع: من أي تبويب يرجّع لـ«الليلة»، ومن «الليلة» يسأل قبل الخروج
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) async {
        if (did) return;
        if (_tab != 0) {
          Nav.go(0);
          return;
        }
        final out = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('تطلع من سراج؟', style: TextStyle(fontWeight: FontWeight.w800)),
            content: const Text('قصة الليلة تنتظركم 🌙'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('لا، أبقى')),
              TextButton(onPressed: () => Navigator.pop(c, true), child: const Text('إيه، اطلع', style: TextStyle(color: Color(0xFFD33A3A), fontWeight: FontWeight.w700))),
            ],
          ),
        );
        if (out == true) SystemNavigator.pop();
      },
      child: Scaffold(
      extendBody: true,
      body: Stack(children: [
        IndexedStack(index: _tab, children: pages),
        if (Sounds.I.cur != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: MediaQuery.of(context).padding.bottom + 92,
            child: Material(
              color: C.night1,
              borderRadius: BorderRadius.circular(22),
              elevation: 6,
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => openCard(context, const SoundsScreen()),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 6, 8),
                  child: Row(children: [
                    Text(Sounds.I.icon, style: const TextStyle(fontSize: 22)),
                    const SizedBox(width: 10),
                    Expanded(child: Text('أصوات النوم: ${Sounds.I.label}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                    IconButton(onPressed: Sounds.I.stop, icon: const Icon(Icons.stop_circle_rounded, color: Colors.white)),
                  ]),
                ),
              ),
            ),
          ),
      ]),
      bottomNavigationBar: Padding(
        // .bnav في الويب: زجاج أبيض عائم، ارتفاع ٦٨، زوايا ٢٦، بعيد عن الحواف ١٤
        padding: EdgeInsets.fromLTRB(14, 0, 14, max(14.0, MediaQuery.of(context).padding.bottom - 14)),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 452),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  height: 68,
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: const Color(0xD1FFFFFF),
                    borderRadius: BorderRadius.circular(26),
                    border: Border.all(color: const Color(0x14141E32)),
                  ),
                  child: Row(children: [
                    for (final i in shown)
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 1),
                          child: _NavItem(
                            label: _tabs[i].$1,
                            icon: _tabs[i].$2,
                            selected: _tab == i,
                            onTap: () {
                              if (_tab == i) return;
                              HapticFeedback.selectionClick();
                              Nav.tab.value = i;
                            },
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ),
      ),
    ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final String label;
  final String icon;
  final bool selected;
  final VoidCallback onTap;
  const _NavItem({required this.label, required this.icon, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
        height: 54,
        decoration: BoxDecoration(
          gradient: selected ? const LinearGradient(colors: [Color(0xFF8A5CF0), Color(0xFF6A42D8)], begin: Alignment.topCenter, end: Alignment.bottomCenter) : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected ? const [BoxShadow(color: Color(0x526A42D8), blurRadius: 14, offset: Offset(0, 6))] : null,
        ),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          StkIcon(icon, size: 26),
          const SizedBox(height: 3),
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.fade,
              softWrap: false,
              style: TextStyle(fontSize: 11, height: 1.2, fontWeight: selected ? FontWeight.w700 : FontWeight.w500, color: selected ? Colors.white : const Color(0xFF7A8291))),
        ]),
      ),
    );
  }
}

/// قفل وقت النوم على جهاز الطفل (وليّ الأمر يفتحه ٣٠ دقيقة برمزه)
class _LockScreen extends StatelessWidget {
  const _LockScreen();
  @override
  Widget build(BuildContext context) {
    final f = Family.I;
    final n = f.myKids.map((k) => k.name).join(' و');
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFF0E1030), C.night1, C.night2], begin: Alignment.topCenter, end: Alignment.bottomCenter)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Text('🌙', style: TextStyle(fontSize: 90)),
              const Text('حان وقت النوم', style: TextStyle(color: Colors.white, fontSize: 23, fontWeight: FontWeight.w800)),
              const SizedBox(height: 10),
              Text('تصبح على خير يا $n 💤\nموعدنا بكرة مع حكاية جديدة', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white70, fontSize: 18, height: 1.7, fontWeight: FontWeight.w600)),
              const SizedBox(height: 40),
              TextButton(
                onPressed: () async {
                  if (await askPin(context, hint: 'فتح التطبيق ٣٠ دقيقة')) f.setUnlock(DateTime.now().add(const Duration(minutes: 30)).millisecondsSinceEpoch);
                },
                child: const Text('🔓 وليّ الأمر', style: TextStyle(color: Colors.white54, fontSize: 16, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/* أزرار النظام تحت (رجوع/الرئيسية) مخفية، وشريط الساعة فوق ظاهر */
Timer? _navT;
int _navHidAt = 0;
void hideNavBar() {
  _navHidAt = DateTime.now().millisecondsSinceEpoch;
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top]);
}
