import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import 'level_screen.dart';
import 'parent_screen.dart';
import 'shop_screen.dart';
import 'world_map_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    void play(Widget page) {
      g.audio.music(g.p.music);
      go(context, page);
    }

    VoidCallback? launch(Widget page) => g.locked ? null : () => play(page);

    return Sky(
      title: 'ساعت بازی',
      child: Pad(children: [
        Container(
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(color: const Color(0xFFB27B44), width: 2),
            boxShadow: const [BoxShadow(color: Color(0x453A3021), blurRadius: 12, offset: Offset(0, 5))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Image.asset('assets/images/tiko_cover.png', width: double.infinity, fit: BoxFit.fitWidth, semanticLabel: 'تیکو یک ساعت طلایی در آغوش دارد'),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
              child: Column(children: [
                const Text('تیکو، جغد ساعت‌ساز', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', color: Color(0xFF16494D), fontSize: 32, height: 1.15)),
                Text(
                  g.locked ? 'زمان بازی امروز تمام شد.' : 'سلام ${g.p.name}! آماده‌ای با هم ساعت را کشف کنیم؟',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: ink, fontSize: 19, fontWeight: FontWeight.bold),
                ),
              ]),
            ),
          ]),
        ),

        // ── دو قسمت اصلی ──────────────────────────────────────────
        const Text('کجا برویم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', color: ink, fontSize: 28)),

        // بخش ۱: خواندن ساعت
        _SectionCard(
          icon: Icons.visibility_rounded,
          title: 'خواندن ساعت',
          subtitle: 'ساعت را ببین و درست بخوان',
          color: const Color(0xFFE2F3F9),
          onTap: () => _showReadMenu(context, g),
        ),

        // بخش ۲: تنظیم ساعت
        _SectionCard(
          icon: Icons.handyman_rounded,
          title: 'تنظیم ساعت',
          subtitle: 'عقربه‌ها یا رقم‌ها را خودت تنظیم کن',
          color: const Color(0xFFFFE6D9),
          onTap: () => _showSetMenu(context, g),
        ),

        // دکمهٔ تنظیمات (نام کاربر، زبان اعداد، صداها)
        _SectionCard(
          icon: Icons.settings_rounded,
          title: 'تنظیمات',
          subtitle: 'نام تو، زبان اعداد و صداها',
          color: const Color(0xFFFFEDC8),
          onTap: () => parentGate(context),
        ),

        // دکمهٔ نقشهٔ دنیاها (اختیاری - نمایش پیشرفت)
        _SectionCard(
          icon: Icons.map_rounded,
          title: 'نقشهٔ دنیاها',
          subtitle: 'پیشرفت بازی‌ات را ببین',
          color: const Color(0xFFD9F2E8),
          onTap: launch(const WorldMapScreen()),
        ),

        // دکمهٔ فروشگاه تیکو (پوشیدنی‌ها با سکه)
        _SectionCard(
          icon: Icons.storefront_rounded,
          title: 'فروشگاه تیکو',
          subtitle: 'کلاه و عینک برای جغد',
          color: const Color(0xFFFFE6D9),
          onTap: launch(const ShopScreen()),
        ),
      ]),
    );
  }

  /// منوی «خواندن ساعت»: سه نوع ساعت
  void _showReadMenu(BuildContext context, GameData g) {
    g.audio.select();
    showModalBottomSheet(
      context: context,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Pad(children: [
        const Text('کدام ساعت را بخوانیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 26, color: ink)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogFive), color: const Color(0xFFFFD166)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.read, ClockKind.analogExact), color: const Color(0xFF06D6A0)),
        PlayButton('📱 ساعت دیجیتالی', g.locked ? null : () => _goDirect(context, LevelScreen(task: Task.read, kind: ClockKind.digital)), color: const Color(0xFF118AB2)),
      ]),
    );
  }

  /// منوی «تنظیم ساعت»: سه نوع ساعت
  void _showSetMenu(BuildContext context, GameData g) {
    g.audio.select();
    showModalBottomSheet(
      context: context,
      backgroundColor: paper,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Pad(children: [
        const Text('کدام ساعت را تنظیم کنیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 26, color: ink)),
        PlayButton('🕰️ عقربه‌ای - دقیقه‌های پنج‌تایی', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogFive), color: const Color(0xFFFFC76C)),
        PlayButton('🕰️ عقربه‌ای - ساعت دقیق', g.locked ? null : () => _pickAnalogLang(context, g, Task.set, ClockKind.analogExact), color: const Color(0xFFEF476F)),
        PlayButton('📱 ساعت دیجیتالی', g.locked ? null : () => _goDirect(context, LevelScreen(task: Task.set, kind: ClockKind.digital)), color: const Color(0xFF6C5CE7)),
      ]),
    );
  }

  /// بستن منوی پایین و سپس پیمایش به صفحهٔ داده‌شده (برای ساعت دیجیتالی)
  void _goDirect(BuildContext context, Widget page) {
    Navigator.pop(context); // بستن bottom sheet
    go(context, page);
  }

  /// برای ساعت عقربه‌ای: ابتدا انتخاب زبان اعداد (فارسی/انگلیسی) سپس ورود به بازی
  void _pickAnalogLang(BuildContext context, GameData g, Task task, ClockKind kind) {
    Navigator.pop(context); // بستن منوی پایین
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('اعداد ساعت چه باشد؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 24)),
        content: const Text('برای ساعت عقربه‌ای می‌توانی اعداد را فارسی یا انگلیسی انتخاب کنی.', textAlign: TextAlign.center),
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
            icon: const Text('۱', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold)),
            label: const Text('فارسی ۱ ۲ ۳', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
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
            label: const Text('English 1 2 3', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.icon, required this.title, required this.subtitle, required this.color, this.onTap});
  final IconData icon;
  final String title, subtitle;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    return Material(
        color: color,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFB38660))),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  g.audio.select();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(children: [
              CircleAvatar(radius: 28, backgroundColor: paper, foregroundColor: const Color(0xFF194F53), child: Icon(icon, size: 28)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontFamily: 'Lalezar', fontSize: 26, color: ink, height: 1.15)),
                    Text(subtitle, style: const TextStyle(fontSize: 16, color: ink, height: 1.4)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: ink),
            ]),
          ),
        ),
      );
  }
}

/// پلی معرفی‌شدهٔ اصلی از home_screen.dart باقی بماند تا world_map_screen به آن وابسته باشد
