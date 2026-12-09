import 'package:url_launcher/url_launcher.dart';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:share_plus/share_plus.dart';

import '../data.dart';
import '../learn.dart';
import '../theme.dart';
import '../widgets/game_card.dart';
import '../widgets/stk.dart';

/// حول التطبيق، سياسة الخصوصية، المشاركة — كلها داخل التطبيق بدون صفحات ويب
class Info {
  static const mail = 'siraj@wamdarc.com';
  static const site = 'https://siraj.wamdarc.com';

  static Future<void> shareApp() => SharePlus.instance.share(ShareParams(
        title: 'سراج | SIRAJ',
        text: 'سراج 🌙 قصص ما قبل النوم، أبطالها أطفالك. قصص هادفة بأسمائهم وبالصور، وتشتغل بدون إنترنت.\n$site',
      ));

  /// تقييم التطبيق في Google Play (يفتح تطبيق المتجر، وإذا ما وُجد يفتح صفحة المتجر في المتصفح)
  static Future<void> rate() async {
    const id = 'com.wamdarc.siraj';
    try {
      if (await launchUrl(Uri.parse('market://details?id=$id'), mode: LaunchMode.externalApplication)) return;
    } catch (_) {}
    await launchUrl(Uri.parse('https://play.google.com/store/apps/details?id=$id'), mode: LaunchMode.externalApplication);
  }

  static Future<String> version() async {
    try {
      final p = await PackageInfo.fromPlatform();
      return '${p.version} (${p.buildNumber})';
    } catch (_) {
      return '';
    }
  }
}

/// شعار WAMD ARC (بدون رابط)
class WamdLogo extends StatelessWidget {
  final bool dark;
  const WamdLogo({super.key, this.dark = false});
  @override
  Widget build(BuildContext context) => Column(children: [
        Image.asset(dark ? 'assets/brand/wamdarc-dark.png' : 'assets/brand/wamdarc-light.png', width: 132, height: 21, errorBuilder: (_, __, ___) => const SizedBox()),
        const SizedBox(height: 4),
        Text('WAMDARC.COM', textDirection: TextDirection.ltr, style: TextStyle(fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w700, color: dark ? Colors.white60 : C.soft)),
      ]);
}

class _InfoPage extends StatelessWidget {
  final String title, sub;
  final List<Widget> children;
  const _InfoPage({required this.title, required this.sub, required this.children});
  // .ihero: الأيقونة + العنوان + الإصدار، والمحتوى تحت (داخل النافذة العائمة)
  @override
  Widget build(BuildContext context) => Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const SizedBox(height: 34),
        Center(
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(20), boxShadow: const [BoxShadow(color: Color(0x2E2B2350), blurRadius: 24, offset: Offset(0, 10))]),
            child: ClipRRect(borderRadius: BorderRadius.circular(20), child: Image.asset('assets/brand/icon.png', width: 72, height: 72)),
          ),
        ),
        const SizedBox(height: 10),
        Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: C.ink)),
        Text(sub, textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: const TextStyle(fontSize: 13, color: C.soft)),
        ...children,
      ]);
}

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  String _v = '';
  @override
  void initState() {
    super.initState();
    Info.version().then((v) => mounted ? setState(() => _v = v) : null);
  }

  @override
  Widget build(BuildContext context) {
    final n = (Library.stories.length ~/ 10) * 10;
    final f = [
      ('📖', 'قصص بأسماء أطفالك', 'أكثر من ${Learn.ar(n)} قصة أصلية: قيم، وقصص أنبياء وصحابة، وعلوم، وقصص «اختر طريقك».'),
      ('🎨', 'شخصيات يصممها الطفل', 'الشكل واللبس والأحذية وقمصان الأندية، وتظهر في رسومات القصص.'),
      ('🔤', 'إنجليزي وألعاب', 'حروف وكلمات ونطق وألغاز وأسئلة، حسب عمر كل طفل.'),
      ('🪐', 'الكواكب والقمر', 'منازل القمر والكواكب والنجوم بأسلوب يناسب الصغار.'),
      ('✈️', 'رحلات حول العالم', 'يسافر مع العائلة، ويتعلم الأعلام والعواصم، ويختم جوازه.'),
      ('🤲', 'أذكار وأصوات النوم', 'أذكار النوم بمصادرها، وأصوات هادئة بمؤقت.'),
      ('👨‍👩‍👧', 'متابعة الوالدين', 'لوحة متابعة، ورسائل للعيال، ومكافأة الأسبوع.'),
      ('🔒', 'خصوصية العائلة', 'أسماء الأطفال وكل بياناتهم تنشفّر على جهازك قبل أي مزامنة.'),
    ];
    return _InfoPage(title: 'سراج | SIRAJ', sub: _v.isEmpty ? '' : 'v$_v', children: [
      const Padding(padding: EdgeInsets.symmetric(vertical: 6), child: Text('قصص قبل النوم بأسماء أطفالك 🌙', textAlign: TextAlign.center, style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: C.orange))),
      const Text(
        'سراج يحوّل وقت النوم لحكاية يكون أطفالك أبطالها: قصة كل ليلة بأسمائهم، ورسومات فيها شخصياتهم، وأنشطة خفيفة تعلّمهم وتسعدهم. بدون إعلانات، وبدون مشتريات داخل التطبيق.',
        style: TextStyle(fontSize: 14.5, height: 1.75, color: C.ink),
      ),
      const SizedBox(height: 10),
      for (final x in f)
        Container(
          padding: const EdgeInsets.symmetric(vertical: 9),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0xFFEFEDF5)))),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(x.$1, style: const TextStyle(fontSize: 21)),
            const SizedBox(width: 10),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(x.$2, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: C.ink)),
                Text(x.$3, style: const TextStyle(color: C.soft, height: 1.55, fontSize: 13)),
              ]),
            ),
          ]),
        ),
      const Padding(padding: EdgeInsets.only(top: 16), child: Text('من تطوير', textAlign: TextAlign.center, style: TextStyle(color: C.soft, fontSize: 13))),
      const SizedBox(height: 4),
      const WamdLogo(),
      const SizedBox(height: 14),
      BigButton(label: 'مشاركة التطبيق 📤', onTap: Info.shareApp),
      const SizedBox(height: 8),
      AltButton(label: 'إغلاق', onTap: () => Navigator.pop(context)),
    ]);
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});
  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: rootBundle.loadString('assets/data/privacy.json'),
      builder: (_, snap) {
        Map<String, dynamic> d = {};
        try {
          if (snap.hasData) d = Map<String, dynamic>.from(jsonDecode(snap.data!) as Map);
        } catch (_) {}
        final secs = ((d['sections'] as List?) ?? []).map((x) => Map<String, dynamic>.from(x as Map)).toList();
        return _InfoPage(title: 'سياسة الخصوصية', sub: 'سراج | SIRAJ${d['updated'] != null ? ' · آخر تحديث: ${d['updated']}' : ''}', children: [
          for (final s in secs)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: const Color(0xFFF8F6FF), borderRadius: BorderRadius.circular(16)),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${s['e']} ${s['h']}', style: const TextStyle(fontSize: 15.5, fontWeight: FontWeight.w800, color: C.ink)),
                  const SizedBox(height: 4),
                  for (final b in (s['b'] as List? ?? []))
                    Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(b.toString(), style: const TextStyle(fontSize: 13.5, height: 1.7, color: C.ink))),
                ]),
              ),
            ),
          const SizedBox(height: 6),
          BigButton(label: 'تم', onTap: () => Navigator.pop(context)),
        ]);
      },
    );
  }
}
