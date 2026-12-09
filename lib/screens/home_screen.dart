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
                left: width * .40, top: height * .735, width: width * .52, height: height * .105,
                child: Material(color: Colors.transparent, child: InkWell(
                  onTap: () => go(context, const ShopScreen()),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    FittedBox(child: Text('فروشگاه ساعت', style: TextStyle(fontFamily: 'Lalezar', fontSize: 35, color: Colors.white, shadows: [Shadow(color: Color(0xFF5B145A), blurRadius: 3, offset: Offset(2, 3))]))),
                    FittedBox(child: Text('⭐ ${fa(g.p.total)} ستاره', style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF58216C)))),
                  ]),
                )),
              ),
              Positioned(
                left: width * .29, top: height * .875, width: width * .43, height: height * .09,
                child: Material(color: Colors.transparent, child: InkWell(
                  onTap: () => go(context, const ParentScreen()),
                  child: const Center(child: FittedBox(child: Text('⚙ تنظیمات', style: TextStyle(fontFamily: 'Lalezar', fontSize: 29, color: Colors.white, shadows: [Shadow(color: Color(0xFF06418D), blurRadius: 3, offset: Offset(1, 3))])))),
                )),
              ),
            ],
          ),
        ));
      }),
    );
  }

  Widget _homeAction(double width, double height, {required double left, required double top, required double w, required double h, required String title, required IconData icon, required Color color, required VoidCallback onTap}) {
    return Positioned(
      left: width * left, top: height * top, width: width * w, height: height * h,
      child: Material(color: Colors.transparent, child: InkWell(
        borderRadius: BorderRadius.circular(28),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, children: [
            Icon(icon, size: width * .095, color: Colors.white, shadows: [Shadow(color: color, blurRadius: 6, offset: const Offset(1, 3))]),
            const SizedBox(height: 4),
            FittedBox(fit: BoxFit.scaleDown, child: Text(title, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: width * .052, height: 1.15, fontWeight: FontWeight.w900, color: color, shadows: const [Shadow(color: Colors.white, blurRadius: 1)]))),
          ]),
        ),
      )),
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

