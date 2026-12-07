import 'package:flutter/material.dart';
import '../main.dart';
import '../models/player_progress.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';

/// صفحهٔ تنظیمات (بدون دروازهٔ ریاضی - ورود مستقیم)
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
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('نام کودک', style: TextStyle(fontFamily: 'Lalezar', fontSize: 28, color: ink)),
              Text('نام فعلی: ${p.name}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(
                  labelText: 'نام جدید را وارد کنید',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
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

        // ── رنگ موضوعی بازی ─────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('رنگ بازی', style: TextStyle(fontFamily: 'Lalezar', fontSize: 28, color: ink)),
              const Text('یک رنگ برای بازی‌ات انتخاب کن:', style: TextStyle(fontSize: 16)),
              const SizedBox(height: 12),
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (final palette in themePalettes)
                  GestureDetector(
                    onTap: () {
                      g.audio.select();
                      p.themeColor = palette.primary.value;
                      g.save();
                    },
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(colors: [palette.gradient1, palette.gradient2]),
                        border: Border.all(
                          color: p.themeColor == palette.primary.value ? ink : const Color(0xFFB38660),
                          width: p.themeColor == palette.primary.value ? 4 : 2,
                        ),
                        boxShadow: [BoxShadow(color: palette.primary.withValues(alpha: .4), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: p.themeColor == palette.primary.value
                          ? const Icon(Icons.check_rounded, color: ink, size: 32)
                          : Center(child: Container(width: 32, height: 32, decoration: BoxDecoration(shape: BoxShape.circle, color: palette.primary))),
                    ),
                  ),
              ]),
              const SizedBox(height: 8),
              Text('انتخاب فعلی: ${themePalettes.where((t) => t.primary.value == p.themeColor).firstOrNull?.name ?? 'بنفش جادویی'}', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),

        // ── صداها ─────────────────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('صداها', style: TextStyle(fontFamily: 'Lalezar', fontSize: 28, color: ink)),
              SwitchListTile(title: const Text('موسیقی پس‌زمینه', style: TextStyle(fontSize: 18)), value: p.music, onChanged: (v) { p.music = v; g.save(); g.audio.music(v && !g.locked); }),
              SwitchListTile(title: const Text('صداهای بازی (افرین/غلط/انتخاب)', style: TextStyle(fontSize: 18)), value: p.effects, onChanged: (v) { p.effects = v; g.save(); }),
              const SizedBox(height: 8),
              PlayButton('🔊 آزمایش صدای آفرین', () { if (p.effects) g.audio.correct(); }, color: const Color(0xFF55EFC4)),
              PlayButton('🔊 آزمایش صدای غلط', () { if (p.effects) g.audio.wrong(); }, color: const Color(0xFFEF476F)),
              PlayButton('🔊 آزمایش صدای انتخاب', () { if (p.effects) g.audio.select(); }, color: const Color(0xFFFFD166)),
            ]),
          ),
        ),

        // ── محدودیت روزانه ───────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('محدودیت روزانه', style: TextStyle(fontFamily: 'Lalezar', fontSize: 28, color: ink)),
              Text('زمان استفادهٔ امروز: ${fa(g.store.seconds ~/ 60)} دقیقه و ${fa(g.store.seconds % 60)} ثانیه', style: const TextStyle(fontSize: 16)),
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
            ]),
          ),
        ),

        // ── پیشرفت ────────────────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('پیشرفت', style: TextStyle(fontFamily: 'Lalezar', fontSize: 28, color: ink)),
              Text('کل ستاره‌ها: ${fa(p.total)}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('بهترین زنجیرهٔ درست: ${fa(p.bestStreak)} 🔥', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ]),
          ),
        ),

        const Text('اطلاعات روی همین دستگاه ذخیره می‌شود. برنامه حساب کاربری، تبلیغ یا خرید پولی ندارد.', style: TextStyle(fontSize: 14)),
      ]),
    );
  }
}
