import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Pilihan bahasa aplikasi: 'id' (Indonesia) atau 'en' (English).
class KontrolBahasa extends ValueNotifier<String> {
  KontrolBahasa() : super('id');

  static const _kunci = 'bahasa';

  bool get inggris => value == 'en';

  Future<void> muat() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      value = prefs.getString(_kunci) == 'en' ? 'en' : 'id';
    } catch (_) {
      value = 'id';
    }
  }

  Future<void> atur(String kode) async {
    value = kode == 'en' ? 'en' : 'id';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_kunci, value);
    } catch (_) {}
  }
}

final kontrolBahasa = KontrolBahasa();

// Pakai: t('Teks Indonesia', 'English text')
// Mengembalikan teks sesuai bahasa yang sedang dipilih.
String t(String id, String en) => kontrolBahasa.inggris ? en : id;