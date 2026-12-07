import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../main.dart';
import '../models/question.dart';
import '../theme/app_theme.dart';
import '../widgets/owl_character.dart';
import '../widgets/confetti_overlay.dart';
import 'read_clock_screen.dart';

enum Mode { story, practice, daily, duo }

class LevelScreen extends StatefulWidget {
  const LevelScreen({
    super.key,
    required this.task,
    required this.kind,
    this.world = 0,
    this.level = 0,
    this.mode = Mode.practice,
  });

  final Task task;
  final ClockKind kind;
  final int world, level;
  final Mode mode;

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> with SingleTickerProviderStateMixin {
  late GameData game;
  late final Random rng = Random();
  final scroll = ScrollController();

  static const int _sessionSize = 10;
  int _indexInSession = 0;
  int _correctInSession = 0;
  int _sessionCount = 1;
  int _totalCorrect = 0;
  int _streak = 0; // زنجیرهٔ پاسخ‌های درست پشت سر هم
  int _bestStreakThisRun = 0;

  Question q = Question(answer: 0, task: Task.read, kind: ClockKind.analogFive, options: const []);
  bool won = false;
  bool wrong = false;
  bool sessionDone = false;
  bool _popupShowing = false;

  String get title {
    final t = widget.task == Task.read ? 'خواندن ساعت' : 'تنظیم ساعت';
    final k = switch (widget.kind) {
      ClockKind.analogFive => 'عقربه‌ای - پنج‌تایی',
      ClockKind.analogExact => 'عقربه‌ای - دقیق',
      ClockKind.digital => 'دیجیتالی',
    };
    return '$t • $k';
  }

  String get userName => game.p.name;

  @override
  void initState() {
    super.initState();
    game = GameScope.read(context);
    _newQuestion(previous: -1);
  }

  void _newQuestion({required int previous}) {
    final bank = ClockBank.instance;
    q = bank.makeDifferent(widget.kind, widget.task, rng, previous);
    setState(() {
      won = false;
      wrong = false;
    });
    if (scroll.hasClients) scroll.jumpTo(0);
  }

  /// بررسی پاسخ کاربر و نمایش popup مناسب
  void answer(int t) {
    if (won || _popupShowing || game.locked) return;
    final right = t == q.answer;
    setState(() {
      wrong = !right;
      won = right;
    });
    unawaited(right ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact());

    if (right) {
      _totalCorrect++;
      _correctInSession++;
      // هر پاسخ صحیح دقیقاً یک ستاره به کیف پول اضافه می‌کند.
      game.p.starWallet++;
      game.save();
      _streak++;
      if (_streak > _bestStreakThisRun) _bestStreakThisRun = _streak;
      if (_streak > game.p.bestStreak) {
        game.p.bestStreak = _streak;
        game.save();
      }
      if (game.p.effects) unawaited(game.audio.correct());
      _showCorrectPopup();
    } else {
      _streak = 0;
      if (game.p.effects) unawaited(game.audio.wrong());
      _showWrongPopup();
    }
  }

  /// پیام تشویقی متنوع با توجه به زنجیرهٔ درست
  String _praiseMessage() {
    if (_streak >= 10) return '🏆 معجزه کردی $userName! ۱۰ تا پشت سر هم درست!';
    if (_streak >= 7) return '🔥 چه زنجیره‌ای $userName! $_streak تا پشت سر هم!';
    if (_streak >= 5) return '⭐ پنج تا پشت سر هم $userName! فوق‌العاده‌ای!';
    if (_streak >= 3) return '🎉 سه تا پشت سر هم $userName! داری گرم می‌شی!';
    final messages = <String>[
      'آفرین $userName! خیلی خوب بود!',
      'ایول $userName! درست زدی!',
      'آفرین آفرین $userName! حالا داری یاد می‌گیری!',
      'چه باهوشی $userName! درست بود!',
      'عالی بود $userName! بزن بریم بعدی!',
      'تبریک $userName! یک ستارهٔ دیگه گرفتی!',
      'آفرین قهرمان $userName! درست بود!',
      'چه خوب $userName! عقربه‌ها رو درست خوندی!',
      'آفرین $userName! دقتت عالیه!',
      'بسیار خوب بود $userName!',
      'آفرین خفن $userName!',
      'آره آره $userName! همین‌طور بمون!',
      'توپ بود $userName!',
      'آفرین ستاره $userName!',
      'عالی $userName! حالا یک تازه!',
    ];
    return messages[_totalCorrect % messages.length];
  }

  /// پیام غلط متنوع
  String _wrongMessage() {
    final messages = <String>[
      'نزدیک بود $userName! دوباره فکر کن.',
      'اشکالی نداره $userName! یه بار دیگه امتحان کن.',
      'حتماً می‌تونی $userName! دوباره نگاه کن.',
      'غلط بود $userName ولی ناامید نشو!',
      'هی هی $userName! دقت کن، می‌تونی!',
      'نزدیک بود $userName! یکم بیشتر دقت کن.',
      'اشکالی نداره قهرمان $userName! دوباره سعی کن.',
      'ببین $userName، عقربه‌ها رو دوباره نگاه کن.',
    ];
    return messages[_totalCorrect % messages.length];
  }

  String _sessionEndMessage() {
    if (_correctInSession == _sessionSize) {
      return '$userName، توپ بود! همهٔ $_sessionSize تا رو درست زدی! 🏆';
    }
    if (_correctInSession >= 8) {
      return '$userName، $_correctInSession از $_sessionSize! تقریباً کامل! ⭐';
    }
    return '$userName، $_correctInSession از $_sessionSize درست. آفرین! 🎉';
  }

  String _feedback(int t) {
    if (widget.kind == ClockKind.digital) {
      if (t ~/ 60 == q.answer ~/ 60) return 'ساعت درست بود، ولی دقیقه‌ها رو دوباره نگاه کن.';
      if (t % 60 == q.answer % 60) return 'دقیقه درست بود، ولی ساعت رو دوباره نگاه کن.';
      return 'هم ساعت و هم دقیقه رو دوباره نگاه کن.';
    }
    if (widget.task == Task.set) {
      if (t ~/ 60 == q.answer ~/ 60) return 'ساعت‌شمار درست بود، عقربهٔ دقیقه‌شمار رو جابجا کن.';
      if (t % 60 == q.answer % 60) return 'دقیقه‌شمار درست بود، عقربهٔ ساعت‌شمار رو جابجا کن.';
    }
    if (t ~/ 60 == q.answer ~/ 60) return 'ساعت رو درست خوندی؛ دوباره به عقربهٔ دقیقه نگاه کن.';
    if (t % 60 == q.answer % 60) return 'دقیقه درست بود؛ دوباره به عقربهٔ ساعت نگاه کن.';
    return 'اول عقربهٔ ساعت و بعد عقربهٔ دقیقه رو نگاه کن.';
  }

  void _showCorrectPopup() {
    _popupShowing = true;
    final msg = _praiseMessage();
    unawaited(game.say(msg));
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('🎉 آفرین!', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 32, color: Color(themeColor()))),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Owl(size: 120, mood: OwlMood.celebrating, wearing: game.p.wearing),
          const SizedBox(height: 12),
          Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', height: 1.4)),
          if (_streak >= 2) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(color: const Color(0xFFFFD166), borderRadius: BorderRadius.circular(20)),
              child: Text('🔥 زنجیره: $_streak درست پشت سر هم', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: ink)),
            ),
          ],
        ]),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _popupShowing = false;
              _onContinue();
            },
            icon: const Icon(Icons.play_arrow_rounded, color: Color(0xFF06D6A0)),
            label: const Text('ادامه', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', color: Color(0xFF06D6A0))),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _popupShowing = false;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home_rounded, color: Color(0xFFFFC76C)),
            label: const Text('صفحهٔ اصلی', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', color: Color(0xFFFFC76C))),
          ),
        ],
      ),
    );
  }

  void _showWrongPopup() {
    _popupShowing = true;
    final msg = _wrongMessage();
    final hint = _feedback(q.answer == 0 ? 60 : 0); // برای نمایش hint
    unawaited(game.say('$msg $hint'));
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFFFFF8E8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text('🤔 نزدیک بود!', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 30, color: const Color(0xFFEF476F))),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          Owl(size: 120, mood: OwlMood.encouraging, wearing: game.p.wearing),
          const SizedBox(height: 12),
          Text(msg, textAlign: TextAlign.center, style: const TextStyle(color: ink, fontSize: 20, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', height: 1.4)),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFFFF3D7), borderRadius: BorderRadius.circular(12)),
            child: Text(hint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: ink, height: 1.4)),
          ),
        ]),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _popupShowing = false;
              _onRetry();
            },
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFF06D6A0)),
            label: const Text('دوباره امتحان کن', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', color: Color(0xFF06D6A0))),
          ),
          TextButton.icon(
            onPressed: () {
              Navigator.pop(dialogContext);
              _popupShowing = false;
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home_rounded, color: Color(0xFFFFC76C)),
            label: const Text('صفحهٔ اصلی', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', color: Color(0xFFFFC76C))),
          ),
        ],
      ),
    );
  }

  /// ادامه: سؤال بعدی یا پایان نشست
  void _onContinue() {
    if (_indexInSession + 1 >= _sessionSize) {
      // پایان نشست
      setState(() => sessionDone = true);
      if (scroll.hasClients) scroll.jumpTo(0);
      // معیار ستاره: ۶ تا = یک ستاره، ۸ تا = دو ستاره، ۱۰ تا = سه ستاره.
      // بهترین نتیجهٔ هر مرحله نگهداری می‌شود و با بازی مجدد کاهش نمی‌یابد.
      final earnedStars = _correctInSession >= 10 ? 3 : (_correctInSession >= 8 ? 2 : (_correctInSession >= 6 ? 1 : 0));
      final progressKey = '${widget.world}:${widget.level}';
      if (earnedStars > (game.p.stars[progressKey] ?? 0)) {
        game.p.stars[progressKey] = earnedStars;
        game.save();
      }
      if (game.p.effects) unawaited(game.audio.play('tada'));
      unawaited(game.say(_sessionEndMessage()));
    } else {
      setState(() {
        _indexInSession++;
        won = false;
        wrong = false;
      });
      if (scroll.hasClients) scroll.jumpTo(0);
      _newQuestion(previous: q.answer);
    }
  }

  /// دوباره امتحان کن: همان سؤال باقی بماند
  void _onRetry() {
    game.audio.select();
    setState(() {
      wrong = false;
      won = false;
    });
  }

  /// تمرین جدید: سؤال واقعاً عوض شود
  void _onNewPractice() {
    game.audio.select();
    setState(() {
      wrong = false;
      won = false;
    });
    _newQuestion(previous: q.answer);
  }

  /// نشست بعدی
  void _onNextSession() {
    game.audio.select();
    setState(() {
      _indexInSession = 0;
      _correctInSession = 0;
      _sessionCount++;
      sessionDone = false;
    });
    _newQuestion(previous: -1);
  }

  int themeColor() => game.p.themeColor;

  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (game.locked) {
      return Sky(title: title, child: const Pad(children: [Text('زمان بازی امروز تمام شد. فردا دوباره می‌بینمت!')]));
    }

    // پایان نشست
    if (sessionDone) {
      return Sky(
        title: title,
        child: Stack(children: [
          Pad(children: [
            Owl(size: 160, mood: OwlMood.celebrating, wearing: game.p.wearing),
            Card(
              color: paper,
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(children: [
                  Text(_sessionEndMessage(), textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, fontFamily: 'Vazirmatn', height: 1.4)),
                  const SizedBox(height: 10),
                  Text('نشست ${fa(_sessionCount)}: ${fa(_correctInSession)} از ${fa(_sessionSize)} درست', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('کل پاسخ‌های درست: ${fa(_totalCorrect)}', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 8),
                  const Text('معیار دریافت ستاره در هر نشست:', style: TextStyle(fontFamily: 'Vazirmatn', fontSize: 17, fontWeight: FontWeight.w900, color: ink)),
                  const SizedBox(height: 6),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 10,
                    runSpacing: 6,
                    children: const [
                      _StarRule(stars: '⭐', label: '۶ تا ۷ پاسخ درست'),
                      _StarRule(stars: '⭐⭐', label: '۸ تا ۹ پاسخ درست'),
                      _StarRule(stars: '⭐⭐⭐', label: '۱۰ پاسخ درست'),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _correctInSession >= 10 ? '🎉 سه ستاره گرفتی!' : _correctInSession >= 8 ? '🌟 دو ستاره گرفتی!' : _correctInSession >= 6 ? '⭐ یک ستاره گرفتی!' : 'این بار ستاره‌ای نگرفتی؛ با ۶ پاسخ درست می‌توانی ستاره بگیری!',
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF7A4B00)),
                  ),
                  Text('بهترین زنجیرهٔ این بازی: ${fa(_bestStreakThisRun)} درست پشت سر هم 🔥', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 14),
                  PlayButton('🎮 نشست بعدی', _onNextSession, color: const Color(0xFF55EFC4)),
                  PlayButton('🗺️ بازگشت به صفحهٔ اصلی', () => Navigator.of(context).popUntil((r) => r.isFirst), color: const Color(0xFFFFC76C)),
                ]),
              ),
            ),
          ]),
          if (!MediaQuery.of(context).disableAnimations) const Positioned.fill(child: IgnorePointer(child: ConfettiOverlay())),
        ]),
      );
    }

    return Sky(
      title: title,
      child: Stack(children: [
        ListView(
          controller: scroll,
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
          children: [
            // کارت پرسش
            Container(
              decoration: BoxDecoration(
                color: const Color(0xFFFFF5DB),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFAA7036), width: 2),
                boxShadow: const [BoxShadow(color: Color(0x50362B20), blurRadius: 8, offset: Offset(0, 3))],
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBC0),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFBE874A)),
                  ),
                  child: Text(
                    q.prompt,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 23, color: ink, fontWeight: FontWeight.w800, height: 1.5),
                  ),
                )
              ),
            ),
            const SizedBox(height: 10),
            KeyedSubtree(
              key: ValueKey('${q.answer}_${q.task}_${q.kind}_$_indexInSession'),
              child: switch ((q.task, q.kind)) {
                (Task.read, ClockKind.digital) => DigitalReadClock(q, won ? null : answer),
                (Task.set, ClockKind.digital) => DigitalSetClock(q, won ? null : answer),
                (Task.read, _) => ReadClockScreen(q, won ? null : answer),
                (Task.set, _) => SetClockScreen(q, won ? null : answer),
              },
            ),
            // دکمهٔ «تمرین جدید» در حالت غلط (در صورت بستن popup بدون انتخاب)
            if (wrong) ...[
              const SizedBox(height: 8),
              PlayButton('🎲 تمرین جدید', _onNewPractice, color: const Color(0xFFFFD166)),
            ],
          ],
        ),
        // بارش کاغذ رنگی هنگام پاسخ درست
        if (won && !MediaQuery.of(context).disableAnimations)
          Positioned.fill(child: IgnorePointer(child: ConfettiOverlay())),
      ]),
    );
  }
}


class _StarRule extends StatelessWidget {
  const _StarRule({required this.stars, required this.label});
  final String stars;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF0C2),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: const Color(0xFFB47E50)),
    ),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Text(stars, style: const TextStyle(fontSize: 22)),
      Text(label, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 13, fontWeight: FontWeight.bold, color: ink)),
    ]),
  );
}
