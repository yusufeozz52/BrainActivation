import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:oyun/core/constants.dart'; // ADIM 1'DEKİ DOSYAYI ÇAĞIRIYORUZ
import 'package:oyun/features/menu/presentation/main_menu_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Hive.initFlutter();
  
  // KRİTİK NOKTA: Kutuyu sabit isimle açıyoruz.
  // Artık yazım hatası yapma şansımız yok.
  await Hive.openBox(AppConstants.boxName);
  
  // Kontrol Amaçlı Log
  final box = Hive.box(AppConstants.boxName);
  print("HIVE AÇILDI -> Kayıtlı Seviye: ${box.get('currentLevel')}");

  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mind Flash',
      debugShowCheckedModeBanner: false, 
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const MainMenuScreen(),
    );
  }
}