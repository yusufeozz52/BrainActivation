import 'package:oyun/features/game/domain/models/game_item.dart';

class GameState {
  final int currentLevel;
  final int currentScore;
  final GameItem? currentItem;
  final int targetSum;
  final bool isGameActive;
  final bool isInputActive;
  final String? feedback;
  final String gameSessionId;
  final bool isPaused;
  
  // YENİ: Geri sayım değeri (0 = Geri sayım yok, oyun başladı demek)
  final int countdownValue; 

  const GameState({
    this.currentLevel = 1,
    this.currentScore = 0,
    this.currentItem,
    this.targetSum = 0,
    this.isGameActive = false,
    this.isInputActive = false,
    this.feedback,
    this.gameSessionId = '',
    this.isPaused = false,
    this.countdownValue = 0, // Varsayılan 0
  });

  factory GameState.initial() {
    return const GameState();
  }

  GameState copyWith({
    int? currentLevel,
    int? currentScore,
    GameItem? currentItem,
    int? targetSum,
    bool? isGameActive,
    bool? isInputActive,
    String? feedback,
    String? gameSessionId,
    bool? isPaused,
    int? countdownValue, // YENİ
  }) {
    return GameState(
      currentLevel: currentLevel ?? this.currentLevel,
      currentScore: currentScore ?? this.currentScore,
      currentItem: currentItem,
      targetSum: targetSum ?? this.targetSum,
      isGameActive: isGameActive ?? this.isGameActive,
      isInputActive: isInputActive ?? this.isInputActive,
      feedback: feedback ?? this.feedback,
      gameSessionId: gameSessionId ?? this.gameSessionId,
      isPaused: isPaused ?? this.isPaused,
      countdownValue: countdownValue ?? this.countdownValue, // YENİ
    );
  }
}