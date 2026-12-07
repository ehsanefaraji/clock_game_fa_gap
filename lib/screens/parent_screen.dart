import 'dart:math';
import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../models/world.dart';
import '../theme/app_theme.dart';

Future<void> parentGate(BuildContext context) async {
  final a = 13 + Random().nextInt(46), b = 19 + Random().nextInt(37);
  String input = '';
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('ورود بزرگسالان'),
      content: TextField(
        autofocus: true,
        keyboardType: TextInputType.number,
        onChanged: (s) => input = s,
        decoration: InputDecoration(labelText: '${fa(a)} به‌علاوهٔ ${fa(b)} چند می‌شود؟'),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('بازگشت')),
        TextButton(
          onPressed: () => Navigator.pop(context, fa(input.trim()).replaceAllMapped(RegExp('[٠-٩]'), (m) => '۰۱۲۳۴۵۶۷۸۹'[m[0]!.codeUnitAt(0) - 0x660]) == fa(a + b)),
          child: const Text('ورود'),
        ),
      ],
    ),
  );
  if (!context.mounted) return;
  if (ok == true) {
    await go(context, const ParentScreen());
  } else if (ok == false && input.trim().isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('پاسخ درست نبود. دوباره تلاش کنید.')));
  }
}

class ParentScreen extends StatelessWidget {
  const ParentScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context), p = g.p;
    final nameController = TextEditingController(text: p.name);
    return Sky(
      title: 'تنظیمات',
      child: Pad(children: [
        // ── نام کودک ──────────────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('نام کودک', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: ink)),
              Text('نام فعلی: ${p.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'نام جدید را وارد کنید',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              PlayButton(
                'ذخیرهٔ نام',
                () {
                  final trimmed = nameController.text.trim();
                  if (trimmed.isNotEmpty) {
                    p.name = trimmed;
                    g.save();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام ذخیره شد.')));
                  } else {
                    p.name = 'دوست کوچولو';
                    g.save();
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام پیش‌فرض «دوست کوچولو» ذخیره شد.')));
                  }
                },
                color: const Color(0xFF55EFC4),
              ),
            ]),
          ),
        ),

        // ── زبان اعداد ساعت عقربه‌ای ─────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('اعداد ساعت عقربه‌ای', style: TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: ink)),
              Text('انتخاب فعلی: ${p.numbersPersian ? "فارسی (۱ ۲ ۳)" : "انگلیسی (1 2 3)"}', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 8),
              Row(children: [
                Expanded(child: PlayButton('فارسی ۱ ۲ ۳', () { p.numbersPersian = true; g.save(); g.audio.select(); }, color: p.numbersPersian ? const Color(0xFF55EFC4) : paper)),
                const SizedBox(width: 8),
                Expanded(child: PlayButton('English 1 2 3', () { p.numbersPersian = false; g.save(); g.audio.select(); }, color: !p.numbersPersian ? const Color(0xFF74B9FF) : paper)),
              ]),
              const SizedBox(height: 6),
              const Text('در هر بار ورود به بازی عقربه‌ای هم می‌توانی این را انتخاب کنی.', style: TextStyle(fontSize: 13)),
            ]),
          ),
        ),

        // ── صداها ─────────────────────────────────────────────
        SwitchListTile(title: const Text('موسیقی پس‌زمینه'), value: p.music, onChanged: (v) { p.music = v; g.save(); g.audio.music(v && !g.locked); }),
        SwitchListTile(title: const Text('گویندهٔ فارسی (تابع تنظیمات دستگاه)'), value: p.voice, onChanged: (v) { p.voice = v; g.save(); if (!v) g.tts.stop(); }),
        SwitchListTile(title: const Text('صداهای بازی (افرین/غلط/انتخاب)'), value: p.effects, onChanged: (v) { p.effects = v; g.save(); }),

        // ── آزمایش صداها ─────────────────────────────────────
        PlayButton('🔊 آزمایش صدای آفرین', () { if (p.effects) g.audio.correct(); }, color: const Color(0xFF55EFC4)),
        PlayButton('🔊 آزمایش صدای غلط', () { if (p.effects) g.audio.wrong(); }, color: const Color(0xFFEF476F)),
        PlayButton('🔊 آزمایش صدای انتخاب', () { if (p.effects) g.audio.select(); }, color: const Color(0xFFFFD166)),
        PlayButton('🔊 آزمایش گویندهٔ فارسی', () async {
          final ok = p.voice && await g.tts.say('سلام ${p.name}! من تیکو هستم.');
          if (context.mounted && !ok) {
            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('گوینده خاموش است یا موتور گفتار فارسی روی دستگاه در دسترس نیست.')));
          }
        }),

        // ── محدودیت روزانه ───────────────────────────────────
        const Text('محدودیت روزانه', style: TextStyle(fontFamily: 'Lalezar', fontSize: 22)),
        Text('زمان استفادهٔ امروز: ${fa(g.store.seconds ~/ 60)} دقیقه و ${fa(g.store.seconds % 60)} ثانیه'),
        DropdownButton<int>(
          value: p.limit,
          isExpanded: true,
          items: [
            for (final t in [0, 5, 10, 15, 20, 30, 45, 60]) DropdownMenuItem(value: t, child: Text(t == 0 ? 'بدون محدودیت' : '${fa(t)} دقیقه')),
          ],
          onChanged: (t) {
            p.limit = t ?? 0;
            g.save();
            g.audio.music(p.music && !g.locked);
          },
        ),

        // ── پیشرفت (اختیاری) ───────────────────────────────
        Text('کل ستاره‌ها: ${fa(p.total)}'),
        for (var w = 0; w < 5; w++)
          Text('${worlds[w]}: ${fa(List.generate(10, (l) => p.stars['$w:$l'] ?? 0).where((s) => s == 3).length)} مرحلهٔ سه‌ستاره از ۱۰'),

        const Text('اطلاعات روی همین دستگاه ذخیره می‌شود. برنامه حساب کاربری، تبلیغ یا خرید پولی ندارد. موتور گفتار تابع تنظیمات دستگاه است.'),
      ]),
    );
  }
}
