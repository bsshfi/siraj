import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../learn.dart';
import '../theme.dart';
import '../widgets/game_card.dart';

/// أصوات النوم (مطر، موج، صحراء، هدوء) + مؤقت يطفي بهدوء — نفس night.js
class Sounds extends ChangeNotifier {
  static final Sounds I = Sounds._();
  Sounds._();

  static const list = [('rain', '🌧️', 'مطر'), ('waves', '🌊', 'موج البحر'), ('desert', '🏜️', 'ليل الصحراء'), ('fan', '🌀', 'هدوء')];
  final AudioPlayer _p = AudioPlayer();
  String? cur;
  DateTime? endAt;
  Timer? _t, _fade;

  String get label => list.firstWhere((x) => x.$1 == cur, orElse: () => ('', '🎵', '')).$3;
  String get icon => list.firstWhere((x) => x.$1 == cur, orElse: () => ('', '🎵', '')).$2;

  Future<void> play(String kind) async {
    await stop(notify: false);
    cur = kind;
    notifyListeners();
    try {
      await _p.setReleaseMode(ReleaseMode.loop);
      await _p.setVolume(0);
      await _p.play(AssetSource('sounds/$kind.wav'));
      _ramp(0, .9, const Duration(seconds: 2));
    } catch (_) {}
  }

  void _ramp(double from, double to, Duration d, [VoidCallback? done]) {
    _fade?.cancel();
    const steps = 20;
    var i = 0;
    _fade = Timer.periodic(Duration(milliseconds: d.inMilliseconds ~/ steps), (t) {
      i++;
      _p.setVolume(from + (to - from) * i / steps);
      if (i >= steps) {
        t.cancel();
        done?.call();
      }
    });
  }

  void setTimer(int min) {
    _t?.cancel();
    endAt = DateTime.now().add(Duration(minutes: min));
    _t = Timer(Duration(minutes: min) - const Duration(seconds: 8), () => _ramp(.9, 0, const Duration(seconds: 8), stop));
    notifyListeners();
  }

  Future<void> stop({bool notify = true}) async {
    _t?.cancel();
    _fade?.cancel();
    endAt = null;
    cur = null;
    try {
      await _p.stop();
    } catch (_) {}
    if (notify) notifyListeners();
  }
}

class SoundsScreen extends StatefulWidget {
  const SoundsScreen({super.key});
  @override
  State<SoundsScreen> createState() => _SoundsScreenState();
}

class _SoundsScreenState extends State<SoundsScreen> {
  Timer? _tick;
  @override
  void initState() {
    super.initState();
    Sounds.I.addListener(_r);
    _tick = Timer.periodic(const Duration(seconds: 15), (_) => _r());
  }

  @override
  void dispose() {
    Sounds.I.removeListener(_r);
    _tick?.cancel();
    super.dispose();
  }

  void _r() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final s = Sounds.I;
    final left = s.endAt != null && s.cur != null ? (s.endAt!.difference(DateTime.now()).inSeconds / 60).ceil().clamp(0, 999) : 0;
    bool on(int m) => s.endAt != null && s.cur != null && (s.endAt!.difference(DateTime.now()).inSeconds / 60 - m).abs() < 1;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      // .snd-sky: سماء بنجوم وقمر
      Container(
        height: 110,
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(gradient: const LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF141838), Color(0xFF2D2A66)]), borderRadius: BorderRadius.circular(18)),
        child: LayoutBuilder(builder: (_, b) => Stack(children: [
              for (var i = 0; i < 22; i++) Positioned(left: b.maxWidth * ((i * 37) % 100) / 100, top: 110 * ((i * 53) % 70) / 100, child: Container(width: 3, height: 3, decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle))),
              const Positioned(top: 18, left: 24, child: Text('🌙', style: TextStyle(fontSize: 48))),
            ])),
      ),
      const Text('أصوات النوم', textAlign: TextAlign.center, style: h2),
      const Text('اختر صوت، وغمّض عيونك… ويطفي لحاله 😴', textAlign: TextAlign.center, style: muted),
      const SizedBox(height: 10),
      Row(children: [
        for (final x in Sounds.list)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  s.cur == x.$1 ? s.stop() : s.play(x.$1);
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 2),
                  decoration: BoxDecoration(color: s.cur == x.$1 ? const Color(0xFFFFF4E8) : const Color(0xFFF4F1FF), borderRadius: BorderRadius.circular(16), border: Border.all(color: s.cur == x.$1 ? C.orange : Colors.transparent, width: 2)),
                  child: Column(children: [
                    Text(x.$2, style: const TextStyle(fontSize: 28)),
                    FittedBox(fit: BoxFit.scaleDown, child: Text(x.$3, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: C.ink))),
                  ]),
                ),
              ),
            ),
          ),
      ]),
      const Padding(padding: EdgeInsets.only(top: 10, bottom: 6), child: Text('يطفي بعد:', textAlign: TextAlign.center, style: muted)),
      Row(children: [
        for (final m in [10, 20, 30])
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: GestureDetector(
                onTap: s.cur == null ? null : () => s.setTimer(m),
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: on(m) ? C.orange : const Color(0xFFF2EFFC), borderRadius: BorderRadius.circular(14)),
                  child: Text('${Learn.ar(m)} د', textAlign: TextAlign.center, style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: on(m) ? Colors.white : C.soft)),
                ),
              ),
            ),
          ),
      ]),
      if (s.cur != null) ...[
        Padding(padding: const EdgeInsets.only(top: 12, bottom: 6), child: Text(left > 0 ? '⏳ باقي ${Learn.ar(left)} دقيقة' : '🎵 شغّال', textAlign: TextAlign.center, style: const TextStyle(color: C.orange, fontSize: 16, fontWeight: FontWeight.w800))),
        AltButton(label: '⏹ إيقاف', onTap: s.stop),
      ],
      TextButton(onPressed: () => Navigator.pop(context), child: const Text('إغلاق', style: TextStyle(color: C.soft, fontSize: 18, fontWeight: FontWeight.w600))),
    ]);
  }
}
