import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models/player_progress.dart';
import 'screens/home_screen.dart';
import 'services/audio_service.dart';
import 'services/progress_service.dart';
import 'services/tts_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = ProgressService(await SharedPreferences.getInstance());
  // چک کردن اولین ورود: اگر نام ذخیره نشده (یا پیش‌فرض است)، درخواست نام بکن
  final p = store.load();
  final isFirstRun = p.name == 'دوست کوچولو' && p.total == 0 && store.seconds == 0;
  runApp(ClockApp(store, askName: isFirstRun));
}

class GameData extends ChangeNotifier {
  GameData(this.store) : p = store.load();
  final ProgressService store;
  final PlayerProgress p;
  final audio = AudioService();
  final tts = TtsService();
  bool get locked => p.limit > 0 && store.seconds >= p.limit * 60;
  void save() {
    unawaited(store.save(p));
    notifyListeners();
  }
  void refresh() => notifyListeners();
  Future<void> say(String line) async {
    if (p.voice) {
      await tts.say(line);
    }
  }
}

class GameScope extends InheritedNotifier<GameData> {
  const GameScope(GameData data, {super.key, required super.child}) : super(notifier: data);
  static GameData of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<GameScope>()!.notifier!;
  static GameData read(BuildContext context) =>
      (context.getElementForInheritedWidgetOfExactType<GameScope>()!.widget as GameScope).notifier!;
}

class ClockApp extends StatefulWidget {
  const ClockApp(this.store, {super.key, this.askName = false});
  final ProgressService store;
  final bool askName;
  @override
  State<ClockApp> createState() => _ClockAppState();
}

class _ClockAppState extends State<ClockApp> with WidgetsBindingObserver {
  late final GameData data = GameData(widget.store);
  late final Timer timer;
  bool active = true;
  String day = ProgressService.day();
  bool _nameAsked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    data.addListener(_onDataChanged);
    timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!active) return;
      final now = ProgressService.day();
      if (now != day) {
        day = now;
        data.refresh();
      }
      if (!data.locked) {
        unawaited(data.store.tick());
        if (data.locked) {
          unawaited(data.tts.stop());
          unawaited(data.audio.music(false));
        }
        data.refresh();
      }
    });
  }

  void _onDataChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    active = state == AppLifecycleState.resumed;
    unawaited(data.audio.music(active && data.p.music && !data.locked));
    if (!active) unawaited(data.tts.stop());
  }

  @override
  void dispose() {
    timer.cancel();
    data.removeListener(_onDataChanged);
    WidgetsBinding.instance.removeObserver(this);
    data.dispose();
    super.dispose();
  }

  Future<void> _askName(BuildContext context) async {
    if (_nameAsked) return;
    _nameAsked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final name = await _showNameDialog(context);
      if (name != null && name.trim().isNotEmpty) {
        data.p.name = name.trim();
        data.save();
      }
    });
  }

  Future<String?> _showNameDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Text('سلام!', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Lalezar', fontSize: 28)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('به بازی ساعت خوش آمدی. اسم تو چیست؟', textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              hintText: 'مثلاً: آرجین، نیما، روآ',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (v) => Navigator.pop(ctx, v),
          ),
        ]),
        actionsAlignment: MainAxisAlignment.spaceEvenly,
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, ''),
            child: const Text('رها کن', style: TextStyle(fontSize: 16)),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, controller.text),
            icon: const Icon(Icons.check_rounded),
            label: const Text('بزن بریم!', style: TextStyle(fontSize: 18)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.askName && !_nameAsked) {
      _askName(context);
    }
    return GameScope(
      data,
      child: MaterialApp(
        title: 'ساعت بازی',
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: theme(themeColorValue: data.p.themeColor),
        builder: (context, child) => Directionality(textDirection: TextDirection.rtl, child: child!),
        home: const HomeScreen(),
      ),
    );
  }
}
