import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../widgets/analog_clock.dart';
import '../widgets/digital_clock.dart';

// ─────────────────────────────────────────────────────────────
//   عقربه‌ای: خواندن
// ─────────────────────────────────────────────────────────────
class ReadClockScreen extends StatelessWidget {
  const ReadClockScreen(this.q, this.answer, {super.key});
  final Question q;
  final ValueChanged<int>? answer;

  @override
  Widget build(BuildContext context) {
    final persian = GameScope.of(context).p.numbersPersian;
    return _Panel(child: Column(children: [
      AnalogClock(time: q.answer, reveal: true, persianNumbers: persian, magnify: false),
      const SizedBox(height: 12),
      _Pairs(children: [
        for (final t in q.options)
          _Choice(words(t), answer == null ? null : () => answer?.call(t), correct: answer == null && t == q.answer),
      ]),
    ]));
  }
}

// ─────────────────────────────────────────────────────────────
//   عقربه‌ای: تنظیم (با دکمهٔ بررسی)
// ─────────────────────────────────────────────────────────────
class SetClockScreen extends StatefulWidget {
  const SetClockScreen(this.q, this.answer, {super.key});
  final Question q;
  final ValueChanged<int>? answer;
  @override
  State<SetClockScreen> createState() => _SetClockScreenState();
}

class _SetClockScreenState extends State<SetClockScreen> {
  late int t = widget.q.answer == 0 ? 60 : 0;

  void update(int next) {
    if (widget.answer == null) return;
    setState(() => t = wrapTime(next));
  }

  /// دکمهٔ بررسی: مقدار فعلی را به level_screen می‌فرستد تا صحت‌سنجی شود
  void check() {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    widget.answer?.call(t);
  }

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    final persian = g.p.numbersPersian;
    final on = widget.answer != null;
    return _Panel(child: Column(children: [
      AnalogClock(
        time: t,
        reveal: true,
        persianNumbers: persian,
        magnify: true,
        exact: widget.q.kind == ClockKind.analogExact,
        edit: on ? (next) => update(next) : null,
        onMinuteChange: on ? (minute) => g.audio.tick(minute) : null,
      ),
      const SizedBox(height: 8),
      Text(
        digitalEn(t),
        textDirection: TextDirection.ltr,
        style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: ink, fontFamily: 'Lalezar'),
      ),
      const SizedBox(height: 4),
      const Text('عقربه را بکش یا از دکمه‌ها کمک بگیر، بعد «بررسی» را بزن.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      const SizedBox(height: 8),
      _Pairs(children: [
        _Choice('یک ساعت جلو', on ? () { g.audio.select(); update(t + 60); } : null),
        _Choice('۵ دقیقه جلو', on ? () { g.audio.select(); update(t + 5); } : null),
        _Choice('یک ساعت عقب', on ? () { g.audio.select(); update(t - 60); } : null),
        _Choice('۵ دقیقه عقب', on ? () { g.audio.select(); update(t - 5); } : null),
      ]),
      const SizedBox(height: 10),
      // دکمهٔ بررسی
      SizedBox(
        width: double.infinity,
        child: PlayButton(
          '✓ بررسی کن',
          on ? check : null,
          color: const Color(0xFF55EFC4),
        ),
      ),
    ]));
  }
}

// ─────────────────────────────────────────────────────────────
//   دیجیتالی: خواندن (نمایش ساعت دیجیتال + ۴ گزینهٔ متن فارسی)
// ─────────────────────────────────────────────────────────────
class DigitalReadClock extends StatelessWidget {
  const DigitalReadClock(this.q, this.answer, {super.key});
  final Question q;
  final ValueChanged<int>? answer;

  @override
  Widget build(BuildContext context) {
    final h = (q.answer ~/ 60) % 12; // 0..11
    final m = q.answer % 60; // 0..59
    final hh = h == 0 ? 12 : h; // 1..12
    final h1 = hh ~/ 10; // 0 یا 1
    final h2 = hh % 10; // 0..9
    final m1 = m ~/ 10; // 0..5
    final m2 = m % 10; // 0..9
    return _Panel(child: Column(children: [
      DigitalClock(h1: h1, h2: h2, m1: m1, m2: m2, editable: false, size: 1.0),
      const SizedBox(height: 14),
      const Text('این ساعت چند است؟', textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Lalezar')),
      const SizedBox(height: 10),
      _Pairs(children: [
        for (final t in q.options)
          _Choice(words(t), answer == null ? null : () => answer?.call(t), correct: answer == null && t == q.answer),
      ]),
    ]));
  }
}

// ─────────────────────────────────────────────────────────────
//   دیجیتالی: تنظیم (متن فارسی هدف + فلش‌های مستقل برای هر رقم)
// ─────────────────────────────────────────────────────────────
class DigitalSetClock extends StatefulWidget {
  const DigitalSetClock(this.q, this.answer, {super.key});
  final Question q;
  final ValueChanged<int>? answer;
  @override
  State<DigitalSetClock> createState() => _DigitalSetClockState();
}

class _DigitalSetClockState extends State<DigitalSetClock> {
  late int h1, h2, m1, m2;

