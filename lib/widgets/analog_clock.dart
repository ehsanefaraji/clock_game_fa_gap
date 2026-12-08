import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/question.dart';
import '../models/clock_theme.dart';
import '../theme/app_theme.dart';

const _minuteInk = Color(0xFFB9541C);

class AnalogClock extends StatefulWidget {
  const AnalogClock({
    super.key,
    required this.time,
    this.edit,
    this.editEnd,
    this.reveal = false,
    this.persianNumbers = true,
    this.magnify = true,
    this.exact = false,
    this.onMinuteChange,
    this.themeId = 'analog_classic',
  });
  final int time;
  final bool reveal;
  final bool persianNumbers;
  final bool magnify;
  final bool exact; // در حالت دقیق، عقربهٔ دقیقه به ۱ دقیقه snap می‌شود
  final ValueChanged<int>? edit;
  final VoidCallback? editEnd;
  final ValueChanged<int>? onMinuteChange; // هنگام تغییر دقیقه (برای صدای تیک)
  final String themeId;
  @override
  State<AnalogClock> createState() => _AnalogClockState();
}

class _AnalogClockState extends State<AnalogClock> {
  bool? hour;
  int? _tickMinute; // دقیقهٔ فعلی هنگام کشیدن (۰..۵۹)

  void drag(Offset point, double side, {bool start = false}) {
    final v = point - Offset(side / 2, side / 2);
    final r = side * .46;
    if (v.distance < 12) return;
    if (start) {
      hour = null;
      Offset tip(double turn, double length) =>
          Offset(sin(turn * 2 * pi), -cos(turn * 2 * pi)) * r * length;
      final h = (v - tip(widget.time / 720, .46)).distance;
      final m = (v - tip(widget.time / 60, .72)).distance;
      final selected = min(h, m) < r * .20 ? h < m : v.distance < r * .58;
      setState(() => hour = selected);
    }
    final isHour = hour;
    if (isHour == null) return;
    final turn = (atan2(v.dx, -v.dy) / (2 * pi)) % 1;
    final time = widget.time;

    if (isHour) {
      // عقربهٔ ساعت
      final division = (turn * 12 - (time % 60) / 60).round() % 12;
      final newTime = division * 60 + time % 60;
      final newMinute = newTime % 60;
      if (newMinute != (_tickMinute ?? time % 60)) {
        _tickMinute = newMinute;
        widget.onMinuteChange?.call(newMinute);
      }
      widget.edit?.call(newTime);
    } else if (widget.exact) {
      // حالت دقیق: عقربهٔ دقیقه به ۱ دقیقه snap می‌شود
      final minute = (turn * 60).round() % 60;
      if (minute != (_tickMinute ?? time % 60)) {
        _tickMinute = minute;
        widget.onMinuteChange?.call(minute);
      }
      widget.edit?.call(time ~/ 60 * 60 + minute);
    } else {
      // حالت پنج‌تایی: به ۵ دقیقه snap می‌شود
      final division = (turn * 12).round() % 12;
      final minute = division * 5;
      if (minute != (_tickMinute ?? time % 60)) {
        _tickMinute = minute;
        widget.onMinuteChange?.call(minute);
      }
      widget.edit?.call(time ~/ 60 * 60 + minute);
    }
  }

  void stop({required bool commit}) {
    setState(() {
      _tickMinute = null;
      hour = null;
    });
    if (commit) widget.editEnd?.call();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final side = min(c.maxWidth, (MediaQuery.sizeOf(context).height * .55).clamp(280.0, 460.0).toDouble());
        final editable = widget.edit != null;
        final isMinute = hour == false && _tickMinute != null;
        // دقیقهٔ نمایش در ذره‌بین: هنگام کشیدن از _tickMinute استفاده می‌کنیم
        final displayMinute = _tickMinute ?? (widget.time % 60);
        return Column(children: [
          Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              Semantics(
                image: !editable,
                label: widget.reveal ? 'ساعت روی ${words(widget.time)}' : 'صفحهٔ ساعت',
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onPanStart: editable ? (d) => drag(d.localPosition - Offset(0, side * .20), side, start: true) : null,
                  onPanUpdate: editable ? (d) => drag(d.localPosition - Offset(0, side * .20), side) : null,
                  onPanEnd: editable ? (_) => stop(commit: true) : null,
                  onPanCancel: editable ? () => stop(commit: false) : null,
                  child: SizedBox(
                    width: side,
                    height: side * 1.20,
                    child: Stack(clipBehavior: Clip.none, children: [
                      // ساعت در نیمهٔ پایین قرار می‌گیرد تا فضای مستقل کاراکتر
                      // بالای صفحهٔ ساعت محفوظ بماند و با متن سؤال تداخل نکند.
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: SizedBox.square(
                          dimension: side,
                          child: CustomPaint(
                            painter: _Clock(widget.time, _tickMinute, hour, widget.persianNumbers, widget.themeId),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: side * .37,
                        child: IgnorePointer(
                          child: _ClockMascot(
                            theme: clockTheme(widget.themeId, ClockThemeKind.analog),
                            size: side * .22,
                          ),
                        ),
                      ),
                    ]),
                  ),
                ),
              ),
              // ذره‌بین دقیقه: هنگام کشیدن عقربهٔ دقیقه، عدد دقیقه را بزرگ نمایش بده
              if (widget.magnify && isMinute)
                Positioned(
                  top: -8,
                  right: -8,
                  child: _MinuteMagnifier(
                    minute: displayMinute,
                    persian: widget.persianNumbers,
                  ),
                ),
            ],
          ),
        ]);
      });
}

