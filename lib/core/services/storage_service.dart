import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:oyun/core/constants.dart'; // Sabitler dosyanı import etmeyi unutma

final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});

class StorageService {
  // Veritabanı anahtarları
  static const String _keyHighScore = 'highScore';
  static const String _keyCurrentLevel = 'currentLevel';
  static const String _keyMaxReachedLevel = 'maxReachedLevel';
  static const String _keyCurrentScore = 'currentScore';
  static const String _keyIsSoundOn = 'isSoundOn';

  // Kutu zaten main.dart'ta açıldığı için burada direkt çağırıyoruz.
  final Box _box = Hive.box(AppConstants.boxName); 

  StorageService();

  // --- OKUMA İŞLEMLERİ ---
  int getHighScore() => _box.get(_keyHighScore, defaultValue: 0);
  int getCurrentLevel() => _box.get(_keyCurrentLevel, defaultValue: 1);
  int getMaxReachedLevel() => _box.get(_keyMaxReachedLevel, defaultValue: 1);
  int getCurrentScore() => _box.get(_keyCurrentScore, defaultValue: 0);
  bool getIsSoundOn() => _box.get(_keyIsSoundOn, defaultValue: true);

  // --- YAZMA İŞLEMLERİ ---

  Future<void> saveHighScore(int score) async {
    if (score > getHighScore()) {
      await _box.put(_keyHighScore, score);
    }
  }

  /// Dedektif Modu Açık Kayıt Fonksiyonu
  Future<void> saveProgress(int playedLevel, int score) async {
    print("\n----- 💾 KAYIT İŞLEMİ BAŞLADI -----");
    print("Kaydedilecek Seviye: $playedLevel");
    print("Önceki Max Seviye: ${getMaxReachedLevel()}");

    try {
      // 1. Verileri Yaz
      await _box.put(_keyCurrentLevel, playedLevel);
      await _box.put(_keyCurrentScore, score);
      
      // 2. Rekor Kontrolü
      if (playedLevel > getMaxReachedLevel()) {
        print("🔓 YENİ REKOR! Max Seviye güncelleniyor...");
        await _box.put(_keyMaxReachedLevel, playedLevel);
      } else {
        print("🔒 Rekor kırılmadı (Oynanan: $playedLevel <= Max: ${getMaxReachedLevel()})");
      }

      // 3. DOĞRULAMA VE FLUSH (Kritik Nokta)
      // Veriyi diske zorla yazdır (Flush), bazen işletim sistemi geciktirebilir.
      await _box.flush(); 

      // 4. Sağlama Yap (Hemen geri oku)
      final savedLvl = _box.get(_keyCurrentLevel);
      final savedMax = _box.get(_keyMaxReachedLevel);
      
      print("✅ VERİTABANI KONTROL (Diskten Okunan): Current=$savedLvl, Max=$savedMax");

    } catch (e) {
      print("❌ KAYIT HATASI: $e");
    }
    
    print("----- 💾 KAYIT İŞLEMİ BİTTİ -----\n");
  }

  Future<void> setLevelManually(int level) async {
     print("Manuel seviye seçimi yapıldı: $level");
     await _box.put(_keyCurrentLevel, level);
     await _box.put(_keyCurrentScore, 0);
     await _box.flush(); // Buraya da flush ekledik
  }
  
  Future<void> setSoundState(bool isOn) async {
    await _box.put(_keyIsSoundOn, isOn);
    await _box.flush();
  }

  Future<void> resetProgress() async {
    print("⚠️ TÜM VERİLER SIFIRLANIYOR!");
    await _box.put(_keyCurrentLevel, 1);
    await _box.put(_keyMaxReachedLevel, 1);
    await _box.put(_keyCurrentScore, 0);
    await _box.flush();
  }
}