import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../widgets/analog_clock.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'shop_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    return Sky(
      title: '',
      showAppBar: false,
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF38B7F5), Color(0xFFB9F0FF), Color(0xFFE5F9D8)],
            stops: [0, .58, 1],
          ),
        ),
        child: Pad(children: [
          _HeroBanner(name: g.p.name),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: .94,
            children: [
              _HomeModeCard(
                title: 'تنظیم ساعت\nعقربه‌ای',
                color: const Color(0xFFFFB323),
                icon: Icons.touch_app_rounded,
                art: const _AnalogPreview(setting: true),
                onTap: () => _showSetMenu(context, g),
              ),
              _HomeModeCard(
                title: 'خواندن ساعت\nعقربه‌ای',
                color: const Color(0xFF73D927),
                icon: Icons.access_time_rounded,
                art: const _AnalogPreview(),
                onTap: () => _showReadMenu(context, g),
              ),
              _HomeModeCard(
                title: 'تنظیم ساعت\nدیجیتال',
                color: const Color(0xFFB45BEB),
                icon: Icons.unfold_more_rounded,
                art: const _DigitalPreview(setting: true),
                onTap: () {
                  if (!g.locked) go(context, LevelScreen(task: Task.set, kind: ClockKind.digital));
                },
              ),
              _HomeModeCard(
                title: 'خواندن ساعت\nدیجیتال',
                color: const Color(0xFF13BBD0),
                icon: Icons.av_timer_rounded,
                art: const _DigitalPreview(),
                onTap: () {
                  if (!g.locked) go(context, LevelScreen(task: Task.read, kind: ClockKind.digital));
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          _ShopBanner(
            stars: g.p.starWallet,
            onTap: () => go(context, const ShopScreen()),
          ),
          const SizedBox(height: 10),
          Center(
            child: _SettingsButton(
              onTap: () => go(context, const ParentScreen()),
            ),
          ),
          const SizedBox(height: 8),
        ]),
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
        const Text('کدام ساعت را بخوانیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 25, color: ink, fontWeight: FontWeight.w900)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogFive), color: const Color(0xFFFFD166)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogExact), color: const Color(0xFF06D6A0)),
        PlayButton('📱 ساعت دیجیتالی', g.locked ? null : () => _goDirect(context, LevelScreen(task: Task.read, kind: ClockKind.digital)), color: const Color(0xFF118AB2)),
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
        const Text('کدام ساعت را تنظیم کنیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 25, color: ink, fontWeight: FontWeight.w900)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogFive), color: const Color(0xFFFFC76C)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogExact), color: const Color(0xFFEF476F)),
        PlayButton('📱 ساعت دیجیتالی', g.locked ? null : () => _goDirect(context, LevelScreen(task: Task.set, kind: ClockKind.digital)), color: const Color(0xFF6C5CE7)),
      ]),
    );
  }

  void _goDirect(BuildContext context, Widget page) {
    Navigator.pop(context);
    go(context, page);
  }

  void _pickAnalogLang(BuildContext context, GameData g, Task task, ClockKind kind) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('✨ انتخاب عددهای ساعت ✨', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
        content: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFF0B8), Color(0xFFFFD6E7)]),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFB77A38), width: 2),
          ),
          child: const Text('برای ساعت عقربه‌ای، شکل عددها را انتخاب کن!', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 21, height: 1.5, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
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
            icon: const Text('۱', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 30, fontWeight: FontWeight.w900, color: Color(0xFF49305F))),
            label: const Text('فارسی ۱ ۲ ۳', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, fontFamily: 'Vazirmatn', color: Color(0xFF49305F))),
          ),
          TextButton.icon(
            onPressed: () {
              g.audio.select();
              g.p.numbersPersian = false;
              g.save();
              Navigator.pop(context);
              go(context, LevelScreen(task: task, kind: kind));
            },
            icon: const Text('1', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            label: const Text('English 1 2 3', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn')),
          ),
        ],
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.name});
  final String name;

  @override
  Widget build(BuildContext context) => Container(
    height: 164,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      gradient: const LinearGradient(colors: [Color(0xFF087CE0), Color(0xFF49C9F5), Color(0xFF8AE4F4)]),
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: Colors.white, width: 3),
      boxShadow: const [BoxShadow(color: Color(0x55305B91), blurRadius: 12, offset: Offset(0, 5))],
    ),
    child: Stack(fit: StackFit.expand, children: [
      Image.asset('assets/images/tiko_cover.png', fit: BoxFit.cover, alignment: Alignment.center),
      Align(
        alignment: Alignment.topCenter,
        child: Container(
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [Color(0xFFFFD56B), Color(0xFFEE922A)]),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF9A531C), width: 2),
            boxShadow: const [BoxShadow(color: Color(0x663B2510), blurRadius: 5, offset: Offset(0, 3))],
          ),
          child: const Text('بازی ساعت', style: TextStyle(fontFamily: 'Lalezar', fontSize: 31, color: Color(0xFF69330D), height: 1.2, shadows: [Shadow(color: Colors.white70, blurRadius: 2, offset: Offset(0, 1))])),
        ),
      ),
      Align(
        alignment: Alignment.bottomCenter,
        child: Container(
          margin: const EdgeInsets.only(bottom: 7),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          decoration: BoxDecoration(color: const Color(0xFFFFF0C9), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFD99A4C), width: 1.5)),
          child: Text('سلام $name! بیا با هم ساعت یاد بگیریم', textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 14, color: Color(0xFF17446C), fontWeight: FontWeight.w900)),
        ),
      ),
    ]),
  );
}