/// ویجت ذره‌بین: یک دایرهٔ رنگی با عدد دقیقه درونش
class _MinuteMagnifier extends StatelessWidget {
  const _MinuteMagnifier({required this.minute, required this.persian});
  final int minute; // 0..59
  final bool persian;
  @override
  Widget build(BuildContext context) {
    // نمایش دقیقه: ۰ → «۶۰» (موقعیت دوازده)، در غیر این صورت همان عدد ۱..۵۹
    final label = persian ? fa(minute == 0 ? 60 : minute) : (minute == 0 ? '60' : '$minute');
    return Material(
      elevation: 8,
      borderRadius: BorderRadius.circular(40),
      color: Colors.white,
      child: Container(
        width: 88,
        height: 88,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFFEAC0),
          border: Border.all(color: _minuteInk, width: 4),
          boxShadow: const [
            BoxShadow(color: Color(0x44000000), blurRadius: 8, offset: Offset(0, 4)),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('دقیقه', style: TextStyle(fontSize: 12, color: _minuteInk, fontWeight: FontWeight.bold, fontFamily: 'Lalezar')),
            Text(
              label,
              textDirection: TextDirection.ltr,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: _minuteInk,
                fontFamily: 'Lalezar',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Clock extends CustomPainter {
  _Clock(this.time, this.tickMinute, this.hour, this.persianNumbers, this.themeId);
  final int time;
  final int? tickMinute; // دقیقهٔ فعلی هنگام کشیدن (۰..۵۹)
  final bool? hour;
  final bool persianNumbers;
  final String themeId;
  @override
  void paint(Canvas canvas, Size size) {
    final spec = clockTheme(themeId, ClockThemeKind.analog);
    final o = size.center(Offset.zero), r = size.shortestSide * .46;
    canvas.drawCircle(o + const Offset(0, 4), r, Paint()..color = const Color(0x40915635)..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    canvas.drawCircle(o, r, Paint()..shader = RadialGradient(colors: [spec.face, spec.secondary]).createShader(Rect.fromCircle(center: o, radius: r)));
    canvas.drawCircle(o, r, Paint()..color = spec.primary..style = PaintingStyle.stroke..strokeWidth = 6);
    for (var i = 0; i < 60; i++) {
      final angle = i * pi / 30;
      final dir = Offset(sin(angle), -cos(angle));
      final major = i % 5 == 0;
      final active = tickMinute != null && tickMinute == i;
      final accent = hour == true ? spec.primary : spec.secondary;
      if (active) canvas.drawCircle(o + dir * r * .72, r * .13, Paint()..color = accent.withValues(alpha: .18));
      canvas.drawLine(o + dir * r * .92, o + dir * r * (major ? .84 : .89), Paint()..color = (active ? accent : major ? spec.ink : spec.primary)..strokeWidth = (major ? 3 : 1.2)..strokeCap = StrokeCap.round);
      if (major) {
        final numText = i == 0 ? 12 : i ~/ 5;
        final text = persianNumbers ? fa(numText) : '$numText';
        final direction = persianNumbers ? TextDirection.rtl : TextDirection.ltr;
        final p = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              fontFamily: 'Lalezar',
              fontWeight: FontWeight.bold,
              fontSize: r * .20,
              color: spec.ink,
            ),
          ),
          textDirection: direction,
        )..layout();
        p.paint(canvas, o + dir * r * .72 - Offset(p.width / 2, p.height / 2));
      }
    }
    void hand(double turn, double length, double width, Color color) {
      final a = turn * pi * 2;
      canvas.drawLine(o, o + Offset(sin(a), -cos(a)) * r * length, Paint()..color = color..strokeWidth = r * width..strokeCap = StrokeCap.round);
    }
    hand(time / 720, .46, .105, spec.primary);
    hand(time / 60, .72, .045, spec.secondary);
    canvas.drawCircle(o, r * .06, Paint()..color = spec.ink);
    canvas.drawCircle(o, r * .025, Paint()..color = paper);
  }
  @override
  bool shouldRepaint(covariant _Clock old) =>
      old.time != time || old.tickMinute != tickMinute || old.hour != hour || old.persianNumbers != persianNumbers || old.themeId != themeId;
}

class _ClockMascot extends StatelessWidget {
  const _ClockMascot({required this.theme, required this.size});
  final ClockThemeSpec theme;
  final double size;
  @override
  Widget build(BuildContext context) => SizedBox(
    width: size, height: size,
    child: theme.assetPath != null
      ? SvgPicture.asset(theme.assetPath!, fit: BoxFit.contain)
      : Center(child: Text(theme.emoji, style: TextStyle(fontSize: size * .62))),
  );
}
