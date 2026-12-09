import 'package:flutter/material.dart';
import '../main.dart';
import '../theme/app_theme.dart';

String toPersianDigits(int value) => value.toString().replaceAllMapped(
      RegExp(r'\d'),
      (match) => '۰۱۲۳۴۵۶۷۸۹'[int.parse(match[0]!)],
    );

class PersonalRecordScreen extends StatelessWidget {
  const PersonalRecordScreen({super.key});

  static const _purple = Color(0xFF6543A5);
  static const _gold = Color(0xFFFFC43D);

  @override
  Widget build(BuildContext context) {
    final game = GameScope.of(context);
    final best = game.p.bestStreak;
    final current = game.p.currentStreak;
    final walletStars = game.p.total;
    final levelStars =
        game.p.stars.values.fold<int>(0, (total, earned) => total + earned);
    final nextGoal = best < 5
        ? 5
        : best < 10
            ? 10
            : best < 20
                ? 20
                : ((best ~/ 10) + 1) * 10;
    final progress = (best / nextGoal).clamp(0.0, 1.0).toDouble();
    final remaining = (nextGoal - best).clamp(0, nextGoal).toInt();

    return Sky(
      title: 'چالش رکورد شخصی',
      child: Pad(children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF7652C8), Color(0xFF39256F)],
            ),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: const Color(0xFFFFD66B), width: 3),
            boxShadow: const [
              BoxShadow(
                color: Color(0x55332168),
                blurRadius: 16,
                offset: Offset(0, 7),
              )
            ],
          ),
          child: Column(children: [
            const Icon(Icons.emoji_events_rounded, size: 76, color: _gold),
            const SizedBox(height: 8),
            const Text(
              'قهرمان رکوردها!',
              style: TextStyle(
                fontFamily: 'Lalezar',
                fontSize: 32,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              best == 0
                  ? 'هنوز رکوردی ثبت نشده؛ اولین زنجیره‌ات را بساز!'
                  : 'بهترین رکورد تو ${toPersianDigits(best)} پاسخ درست پشت سر هم است!',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: 'Vazirmatn',
                fontSize: 18,
                height: 1.6,
                color: Colors.white,
                fontWeight: FontWeight.w800,
              ),
            ),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(
            child: _RecordStat(
              icon: Icons.local_fire_department_rounded,
              title: 'رکورد فعلی',
              value: toPersianDigits(current),
              suffix: 'پشت سر هم',
              color: const Color(0xFFFF8A45),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _RecordStat(
              icon: Icons.workspace_premium_rounded,
              title: 'بهترین رکورد',
              value: toPersianDigits(best),
              suffix: 'پشت سر هم',
              color: _gold,
            ),
          ),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          Expanded(
            child: _RecordStat(
              icon: Icons.stars_rounded,
              title: 'ستاره‌های در دسترس',
              value: toPersianDigits(walletStars),
              suffix: 'ستاره',
              color: const Color(0xFFFFC43D),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _RecordStat(
              icon: Icons.auto_awesome_rounded,
              title: 'ستاره‌های مرحله‌ها',
              value: toPersianDigits(levelStars),
              suffix: 'ستاره',
              color: const Color(0xFF19A7A0),
            ),
          ),
        ]),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: const Color(0xFFFFF3D7),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFCB9A58), width: 2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                '🎯 هدف بعدی',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'Lalezar',
                  fontSize: 27,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${toPersianDigits(nextGoal)} پاسخ صحیح متوالی',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 20,
                  fontWeight: FontWeight.w900,
                  color: _purple,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 18,
                  backgroundColor: const Color(0xFFE8D8B8),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    Color(0xFF19B887),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'فقط ${toPersianDigits(remaining)} پاسخ درست دیگر تا هدف بعدی!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontFamily: 'Vazirmatn',
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: _purple,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'هر پاسخ درست زنجیره‌ات را یک قدم بلندتر می‌کند؛ با یک پاسخ اشتباه، زنجیره از نو شروع می‌شود. بهترین رکوردت همیشه ذخیره می‌ماند. وقتی رکورد قبلی‌ات را بشکنی، تیکو با یک جشن ویژه به تو تبریک می‌گوید!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: 'Vazirmatn',
            fontSize: 15,
            height: 1.7,
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ]),
    );
  }
}

class _RecordStat extends StatelessWidget {
  const _RecordStat({
    required this.icon,
    required this.title,
    required this.value,
    required this.suffix,
    required this.color,
  });

  final IconData icon;
  final String title, value, suffix;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8E8),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFD4B17B), width: 2),
          boxShadow: const [
            BoxShadow(
              color: Color(0x223A3021),
              blurRadius: 7,
              offset: Offset(0, 3),
            )
          ],
        ),
        child: Column(children: [
          Icon(icon, size: 36, color: color),
          const SizedBox(height: 5),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 14,
              color: ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontFamily: 'Lalezar',
              fontSize: 34,
              color: color,
            ),
          ),
          Text(
            suffix,
            style: const TextStyle(
              fontFamily: 'Vazirmatn',
              fontSize: 12,
              color: ink,
              fontWeight: FontWeight.bold,
            ),
          ),
        ]),
      );
}
