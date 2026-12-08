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
      title: 'ساعت بازی',
      child: Pad(children: [
        // ── کارت خوشامد + ستاره‌ها ──────────────────────────────
        Container(
          decoration: BoxDecoration(
            color: paper,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFB27B44), width: 2),
            boxShadow: const [BoxShadow(color: Color(0x453A3021), blurRadius: 14, offset: Offset(0, 5))],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: [
            Image.asset('assets/images/tiko_cover.png', width: double.infinity, fit: BoxFit.fitWidth, semanticLabel: 'تیکو یک ساعت طلایی در آغوش دارد'),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 16),
              child: Column(children: [
                const Text('تیکو، جغد ساعت‌ساز', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', color: Color(0xFF16494D), fontSize: 34, height: 1.15)),
                Text(
                  g.locked ? 'زمان بازی امروز تمام شد.' : 'سلام ${g.p.name}! آماده‌ای با هم ساعت را کشف کنیم؟',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: ink, fontSize: 21, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn'),
                ),
                const SizedBox(height: 12),
                // ── نمایش ستاره‌های بزرگ ──────────────────────────────
                InkWell(borderRadius: BorderRadius.circular(22), onTap: () => _showStarInfo(context), child: _StarCounter(count: g.p.total, bestStreak: g.p.bestStreak)),
              ]),
            ),
          ]),
        ),

        // چهار ورودی اصلی تمرین در چیدمان دو در دو
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.16,
          children: [
            _ModeCard(
              icon: Icons.access_time_filled_rounded,
              title: 'خواندن ساعت\nعقربه‌ای',
              subtitle: 'ساعت را بخوان',
              colors: const [Color(0xFFBDEBFF), Color(0xFFE4F7FF)],
              onTap: () => _showReadMenu(context, g),
            ),
            _ModeCard(
              icon: Icons.edit_calendar_rounded,
              title: 'تنظیم ساعت\nعقربه‌ای',
              subtitle: 'عقربه‌ها را حرکت بده',
              colors: const [Color(0xFFFFD9B8), Color(0xFFFFEFE0)],
              onTap: () => _showSetMenu(context, g),
            ),
            _ModeCard(
              icon: Icons.av_timer_rounded,
              title: 'خواندن ساعت\nدیجیتال',
              subtitle: 'عددها را بخوان',
              colors: const [Color(0xFFDCCBFF), Color(0xFFF0E9FF)],
              onTap: () {
                if (!g.locked) go(context, LevelScreen(task: Task.read, kind: ClockKind.digital));
              },
            ),
            _ModeCard(
              icon: Icons.pin_rounded,
              title: 'تنظیم ساعت\nدیجیتال',
              subtitle: 'رقم‌ها را تنظیم کن',
              colors: const [Color(0xFFC8F2D5), Color(0xFFE9FAEF)],
              onTap: () {
                if (!g.locked) go(context, LevelScreen(task: Task.set, kind: ClockKind.digital));
              },
            ),
          ],
        ),
        Row(children: [
          Expanded(child: _SectionCard(
            icon: Icons.storefront_rounded,
            title: 'فروشگاه ساعت',
            subtitle: 'خرید با ستاره‌ها',
            color: const Color(0xFFFFE9A8),
            onTap: () => go(context, const ShopScreen()),
          )),
          const SizedBox(width: 10),
          Expanded(child: _SectionCard(
            icon: Icons.settings_rounded,
            title: 'تنظیمات',
            subtitle: 'نام و صداها',
            color: const Color(0xFFE6E0F7),
            onTap: () => go(context, const ParentScreen()),
          )),
        ]),

      ]),
    );
  }

  void _showStarInfo(BuildContext context) {
    showDialog(context:context,builder:(dialogContext)=>AlertDialog(
      backgroundColor:const Color(0xFFFFF3D7),
      shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(26)),
      title:const Text('ستاره‌های جادویی تو! ⭐',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF49305F),fontWeight:FontWeight.w900)),
      content:const Text('هر بار که یک سؤال را درست جواب بدهی، یک ستاره می‌گیری! با ستاره‌ها می‌توانی ساعت‌های تازه و بامزه بخری و ظاهر ساعتت را عوض کنی. آفرین قهرمان!',textAlign:TextAlign.center,style:TextStyle(color:Color(0xFF49305F),fontSize:18,fontWeight:FontWeight.bold,height:1.6)),
      actionsAlignment:MainAxisAlignment.center,
      actions:[FilledButton.icon(
        style:FilledButton.styleFrom(backgroundColor:const Color(0xFF6C5CE7),foregroundColor:Colors.white),
        onPressed:(){Navigator.pop(dialogContext);go(context,const ShopScreen());},
        icon:const Icon(Icons.storefront_rounded),label:const Text('بریم فروشگاه ساعت‌ها!'),
      )],
    ));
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
        const Text('کدام ساعت را تنظیم کنیم؟', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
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

class _ModeCard extends StatelessWidget {
  const _ModeCard({required this.icon, required this.title, required this.subtitle, required this.colors, required this.onTap});
  final IconData icon;
  final String title, subtitle;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () { g.audio.select(); onTap(); },
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topRight, end: Alignment.bottomLeft, colors: colors),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFB38660), width: 2),
            boxShadow: const [BoxShadow(color: Color(0x263A3021), blurRadius: 8, offset: Offset(0, 4))],
          ),
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                width: 58, height: 58,
                decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                child: Icon(icon, size: 34, color: const Color(0xFF315B68)),
              ),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 19, height: 1.25, fontWeight: FontWeight.w900, color: ink)),
              const SizedBox(height: 3),
              Text(subtitle, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 12, fontWeight: FontWeight.w700, color: ink)),
            ]),
          ),
        ),
      ),
    );
  }
}

/// نمایش ستاره‌های جمع‌شده با آیکون بزرگ و جذاب
class _StarCounter extends StatelessWidget {
  const _StarCounter({required this.count, required this.bestStreak});
  final int count;
  final int bestStreak;
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFFFFD93D), Color(0xFFFFA502)]),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFB47E50), width: 2),
        boxShadow: const [BoxShadow(color: Color(0x44FFA502), blurRadius: 8, offset: Offset(0, 3))],
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        // ستارهٔ بزرگ با درخشش
        Stack(alignment: Alignment.center, children: [
          Icon(Icons.star_rounded, size: 56, color: const Color(0xFFFFEB99).withValues(alpha: .5)),
          const Icon(Icons.star_rounded, size: 44, color: Colors.white),
        ]),
        const SizedBox(width: 10),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('${fa(count)} ستاره', style: const TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: ink, fontFamily: 'Vazirmatn')),
          if (bestStreak > 0)
            Text('بهترین زنجیره: ${fa(bestStreak)} 🔥', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: ink)),
        ]),
      ]),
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
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22), side: const BorderSide(color: Color(0xFFB38660), width: 2)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap == null
              ? null
              : () {
                  g.audio.select();
                  onTap!();
                },
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(children: [
              CircleAvatar(radius: 30, backgroundColor: paper, foregroundColor: const Color(0xFF194F53), child: Icon(icon, size: 32)),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink, height: 1.15)),
                    Text(subtitle, style: const TextStyle(fontSize: 17, color: ink, height: 1.4, fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_left_rounded, color: ink, size: 30),
            ]),
          ),
        ),
      );
  }
}
