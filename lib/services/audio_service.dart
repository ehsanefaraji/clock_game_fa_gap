import 'dart:math';
import 'package:audioplayers/audioplayers.dart';

class AudioService {
  final _music = AudioPlayer();
  final _effects = AudioPlayer();
  final _tick = AudioPlayer();
  bool _playing = false;
  final _rng = Random();
  int _lastTickMinute = -1;

  Future<void> music(bool on) async {
    if (_playing == on) return;
    _playing = on;
    try {
      if (on) {
        await _music.setReleaseMode(ReleaseMode.loop);
        await _music.play(AssetSource('audio/music.mp3'), volume: .16);
      } else {
        await _music.stop();
      }
    } catch (_) {
      _playing = false;
    }
  }

  Future<void> play(String name) async {
    try {
      await _effects.stop();
      await _effects.play(AssetSource('audio/$name.mp3'), volume: .48);
    } catch (_) {}
  }

  /// صدای انتخاب هنگام کلیک روی بخش‌ها و مراحل
  Future<void> select() async => play('select');

  /// صدای پاسخ درست: یکی از افرین/افرین۲ به‌صورت رندوم
  Future<void> correct() async => play(_rng.nextBool() ? 'afarin' : 'afarin2');

  /// صدای پاسخ غلط
  Future<void> wrong() async => play('wrong');

  /// صدای تیک‌تیک آرام هنگام تغییر عقربه (فقط وقتی دقیقه تغییر کند)
  Future<void> tick(int minuteValue) async {
    if (minuteValue == _lastTickMinute) return;
    _lastTickMinute = minuteValue;
    try {
      await _tick.stop();
      await _tick.play(AssetSource('audio/boop.mp3'), volume: .25);
    } catch (_) {}
  }
}
