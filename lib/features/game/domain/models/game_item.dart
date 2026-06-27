import 'package:flutter/material.dart';

/// Oyun içinde yapılacak işlem türleri
enum OperationType {
  addition,       // Toplama (+)
  subtraction,    // Çıkarma (-)
  multiplication, // Çarpma (x)
  division,       // Bölme (/)
  none,           // İşlemsiz (Sadece göster, hesaplama)
}

/// Sayının ekrandaki rengi (Kural setleri için)
enum ItemColor {
  white,  // Standart
  red,    // Genelde çıkarma veya negatif
  green,  // Bonus veya özel toplama
  blue,   // Görmezden gelinecek sayı vs.
}

/// Ekranda beliren her bir öğeyi temsil eden sınıf
class GameItem {
  final int value;                // Sayısal değer (Örn: 5)
  final OperationType operation;  // Yapılacak işlem (Örn: Çarpma)
  final ItemColor color;          // Görsel renk
  final String text;              // Ekranda görünecek metin (Örn: "x5")

  const GameItem({
    required this.value,
    required this.operation,
    required this.color,
    required this.text,
  });

  /// Boş item (Sayılar arası bekleme süresi için)
  factory GameItem.empty() {
    return const GameItem(
      value: 0,
      operation: OperationType.none,
      color: ItemColor.white,
      text: "",
    );
  }
}