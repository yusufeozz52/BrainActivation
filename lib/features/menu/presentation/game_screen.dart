import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oyun/core/services/storage_service.dart';
import 'package:oyun/core/widgets/shake_widget.dart';
import 'package:oyun/features/game/domain/models/game_item.dart';
import 'package:oyun/features/game/logic/game_provider.dart';
import 'package:oyun/features/menu/presentation/numpad_widget.dart';

class GameScreen extends ConsumerStatefulWidget {
  const GameScreen({super.key});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  final GlobalKey<ShakeWidgetState> _shakeKey = GlobalKey<ShakeWidgetState>();

  @override
  Widget build(BuildContext context) {
    final gameState = ref.watch(gameProvider);
    final gameController = ref.read(gameProvider.notifier);

    // DİNLEYİCİ
    ref.listen(gameProvider, (previous, next) {
      final prevFeedback = previous?.feedback ?? "";
      final nextFeedback = next.feedback ?? "";

      // Yanlış cevapta titret
      if (nextFeedback.contains("Yanlış") && !prevFeedback.contains("Yanlış")) {
        _shakeKey.currentState?.shake();
      }
    });

    Color backgroundColor = Colors.black;
    if (gameState.feedback != null) {
      if (gameState.feedback!.contains("Doğru")) {
        backgroundColor = Colors.green.shade900;
      } else if (gameState.feedback!.contains("Yanlış")) {
        backgroundColor = Colors.red.shade900;
      }
    }

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          tooltip: "Ana Menüye Dön",
          onPressed: () {
            ref.read(gameProvider.notifier).stopGameNow();
            Navigator.pop(context);
          },
        ),
        centerTitle: true,
        title: Text(
          "Seviye: ${gameState.currentLevel}",
          style: const TextStyle(color: Colors.white70, fontSize: 18),
        ),
        actions: [
          // Geri sayım sırasında veya oyun durmuşken Pause butonu gösterme
          if (gameState.isGameActive && !gameState.isInputActive && gameState.countdownValue == 0)
            IconButton(
              icon: const Icon(Icons.pause_circle_filled_rounded, 
                  color: Colors.amber, size: 32),
              onPressed: () {
                gameController.pauseGame();
                _showPauseMenu(context, ref);
              },
            ),
          if (!gameState.isGameActive)
            Center(
              child: Padding(
                padding: const EdgeInsets.only(right: 20.0),
                child: Text(
                  "Skor: ${gameState.currentScore}",
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
            )
        ],
      ),
      body: ShakeWidget(
        key: _shakeKey,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          color: backgroundColor,
          child: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: _buildGameContent(gameState, gameController),
                  ),
                ),
                if (gameState.feedback != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 40.0),
                    child: Text(
                      gameState.feedback!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        shadows: [Shadow(blurRadius: 10, color: Colors.black)],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ... PAUSE MENU AYNI ...
  void _showPauseMenu(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Consumer(
          builder: (context, ref, child) {
            final storage = ref.watch(storageServiceProvider);
            final isSoundOn = storage.getIsSoundOn();

            return AlertDialog(
              backgroundColor: Colors.grey[900],
              title: const Center(
                  child: Text("DURAKLATILDI", 
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: Icon(
                      isSoundOn ? Icons.volume_up_rounded : Icons.volume_off_rounded,
                      color: isSoundOn ? Colors.greenAccent : Colors.redAccent,
                    ),
                    title: Text(
                      isSoundOn ? "Ses Açık" : "Ses Kapalı",
                      style: const TextStyle(color: Colors.white),
                    ),
                    onTap: () async {
                      await ref.read(gameProvider.notifier).toggleSound();
                    },
                  ),
                  const Divider(color: Colors.white24),
                  ElevatedButton.icon(
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text("DEVAM ET"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 45),
                    ),
                    onPressed: () {
                      ref.read(gameProvider.notifier).resumeGame();
                      Navigator.pop(context);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextButton.icon(
                    icon: const Icon(Icons.exit_to_app_rounded, color: Colors.white70),
                    label: const Text("MENÜYE DÖN", style: TextStyle(color: Colors.white70)),
                    onPressed: () {
                      ref.read(gameProvider.notifier).stopGameNow();
                      Navigator.pop(context);
                      Navigator.pop(context);
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Color _mapItemColor(ItemColor color) {
    switch (color) {
      case ItemColor.red: return Colors.redAccent;
      case ItemColor.green: return Colors.greenAccent;
      case ItemColor.blue: return Colors.blueAccent;
      case ItemColor.white: default: return Colors.white;
    }
  }

  Widget _buildGameContent(gameState, gameController) {
    if (gameState.isInputActive) {
      return NumpadWidget(
        onSubmit: (int answer) {
          gameController.submitAnswer(answer);
        },
      );
    }

    if (gameState.isGameActive) {
      
      // YENİ: GERİ SAYIM GÖRÜNTÜSÜ
      // Eğer countdownValue > 0 ise devasa sayıyı göster
      if (gameState.countdownValue > 0) {
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (Widget child, Animation<double> animation) {
            return ScaleTransition(scale: animation, child: child);
          },
          child: Text(
            "${gameState.countdownValue}",
            key: ValueKey<int>(gameState.countdownValue), // Key değişince animasyon olur
            style: const TextStyle(
              fontSize: 150,
              fontWeight: FontWeight.bold,
              color: Colors.amber,
              shadows: [
                Shadow(color: Colors.orange, blurRadius: 30),
              ],
            ),
          ),
        );
      }

      // NORMAL OYUN AKIŞI
      final GameItem? item = gameState.currentItem;
      final bool isVisible = item != null;
      Color textColor = Colors.white;
      String textToShow = "";
      
      if (isVisible) {
        textColor = _mapItemColor(item.color);
        textToShow = item.text;
      }
      
      if (gameState.isPaused) {
        return const Icon(Icons.pause_circle_outline, size: 100, color: Colors.white24);
      }

      return AnimatedSwitcher(
        duration: const Duration(milliseconds: 150),
        reverseDuration: Duration.zero,
        transitionBuilder: (Widget child, Animation<double> animation) {
          return ScaleTransition(scale: animation, child: child);
        },
        child: isVisible
            ? Text(
                textToShow,
                key: ObjectKey(item), 
                style: TextStyle(
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                  shadows: [
                    Shadow(
                      blurRadius: 20.0,
                      color: textColor.withOpacity(0.6),
                      offset: const Offset(0, 0),
                    ),
                  ],
                ),
              )
            : const SizedBox(key: ValueKey("empty"), height: 120), 
      );
    }

    return ElevatedButton.icon(
      onPressed: () {
        gameController.startLevel();
      },
      icon: const Icon(Icons.play_arrow, size: 30),
      label: Text(
        gameState.feedback != null ? "SONRAKİ SEVİYE" : "OYUNU BAŞLAT",
      ),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
        textStyle: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }
}