import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    return Sky(
      title: 'بازی ساعت',
      child: LayoutBuilder(builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * 1672 / 941;
        return SingleChildScrollView(
          child: SizedBox(
          width: width,
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset('assets/images/home_3d_menu.png', fit: BoxFit.fill),
              // عنوان روی پلاک چوبی
              Positioned(
                left: width * .25, top: height * .065, width: width * .55, height: height * .085,
                child: const Center(child: FittedBox(fit: BoxFit.scaleDown, child: Text('بازی ساعت', style: TextStyle(fontFamily: 'Lalezar', fontSize: 48, color: Color(0xFFFFD52A), shadows: [Shadow(color: Color(0xFF71320B), blurRadius: 2, offset: Offset(2, 4))])))),
              ),
              Positioned(
                left: width * .29, top: height * .155, width: width * .46, height: height * .045,
                child: const Center(child: FittedBox(child: Text('بیا با هم ساعت یاد بگیریم!', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF17466A))))),
              ),
              _homeAction(width, height, left: .045, top: .215, w: .435, h: .215,
                title: 'تنظیم ساعت عقربه‌ای', icon: Icons.touch_app_rounded,
                color: const Color(0xFF87400A), onTap: () => _showSetMenu(context, g)),
              _homeAction(width, height, left: .525, top: .215, w: .435, h: .215,
                title: 'خواندن ساعت عقربه‌ای', icon: Icons.access_time_filled_rounded,
                color: const Color(0xFF176B13), onTap: () => _showReadMenu(context, g)),
              _homeAction(width, height, left: .045, top: .445, w: .435, h: .215,
                title: 'تنظیم ساعت دیجیتال', icon: Icons.pin_rounded,
                color: const Color(0xFF52218C), onTap: () { if (!g.locked) go(context, LevelScreen(task: Task.set, kind: ClockKind.digital)); }),
              _homeAction(width, height, left: .525, top: .445, w: .435, h: .215,
                title: 'خواندن ساعت دیجیتال', icon: Icons.av_timer_rounded,
                color: const Color(0xFF075D78), onTap: () { if (!g.locked) go(context, LevelScreen(task: Task.read, kind: ClockKind.digital)); }),
              Positioned(
                left: width * .405, top: height * .718, width: width * .515, height: height * .135,
                child: Material(color: Colors.transparent, child: InkWell(
                  onTap: () => go(context, const ShopScreen()),
                  child: Center(child: Column(mainAxisSize: MainAxisSize.min, mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(fit: BoxFit.scaleDown, child: Text('فروشگاه ساعت', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 35, height: 1.0, color: Colors.white, shadows: [Shadow(color: Color(0xFF5B145A), blurRadius: 3, offset: Offset(2, 3))]))),
                    const SizedBox(height: 5),
                    FittedBox(fit: BoxFit.scaleDown, child: Text('⭐ ${fa(g.p.total)} ستاره', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, height: 1.0, fontWeight: FontWeight.w900, color: Color(0xFF58216C)))),
                  ])),
                )),
              ),
              Positioned(
                left: width * .27, top: height * .862, width: width * .46, height: height * .105,
                child: Material(color: Colors.transparent, child: InkWell(
                  onTap: () => go(context, const ParentScreen()),
                  child: const Center(child: Padding(padding: EdgeInsets.only(bottom: 2), child: FittedBox(fit: BoxFit.scaleDown, child: Text('⚙ تنظیمات', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 29, height: 1.0, color: Colors.white, shadows: [Shadow(color: Color(0xFF06418D), blurRadius: 3, offset: Offset(1, 3))]))))),
                )),
              ),
            ],
          ),
        ));
      }),
    );
  }

  Widget _homeAction(double width, double height, {required double left, required double top, required double w, required double h, required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    final isDigital = icon == Icons.pin_rounded || icon == Icons.av_timer_rounded;
    final isSet = icon == Icons.touch_app_rounded || icon == Icons.pin_rounded;
    return Positioned(
      left: width * left, top: height * top, width: width * w, height: height * h,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(9, 8, 9, 8),
            child: LayoutBuilder(builder: (context, card) {
              final artSize = width * .275;
              return Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Expanded(
                    flex: 7,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.contain,
                        child: _HomeCardArt(digital: isDigital, setting: isSet, accent: color, size: artSize),
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Expanded(
                    flex: 3,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0xFFFFF5D7), Color(0xFFFFD98A)],
                        ),
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFFFF9E8), width: 2),
                        boxShadow: const [
                          BoxShadow(color: Color(0x66000000), blurRadius: 5, offset: Offset(0, 3)),
                          BoxShadow(color: Color(0x88FFFFFF), blurRadius: 3, spreadRadius: -2),
                        ],
                      ),
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            style: TextStyle(
                              fontFamily: 'Vazirmatn',
                              fontSize: width * .039,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                              color: const Color(0xFF173F70),
                              shadows: const [Shadow(color: Color(0x55FFFFFF), blurRadius: 2, offset: Offset(0, 1))],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),
        ),
      ),
    );
  }

  void _showReadMenu(BuildContext context, GameData g) {
    g.audio.select();
    showModalBottomSheet(
      context: context,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Pad(children: [
        const Text('کدام ساعت را بخوانیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogFive), color: const Color(0xFFFFD166)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogExact), color: const Color(0xFF06D6A0)),
      ]),
    );
  }

  void _showSetMenu(BuildContext context, GameData g) {
    g.audio.select();
    showModalBottomSheet(
      context: context,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Pad(children: [
        const Text('کدام ساعت را تنظیم کنیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogFive), color: const Color(0xFFFFC76C)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogExact), color: const Color(0xFFEF476F)),
      ]),
    );
  }

  void _pickAnalogLang(BuildContext context, GameData g, Task task, ClockKind kind) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('✨ انتخاب عددهای ساعت ✨', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 29, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFF0B8), Color(0xFFFFD6E7)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFB77A38), width: 2),
          ),
          child: const Text(
            'برای ساعت عقربه‌ای، شکل عددها را انتخاب کن!',
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 23, height: 1.5, fontWeight: FontWeight.w900, color: Color(0xFF49305F)),
          ),
        ),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton.icon(
            onPressed: () {
              g.audio.select();
              g.p.numbersPersian = true;
              g.save();
              Navigator.pop(context);
              go(context, LevelScreen(task: task, kind: kind));
            },
            icon: const Text('۱', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 34, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
            label: const Text('فارسی ۱ ۲ ۳', style: TextStyle(fontSize: 23, fontWeight: FontWeight.w900, fontFamily: 'Vazirmatn', color: Color(0xFF49305F))),
          ),
          TextButton.icon(
            onPressed: () {
              g.audio.select();
              g.p.numbersPersian = false;
              g.save();
              Navigator.pop(context);
              go(context, LevelScreen(task: task, kind: kind));
            },
            icon: const Text('1', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
            label: const Text('English 1 2 3', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn')),
          ),
        ],
      ),
    );
  }
}



