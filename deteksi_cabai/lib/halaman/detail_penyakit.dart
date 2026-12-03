import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../bahasa.dart';
import '../data/obat.dart';
import '../data/panduan.dart';
import '../data/penyakit.dart';
import '../tema.dart';
import 'obat.dart';

// Halaman rincian satu penyakit: obat dan takaran, aturan pakai, sanitasi,
// pencegahan, penanganan, dan kebiasaan rutin di lahan.
class DetailPenyakit extends StatefulWidget {
  final String kunci; // contoh: 'antraknosa'
  final String? gambar; // jalur foto penyakit (null = ikon daun)
  const DetailPenyakit({super.key, required this.kunci, this.gambar});

  @override
  State<DetailPenyakit> createState() => _DetailPenyakitState();
}

class _DetailPenyakitState extends State<DetailPenyakit> {
  late final Future<DaftarPanduan> _panduan = muatPanduan();
  late final Future<DaftarObat> _obat = muatObat();

  // Bagian yang ditampilkan, berurutan: kunci di JSON, judul, ikon
  static const _bagian = <(String, String, String, IconData)>[
    ('obat', 'Obat dan takaran', 'Medicine and dosage', Icons.medication_outlined),
    ('aturan', 'Aturan pakai', 'How to use', Icons.checklist_rounded),
    ('sanitasi', 'Sanitasi', 'Sanitation', Icons.cleaning_services_outlined),
    ('pencegahan', 'Pencegahan', 'Prevention', Icons.shield_outlined),
    ('penanganan', 'Penanganan awal dan parah', 'Early and severe cases',
        Icons.healing_outlined),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final info = kamusPenyakit[widget.kunci];

    return Scaffold(
      backgroundColor: p.latar,
      appBar: AppBar(
        backgroundColor: p.latar,
        foregroundColor: p.teks,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        systemOverlayStyle:
            gelap ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        title: Text(
          info?.nama ?? widget.kunci,
          style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
        ),
      ),
      body: FutureBuilder<DaftarPanduan>(
        future: _panduan,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final pd = snap.data?.penyakit[widget.kunci];
          if (snap.hasError || pd == null) {
            return Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                t('Panduan untuk penyakit ini belum tersedia.',
                    'No guide is available for this disease yet.'),
                style: TextStyle(color: p.merah),
              ),
            );
          }
          final data = snap.data!;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            children: [
              _Sampul(
                nama: info?.nama ?? widget.kunci,
                keterangan: pd.ringkas.teks,
                sumber: data.sumber,
                gambar: widget.gambar,
              ),
              const SizedBox(height: 16),

              for (final b in _bagian)
                if (pd.bagianUntuk(b.$1).isNotEmpty) ...[
                  _Bagian(
                    judul: t(b.$2, b.$3),
                    ikon: b.$4,
                    butir: pd.bagianUntuk(b.$1),
                  ),
                  const SizedBox(height: 12),
                ],

              // Kartu bahan aktif dari obat.json untuk penyakit ini
              FutureBuilder<DaftarObat>(
                future: _obat,
                builder: (context, s) {
                  if (!s.hasData) return const SizedBox.shrink();
                  final daftar = s.data!.obat
                      .where((o) =>
                          o.target.contains(widget.kunci) &&
                          o.bahanAktif != null)
                      .toList();
                  if (daftar.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(4, 4, 0, 10),
                        child: Text(
                          t('Rincian bahan aktif', 'Active ingredient details'),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: p.teks,
                          ),
                        ),
                      ),
                      for (final o in daftar)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: KartuObat(obat: o),
                        ),
                    ],
                  );
                },
              ),

              _Bagian(
                judul: t('Kebiasaan rutin di lahan', 'Routine field habits'),
                ikon: Icons.agriculture_outlined,
                butir: data.umum,
              ),
              const SizedBox(height: 16),
              Text(
                t(
                  'Informasi dari ${data.sumber}. Ikuti label produk dan arahan penyuluh. Hasil deteksi aplikasi adalah bantuan awal, bukan diagnosis pasti.',
                  'Information from ${data.sumber}. Follow the product label and extension officer advice. The app result is first-step guidance, not a definitive diagnosis.',
                ),
                style: TextStyle(color: p.teksRedup, fontSize: 12, height: 1.4),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Kartu besar di atas: nama penyakit dan keterangan singkat
class _Sampul extends StatelessWidget {
  final String nama;
  final String keterangan;
  final String sumber;
  final String? gambar;
  const _Sampul({
    required this.nama,
    required this.keterangan,
    required this.sumber,
    required this.gambar,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: gradienUngu(context),
        borderRadius: BorderRadius.circular(26),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  nama,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  keterangan,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
                if (sumber.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      t('Sumber: $sumber', 'Source: $sumber'),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (gambar == null)
            Transform.rotate(
              angle: -0.5,
              child: const Icon(Icons.eco, size: 58, color: Warna.lime),
            )
          else
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.asset(
                gambar!,
                width: 92,
                height: 92,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Transform.rotate(
                  angle: -0.5,
                  child: const Icon(Icons.eco, size: 58, color: Warna.lime),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// Satu bagian: judul berikon dan daftar butir
class _Bagian extends StatelessWidget {
  final String judul;
  final IconData ikon;
  final List<ItemPanduan> butir;
  const _Bagian({
    required this.judul,
    required this.ikon,
    required this.butir,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    if (butir.isEmpty) return const SizedBox.shrink();

    return Material(
      color: p.kartu,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: p.aksenMuda,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(ikon, size: 19, color: p.teks),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    judul,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: p.teks,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final b in butir)
              Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 7, right: 10),
                      child: Container(
                        width: 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: p.teksRedup,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            b.teks,
                            style: TextStyle(
                              fontSize: 13.5,
                              height: 1.45,
                              color: p.teks,
                            ),
                          ),
                          if (b.perluVerifikasi)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                t('Perlu diverifikasi', 'Needs verification'),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.orange.shade700,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}