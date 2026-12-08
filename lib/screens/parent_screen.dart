import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';

/// صفحهٔ تنظیمات (بدون دروازهٔ ریاضی - ورود مستقیم)
class ParentScreen extends StatefulWidget {
  const ParentScreen({super.key});
  @override
  State<ParentScreen> createState() => _ParentScreenState();
}

class _ParentScreenState extends State<ParentScreen> {
  late final TextEditingController nameController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: GameScope.read(context).p.name);
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context), p = g.p;
    return Sky(
      title: 'تنظیمات',
      child: Pad(children: [
        // ── نام کودک ──────────────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('نام کودک', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
              Text('نام فعلی: ${p.name}', style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
              const SizedBox(height: 10),
              TextField(
                controller: nameController,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.right,
                style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, color: ink),
                decoration: const InputDecoration(
                  labelStyle: TextStyle(fontFamily: 'Vazirmatn', color: ink),
                  hintStyle: TextStyle(fontFamily: 'Vazirmatn'),
                  labelText: 'نام جدید را وارد کنید',
                  border: OutlineInputBorder(),
                  suffixIcon: IconButton(
                    tooltip: 'پاک کردن نام',
                    onPressed: () => nameController.clear(),
                    icon: const Icon(Icons.clear_rounded),
                  ),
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
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام ذخیره شد.')));
                  } else {
                    p.name = 'دوست کوچولو';
                    nameController.text = p.name;
                    g.save();
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('نام پیش‌فرض «دوست کوچولو» ذخیره شد.')));
                  }
                },
                color: const Color(0xFF55EFC4),
              ),
            ]),
          ),
        ),

        // ── صداها ─────────────────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('صداها', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
              SwitchListTile(title: const Text('موسیقی پس‌زمینه', style: TextStyle(fontSize: 18)), value: p.music, onChanged: (v) { p.music = v; g.save(); g.audio.music(v && !g.locked); }),
              SwitchListTile(title: const Text('صداهای بازی (افرین/غلط/انتخاب)', style: TextStyle(fontSize: 18)), value: p.effects, onChanged: (v) { p.effects = v; g.save(); }),
              const SizedBox(height: 8),
              PlayButton('🔊 آزمایش صدای آفرین', () { if (p.effects) g.audio.correct(); }, color: const Color(0xFF55EFC4)),
              PlayButton('🔊 آزمایش صدای غلط', () { if (p.effects) g.audio.wrong(); }, color: const Color(0xFFEF476F)),
              PlayButton('🔊 آزمایش صدای انتخاب', () { if (p.effects) g.audio.select(); }, color: const Color(0xFFFFD166)),
            ]),
          ),
        ),

        // ── پیشرفت ────────────────────────────────────────────
        Card(
          color: paper,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('پیشرفت', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 28, color: ink)),
              Text('کل ستاره‌ها: ${fa(p.total)}', style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
              Text('بهترین زنجیرهٔ درست: ${fa(p.bestStreak)} 🔥', style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, fontWeight: FontWeight.bold, color: ink)),
            ]),
          ),
        ),

        const Text('اطلاعات روی همین دستگاه ذخیره می‌شود. برنامه حساب کاربری، تبلیغ یا خرید پولی ندارد.', style: TextStyle(fontSize: 14)),
      ]),
    );
  }
}
