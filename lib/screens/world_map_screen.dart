import 'package:flutter/material.dart';
import '../main.dart';
import '../models/question.dart';
import '../models/world.dart';
import '../theme/app_theme.dart';
import '../widgets/owl_character.dart';

/// صفحهٔ «نقشهٔ دنیاها» به‌عنوان نمایش پیشرفت استفاده می‌شود
/// (مراحل خطی حذف شده‌اند، ولی ستاره‌های جمع‌شده قابل نمایش است)
class WorldMapScreen extends StatelessWidget {
  const WorldMapScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final g = GameScope.of(context);
    return Sky(
      title: '🗺️ نقشهٔ دنیاها',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          Owl(size: 140, mood: OwlMood.happy, wearing: g.p.wearing),
          Text(
            '${g.p.name}، تا حالا ${fa(g.p.total)} ستاره گرفته‌ای!',
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Lalezar', fontSize: 24, color: ink),
          ),
          const SizedBox(height: 16),
          // خلاصهٔ ستاره‌های هر دنیا
          for (var i = 0; i < worlds.length; i++) ...[
            _WorldCard(
              index: i,
              name: worlds[i],
              description: worldDescriptions[i],
              color: worldColors[i],
              stars: g.p.stars,
            ),
            if (i < worlds.length - 1) const SizedBox(height: 12),
          ],
          const SizedBox(height: 16),
          if (g.p.stars['0:9'] == 3) _BadgeCard('🏅', 'نشان استاد ساعت', 'همهٔ مراحل جنگل را با سه ستاره کامل کردی', const Color(0xFF00B894)),
          if (g.p.stars['3:9'] == 3) _BadgeCard('🏅', 'نشان دقیقه‌شناس', 'همهٔ مراحل دقیقه‌ها را با سه ستاره کامل کردی', const Color(0xFF0984E3)),
          if (g.p.stars['4:9'] == 3) _BadgeCard('🏅', 'نشان قهرمان زمان', 'همهٔ چالش‌ها را با سه ستاره کامل کردی', const Color(0xFFEF476F)),
          const SizedBox(height: 12),
          PlayButton('بازگشت', () => Navigator.pop(context), color: const Color(0xFFFFC76C)),
        ],
      ),
    );
  }
}

class _WorldCard extends StatelessWidget {
  const _WorldCard({required this.index, required this.name, required this.description, required this.color, required this.stars});
  final int index;
  final String name, description;
  final Color color;
  final Map<String, int> stars;

  @override
  Widget build(BuildContext context) {
    final totalStars = List.generate(10, (l) => stars['$index:$l'] ?? 0).fold<int>(0, (a, b) => a + b);
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [Color.lerp(paper, color, .14)!, Color.lerp(paper, color, .27)!]),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: color.withValues(alpha: 0.3), offset: const Offset(0, 6), blurRadius: 12)],
        border: Border.all(color: Colors.white.withValues(alpha: 0.3), width: 2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.asset(worldBgAssets[index], width: 78, height: 88, fit: BoxFit.cover),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: ink)),
                const SizedBox(height: 2),
                Text(description, style: const TextStyle(fontSize: 13, color: ink)),
                const SizedBox(height: 4),
                Row(children: [
                  const Icon(Icons.star, color: Color(0xFFFFD93D), size: 16),
                  const SizedBox(width: 4),
                  Text('${fa(totalStars)} / ۳۰ ستاره', style: const TextStyle(fontSize: 12, color: ink, fontWeight: FontWeight.bold)),
                ]),
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _BadgeCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final Color color;
  const _BadgeCard(this.emoji, this.title, this.subtitle, this.color);
  @override
  Widget build(BuildContext context) => Container(
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color, width: 2),
        ),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 32)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color)),
                Text(subtitle, style: TextStyle(fontSize: 12, color: color.withValues(alpha: 0.7))),
              ],
            ),
          ),
        ]),
      );
}

const worldDescriptions = [
  'ساعت‌های کامل را یاد بگیر',
  'سی دقیقه را کشف کن',
  'پانزده دقیقه را بشناس',
  'دقیقه‌های پنج‌تایی را تمرین کن',
  'چالش ترکیبی همهٔ آموخته‌ها',
];
