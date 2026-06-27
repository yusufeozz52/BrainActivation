import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oyun/core/services/storage_service.dart'; // EKLENDİ

// Provider güncellendi: StorageService'i AudioService'e veriyoruz
final audioServiceProvider = Provider<AudioService>((ref) {
  final storage = ref.watch(storageServiceProvider);
  return AudioService(storage);
});

class AudioService {
  final StorageService _storage; // EKLENDİ

  static const String _popSound = 'sounds/pop.mp3';
  static const String _correctSound = 'sounds/correct.mp3';
  static const String _wrongSound = 'sounds/wrong.mp3';

  // Constructor güncellendi
  AudioService(this._storage); 

  Future<void> _playSound(String path) async {
    // KONTROL: Eğer ses kapalıysa çalma ve çık
    if (!_storage.getIsSoundOn()) return;

    try {
      final player = AudioPlayer();
      await player.play(AssetSource(path));
      player.onPlayerComplete.listen((event) {
        player.dispose();
      });
    } catch (e) {
      print("Ses hatası ($path): $e");
    }
  }

  Future<void> playPop() async {
    await _playSound(_popSound);
  }

  Future<void> playCorrect() async {
    await _playSound(_correctSound);
  }

  Future<void> playWrong() async {
    await _playSound(_wrongSound);
  }
}