class _HomeCardArt extends StatelessWidget {
  const _HomeCardArt({required this.digital, required this.setting, required this.accent, required this.size});
  final bool digital;
  final bool setting;
  final Color accent;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (digital) {
      return Container(
        width: size * 1.82,
        height: size * .94,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF34445F), Color(0xFF101A31)]),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: const Color(0xFFB8DFFF), width: 3),
          boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 7, offset: Offset(0, 4)), BoxShadow(color: Color(0x88FFFFFF), blurRadius: 3, spreadRadius: -2)],
        ),
        child: Text(
          setting ? '۰۷:۵۲' : '۰۷:۵۲',
          textDirection: TextDirection.ltr,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 34, fontWeight: FontWeight.w900, letterSpacing: 1.5, color: Color(0xFF55E8FF), shadows: [Shadow(color: Color(0xFF00BFFF), blurRadius: 8)]),
        ),
      );
    }
    return Container(
      width: size * 1.02,
      height: size * 1.02,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(center: Alignment(-.3, -.4), radius: .95, colors: [Color(0xFFFFFFFF), Color(0xFFFFE7B2), Color(0xFFE8A94E)]),
        border: Border.all(color: const Color(0xFF2877D2), width: 5),
        boxShadow: const [BoxShadow(color: Color(0x66000000), blurRadius: 7, offset: Offset(0, 4)), BoxShadow(color: Color(0x99FFFFFF), blurRadius: 4, spreadRadius: -2)],
      ),
      child: CustomPaint(painter: _HomeMiniClockPainter(accent: accent, setting: setting)),
    );
  }
}

class _HomeMiniClockPainter extends CustomPainter {
  const _HomeMiniClockPainter({required this.accent, required this.setting});
  final Color accent;
  final bool setting;
  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide * .39;
    final tick = Paint()..color = const Color(0xFF234D78)..strokeWidth = 2.2..strokeCap = StrokeCap.round;
    for (var i = 0; i < 12; i++) {
      final a = i * 3.141592653589793 / 6;
      final p1 = c + Offset(math.sin(a), -math.cos(a)) * r;
      final p2 = c + Offset(math.sin(a), -math.cos(a)) * r * .84;
      canvas.drawLine(p1, p2, tick);
    }
    final hour = Paint()..color = const Color(0xFF1769B0)..strokeWidth = size.width * .055..strokeCap = StrokeCap.round;
    final minute = Paint()..color = const Color(0xFFE64C2E)..strokeWidth = size.width * .045..strokeCap = StrokeCap.round;
    canvas.drawLine(c, c + Offset(0, -r * .48), hour);
    canvas.drawLine(c, c + Offset(r * .60, -r * .38), minute);
    canvas.drawCircle(c, size.width * .055, Paint()..color = const Color(0xFF174D83));
    if (setting) {
      final finger = Paint()..color = const Color(0xFFFFC18C);
      canvas.drawCircle(Offset(size.width * .76, size.height * .72), size.width * .105, finger);
      canvas.drawLine(Offset(size.width * .76, size.height * .72), Offset(size.width * .70, size.height * .48), Paint()..color = const Color(0xFFFFC18C)..strokeWidth = size.width * .10..strokeCap = StrokeCap.round);
    }
  }
  @override
  bool shouldRepaint(covariant _HomeMiniClockPainter old) => old.accent != accent || old.setting != setting;
}
