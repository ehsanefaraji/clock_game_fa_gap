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

/// حالت بازی: تنها «practice» باقی می‌ماند (مراحل حذف شد)
/// daily / duo / parents از UI مخفی هستند ولی کدشان باقی است.
enum Mode { story, practice, daily, duo }

/// صفحهٔ بازی اصلی
/// task: خواندن یا تنظیم
/// kind: عقربه‌ای پنج‌تایی / عقربه‌ای دقیق / دیجیتالی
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
  late final AnimationController motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  final scroll = ScrollController();

  static const int _sessionSize = 10; // هر نشست ۱۰ سؤال
  int _indexInSession = 0; // شمارهٔ سؤال در نشست فعلی (۰..۹)
  int _correctInSession = 0; // تعداد پاسخ‌های درست در نشست فعلی
  int _sessionCount = 1; // شمارهٔ نشست
  int _totalCorrect = 0; // کل پاسخ‌های درست در این اجرای بازی

  Question q = Question(answer: 0, task: Task.read, kind: ClockKind.analogFive, options: const []);
  bool won = false;
  bool wrong = false;
  bool sessionDone = false;
  String hint = '';
  bool voiceMissing = false;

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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || game.locked) return;
      unawaited(game.say('${userName}، ${widget.kind == ClockKind.digital ? "ساعت دیجیتالی" : "ساعت عقربه‌ای"} رو با هم تمرین کنیم!'));
    });
  }

  /// ساخت یک سؤال جدید از بانک متناسب با نوع ساعت و نوع وظیفه
  void _newQuestion({required int previous}) {
    final bank = ClockBank.instance;
    q = bank.makeDifferent(widget.kind, widget.task, rng, previous);
    setState(() {
      won = false;
      wrong = false;
      hint = '';
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    unawaited(game.say(q.prompt));
  }

  /// پاسخ کاربر بررسی می‌شود
  void answer(int t) {
    if (won || game.locked) return;
    final right = t == q.answer;
    setState(() {
      wrong = !right;
      won = right;
      hint = right ? '' : _feedback(t);
    });
    unawaited(right ? HapticFeedback.lightImpact() : HapticFeedback.mediumImpact());

    if (right) {
      _totalCorrect++;
      _correctInSession++;
      // صدای آفرین رندوم
      if (game.p.effects) unawaited(game.audio.correct());
      final msg = _praiseMessage();
      unawaited(game.say(msg));
      // پایان نشست با دکمهٔ دستی کاربر انجام می‌شود (ادامه بازی / پایان نشست)
    } else {
      // صدای غلط
      if (game.p.effects) unawaited(game.audio.wrong());
      unawaited(game.say(_wrongMessage()));
    }

    if (!MediaQuery.of(context).disableAnimations) motion.forward(from: 0);
  }

  /// پیام تشویقی با نام کاربر
  String _praiseMessage() {
    final messages = <String>[
      'آفرین $userName! خیلی خوب بود!',
      'ایول $userName! درست زدی!',
      'آفرین آفرین $userName! حالا داری یاد می‌گیری!',
      'چه باهوشی $userName! درست بود!',
      'عالی بود $userName! بزن بریم بعدی!',
      'تبریک $userName! یک ستارهٔ دیگه گرفتی!',
    ];
    return messages[_totalCorrect % messages.length];
  }

  /// پیام غلط با نام کاربر
  String _wrongMessage() {
    final messages = <String>[
      'نزدیک بود $userName! دوباره فکر کن.',
      'اشکالی نداره $userName! یه بار دیگه امتحان کن.',
      'حتماً می‌تونی $userName! دوباره نگاه کن.',
      'غلط بود $userName ولی ناامید نشو!',
    ];
    return messages[_totalCorrect % messages.length];
  }

  /// پیام پایان نشست
  String _sessionEndMessage() {
    if (_correctInSession == _sessionSize) {
      return '$userName، توپ بود! همهٔ $_sessionSize تا رو درست زدی!';
    }
    return '$userName، ${_correctInSession} تا از $_sessionSize تا رو درست زدی. آفرین!';
  }

  /// بازخورد مناسب هنگام پاسخ غلط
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

  /// کاربر «دوباره امتحان کن» را زد → سؤال همان می‌ماند
  void _retry() {
    game.audio.select();
    setState(() {
      wrong = false;
      won = false;
      hint = '';
    });
  }

  /// کاربر «تمرین جدید» را زد → سؤال واقعاً عوض شود
  void _newPractice() {
    game.audio.select();
    setState(() {
      wrong = false;
      won = false;
      hint = '';
    });
    _newQuestion(previous: q.answer);
  }

  /// کاربر «ادامه بازی» را زد → سؤال بعدی در نشست
  void _nextQuestion() {
    game.audio.select();
    setState(() {
      _indexInSession++;
      won = false;
      wrong = false;
      hint = '';
    });
    if (scroll.hasClients) scroll.jumpTo(0);
    _newQuestion(previous: q.answer);
  }

  /// کاربر «نشست بعدی» را زد → شمارش نشست ریست
  void _nextSession() {
    game.audio.select();
    setState(() {
      _indexInSession = 0;
      _correctInSession = 0;
      _sessionCount++;
      sessionDone = false;
    });
    _newQuestion(previous: -1);
  }

  Future<void> repeatVoice(String text) async {
    if (!game.p.voice) {
      setState(() => voiceMissing = true);
      return;
    }
    final ok = await game.tts.say(text);
    if (mounted) setState(() => voiceMissing = !ok);
  }

  @override
  void dispose() {
    motion.dispose();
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
            Owl(size: 150, mood: OwlMood.celebrating, wearing: game.p.wearing),
            Card(
              color: paper,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(children: [
                  Text(_sessionEndMessage(), textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('نشست $fa($_sessionCount): ${fa(_correctInSession)} از ${fa(_sessionSize)} درست', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text('کل پاسخ‌های درست این بازی: ${fa(_totalCorrect)}', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 12),
                  PlayButton('🎮 نشست بعدی', _nextSession, color: const Color(0xFF55EFC4)),
                  PlayButton('🗺️ بازگشت به نقشه', () => Navigator.pop(context), color: const Color(0xFFFFC76C)),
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
      child: ListView(
        controller: scroll,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
        children: [
          // کارت پرسش
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF5DB),
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: const Color(0xFFAA7036), width: 2),
              boxShadow: const [BoxShadow(color: Color(0x50362B20), blurRadius: 8, offset: Offset(0, 3))],
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 9, 10, 9),
              child: Column(children: [
                LinearProgressIndicator(
                  value: (_indexInSession + (won ? 1 : 0)) / _sessionSize,
                  semanticsLabel: 'پیشرفت نشست',
                  minHeight: 6,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 6),
                Row(children: [
                  Owl(size: 50, wearing: game.p.wearing, mood: won ? OwlMood.happy : wrong ? OwlMood.encouraging : OwlMood.thinking),
                  const SizedBox(width: 6),
                  Expanded(child: Text('$userName، تیکو می‌پرسد', style: const TextStyle(fontFamily: 'Lalezar', fontSize: 23, color: Color(0xFF174A4F)))),
                  IconButton(tooltip: 'شنیدن پرسش', onPressed: () => repeatVoice(q.prompt), icon: const Icon(Icons.volume_up_rounded, color: Color(0xFF174A4F))),
                ]),
                Text(
                  'سؤال ${fa(_indexInSession + 1)} از ${fa(_sessionSize)} • نشست ${fa(_sessionCount)}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 15, color: ink, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 5),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBC0),
                    borderRadius: const BorderRadiusDirectional.only(topStart: Radius.circular(5), topEnd: Radius.circular(18), bottomStart: Radius.circular(18), bottomEnd: Radius.circular(18)),
                    border: Border.all(color: const Color(0xFFBE874A)),
                  ),
                  child: Text(q.prompt, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Vazirmatn', fontSize: 24, color: ink, fontWeight: FontWeight.bold, height: 1.4)),
                ),
                if (won || wrong)
                  AnimatedBuilder(
                    animation: motion,
                    builder: (context, child) => Transform.translate(
                      offset: Offset(wrong ? sin(motion.value * pi * 6) * 4 * (1 - motion.value) : 0, 0),
                      child: child,
                    ),
                    child: Semantics(
                      liveRegion: true,
                      child: Text(
                        won ? _praiseMessage() : hint,
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: won ? const Color(0xFF246839) : const Color(0xFF8A431F)),
                      ),
                    ),
                  ),
                if (voiceMissing) const Text('صدای فارسی دستگاه در دسترس نیست یا خاموش است.', style: TextStyle(fontSize: 14, color: ink)),
              ]),
            ),
          ),
          const SizedBox(height: 8),
          KeyedSubtree(
            key: ValueKey('${q.answer}_${q.task}_${q.kind}_$_indexInSession'),
            child: switch ((q.task, q.kind)) {
              (Task.read, ClockKind.digital) => DigitalReadClock(q, won ? null : answer),
              (Task.set, ClockKind.digital) => DigitalSetClock(q, won ? null : answer),
              (Task.read, _) => ReadClockScreen(q, won ? null : answer),
              (Task.set, _) => SetClockScreen(q, won ? null : answer),
            },
          ),
          // دکمه‌های پایین بر اساس وضعیت
          if (won) ...[
            const SizedBox(height: 8),
            if (_indexInSession + 1 < _sessionSize)
              PlayButton('🎮 ادامه بازی - سؤال بعدی', _nextQuestion, color: const Color(0xFF55EFC4))
            else
              PlayButton('🎉 پایان نشست', () {
                setState(() => sessionDone = true);
                if (scroll.hasClients) scroll.jumpTo(0);
                if (game.p.effects) unawaited(game.audio.play('tada'));
                unawaited(game.say(_sessionEndMessage()));
              }, color: const Color(0xFF55EFC4)),
            PlayButton('🗺️ بازگشت به نقشه', () => Navigator.pop(context), color: const Color(0xFFFFC76C)),
          ],
          if (wrong) ...[
            const SizedBox(height: 8),
            PlayButton('🔄 دوباره امتحان کن', _retry, color: const Color(0xFF06D6A0)),
            PlayButton('🎲 تمرین جدید', _newPractice, color: const Color(0xFFFFD166)),
            PlayButton('🗺️ بازگشت به نقشه', () => Navigator.pop(context), color: const Color(0xFFFFC76C)),
          ],
        ],
      ),
    );
  }
}
