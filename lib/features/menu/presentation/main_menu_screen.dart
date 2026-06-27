import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oyun/core/services/storage_service.dart';
import 'package:oyun/features/game/logic/game_provider.dart';
import 'package:oyun/features/menu/presentation/game_screen.dart';
import 'package:oyun/features/menu/presentation/level_select_screen.dart';

class MainMenuScreen extends ConsumerWidget {
  const MainMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kayıtlı veriyi okuyalım (Butonun üzerindeki yazı için)
    final storage = ref.watch(storageServiceProvider);
    final currentLevel = storage.getCurrentLevel();

    return Scaffold(
      body: Container(
        // Arka Plan: Şık bir Mor-Siyah geçişi
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.deepPurple, Colors.black],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 1. OYUN LOGOSU / BAŞLIĞI
                const Icon(Icons.flash_on_rounded, size: 80, color: Colors.amber),
                const SizedBox(height: 20),
                const Text(
                  "MIND FLASH",
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 3,
                    shadows: [Shadow(color: Colors.black, blurRadius: 10)],
                  ),
                ),
                const Text(
                  "Mental Aritmetik",
                  style: TextStyle(color: Colors.white70, fontSize: 18),
                ),
                
                const SizedBox(height: 60),

                // 2. OYNA / DEVAM ET BUTONU
                _buildMenuButton(
                  context: context,
                  label: currentLevel > 1 
                      ? "SEVİYE $currentLevel DEVAM ET" 
                      : "OYUNA BAŞLA",
                  icon: Icons.play_arrow_rounded,
                  color: Colors.amber,
                  textColor: Colors.black,
                  onTap: () {
                    // GameController'a veriyi yüklemesini söyle
                    ref.read(gameProvider.notifier).loadSavedGame();
                    
                    // Oyun ekranına git
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const GameScreen()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // 3. SEVİYELER BUTONU
                _buildMenuButton(
                  context: context,
                  label: "SEVİYELER",
                  icon: Icons.grid_view_rounded,
                  color: Colors.white24,
                  textColor: Colors.white,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const LevelSelectScreen()),
                    );
                  },
                ),

                const SizedBox(height: 20),

                // 4. NASIL OYNANIR?
                _buildMenuButton(
                  context: context,
                  label: "NASIL OYNANIR?",
                  icon: Icons.help_outline_rounded,
                  color: Colors.white10,
                  textColor: Colors.white70,
                  onTap: () {
                    _showHowToPlayDialog(context);
                  },
                ),
                
                const SizedBox(height: 40),
                
                // Alt Versiyon Bilgisi
                const Text(
                  "v1.0.0 Alpha", 
                  style: TextStyle(color: Colors.white24),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // Menü Buton Tasarımı (Tekrar tekrar kod yazmamak için)
  Widget _buildMenuButton({
    required BuildContext context,
    required String label,
    required IconData icon,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 280,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: onTap,
        icon: Icon(icon, color: textColor),
        label: Text(
          label,
          style: TextStyle(
              color: textColor, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          elevation: 5,
        ),
      ),
    );
  }

  // Nasıl Oynanır Penceresi
  void _showHowToPlayDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.grey[900],
        title: const Text("Nasıl Oynanır?", style: TextStyle(color: Colors.white)),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _InfoRow(icon: Icons.add, text: "Sayıları aklında topla."),
            _InfoRow(icon: Icons.remove, text: "Kırmızı sayıları çıkar."),
            _InfoRow(icon: Icons.timer, text: "Seviye arttıkça hızlan!"),
            SizedBox(height: 10),
            Text(
              "Sayılar bittiğinde toplam sonucu tuşla ve sonraki seviyeye geç!",
              style: TextStyle(color: Colors.white70),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("ANLADIM", style: TextStyle(color: Colors.amber)),
          )
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _InfoRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        children: [
          Icon(icon, color: Colors.amber, size: 20),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: const TextStyle(color: Colors.white))),
        ],
      ),
    );
  }
}