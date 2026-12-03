import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data.dart';
import '../family.dart';
import '../learn.dart';
import '../nav.dart';
import '../theme.dart';
import '../tts.dart';
import '../widgets/common.dart';
import 'english.dart';
import 'story_games.dart';

/// تبويب "العب وتعلّم": الإنجليزي (حروف، كلمات، جمل) + ألعاب
class PlayLearnScreen extends StatefulWidget {
  const PlayLearnScreen({super.key});
  @override
  State<PlayLearnScreen> createState() => _PlayLearnScreenState();
}

class _PlayLearnScreenState extends State<PlayLearnScreen> {
  int _cat = 0;
  int get _sec => Nav.learn.value;

  @override
  void initState() {
    super.initState();
    Nav.learn.addListener(_r);
  }

  @override
  void dispose() {
    Nav.learn.removeListener(_r);
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  bool _logged = false;

  void _say(String t) {
    HapticFeedback.lightImpact();
    Voice.stop().then((_) => Voice.speak(t, .42, en: true));
    if (!_logged) {
      _logged = true;
      Family.I.logAct('en', s: 'browse');
    }
  }

  @override
  Widget build(BuildContext context) {
    return TabPage(
      title: 'العب وتعلّم',
      id: 'learn',
      children: [
        // نفس ترتيب الويب: English أول (يمين) وبعده ألعاب
        SubNav(items: const ['English', 'ألعاب'], icons: const ['abc', 'palette'], index: _sec >= 1 ? 0 : 1, onTap: (i) => Nav.learn.value = i == 0 ? 1 : 0),
        const SizedBox(height: 12),
        if (_sec == 0) ..._games(context),
        if (_sec >= 1) const EnglishSection(),
      ],
    );
  }

  Widget _letters() {
    final l = Learn.letters;
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: l.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: .82),
      itemBuilder: (_, i) {
        final r = l[i];
        return _Tile(
          onTap: () => _say('${r[0]}. ${r[1]}'),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Text('${r[0]}${r[0].toLowerCase()}', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w800, color: C.orange, fontFamily: 'sans-serif', height: 1.1)),
            Text(r[3], style: const TextStyle(fontSize: 32)),
            Text(r[1], style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, fontFamily: 'sans-serif')),
            Text(r[2], style: const TextStyle(fontSize: 12.5, color: C.soft, fontWeight: FontWeight.w700)),
          ]),
        );
      },
    );
  }

  List<Widget> _words() {
    final w = Learn.words;
    final cats = w.keys.toList();
    if (cats.isEmpty) return [];
    if (_cat >= cats.length) _cat = 0;
    final list = w[cats[_cat]]!;
    return [
      Pills(items: cats, index: _cat, onTap: (i) => setState(() => _cat = i)),
      const SizedBox(height: 12),
      GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: list.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, mainAxisSpacing: 10, crossAxisSpacing: 10, childAspectRatio: 1.25),
        itemBuilder: (_, i) {
          final r = list[i];
          return _Tile(
            onTap: () => _say(r[0]),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(r[2], style: const TextStyle(fontSize: 40)),
              Text(r[0], style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800, fontFamily: 'sans-serif')),
              Text(r[1], style: const TextStyle(fontSize: 14, color: C.soft, fontWeight: FontWeight.w700)),
            ]),
          );
        },
      ),
      const SectionTitle('كلمات نشوفها كثير 👀'),
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final s in Learn.sight)
          ActionChip(
            onPressed: () => _say(s),
            label: Text(s, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800, fontFamily: 'sans-serif')),
            backgroundColor: Colors.white,
            side: BorderSide.none,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
      ]),
    ];
  }

  List<Widget> _sentences() {
    final hero = currentHeroes().first;
    return [
      for (final r in Learn.sentences)
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: _Tile(
            onTap: () => _say(r[0].replaceAll('{n}', hero.name)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(children: [
                Text(r[2], style: const TextStyle(fontSize: 30)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(r[0].replaceAll('{n}', hero.name), style: const TextStyle(fontSize: 18.5, fontWeight: FontWeight.w800, fontFamily: 'sans-serif')),
                    ),
                    Text(r[1].replaceAll('{n}', hero.name), style: const TextStyle(fontSize: 14.5, color: C.soft, fontWeight: FontWeight.w700)),
                  ]),
                ),
                const Icon(Icons.volume_up_rounded, color: C.orange),
              ]),
            ),
          ),
        ),
    ];
  }

  /* ---------------- الألعاب ---------------- */
  /// ألعاب: نفس الويب — ألعاب القصة (لوّن المشهد، أحجية الصورة، سؤال وجواب)
  List<Widget> _games(BuildContext context) => const [StoryGamesCard()];
}

class _Tile extends StatelessWidget {
  final Widget child;
  final VoidCallback onTap;
  const _Tile({required this.child, required this.onTap});
  @override
  Widget build(BuildContext context) => Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(borderRadius: BorderRadius.circular(22), onTap: onTap, child: child),
      );
}
