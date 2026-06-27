import 'dart:async';
import 'dart:math';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oyun/core/services/audio_service.dart';
import 'package:oyun/core/services/storage_service.dart';
import 'package:oyun/features/game/domain/models/game_item.dart';
import 'package:oyun/features/game/logic/game_state.dart';
import 'package:oyun/features/game/logic/number_generator.dart';

final numberGeneratorProvider = Provider<NumberGenerator>((ref) {
  return NumberGenerator();
});

final gameProvider = StateNotifierProvider<GameController, GameState>((ref) {
  final generator = ref.watch(numberGeneratorProvider);
  final audioService = ref.watch(audioServiceProvider);
  final storageService = ref.watch(storageServiceProvider);
  return GameController(generator, audioService, storageService);
});

class GameController extends StateNotifier<GameState> {
  final NumberGenerator _generator;
  final AudioService _audioService;
  final StorageService _storageService;

  GameController(this._generator, this._audioService, this._storageService) 
      : super(GameState.initial()) {
    loadSavedGame();
  }

  void stopGameNow() {
    state = state.copyWith(
      isGameActive: false,
      isInputActive: false,
      currentItem: null,
      feedback: null,
      gameSessionId: DateTime.now().toIso8601String(),
      isPaused: false,
      countdownValue: 0, // Sıfırla
    );
  }
  
  void pauseGame() {
    if (state.isGameActive && !state.isInputActive) {
      state = state.copyWith(isPaused: true);
    }
  }

  void resumeGame() {
    state = state.copyWith(isPaused: false);
  }
  
  Future<void> toggleSound() async {
    final current = _storageService.getIsSoundOn();
    await _storageService.setSoundState(!current);
  }

  void loadSavedGame() {
    stopGameNow();
    final savedLevel = _storageService.getCurrentLevel();
    final savedScore = _storageService.getCurrentScore();
    state = state.copyWith(currentLevel: savedLevel, currentScore: savedScore);
  }

  int _calculateDuration(int level) {
    int duration = 1200 - ((level - 1) * 40);
    return max(300, duration); 
  }

  int _calculateNumberCount(int level) {
    return 3 + ((level - 1) ~/ 3);
  }

  Future<void> startLevel() async {
    // 1. Temizlik
    stopGameNow();
    final String mySessionId = state.gameSessionId; 

    // 2. GERİ SAYIM BAŞLATIYORUZ (3 saniye)
    // Oyun aktif ama henüz input veya item yok.
    state = state.copyWith(
      isGameActive: true,
      targetSum: 0,
      feedback: null,
      currentItem: null,
      isPaused: false,
      countdownValue: 3, // 3'ten başla
    );

    // 3.. 2.. 1.. Döngüsü
    for (int i = 3; i > 0; i--) {
      // Eğer kullanıcı geri sayım sırasında çıkarsa durdur
      if (!state.isGameActive || state.gameSessionId != mySessionId) return;
      
      state = state.copyWith(countdownValue: i);
      
      // Her sayıda küçük bir "tık" sesi çalabilirsin istersen.
      // Şimdilik sadece "Pop" sesini oyun başladığında çalalım.
      
      await Future.delayed(const Duration(seconds: 1));
    }

    // Geri sayım bitti mi? Tekrar kontrol et (Belki çıkmıştır)
    if (!state.isGameActive || state.gameSessionId != mySessionId) return;

    // GERİ SAYIM BİTTİ, OYUN MODUNA GEÇ (Değer 0)
    state = state.copyWith(countdownValue: 0);

    // "BAŞLA!" Sesi
    _audioService.playPop();

    int durationMs = _calculateDuration(state.currentLevel);
    int numbersToShow = _calculateNumberCount(state.currentLevel);

    // NORMAL OYUN DÖNGÜSÜ
    for (int i = 0; i < numbersToShow; i++) {
      if (!state.isGameActive || state.gameSessionId != mySessionId) return;

      while (state.isPaused) {
        if (!state.isGameActive || state.gameSessionId != mySessionId) return; 
        await Future.delayed(const Duration(milliseconds: 100));
      }

      showNextItem();
      
      await Future.delayed(Duration(milliseconds: durationMs));

      while (state.isPaused) {
        if (!state.isGameActive || state.gameSessionId != mySessionId) return;
        await Future.delayed(const Duration(milliseconds: 100));
      }

      if (!state.isGameActive || state.gameSessionId != mySessionId) return;

      clearScreen();
      
      await Future.delayed(Duration(milliseconds: durationMs ~/ 3)); 
    }

    if (state.isGameActive && state.gameSessionId == mySessionId) {
      state = state.copyWith(isInputActive: true);
    }
  }

  void showNextItem() {
    if (!state.isGameActive) return;

    final GameItem item = _generator.generateNextItem(state.currentLevel);
    
    int newTargetSum = state.targetSum;
    switch (item.operation) {
      case OperationType.addition: newTargetSum += item.value; break;
      case OperationType.subtraction: newTargetSum -= item.value; break;
      case OperationType.multiplication: newTargetSum *= item.value; break;
      case OperationType.division:
        if (item.value != 0) newTargetSum = newTargetSum ~/ item.value;
        break;
      case OperationType.none: break;
    }

    state = state.copyWith(
      currentItem: item,
      targetSum: newTargetSum,
    );
  }
  
  void clearScreen() {
    if (state.isGameActive) {
       state = state.copyWith(currentItem: null);
    }
  }

  void submitAnswer(int userAnswer) {
    state = state.copyWith(isInputActive: false);

    if (userAnswer == state.targetSum) {
      _audioService.playCorrect();
      
      final newScore = state.currentScore + (state.currentLevel * 10);
      final newLevel = state.currentLevel + 1;

      _storageService.saveProgress(newLevel, newScore);
      _storageService.saveHighScore(newScore);

      state = state.copyWith(
        currentScore: newScore,
        currentLevel: newLevel,
        feedback: "Doğru! Sonraki Seviye...",
        isGameActive: false,
      );
    } else {
      _audioService.playWrong();
      state = state.copyWith(
        feedback: "Yanlış! Cevap: ${state.targetSum}",
        isGameActive: false,
      );
    }
  }
}