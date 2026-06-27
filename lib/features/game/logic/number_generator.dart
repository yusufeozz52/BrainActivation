import 'dart:math';
import 'package:flutter/material.dart'; // Color için gerekli değil ama logic yapısı için dursun
import 'package:oyun/features/game/domain/models/game_item.dart';

class NumberGenerator {
  final Random _random = Random();

  /// Seviyeye göre gelişmiş oyun öğesi üretir.
  GameItem generateNextItem(int currentLevel) {
    int value = 0;
    OperationType op = OperationType.addition;
    ItemColor color = ItemColor.white;
    String text = "";

    // --- BÖLÜM 1: TEMEL MATEMATİK (Level 1 - 80) ---
    if (currentLevel <= 80) {
      int min = 1;
      int max = 9;
      bool allowNegative = false;

      if (currentLevel <= 5) {
        min = 1; max = 9;
      } else if (currentLevel <= 20) {
        min = 1; max = 19;
      } else if (currentLevel <= 50) {
        min = 10; max = 50;
      } else {
        // Level 51-80: Negatifler (Çıkarma)
        min = 10; max = 99;
        allowNegative = true;
      }

      value = min + _random.nextInt(max - min + 1);

      // Negatif kontrolü (Level 50 sonrası)
      if (allowNegative && _random.nextInt(3) == 0) {
        value = value * -1; // Sayıyı eksi yap
        op = OperationType.addition; // Matematiksel olarak (-5) eklemek, 5 çıkarmaktır.
        color = ItemColor.red;
      } else {
        color = ItemColor.white;
      }
      
      text = value.toString();
    }

    // --- BÖLÜM 2: RENKLER / SEÇİCİ DİKKAT (Level 81 - 99) ---
    else if (currentLevel <= 99) {
      // Kural: "Sadece YEŞİL olanları topla" (Diğerleri çöp)
      // Veya ileride kural değişebilir. Şimdilik temel mantığı kuralım.
      
      int min = 10; int max = 99;
      value = min + _random.nextInt(max - min + 1);
      
      // %60 ihtimalle Yeşil (İşleme girer), %40 ihtimalle Mavi (Görmezden gel)
      bool isTarget = _random.nextBool(); 
      
      if (isTarget) {
        op = OperationType.addition;
        color = ItemColor.green;
      } else {
        op = OperationType.none; // İşleme alınmayacak!
        color = ItemColor.blue;
      }
      text = value.toString();
    }

    // --- BÖLÜM 3: ÇARPMA (Level 100 - 120) ---
    else if (currentLevel <= 120) {
      // Arada sırada "x2", "x3" gibi çarpanlar gelecek.
      bool isMultiplier = _random.nextInt(4) == 0; // %25 ihtimal

      if (isMultiplier) {
        value = 2 + _random.nextInt(2); // 2 veya 3 ile çarp
        op = OperationType.multiplication;
        color = ItemColor.red; // Çarpanlar dikkat çekici olsun
        text = "x$value";
      } else {
        // Normal toplama
        value = 10 + _random.nextInt(40);
        op = OperationType.addition;
        color = ItemColor.white;
        text = value.toString();
      }
    }

    // --- BÖLÜM 4: BÖLME (Level 121 - 140) ---
    else if (currentLevel <= 140) {
      // Bölme işlemi risklidir, tam sayı çıkmayabilir.
      // O yüzden sadece "Bölü 2" gibi basit şeyler kullanacağız.
      bool isDivider = _random.nextInt(5) == 0; // %20 ihtimal

      if (isDivider) {
        value = 2; 
        op = OperationType.division;
        color = ItemColor.blue;
        text = "/$value";
      } else {
        // Normal sayı (Bölünebilecek çift sayılar seçmeye çalışabiliriz ama şimdilik rastgele)
        value = 10 + _random.nextInt(90);
        op = OperationType.addition;
        color = ItemColor.white;
        text = value.toString();
      }
    }

    // --- BÖLÜM 5: TİTAN MODU (Level 141+) ---
    else {
      // 3 Basamaklı Sayılar
      int difficultyStep = (currentLevel - 141) ~/ 10;
      int min = 100 + (difficultyStep * 10);
      int max = 200 + (difficultyStep * 50);
      
      value = min + _random.nextInt(max - min + 1);
      op = OperationType.addition;
      color = ItemColor.white;
      
      // Arada negatif titanlar
      if (_random.nextInt(4) == 0) {
        value = value * -1;
        color = ItemColor.red;
      }
      
      text = value.toString();
    }

    return GameItem(
      value: value,
      operation: op,
      color: color,
      text: text,
    );
  }
}