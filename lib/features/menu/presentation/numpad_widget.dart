import 'package:flutter/material.dart';

class NumpadWidget extends StatefulWidget {
  final Function(int) onSubmit; // Cevap onaylandığında çalışacak fonksiyon

  const NumpadWidget({super.key, required this.onSubmit});

  @override
  State<NumpadWidget> createState() => _NumpadWidgetState();
}

class _NumpadWidgetState extends State<NumpadWidget> {
  String _typedValue = ""; // Kullanıcının yazdığı sayı (String olarak tutuyoruz)

  void _onKeyPressed(String value) {
    setState(() {
      if (_typedValue.length < 5) { // En fazla 5 basamak girilebilsin
        _typedValue += value;
      }
    });
  }

  void _onDelete() {
    setState(() {
      if (_typedValue.isNotEmpty) {
        _typedValue = _typedValue.substring(0, _typedValue.length - 1);
      }
    });
  }

  void _submit() {
    if (_typedValue.isNotEmpty) {
      final int answer = int.parse(_typedValue);
      widget.onSubmit(answer); // Cevabı ana ekrana/controller'a yolla
      _typedValue = ""; // Temizle
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // 1. Yazılan Sayının Gösterildiği Alan
        Container(
          height: 80,
          alignment: Alignment.center,
          margin: const EdgeInsets.symmetric(horizontal: 40, vertical: 20),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.white.withOpacity(0.5), width: 2)),
          ),
          child: Text(
            _typedValue.isEmpty ? "?" : _typedValue,
            style: const TextStyle(
              fontSize: 60,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 5,
            ),
          ),
        ),

        const SizedBox(height: 20),

        // 2. Tuş Takımı (Grid)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: GridView.count(
            crossAxisCount: 3, // 3 Sütunlu yapı
            shrinkWrap: true,
            mainAxisSpacing: 15,
            crossAxisSpacing: 15,
            childAspectRatio: 1.5, // Tuşların en/boy oranı
            children: [
              ...["1", "2", "3", "4", "5", "6", "7", "8", "9"].map((num) {
                return _buildNumButton(num);
              }),
              // Son satır: Silme, 0, Onay
              _buildActionButton(Icons.backspace_outlined, Colors.redAccent, _onDelete),
              _buildNumButton("0"),
              _buildActionButton(Icons.check, Colors.greenAccent, _submit),
            ],
          ),
        ),
      ],
    );
  }

  // Standart Rakam Butonu Tasarımı
  Widget _buildNumButton(String text) {
    return ElevatedButton(
      onPressed: () => _onKeyPressed(text),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey[800],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
      child: Text(
        text,
        style: const TextStyle(fontSize: 28, color: Colors.white),
      ),
    );
  }

  // Aksiyon Butonu (Sil / Onayla) Tasarımı
  Widget _buildActionButton(IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withOpacity(0.2),
        foregroundColor: color, // İkon rengi
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        side: BorderSide(color: color, width: 2),
      ),
      child: Icon(icon, size: 28),
    );
  }
}