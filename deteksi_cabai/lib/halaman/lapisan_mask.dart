import 'package:flutter/material.dart';
import '../data/model_cabai.dart';
import '../data/penyakit.dart';

// Menggambar mask dan label di atas foto. Ukuran kanvas = ukuran foto
// yang tampil, jadi mask (yang mencakup seluruh foto) langsung pas.
class PelukisMask extends CustomPainter {
  final List<Deteksi> deteksi;
  final Color warnaSehat;
  final Color warnaSakit;
  final Color warnaLabel;

  PelukisMask({
    required this.deteksi,
    required this.warnaSehat,
    required this.warnaSakit,
    required this.warnaLabel,
  });
    static const _warnaKelas = <String, Color>{
    'daun_sehat': Color(0xFF2FA866),
    'antraknosa': Color(0xFF3B82F6),
    'trips': Color(0xFFF59E0B),
    'layu_fusarium': Color(0xFF14B8A6),
    'virus_keriting': Color(0xFFEC4899),
    'virus_kuning': Color(0xFFEAB308),
  };

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Mask
    for (final d in deteksi) {
      final m = d.mask;
      if (m == null || m.isEmpty) continue;
            final warna = _warnaKelas[kunciKelas(d.nama)] ??
          ((d.info?.sehat ?? false) ? warnaSehat : warnaSakit);
      final baris = m.length;
      final kolom = m.first.length;
      final w = size.width / kolom;
      final h = size.height / baris;

      // Sel bernilai > 0 digabung per baris supaya jumlah kotak sedikit
      final jalur = Path();
      for (var r = 0; r < baris; r++) {
        final row = m[r];
        var c = 0;
        while (c < row.length) {
          if (row[c] > 0) {
            final mulai = c;
            while (c < row.length && row[c] > 0) {
              c++;
            }
            jalur.addRect(
              Rect.fromLTRB(mulai * w, r * h, c * w, (r + 1) * h + 0.5),
            );
          } else {
            c++;
          }
        }
      }
      canvas.drawPath(jalur, Paint()..color = warna.withValues(alpha: 0.5));
    }

    // 2. Label
    for (final d in deteksi) {
      final k = d.kotakNorm;
      if (k == null) continue;
      final teks =
          '${d.info?.nama ?? d.nama} ${(d.skor * 100).toStringAsFixed(0)}%';
      final tp = TextPainter(
        text: TextSpan(
          text: teks,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      const padH = 8.0;
      const padV = 4.0;
      final lebar = tp.width + padH * 2;
      final tinggi = tp.height + padV * 2;
      var x = k.left * size.width;
      var y = k.top * size.height - tinggi - 4;
      if (y < 2) y = k.top * size.height + 4;
      x = x.clamp(2.0, size.width - lebar - 2).toDouble();

      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, y, lebar, tinggi),
          Radius.circular(tinggi / 2),
        ),
        Paint()..color = warnaLabel,
      );
      tp.paint(canvas, Offset(x + padH, y + padV));
    }
  }

  @override
  bool shouldRepaint(covariant PelukisMask old) =>
      old.deteksi != deteksi ||
      old.warnaSehat != warnaSehat ||
      old.warnaSakit != warnaSakit ||
      old.warnaLabel != warnaLabel;
}

// Pemeriksa sementara: bandingkan area mask dengan kotak (semua 0..1).
// Kalau angkanya jauh berbeda, mask belum pas dan perlu disesuaikan.
String cekMask(Deteksi d) {
  final m = d.mask;
  if (m == null || m.isEmpty) return 'tanpa mask';
  var r1 = m.length, r2 = -1, c1 = m.first.length, c2 = -1;
  for (var r = 0; r < m.length; r++) {
    for (var c = 0; c < m[r].length; c++) {
      if (m[r][c] > 0) {
        if (r < r1) r1 = r;
        if (r > r2) r2 = r;
        if (c < c1) c1 = c;
        if (c > c2) c2 = c;
      }
    }
  }
  if (r2 < 0) return 'mask kosong';
  final t = m.length.toDouble();
  final l = m.first.length.toDouble();
  String f(num v) => v.toStringAsFixed(2);
  return 'mask kiri=${f(c1 / l)} atas=${f(r1 / t)} '
      'kanan=${f((c2 + 1) / l)} bawah=${f((r2 + 1) / t)} | kotak=${d.kotakNorm}';
}