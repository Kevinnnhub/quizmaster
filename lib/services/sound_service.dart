import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

// Plays short UI sound effects. The asset paths used here are RELATIVE to
// the `assets/` directory declared in pubspec.yaml (AssetSource convention).
//
// To enable sounds:
//   1. Drop `correct.mp3` and `wrong.mp3` (or .wav/.ogg) into `assets/sounds/`
//      at the project root.
//   2. Uncomment the `assets:` section in pubspec.yaml.
//   3. `flutter pub get` and rebuild.
//
// If the file is missing or the platform has no audio backend, playCorrect()
// silently no-ops — the app keeps working without sound.
class SoundService {
  SoundService._();
  static final SoundService instance = SoundService._();

  final AudioPlayer _player = AudioPlayer()..setReleaseMode(ReleaseMode.stop);
  bool enabled = true;

  Future<void> playCorrect() => _safePlay('sounds/correct.mp3');
  Future<void> playWrong() => _safePlay('sounds/wrong.mp3');

  Future<void> _safePlay(String assetPath) async {
    if (!enabled) return;
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath), volume: 0.7);
    } catch (e) {
      // Most common cause: asset not bundled yet (see header doc).
      if (kDebugMode) debugPrint('SoundService: skipping $assetPath ($e)');
    }
  }

  Future<void> dispose() => _player.dispose();
}
