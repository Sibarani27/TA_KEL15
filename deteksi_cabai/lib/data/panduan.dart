import 'dart:convert';
import 'package:flutter/services.dart';
import '../bahasa.dart';

// Satu butir keterangan (satu poin) dengan dua bahasa.
class ItemPanduan {
  final String id;
  final String en;
  final bool perluVerifikasi;
  const ItemPanduan({
    required this.id,
    required this.en,
    this.perluVerifikasi = false,
  });

  // Teks sesuai bahasa yang sedang dipilih (dibaca saat ditampilkan)
  String get teks => t(id, en);

  factory ItemPanduan.dariJson(Map<String, dynamic> m) => ItemPanduan(
        id: m['id'] as String,
        en: (m['en'] as String?) ?? (m['id'] as String),
        perluVerifikasi: m['verifikasi'] == true,
      );
}

// Panduan lengkap satu penyakit.
class Panduan {
  final String kunci;
  final ItemPanduan ringkas;
  final Map<String, List<ItemPanduan>> bagian;
  const Panduan({
    required this.kunci,
    required this.ringkas,
    required this.bagian,
  });

  List<ItemPanduan> bagianUntuk(String nama) => bagian[nama] ?? const [];

  // Dipakai kolom cari: cocok bila kata ada di ringkasan atau butir mana pun
  bool cocok(String q) {
    final kata = q.trim().toLowerCase();
    if (kata.isEmpty) return true;
    if (ringkas.id.toLowerCase().contains(kata) ||
        ringkas.en.toLowerCase().contains(kata)) {
      return true;
    }
    for (final daftar in bagian.values) {
      for (final i in daftar) {
        if (i.id.toLowerCase().contains(kata) ||
            i.en.toLowerCase().contains(kata)) {
          return true;
        }
      }
    }
    return false;
  }
}

class DaftarPanduan {
  final String sumber;
  final List<ItemPanduan> umum; // kebiasaan rutin di lahan, untuk semua penyakit
  final Map<String, Panduan> penyakit;
  const DaftarPanduan({
    required this.sumber,
    required this.umum,
    required this.penyakit,
  });
}

List<ItemPanduan> _daftarItem(Object? mentah) => [
      for (final e in (mentah as List? ?? const []))
        ItemPanduan.dariJson(e as Map<String, dynamic>),
    ];

Future<DaftarPanduan>? _simpanan;

// Dibaca dari assets/data/panduan.json, hanya sekali.
Future<DaftarPanduan> muatPanduan() => _simpanan ??= _baca();

Future<DaftarPanduan> _baca() async {
  final teks = await rootBundle.loadString('assets/data/panduan.json');
  final json = jsonDecode(teks) as Map<String, dynamic>;

  final peta = <String, Panduan>{};
  (json['penyakit'] as Map<String, dynamic>).forEach((kunci, nilai) {
    final m = nilai as Map<String, dynamic>;
    peta[kunci] = Panduan(
      kunci: kunci,
      ringkas: ItemPanduan.dariJson(m['ringkas'] as Map<String, dynamic>),
      bagian: {
        for (final b in const [
          'obat',
          'aturan',
          'sanitasi',
          'pencegahan',
          'penanganan',
        ])
          b: _daftarItem(m[b]),
      },
    );
  });

  return DaftarPanduan(
    sumber: (json['sumber'] as String?) ?? '',
    umum: _daftarItem(json['umum']),
    penyakit: peta,
  );
}