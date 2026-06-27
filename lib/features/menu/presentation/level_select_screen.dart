import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oyun/core/services/storage_service.dart';
import 'package:oyun/features/game/logic/game_provider.dart';

class LevelSelectScreen extends ConsumerWidget {
  const LevelSelectScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storageService = ref.watch(storageServiceProvider);
    final maxReached = storageService.getMaxReachedLevel();
    final currentLevel = storageService.getCurrentLevel();

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text("Seviye Seçimi"),
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(20),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 4, 
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
        ),
        itemCount: 200, 
        itemBuilder: (context, index) {
          final int level = index + 1;
          final bool isLocked = level > maxReached;
          final bool isCurrent = level == currentLevel;

          return GestureDetector(
            onTap: () async {
              if (!isLocked) {
                // 1. Önce veritabanına kaydet
                await storageService.setLevelManually(level);
                
                // 2. GameController'a "Her şeyi durdur ve yeni seviyeyi yükle" de
                // Bu 'stopGameNow' sayesinde eski loop anında kırılır.
                ref.read(gameProvider.notifier).loadSavedGame();

                // 3. Menüyü kapat
                if (context.mounted) {
                   Navigator.pop(context); 
                }
              }
            },
            child: Container(
              decoration: BoxDecoration(
                color: isLocked 
                    ? Colors.grey.shade900 
                    : (isCurrent ? Colors.amber : Colors.deepPurple),
                borderRadius: BorderRadius.circular(15),
                border: isCurrent 
                    ? Border.all(color: Colors.white, width: 2) 
                    : null,
                boxShadow: isLocked ? [] : [
                  BoxShadow(
                    color: Colors.deepPurple.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  )
                ],
              ),
              alignment: Alignment.center,
              child: isLocked
                  ? const Icon(Icons.lock, color: Colors.grey)
                  : Text(
                      "$level",
                      style: TextStyle(
                        color: isCurrent ? Colors.black : Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}