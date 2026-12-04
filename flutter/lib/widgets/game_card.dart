import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../theme.dart';

/* سراج — النافذة العائمة (#gameModal .card.gamecard في الويب):
   خلفية كحلية شفافة، بطاقة زجاجية بالنص (عرضها ٤٢٠ كحد أقصى)، وزر ✕ دائري فوق يسار. كل الصفحات الداخلية تنفتح فيها */

/// مسار نافذة عائمة (يدعم push / pushReplacement / pop مثل أي صفحة)
Route<T> cardRoute<T>(Widget child, {bool close = true, double maxWidth = 420, Gradient? bg}) => PageRouteBuilder<T>(
      opaque: false,
      barrierDismissible: true,
      barrierColor: const Color(0xCC120F33),
      barrierLabel: 'إغلاق',
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, __, ___) => GameCard(close: close, maxWidth: maxWidth, bg: bg, child: child),
      transitionsBuilder: (_, a, __, c) {
        final k = CurvedAnimation(parent: a, curve: Curves.easeOutCubic);
        return FadeTransition(opacity: k, child: ScaleTransition(scale: Tween(begin: .94, end: 1.0).animate(k), child: c));
      },
    );

Future<T?> openCard<T>(BuildContext context, Widget child, {bool close = true, double maxWidth = 420, Gradient? bg}) => Navigator.of(context).push<T>(cardRoute<T>(child, close: close, maxWidth: maxWidth, bg: bg));

class GameCard extends StatelessWidget {
  final Widget child;
  final bool close;
  final double maxWidth;
  final Gradient? bg;
  const GameCard({super.key, required this.child, this.close = true, this.maxWidth = 420, this.bg});

  @override
  Widget build(BuildContext context) {
    final mq = MediaQuery.of(context);
    final r = BorderRadius.circular(26);
    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, mq.padding.top + 16, 16, mq.padding.bottom + 16 + mq.viewInsets.bottom),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth, maxHeight: (mq.size.height - mq.padding.vertical - mq.viewInsets.bottom - 32) * .98),
            child: DecoratedBox(
              decoration: BoxDecoration(borderRadius: r, boxShadow: const [BoxShadow(color: Color(0x33100A30), blurRadius: 30, offset: Offset(0, 10))]),
              child: ClipRRect(
                borderRadius: r,
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                  child: Container(
                    decoration: BoxDecoration(color: bg == null ? const Color(0xBDFFFFFF) : null, gradient: bg, borderRadius: r, border: Border.all(color: const Color(0xF2FFFFFF), width: 1.5)),
                    child: Stack(children: [
                      SingleChildScrollView(padding: const EdgeInsets.all(18), child: child),
                      if (close) const Positioned(left: 10, top: 10, child: CardClose()),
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

/// زر ✕ (.gclose)
class CardClose extends StatelessWidget {
  const CardClose({super.key});
  @override
  Widget build(BuildContext context) => Material(
        color: const Color(0xFFF2EFFC),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => Navigator.of(context).maybePop(),
          child: const SizedBox(width: 40, height: 40, child: Center(child: Text('✕', style: TextStyle(fontSize: 19, color: C.ink, height: 1.1)))),
        ),
      );
}

/// عنوان البطاقة: سطر عريض بالجهة اليمنى (يترك مكان زر ✕)، وتحته سطر رمادي اختياري
class CardHead extends StatelessWidget {
  final String title;
  final String? sub, count;
  final bool center;
  const CardHead(this.title, {super.key, this.sub, this.count, this.center = false});
  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.only(left: center ? 44 : 48, right: center ? 44 : 0, top: 6, bottom: 10),
        child: Column(crossAxisAlignment: center ? CrossAxisAlignment.center : CrossAxisAlignment.start, children: [
          Row(mainAxisAlignment: center ? MainAxisAlignment.center : MainAxisAlignment.start, children: [
            Flexible(child: Text(title, textAlign: center ? TextAlign.center : TextAlign.start, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: C.ink, height: 1.35))),
            if (count != null) ...[const SizedBox(width: 8), Text(count!, style: const TextStyle(fontSize: 14, color: C.soft, fontWeight: FontWeight.w600))],
          ]),
          if (sub != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(sub!, textAlign: center ? TextAlign.center : TextAlign.start, style: const TextStyle(fontSize: 13.5, color: C.soft, height: 1.5))),
        ]),
      );
}

/// زر أبيض (.btn.alt): خلفية بيضاء، نص برتقالي غامق، حدّ كريمي
class AltButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  final double fontSize;
  const AltButton({super.key, required this.label, this.onTap, this.fontSize = 18});
  @override
  Widget build(BuildContext context) {
    final r = BorderRadius.circular(20);
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: r, border: Border.all(color: const Color(0xFFF6E3CF), width: 1.5), boxShadow: const [BoxShadow(color: Color(0x1A50628A), blurRadius: 10, offset: Offset(0, 4))]),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: r,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text(label, maxLines: 1, style: TextStyle(color: const Color(0xFFC9650C), fontSize: fontSize, fontWeight: FontWeight.w800, height: 1.4)))),
          ),
        ),
      ),
    );
  }
}

/// خيار جواب (.opt): بنفسجي فاتح، صح = أخضر، خطأ = أحمر
class OptTile extends StatelessWidget {
  final String text;
  final int state; // 0 عادي، 1 صح، 2 خطأ، 3 باقي الخيارات بعد الجواب
  final VoidCallback? onTap;
  final double fontSize;
  final TextDirection? dir;
  const OptTile({super.key, required this.text, this.state = 0, this.onTap, this.fontSize = 18, this.dir});
  @override
  Widget build(BuildContext context) {
    final bg = state == 1 ? const Color(0xFFE5FBEA) : state == 2 ? const Color(0xFFFFE5E5) : const Color(0xFFF2EFFC);
    final bd = state == 1 ? const Color(0xFF4CD08A) : state == 2 ? const Color(0xFFFF6B6B) : Colors.transparent;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: state == 0 ? onTap : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16), border: Border.all(color: bd, width: 3)),
          child: Text(text, textAlign: TextAlign.center, textDirection: dir, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w700, color: C.ink, height: 1.4)),
        ),
      ),
    );
  }
}

/// صندوق النص البنفسجي الفاتح (.gq)
class GqBox extends StatelessWidget {
  final Widget child;
  const GqBox(this.child, {super.key});
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: const Color(0xFFF6F3FF), borderRadius: BorderRadius.circular(14)),
        child: child,
      );
}

/// صف زرين متساويين (.row)
Widget row2(Widget a, Widget b) => Row(children: [Expanded(child: a), const SizedBox(width: 10), Expanded(child: b)]);

const h2 = TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: C.ink, height: 1.35);
const muted = TextStyle(fontSize: 15, color: C.soft, height: 1.5);
const fbStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: C.ink);
