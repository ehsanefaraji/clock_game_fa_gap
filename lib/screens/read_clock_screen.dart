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
//   عقربه‌ای: تنظیم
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

  void update(int next, {bool commit = true}) {
    if (widget.answer == null) return;
    setState(() => t = wrapTime(next));
    if (commit) check();
  }

  void check() {
    if (t == widget.q.answer) widget.answer?.call(t);
  }

  @override
  Widget build(BuildContext context) {
    final persian = GameScope.of(context).p.numbersPersian;
    final on = widget.answer != null;
    return _Panel(child: Column(children: [
      AnalogClock(
        time: t,
        reveal: true,
        persianNumbers: persian,
        magnify: true,
        edit: on ? (next) => update(next, commit: false) : null,
        editEnd: check,
      ),
      const SizedBox(height: 8),
      Text(
        digitalEn(t),
        textDirection: TextDirection.ltr,
        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: ink),
      ),
      const SizedBox(height: 4),
      const Text('عقربه را بکش یا از دکمه‌ها کمک بگیر.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
      const SizedBox(height: 8),
      _Pairs(children: [
        _Choice('یک ساعت جلو', on ? () { GameScope.of(context).audio.select(); update(t + 60); } : null),
        _Choice('۵ دقیقه جلو', on ? () { GameScope.of(context).audio.select(); update(t + 5); } : null),
        _Choice('یک ساعت عقب', on ? () { GameScope.of(context).audio.select(); update(t - 60); } : null),
        _Choice('۵ دقیقه عقب', on ? () { GameScope.of(context).audio.select(); update(t - 5); } : null),
      ]),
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
    final h = (q.answer ~/ 60) % 12;
    final m = q.answer % 60;
    final hh = h == 0 ? 12 : h;
    return _Panel(child: Column(children: [
      DigitalClock(hour: hh, minute: m, editable: false, size: 1.0),
      const SizedBox(height: 12),
      const Text('این ساعت چند است؟', textAlign: TextAlign.center, style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      _Pairs(children: [
        for (final t in q.options)
          _Choice(words(t), answer == null ? null : () => answer?.call(t), correct: answer == null && t == q.answer),
      ]),
    ]));
  }
}

// ─────────────────────────────────────────────────────────────
//   دیجیتالی: تنظیم (متن فارسی هدف + ۴ فلش ▲▼ روی هر رقم)
// ─────────────────────────────────────────────────────────────
class DigitalSetClock extends StatefulWidget {
  const DigitalSetClock(this.q, this.answer, {super.key});
  final Question q;
  final ValueChanged<int>? answer;
  @override
  State<DigitalSetClock> createState() => _DigitalSetClockState();
}

class _DigitalSetClockState extends State<DigitalSetClock> {
  late int h = (widget.q.answer ~/ 60) % 12; // 0..11
  late int m = widget.q.answer % 60; // 0..59

  int get displayHour => h == 0 ? 12 : h; // 1..12 برای نمایش

  void _set(int newH, int newM) {
    if (widget.answer == null) return;
    GameScope.of(context).audio.select();
    setState(() {
      h = ((newH % 12) + 12) % 12;
      m = ((newM % 60) + 60) % 60;
    });
    final t = h * 60 + m;
    if (t == widget.q.answer) widget.answer?.call(t);
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.answer != null;
    return _Panel(child: Column(children: [
      // متن فارسی ساعت هدف
      Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBC0),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFBE874A), width: 2),
        ),
        child: Column(children: [
          const Text('ساعت را تنظیم کن تا بشود:', textAlign: TextAlign.center, style: TextStyle(fontSize: 14, color: ink)),
          const SizedBox(height: 6),
          Text(words(widget.q.answer), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 22, fontWeight: FontWeight.bold, color: ink, height: 1.4)),
        ]),
      ),
      const SizedBox(height: 12),
      // ساعت دیجیتال قابل تنظیم
      DigitalClock(
        hour: displayHour,
        minute: m,
        editable: on,
        size: 1.0,
        onHourUp: on ? () => _set(h + 1, m) : null,
        onHourDown: on ? () => _set(h - 1, m) : null,
        onMinuteUp: on ? () => _set(h, m + 1) : null,
        onMinuteDown: on ? () => _set(h, m - 1) : null,
      ),
      const SizedBox(height: 8),
      const Text('برای تغییر هر رقم، فلش بالایی یا پایینی آن را بزن.', textAlign: TextAlign.center, style: TextStyle(fontSize: 13)),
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
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: paper,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: const Color(0xFFE2BD90)),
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
        minimumSize: const Size(0, 56),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      child: Text(correct ? '✓ $label' : label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
    );
  }
}
