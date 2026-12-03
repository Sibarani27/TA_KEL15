import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../bahasa.dart';
import '../data/obat.dart';
import '../data/panduan.dart';
import '../data/penyakit.dart';
import '../tema.dart';
import 'detail_penyakit.dart';

// Tab Obat: daftar penyakit. Tiap penyakit bisa diketuk untuk membuka
// halaman rincian (obat, aturan pakai, sanitasi, pencegahan, penanganan).
class HalamanObat extends StatefulWidget {
  final String? filterAwal; // kunci penyakit dari Home: langsung buka rincian
  const HalamanObat({super.key, this.filterAwal});

  @override
  State<HalamanObat> createState() => _HalamanObatState();
}

class _HalamanObatState extends State<HalamanObat> {
  late final Future<DaftarPanduan> _data = muatPanduan();
  final _cari = TextEditingController();

  // ====================================================================
  // >>> TEMPAT MENGGANTI GAMBAR KARTU PENYAKIT <<<
  // Isi jalur foto tiap penyakit di bawah ini (null = tampil ikon daun).
  // 1. Taruh file di folder:  assets/images/penyakit/
  // 2. Folder itu harus terdaftar di pubspec.yaml bagian assets
  // 3. Ganti jalurnya sesuai nama file Anda.
  // Gambar yang sama dipakai di sampul halaman rincian.
  // ====================================================================
  static const Map<String, String?> gambarPenyakit = {
    'antraknosa': 'assets/images/penyakit/antraknosa.png',
    'layu_fusarium': 'assets/images/penyakit/layu_fusarium.png',
    'trips': 'assets/images/penyakit/trips.png',
    'virus_kuning': 'assets/images/penyakit/virus_kuning.png',
    'virus_keriting': 'assets/images/penyakit/virus_keriting.png',
  };

  // Urutan penyakit di daftar
  static const _urutan = [
    'antraknosa',
    'layu_fusarium',
    'trips',
    'virus_kuning',
    'virus_keriting',
  ];