class _HomeModeCard extends StatelessWidget {
  const _HomeModeCard({required this.title, required this.color, required this.icon, required this.art, required this.onTap});
  final String title;
  final Color color;
  final IconData icon;
  final Widget art;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: color,
    elevation: 7,
    shadowColor: color.withValues(alpha: .55),
    borderRadius: BorderRadius.circular(27),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color.lerp(color, Colors.white, .25)!, color, Color.lerp(color, Colors.black, .08)!]),
          border: Border.all(color: Colors.white, width: 3),
          borderRadius: BorderRadius.circular(27),
        ),
        child: Column(children: [
          Expanded(
            child: Stack(children: [
              Positioned.fill(child: Center(child: art)),
              Positioned(top: 8, right: 8, child: Container(
                padding: const EdgeInsets.all(5),
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(icon, size: 19, color: const Color(0xFF31506A)),
              )),
              Positioned(top: 8, left: 8, child: const Icon(Icons.star_rounded, size: 24, color: Color(0xFFFFF1A8))),
            ]),
          ),
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(9, 0, 9, 9),
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 9),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFFFFF2C9), Color(0xFFFFDFA0)]),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0xFFD99A4C), width: 2),
              boxShadow: const [BoxShadow(color: Color(0x554F321B), blurRadius: 4, offset: Offset(0, 2))],
            ),
            child: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', color: Color(0xFF153E69), fontSize: 17, height: 1.28, fontWeight: FontWeight.w900)),
          ),
        ]),
      ),
    ),
  );
}

class _AnalogPreview extends StatelessWidget {
  const _AnalogPreview({this.setting = false});
  final bool setting;
  @override
  Widget build(BuildContext context) => Transform.scale(
    scale: .62,
    child: SizedBox(
      width: 180,
      child: Stack(children: [
        AnalogClock(time: 482, reveal: true, persianNumbers: true, magnify: false, themeId: 'analog_classic'),
        if (setting)
          const Positioned(right: 0, bottom: 28, child: Icon(Icons.touch_app_rounded, size: 48, color: Color(0xFFFF7043))),
      ]),
    ),
  );
}

class _DigitalPreview extends StatelessWidget {
  const _DigitalPreview({this.setting = false});
  final bool setting;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
    decoration: BoxDecoration(
      color: const Color(0xFF142C50),
      borderRadius: BorderRadius.circular(19),
      border: Border.all(color: const Color(0xFFE7F7FF), width: 4),
      boxShadow: const [BoxShadow(color: Color(0x66351A5E), blurRadius: 8, offset: Offset(0, 4))],
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text('۰۷:۵۲', textDirection: TextDirection.ltr, style: const TextStyle(fontFamily: 'Lalezar', color: Color(0xFF48E5FF), fontSize: 39, height: 1.1, shadows: [Shadow(color: Color(0xFF48E5FF), blurRadius: 9)])),
      if (setting) const Icon(Icons.swap_vert_rounded, color: Color(0xFFFFD166), size: 26),
    ]),
  );
}

class _ShopBanner extends StatelessWidget {
  const _ShopBanner({required this.stars, required this.onTap});
  final int stars;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFFF45B9B),
    elevation: 8,
    borderRadius: BorderRadius.circular(28),
    clipBehavior: Clip.antiAlias,
    child: InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFFFF8BB8), Color(0xFFE83E8B)]),
          border: Border.all(color: Colors.white, width: 3),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Row(children: [
          Container(width: 68, height: 68, decoration: BoxDecoration(color: const Color(0xFFFFF0D1), borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFDFA24F), width: 2)), child: const Icon(Icons.storefront_rounded, size: 49, color: Color(0xFFB45D24))),
          const SizedBox(width: 13),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
            const Text('فروشگاه ساعت', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 28, color: Colors.white, shadows: [Shadow(color: Color(0xFF5D1760), blurRadius: 5, offset: Offset(0, 3))])),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 4),
              decoration: BoxDecoration(color: const Color(0xFFFFF0C9), borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFFFD166), width: 2)),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.star_rounded, color: Color(0xFFFFA000), size: 27),
                const SizedBox(width: 5),
                Text('${fa(stars)} ستاره', style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF5D2771))),
              ]),
            ),
          ])),
          const Icon(Icons.chevron_left_rounded, color: Colors.white, size: 32),
        ]),
      ),
    ),
  );
}

class _SettingsButton extends StatelessWidget {
  const _SettingsButton({required this.onTap});
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Material(
    color: const Color(0xFF1688E8),
    elevation: 7,
    borderRadius: BorderRadius.circular(28),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 10),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF4BB8FF), Color(0xFF0872D8)]),
          border: Border.all(color: Colors.white, width: 3),
          borderRadius: BorderRadius.circular(28),
        ),
        child: const Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.settings_rounded, color: Colors.white, size: 38),
          SizedBox(width: 12),
          Text('تنظیمات', style: TextStyle(fontFamily: 'Lalezar', fontSize: 25, color: Colors.white, shadows: [Shadow(color: Color(0xFF124B91), blurRadius: 4, offset: Offset(0, 2))])),
        ]),
      ),
    ),
  );
}
