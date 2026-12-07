import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// ساعت دیجیتالی فانتزی و کودکانه با ۴ رقم
/// دو رقم ساعت + دو دونقطه + دو رقم دقیقه
/// بالای هر رقم فلش ▲ افزایش، پایین آن فلش ▼ کاهش
class DigitalClock extends StatelessWidget {
  const DigitalClock({
    super.key,
    required this.hour,
    required this.minute,
    this.onHourUp,
    this.onHourDown,
    this.onMinuteUp,
    this.onMinuteDown,
    this.editable = false,
    this.size = 1.0,
  });

  final int hour; // 1..12
  final int minute; // 0..59
  final VoidCallback? onHourUp, onHourDown, onMinuteUp, onMinuteDown;
  final bool editable;
  final double size;

  @override
  Widget build(BuildContext context) {
    final h1 = (hour ~/ 10) % 10;
    final h2 = hour % 10;
    final m1 = (minute ~/ 10) % 10;
    final m2 = minute % 10;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFF6B9D), Color(0xFFC44569), Color(0xFF6C5CE7)],
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white.withValues(alpha: .85), width: 4),
        boxShadow: const [
          BoxShadow(color: Color(0x662D1B4E), offset: Offset(0, 8), blurRadius: 16),
          BoxShadow(color: Color(0x44FFFFFF), offset: Offset(0, 2), blurRadius: 4),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _DigitBox(digit: h1, onUp: editable ? onHourUp : null, onDown: editable ? onHourDown : null, size: size),
          _DigitBox(digit: h2, onUp: editable ? onHourUp : null, onDown: editable ? onHourDown : null, size: size),
          _Colon(size: size),
          _DigitBox(digit: m1, onUp: editable ? onMinuteUp : null, onDown: editable ? onMinuteDown : null, size: size),
          _DigitBox(digit: m2, onUp: editable ? onMinuteUp : null, onDown: editable ? onMinuteDown : null, size: size),
        ],
      ),
    );
  }
}

class _DigitBox extends StatelessWidget {
  const _DigitBox({required this.digit, required this.onUp, required this.onDown, required this.size});
  final int digit;
  final VoidCallback? onUp, onDown;
  final double size;

  @override
  Widget build(BuildContext context) {
    final enabled = onUp != null || onDown != null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // فلش بالا
        SizedBox(
          width: 64 * size,
          height: 36 * size,
          child: Material(
            color: enabled ? const Color(0xFFFFF3D7) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onUp,
              borderRadius: BorderRadius.circular(12),
              child: Center(
                child: Icon(Icons.arrow_drop_up_rounded, size: 36 * size, color: enabled ? ink : Colors.transparent),
              ),
            ),
          ),
        ),
        // رقم
        Container(
          width: 64 * size,
          height: 84 * size,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: const Color(0xFF1B1B3A),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFFFD93D), width: 2),
            boxShadow: const [
              BoxShadow(color: Color(0x55000000), offset: Offset(0, 3), blurRadius: 4),
            ],
          ),
          child: Text(
            '$digit',
            textDirection: TextDirection.ltr,
            style: TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 56 * size,
              fontWeight: FontWeight.bold,
              color: const Color(0xFF52FFB8),
              shadows: const [
                Shadow(color: Color(0xFF52FFB8), blurRadius: 8, offset: Offset(0, 0)),
              ],
            ),
          ),
        ),
        // فلش پایین
        SizedBox(
          width: 64 * size,
          height: 36 * size,
          child: Material(
            color: enabled ? const Color(0xFFFFF3D7) : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              onTap: onDown,
              borderRadius: BorderRadius.circular(12),
              child: Center(
                child: Icon(Icons.arrow_drop_down_rounded, size: 36 * size, color: enabled ? ink : Colors.transparent),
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
        height: 156 * size, // هم‌اندازه با ستون رقم (دو فلش + رقم)
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // فضای فلش بالا
            SizedBox(height: 36 * size),
            // دو نقطهٔ روشن در میانه (با ارتفاع معادل رقم)
            SizedBox(
              width: 16 * size,
              height: 84 * size,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _dot(size),
                  SizedBox(height: 10 * size),
                  _dot(size),
                ],
              ),
            ),
            // فضای فلش پایین
            SizedBox(height: 36 * size),
          ],
        ),
      ),
    );
  }

  Widget _dot(double s) => Container(
        width: 12 * s,
        height: 12 * s,
        decoration: const BoxDecoration(
          color: Color(0xFFFFD93D),
          shape: BoxShape.circle,
          boxShadow: [BoxShadow(color: Color(0xFFFFD93D), blurRadius: 6)],
        ),
      );
}
