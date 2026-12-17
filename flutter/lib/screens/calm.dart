import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:screen_brightness/screen_brightness.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../learn.dart';
import 'sounds.dart';

/// يفتح «نوم هادي»: الشاشة تخفت شوي شوي مع صوت هادي، وتنطفي بعد ١٠-١٥ دقيقة
Future<void> openCalm(BuildContext context) {
  HapticFeedback.lightImpact();
  return Navigator.of(context).push(PageRouteBuilder(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 900),
    pageBuilder: (_, a, __) => FadeTransition(opacity: a, child: const CalmScreen()),
  ));
}

class CalmScreen extends StatefulWidget {
  const CalmScreen({super.key});
  @override
  State<CalmScreen> createState() => _CalmScreenState();
}

class _CalmScreenState extends State<CalmScreen> with SingleTickerProviderStateMixin {
  String _snd = 'rain';
  int _min = 15;
  bool _on = false, _ui = true, _over = false;
  DateTime? _start;
  Timer? _tick, _hideUi;
  double _b0 = .5, _dim = 0;
  late final AnimationController _breath = AnimationController(vsync: this, duration: const Duration(seconds: 5))..repeat(reverse: true);

  @override
  void initState() {
    super.initState();
    ScreenBrightness.instance.application.then((v) => _b0 = v).catchError((_) => .5);
  }

  Future<void> _go() async {
    HapticFeedback.mediumImpact();
    setState(() {
      _on = true;
      _over = false;
      _start = DateTime.now();
    });
    try {
      await WakelockPlus.enable();
    } catch (_) {}
    await Sounds.I.play(_snd);
    Sounds.I.setTimer(_min);
    _tick?.cancel();
    _tick = Timer.periodic(const Duration(seconds: 2), (_) => _step());
    _poke();
  }

  /// الشاشة تخفت تدريجيًا: أول دقيقتين نزول سريع، وبعدها لين آخر الوقت شبه مطفية
  void _step() {
    if (!mounted || _start == null) return;
    final el = DateTime.now().difference(_start!).inSeconds, tot = _min * 60;
    final p = (el / tot).clamp(0.0, 1.0);
    final b = el < 120 ? _b0 - (_b0 - .12) * (el / 120) : .12 - .11 * ((el - 120) / (tot - 120)).clamp(0.0, 1.0);
    try {
      ScreenBrightness.instance.setApplicationScreenBrightness(b.clamp(.01, 1.0));
    } catch (_) {}
    setState(() => _dim = (p * 1.15).clamp(0.0, .92));
    if (el >= tot) _end();
  }

  /// خلص الوقت: نوقف الصوت ونخلّي الجوال يطفي الشاشة بنفسه
  Future<void> _end() async {
    _tick?.cancel();
    setState(() {
      _over = true;
      _ui = false;
      _dim = 1;
    });
    try {
      await WakelockPlus.disable();
    } catch (_) {}
  }

  void _poke() {
    setState(() => _ui = true);
    _hideUi?.cancel();
    if (_on) _hideUi = Timer(const Duration(seconds: 6), () => mounted ? setState(() => _ui = false) : null);
  }

  Future<void> _stop() async {
    _tick?.cancel();
    _hideUi?.cancel();
    await Sounds.I.stop();
    try {
      await WakelockPlus.disable();
      await ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _tick?.cancel();
    _hideUi?.cancel();
    _breath.dispose();
    try {
      WakelockPlus.disable();
      ScreenBrightness.instance.resetApplicationScreenBrightness();
    } catch (_) {}
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final left = _start == null ? _min * 60 : (_min * 60 - DateTime.now().difference(_start!).inSeconds).clamp(0, 99999);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (did, _) {
        if (!did) _stop();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF070A1C),
        body: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _on ? _poke : null,
          child: Stack(children: [
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF141A3D), Color(0xFF0A0E26), Color(0xFF05060F)]),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 440),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      AnimatedBuilder(
                        animation: _breath,
                        builder: (_, __) => Transform.scale(
                          scale: 1 + _breath.value * .08,
                          child: Container(
                            width: 130,
                            height: 130,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(shape: BoxShape.circle, boxShadow: [BoxShadow(color: const Color(0xFFFFE9A8).withValues(alpha: .12 + _breath.value * .16), blurRadius: 60, spreadRadius: 10)]),
                            child: const Text('🌙', style: TextStyle(fontSize: 84)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 18),
                      Text(_on ? 'تنفّس بهدوء… وغمّض عيونك 😴' : 'نوم هادي', textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 6),
                      Text(
                        _on ? 'الشاشة بتخفت شوي شوي وتنطفي لحالها' : 'صوت هادي، والشاشة تخفت شوي شوي، وبعدها تنطفي لحالها',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white60, fontSize: 15, height: 1.6, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 22),
                      AnimatedOpacity(
                        opacity: !_on || _ui ? 1 : 0,
                        duration: const Duration(milliseconds: 800),
                        child: IgnorePointer(ignoring: _on && !_ui, child: _controls(left)),
                      ),
                    ]),
                  ),
                ),
              ),
            ),
            // طبقة الظلام اللي تزيد مع الوقت
            IgnorePointer(child: AnimatedContainer(duration: const Duration(seconds: 2), color: Colors.black.withValues(alpha: _ui && !_over ? _dim * .5 : _dim))),
          ]),
        ),
      ),
    );
  }

  Widget _controls(int left) {
    if (_on) {
      return Column(children: [
        Text('${Sounds.I.icon} ${Sounds.I.label} · باقي ${Learn.ar(left ~/ 60)} د', style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        OutlinedButton(
          onPressed: _stop,
          style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white38, width: 1.5), padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          child: const Text('⏹ إيقاف', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
      ]);
    }
    Widget pill(String t, bool on, VoidCallback f) => Padding(
          padding: const EdgeInsets.all(4),
          child: Material(
            color: on ? const Color(0xFF8B5CF6) : Colors.white10,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.selectionClick();
                f();
              },
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10), child: Text(t, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 15))),
            ),
          ),
        );
    return Column(children: [
      const Text('الصوت', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w700)),
      Wrap(alignment: WrapAlignment.center, children: [for (final s in Sounds.list) pill('${s.$2} ${s.$3}', _snd == s.$1, () => setState(() => _snd = s.$1))]),
      const SizedBox(height: 10),
      const Text('تنطفي الشاشة بعد', style: TextStyle(color: Colors.white54, fontWeight: FontWeight.w700)),
      Wrap(alignment: WrapAlignment.center, children: [for (final m in const [10, 15]) pill('${Learn.ar(m)} دقيقة', _min == m, () => setState(() => _min = m))]),
      const SizedBox(height: 20),
      SizedBox(
        width: double.infinity,
        child: FilledButton(
          onPressed: _go,
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFF8B5CF6), padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
          child: const Text('😴 ابدأ النوم الهادي', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ),
      ),
      TextButton(onPressed: _stop, child: const Text('رجوع', style: TextStyle(color: Colors.white60, fontWeight: FontWeight.w700))),
    ]);
  }
}
