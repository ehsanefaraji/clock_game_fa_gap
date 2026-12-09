import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:audioplayers/audioplayers.dart';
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
  final AudioPlayer _questionAudio = AudioPlayer();

  static const int _sessionSize = 10;
  int _indexInSession = 0;
  int _correctInSession = 0;
  int _totalCorrect = 0;
  int _streak = 0; // زنجیرهٔ پاسخ‌های درست پشت سر هم
  int _bestStreakThisRun = 0;
  bool _newPersonalRecord = false;

  Question q = Question(answer: 0, task: Task.read, kind: ClockKind.analogFive, options: const []);
  bool won = false;
  bool wrong = false;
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
    _questionAudio.setReleaseMode(ReleaseMode.stop);
    game = GameScope.read(context);
    _streak = game.p.currentStreak;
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

    _newPersonalRecord = false;
    if (right) {
      _totalCorrect++;
      _correctInSession++;
      // هر پاسخ صحیح دقیقاً یک ستاره به کیف پول اضافه می‌کند.
      game.p.starWallet++;
      _streak++;
      game.p.currentStreak = _streak;
      if (_streak > _bestStreakThisRun) _bestStreakThisRun = _streak;
      _newPersonalRecord = _streak > game.p.bestStreak;
      if (_newPersonalRecord) {
        game.p.bestStreak = _streak;
      }
      // رکورد و زنجیرهٔ فعلی پس از به‌روزرسانی، یک‌جا ذخیره می‌شوند.
      game.save();
      if (game.p.effects) {
        unawaited(_newPersonalRecord
            ? game.audio.play('tada')
            : game.audio.correct());
      }
      _showCorrectPopup();
    } else {
      _streak = 0;
      game.p.currentStreak = 0;
      game.save();
      if (game.p.effects) unawaited(game.audio.wrong());
      _showWrongPopup();
    }
  }

  /// پیام تشویقی متنوع با توجه به زنجیرهٔ درست
  String _praiseMessage() {
    if (_newPersonalRecord) {
      return '🏆 آفرین قهرمان $userName! رکورد قبلیت رو شکستی! $_streak پاسخ درست پشت سر هم!';
    }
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

  /// ادامهٔ پیوستهٔ تمرین؛ پس از هر ۱۰ سؤال بدون نمایش پیام نشست، دور تازه آغاز می‌شود.
  void _onContinue() {
    if (_indexInSession + 1 >= _sessionSize) {
      final earnedStars = _correctInSession.clamp(0, 3);
      final progressKey = '${widget.world}:${widget.level}';
      if (earnedStars > (game.p.stars[progressKey] ?? 0)) {
        game.p.stars[progressKey] = earnedStars;
        game.save();
      }
      setState(() {
        _indexInSession = 0;
        _correctInSession = 0;
        won = false;
        wrong = false;
      });
      if (game.p.effects) unawaited(game.audio.play('tada'));
    } else {
      setState(() {
        _indexInSession++;
        won = false;
        wrong = false;
      });
    }
    if (scroll.hasClients) scroll.jumpTo(0);
    _newQuestion(previous: q.answer);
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

  Future<void> _playQuestionTime() async {
    // فایل‌ها بر اساس ساعت ۱۲ ساعته نام‌گذاری شده‌اند: 01..12 و دقیقهٔ 00..59.
    final totalMinutes = q.answer % (12 * 60);
    final rawHour = totalMinutes ~/ 60;
    final hour12 = rawHour == 0 ? 12 : rawHour;
    final minute = totalMinutes % 60;
    final fileName = '${hour12.toString().padLeft(2, '0')}${minute.toString().padLeft(2, '0')}.mp3';
    try {
      await _questionAudio.stop();
      await _questionAudio.play(AssetSource('audio/clock/$fileName'));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('فایل صوتی این ساعت در دسترس نیست.')),
      );
    }
  }

  int themeColor() => game.p.themeColor;

  @override
  void dispose() {
    _questionAudio.stop();
    _questionAudio.dispose();
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (game.locked) {
      return Sky(title: title, child: const Pad(children: [Text('زمان بازی امروز تمام شد. فردا دوباره می‌بینمت!')]));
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Text(
                          q.prompt,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 23, color: ink, fontWeight: FontWeight.w800, height: 1.5),
                        ),
                      ),
                      if (q.task == Task.set)
                        IconButton(
                          tooltip: 'شنیدن ساعت سؤال',
                          onPressed: _playQuestionTime,
                          icon: const Icon(Icons.volume_up_rounded, size: 30, color: Color(0xFF7542A5)),
                          style: IconButton.styleFrom(
                            backgroundColor: const Color(0xFFEAD9FF),
                            minimumSize: const Size(48, 48),
                          ),
                        ),
                    ],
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

