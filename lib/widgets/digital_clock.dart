import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';
import '../models/clock_theme.dart';

/// ساعت دیجیتالی فانتزی و کودکانه با ۴ رقم مستقل
/// هر رقم فلش ▲/▼ مخصوص خودش را دارد
class DigitalClock extends StatelessWidget {
  const DigitalClock({
    super.key,
    required this.h1,
    required this.h2,
    required this.m1,
    required this.m2,
    this.onH1Up,
    this.onH1Down,
    this.onH2Up,
    this.onH2Down,
    this.onM1Up,
    this.onM1Down,
    this.onM2Up,
    this.onM2Down,
    this.editable = false,
    this.size = 1.0,
    this.accentColor = const Color(0xFFFFD93D),
    this.themeId = 'digital_classic',
  });

  final int h1, h2, m1, m2; // ۴ رقم مستقل
  final VoidCallback? onH1Up, onH1Down, onH2Up, onH2Down, onM1Up, onM1Down, onM2Up, onM2Down;
  final bool editable;
  final double size;
  final Color accentColor;
  final String themeId;

  @override
  Widget build(BuildContext context) {
    final spec = clockTheme(themeId, ClockThemeKind.digital);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [spec.primary, spec.secondary, spec.primary],
        ),
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: Colors.white.withValues(alpha: .9), width: 5),
        boxShadow: const [
          BoxShadow(color: Color(0x662D1B4E), offset: Offset(0, 8), blurRadius: 18),
          BoxShadow(color: Color(0x44FFFFFF), offset: Offset(0, 2), blurRadius: 4),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(padding: EdgeInsets.symmetric(horizontal: 4 * size), child: spec.assetPath != null ? SvgPicture.asset(spec.assetPath!, width: 42 * size, height: 42 * size) : Text(spec.emoji, style: TextStyle(fontSize: 26 * size))),
          _DigitBox(digit: h1, onUp: editable ? onH1Up : null, onDown: editable ? onH1Down : null, size: size, accentColor: spec.ink, digitColor: spec.face),
          _DigitBox(digit: h2, onUp: editable ? onH2Up : null, onDown: editable ? onH2Down : null, size: size, accentColor: spec.ink, digitColor: spec.face),
          _Colon(size: size),
          _DigitBox(digit: m1, onUp: editable ? onM1Up : null, onDown: editable ? onM1Down : null, size: size, accentColor: spec.ink, digitColor: spec.face),
          _DigitBox(digit: m2, onUp: editable ? onM2Up : null, onDown: editable ? onM2Down : null, size: size, accentColor: spec.ink, digitColor: spec.face),
        ],
      ),
      ),
    );
  }
}

class _DigitBox extends StatelessWidget {
  const _DigitBox({required this.digit, required this.onUp, required this.onDown, required this.size, required this.accentColor, this.digitColor = const Color(0xFF1B1B3A)});
  final int digit;
  final VoidCallback? onUp, onDown;
  final double size;
  final Color accentColor;
  final Color digitColor;

  @override
  Widget build(BuildContext context) {
    final enabled = onUp != null || onDown != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // فلش بالا
        SizedBox(
          width: 72 * size,
          height: 40 * size,
          child: Material(
            color: enabled ? const Color(0xFFFFF3D7) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onUp,
              borderRadius: BorderRadius.circular(14),
              child: Center(
                child: Icon(Icons.arrow_drop_up_rounded, size: 40 * size, color: enabled ? ink : Colors.transparent),
              ),
            ),
          ),
        ),
        // رقم
        Container(
          width: 72 * size,
          height: 96 * size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: digitColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: accentColor, width: 3),
            boxShadow: const [
              BoxShadow(color: Color(0x55000000), offset: Offset(0, 3), blurRadius: 4),
            ],
          ),
          child: Text(
            '$digit',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: 'Lalezar',
              fontSize: 68 * size,
              fontWeight: FontWeight.bold,
              color: accentColor,
              shadows: [
                Shadow(color: accentColor.withValues(alpha: .6), blurRadius: 10, offset: const Offset(0, 0)),
              ],
            ),
          ),
        ),
        // فلش پایین
        SizedBox(
          width: 72 * size,
          height: 40 * size,
          child: Material(
            color: enabled ? const Color(0xFFFFF3D7) : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: onDown,
              borderRadius: BorderRadius.circular(14),
              child: Center(
                child: Icon(Icons.arrow_drop_down_rounded, size: 40 * size, color: enabled ? ink : Colors.transparent),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Colon extends StatelessWidget {
  const _Colon({required this.size});
  final double size;
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4 * size),
      child: SizedBox(
        width: 16 * size,
        height: 176 * size, // هم‌اندازه با ستون رقم (دو فلش + رقم)
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(height: 40 * size),
            SizedBox(
              width: 16 * size,
              height: 96 * size,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dot(size),
                  SizedBox(height: 12 * size),
                  _dot(size),
                ],
              ),
            ),
            SizedBox(height: 40 * size),
          ],
        ),
      ),
    );
  }

  Widget _dot(double s) => Container(
        width: 14 * s,
        height: 14 * s,
        decoration: const BoxDecoration(
          color: Color(0xFFFFD93D),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0xFFFFD93D), blurRadius: 8)],
        ),
      );
}