  @override
  void initState() {
    super.initState();
    // Datang dari kartu penyakit di Home: langsung buka rinciannya
    final awal = widget.filterAwal;
    if (awal != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _buka(awal);
      });
    }
  }

  @override
  void dispose() {
    _cari.dispose();
    super.dispose();
  }

  void _buka(String kunci) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetailPenyakit(
          kunci: kunci,
          gambar: gambarPenyakit[kunci],
        ),
      ),
    );
  }

  Widget _kartu(DaftarPanduan data, String k) => _KartuPenyakitObat(
        info: kamusPenyakit[k]!,
        keterangan: data.penyakit[k]!.ringkas.teks,
        gambar: gambarPenyakit[k],
        onTap: () => _buka(k),
      );

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (gelap ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Judul: logo kotak di kiri, judul di tengah
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      gradient: gradienUngu(context),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      Icons.medication_outlined,
                      color: gelap ? Colors.white : Warna.lime,
                      size: 24,
                    ),
                  ),
                  Expanded(
                    child: Column(
                      children: [
                        Text(
                          t('Obat', 'Medicine'),
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: p.teks,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          t('Panduan tanpa internet', 'Offline guide'),
                          style: TextStyle(fontSize: 11.5, color: p.teksRedup),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 46),
                ],
              ),
              const SizedBox(height: 14),

              // Kolom cari berbentuk pil
              Material(
                color: p.kartu,
                elevation: 1.5,
                shadowColor: Colors.black.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(24),
                child: TextField(
                  controller: _cari,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: t('Cari penyakit, obat, atau bahan aktif',
                        'Search disease, medicine, or active ingredient'),
                    hintStyle: TextStyle(color: p.teksRedup, fontSize: 13.5),
                    prefixIcon: Icon(Icons.search, color: p.teksRedup),
                    suffixIcon: _cari.text.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close),
                            onPressed: () => setState(_cari.clear),
                          ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 14),
                    border: InputBorder.none,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              FutureBuilder<DaftarPanduan>(
                future: _data,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }
                  if (snap.hasError) {
                    return Text(
                      t(
                        'Data panduan gagal dimuat: ${snap.error}. Pastikan assets/data/ sudah didaftarkan di pubspec.yaml.',
                        'Failed to load guide data: ${snap.error}. Make sure assets/data/ is listed in pubspec.yaml.',
                      ),
                      style: TextStyle(color: p.merah),
                    );
                  }

                  final data = snap.data!;
                  final kata = _cari.text.trim().toLowerCase();
                  final tampil = _urutan.where((k) {
                    final pd = data.penyakit[k];
                    if (pd == null || kamusPenyakit[k] == null) return false;
                    if (kata.isEmpty) return true;
                    return kamusPenyakit[k]!.nama.toLowerCase().contains(kata) ||
                        pd.cocok(kata);
                  }).toList();

                  if (tampil.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: Center(
                        child: Text(
                          t('Tidak ada hasil. Coba kata kunci lain.',
                              'No results. Try another keyword.'),
                          textAlign: TextAlign.center,
                          style: TextStyle(color: p.teksRedup),
                        ),
                      ),
                    );
                  }

                  // Dua kartu per baris; kartu ganjil terakhir di kiri
                  return Column(
                    children: [
                      for (var i = 0; i < tampil.length; i += 2)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _kartu(data, tampil[i])),
                              const SizedBox(width: 12),
                              Expanded(
                                child: i + 1 < tampil.length
                                    ? _kartu(data, tampil[i + 1])
                                    : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuPenyakitObat extends StatelessWidget {
  final Penyakit info;
  final String keterangan;
  final String? gambar;
  final VoidCallback onTap;
  const _KartuPenyakitObat({
    required this.info,
    required this.keterangan,
    required this.gambar,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warna = info.sehat ? p.hijau : p.merah;

    final ikon = Center(child: Icon(Icons.eco, color: warna, size: 40));

    return Material(
      color: p.kartu,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 112,
                width: double.infinity,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(color: warna.withValues(alpha: 0.12)),
                      if (gambar == null)
                        ikon
                      else
                        Image.asset(
                          gambar!,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => ikon,
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                info.nama,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: p.teks,
                ),
              ),
              const SizedBox(height: 2),
              // Tinggi tetap supaya dua kartu sebaris selalu sama tinggi
              SizedBox(
                height: 34,
                child: Text(
                  keterangan,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, height: 1.35, color: p.teksRedup),
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      t('Lihat rincian', 'View details'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: p.teks,
                      ),
                    ),
                  ),
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: p.aksen,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.arrow_forward,
                      size: 17,
                      color: gelap ? Colors.black : Warna.lime,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Kartu obat (dipakai di halaman rincian penyakit)
class KartuObat extends StatelessWidget {
  final Obat obat;
  const KartuObat({required this.obat});

  Widget _lencana(String teks, Color warna, {Color? isi}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: isi ?? warna.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        teks,
        style: TextStyle(
          color: warna,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final draf = Colors.orange.shade700;

    return Material(
      color: p.kartu,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(22),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.aksenMuda,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.medication_outlined,
                      size: 22, color: p.teks),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        obat.nama,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.2,
                          color: p.teks,
                        ),
                      ),
                      if (obat.bahanAktif != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          t('Bahan aktif: ${obat.bahanAktif}',
                              'Active ingredient: ${obat.bahanAktif}'),
                          style: TextStyle(color: p.teksRedup, fontSize: 12.5),
                        ),
                      ],
                      if (obat.merek.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          t('Merek: ${obat.merek.join(', ')}',
                              'Brand: ${obat.merek.join(', ')}'),
                          style: TextStyle(color: p.teksRedup, fontSize: 12.5),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _lencana(obat.jenis, p.teks, isi: p.aksenMuda),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final k in obat.target)
                  _lencana(
                    kamusPenyakit[k]?.nama ?? k,
                    (kamusPenyakit[k]?.sehat ?? false) ? p.hijau : p.merah,
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: p.latar,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                obat.dosis == null
                    ? t('Dosis: ikuti label produk dan arahan penyuluh',
                        'Dose: follow the product label and extension officer advice')
                    : t('Dosis: ${obat.dosis}', 'Dose: ${obat.dosis}'),
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13.5,
                  color: p.teks,
                ),
              ),
            ),
            if (obat.catatan != null) ...[
              const SizedBox(height: 10),
              Text(
                obat.catatan!,
                style: TextStyle(fontSize: 13, height: 1.4, color: p.teks),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                _lencana(
                  obat.terverifikasi ? t('Terverifikasi', 'Verified') : t('DRAF', 'DRAFT'),
                  obat.terverifikasi ? p.hijau : draf,
                ),
                if (obat.sumber != null) ...[
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t('Sumber: ${obat.sumber}', 'Source: ${obat.sumber}'),
                      style: TextStyle(color: p.teksRedup, fontSize: 12),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}