  @override
  void initState() {
    super.initState();
    final h = (widget.q.answer ~/ 60) % 12; // 0..11
    final m = widget.q.answer % 60; // 0..59
    // شروع از یک زمان متفاوت از هدف
    final startH = (h + 5) % 12;
    final startM = (m + 23) % 60;
    final hh = startH == 0 ? 12 : startH; // 1..12
    h1 = hh ~/ 10;
    h2 = hh % 10;
    m1 = startM ~/ 10;
    m2 = startM % 10;
  }

  int get displayHour => h1 * 10 + h2;
  int get displayMinute => m1 * 10 + m2;

  /// پس از هر تغییر، ساعت را در بازهٔ ۱..۱۲ نگه می‌داریم
  void _clampHour() {
    int hour = h1 * 10 + h2;
    if (hour == 0) hour = 12;
    else if (hour > 12) hour = ((hour - 1) % 12) + 1;
    h1 = hour ~/ 10;
    h2 = hour % 10;
  }

  void _changeH1(int delta) {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    setState(() {
      h1 = ((h1 + delta) % 2 + 2) % 2; // 0 یا ۱
      _clampHour();
    });
  }

  void _changeH2(int delta) {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    setState(() {
      h2 = ((h2 + delta) % 10 + 10) % 10;
      _clampHour();
    });
  }

  void _changeM1(int delta) {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    setState(() {
      m1 = ((m1 + delta) % 6 + 6) % 6; // 0..5
    });
  }

  void _changeM2(int delta) {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    setState(() {
      m2 = ((m2 + delta) % 10 + 10) % 10;
    });
  }

  /// دکمهٔ بررسی: مقدار فعلی را به level_screen می‌فرستد
  void check() {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    final t = (displayHour % 12) * 60 + displayMinute;
    widget.answer?.call(t);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.answer != null;
    return _Panel(child: Column(children: [
      // متن فارسی ساعت هدف
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBC0),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFBE874A), width: 2),
        ),
        child: Column(children: [
          const Text('ساعت را تنظیم کن تا بشود:', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: ink, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(words(widget.q.answer), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Lalezar', fontSize: 26, fontWeight: FontWeight.bold, color: ink, height: 1.4)),
        ]),
      ),
      const SizedBox(height: 14),
      // ساعت دیجیتال قابل تنظیم - هر رقم فلش مستقل دارد
      DigitalClock(
        h1: h1, h2: h2, m1: m1, m2: m2,
        editable: on,
        size: 1.0,
        onH1Up: on ? () => _changeH1(1) : null,
        onH1Down: on ? () => _changeH1(-1) : null,
        onH2Up: on ? () => _changeH2(1) : null,
        onH2Down: on ? () => _changeH2(-1) : null,
        onM1Up: on ? () => _changeM1(1) : null,
        onM1Down: on ? () => _changeM1(-1) : null,
        onM2Up: on ? () => _changeM2(1) : null,
        onM2Down: on ? () => _changeM2(-1) : null,
      ),
      const SizedBox(height: 10),
      const Text('با فلش‌های ▲▼ هر رقم را جداگانه تنظیم کن، بعد «بررسی» را بزن.', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      const SizedBox(height: 12),
      // دکمهٔ بررسی
      SizedBox(
        width: double.infinity,
        child: PlayButton(
          '✓ بررسی کن',
          on ? check : null,
          color: const Color(0xFF55EFC4),
        ),
      ),
    ]));
  }
}

// ─────────────────────────────────────────────────────────────
//   اجزای مشترک
// ─────────────────────────────────────────────────────────────
class _Panel extends StatelessWidget {
  const _Panel({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: const Color(0xFFE2BD90), width: 2),
          boxShadow: const [BoxShadow(color: Color(0x503D2C1E), offset: Offset(0, 4), blurRadius: 12)],
        ),
        child: child,
      );
}

class _Pairs extends StatelessWidget {
  const _Pairs({required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final width = c.maxWidth < 270 || MediaQuery.textScalerOf(context).scale(16) > 22 ? c.maxWidth : (c.maxWidth - 8) / 2;
        return Wrap(spacing: 8, runSpacing: 8, children: [for (final child in children) SizedBox(width: width, child: child)]);
      });
}

class _Choice extends StatelessWidget {
  const _Choice(this.label, this.action, {this.correct = false});
  final String label;
  final VoidCallback? action;
  final bool correct;
  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: action == null ? null : () => action?.call(),
      style: FilledButton.styleFrom(
        backgroundColor: const Color(0xFFFFDC91),
        foregroundColor: ink,
        disabledBackgroundColor: correct ? const Color(0xFFBDDFB5) : const Color(0xFFEDE4D7),
        disabledForegroundColor: ink,
        minimumSize: const Size(0, 60),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(correct ? '✓ $label' : label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Lalezar', height: 1.3)),
    );
  }
}
