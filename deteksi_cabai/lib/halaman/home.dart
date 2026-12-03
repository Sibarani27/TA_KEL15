import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/penyakit.dart';
import '../data/riwayat.dart';
import '../bahasa.dart';
import '../tema.dart';

class HalamanHome extends StatefulWidget {
  final void Function(int) pindahTab;
  final void Function(String) bukaObat; // buka tab Obat dengan filter penyakit
  const HalamanHome({
    super.key,
    required this.pindahTab,
    required this.bukaObat,
  });

  // Urutan kartu penyakit di Home
  static const _urutan = [
    'antraknosa',
    'layu_fusarium',
    'trips',
    'virus_kuning',
    'virus_keriting',
  ];

  // Kategori di baris ikon: nama, ikon, dan kunci penyakit yang ditampilkan
  static const _kategori = <(String, String, IconData, List<String>)>[
    ('Semua', 'All', Icons.grid_view_rounded, _urutan),
    ('Antraknosa', 'Anthracnose', Icons.eco_outlined, ['antraknosa']),
    ('Layu', 'Wilt', Icons.water_drop_outlined, ['layu_fusarium']),
    ('Trips', 'Thrips', Icons.bug_report_outlined, ['trips']),
    ('Virus', 'Virus', Icons.coronavirus_outlined, ['virus_kuning', 'virus_keriting']),
  ];

  // Keterangan singkat dan tag tiap kartu (boleh disesuaikan)
  static const Map<String, (String, String, String, String)> _ringkas = {
    'antraknosa': ('Jamur pada buah dan daun', 'Fungus on fruit and leaves', 'Jamur', 'Fungus'),
    'layu_fusarium': ('Layu dari akar dan batang', 'Wilt from roots and stem', 'Jamur', 'Fungus'),
    'trips': ('Hama pengisap pucuk', 'Shoot-sucking pest', 'Hama', 'Pest'),
    'virus_kuning': ('Virus, daun menguning', 'Virus, yellowing leaves', 'Virus', 'Virus'),
    'virus_keriting': ('Virus, daun mengeriting', 'Virus, curling leaves', 'Virus', 'Virus'),
  };

  // ====================================================================
  // >>> TEMPAT MENAMBAHKAN GAMBAR KARTU PENYAKIT (1 dari 2) <<<
  // Isi jalur foto tiap penyakit di bawah ini.
  // 1. Taruh file di folder:  assets/images/penyakit/
  // 2. Daftarkan di pubspec.yaml di bagian assets:
  //      - assets/images/penyakit/
  // 3. Ganti null dengan jalurnya, contoh:
  //      'antraknosa': 'assets/images/penyakit/antraknosa.jpg',
  // Kalau masih null, kartu menampilkan ikon.
  // ====================================================================
  static const Map<String, String?> _gambarPenyakit = {
  'antraknosa': 'assets/images/penyakit/antraknosa.png',
  'layu_fusarium': 'assets/images/penyakit/layu_fusarium.png',
  'trips': 'assets/images/penyakit/trips.png',
  'virus_kuning': 'assets/images/penyakit/virus_kuning.png',
  'virus_keriting': 'assets/images/penyakit/virus_keriting.png',
};

  // Gambar di banner "Cek daun cabai sekarang" (null = ikon daun)
  static const String? _gambarBanner = 'assets/images/penyakit/hero.png'; // contoh: 'assets/images/penyakit/hero.jpg'

  @override
  State<HalamanHome> createState() => _HalamanHomeState();
}

class _HalamanHomeState extends State<HalamanHome> {
  int _kategori = 0; // 0 = Semua

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final kunciTampil = HalamanHome._kategori[_kategori].$4
        .where((k) => kamusPenyakit[k] != null)
        .toList();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (gelap ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.only(bottom: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                child: _judul(context),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: _banner(context),
              ),

              // Baris kategori
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 12, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < HalamanHome._kategori.length; i++)
                      _Kategori(
                        label: t(HalamanHome._kategori[i].$1, HalamanHome._kategori[i].$2),
                        ikon: HalamanHome._kategori[i].$3,
                        aktif: i == _kategori,
                        onTap: () => setState(() => _kategori = i),
                      ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t('Penyakit Cabai', 'Chili Diseases'),
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                          color: p.teks,
                        ),
                      ),
                    ),
                    GestureDetector(
                      onTap: () => widget.pindahTab(2),
                      child: Text(
                        t('Lihat obat', 'View treatment'),
                        style: TextStyle(
                          color: p.teks,
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Kartu penyakit yang bisa digeser ke samping
              SizedBox(
                height: 262,
                child: ListView.separated(
                  key: ValueKey(_kategori),
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                  itemCount: kunciTampil.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, i) {
                    final kunci = kunciTampil[i];
                    final r = HalamanHome._ringkas[kunci];
                    return _KartuPenyakit(
                      info: kamusPenyakit[kunci]!,
                      keterangan: r == null ? '' : t(r.$1, r.$2),
                      tag: r == null ? '' : t(r.$3, r.$4),
                      gambar: HalamanHome._gambarPenyakit[kunci],
                      onTap: () => widget.bukaObat(kunci),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _kartuTips(context),
                    const SizedBox(height: 22),
                    Text(
                      t('Ringkasan', 'Summary'),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: p.teksRedup,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ListenableBuilder(
                      listenable: riwayat,
                      builder: (context, _) {
                        final rata = riwayat.rataMs;
                        return Row(
                          children: [
                            Expanded(
                              child: _Statistik(
                                judul: t('Pindaian tersimpan', 'Saved scans'),
                                nilai: '${riwayat.jumlah}',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _Statistik(
                                judul: t('Rata-rata proses', 'Avg. processing'),
                                nilai: rata == null
                                    ? '-'
                                    : '${rata.toStringAsFixed(0)} ms',
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Baris atas: logo kotak, judul di tengah
  Widget _judul(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            gradient: gradienUngu(context),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(
            Icons.eco_outlined,
            color: gelap ? Colors.white : Warna.lime,
            size: 24,
          ),
        ),
        Expanded(
          child: Column(
            children: [
              Text(
                'PALAS',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: p.teks,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                t('Deteksi penyakit cabai', 'Chili disease detection'),
                style: TextStyle(fontSize: 11.5, color: p.teksRedup),
              ),
            ],
          ),
        ),
        const SizedBox(width: 46),
      ],
    );
  }

  // Banner besar: judul, tombol, dan gambar di kanan
  Widget _banner(BuildContext context) {
    final p = context.palet;

    final ikonDaun = Transform.rotate(
      angle: -0.5,
      child: const Icon(Icons.eco, size: 70, color: Warna.lime),
    );

    return Container(
      height: 178,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: gradienUngu(context),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -14,
            top: 22,
            child: Container(
              width: 136,
              height: 136,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.10),
                shape: BoxShape.circle,
              ),
              child: ClipOval(
                child: HalamanHome._gambarBanner == null
                    ? Center(child: ikonDaun)
                    : Image.asset(
                        HalamanHome._gambarBanner!,
                        fit: BoxFit.cover,
                        width: 136,
                        height: 136,
                        errorBuilder: (_, __, ___) => Center(child: ikonDaun),
                      ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(22, 22, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 190,
                  child: Text(
                    t('Cek daun cabai sekarang.', 'Check your chili leaf now.'),
                    style: TextStyle(
                      fontSize: 25,
                      height: 1.12,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.7,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: 170,
                  child: Text(
                    t('Foto satu daun, lihat penyakit dan saran awalnya.', 'Snap one leaf, see the disease and first advice.'),
                    style: TextStyle(
                      fontSize: 12.5,
                      height: 1.4,
                      color: Colors.white.withValues(alpha: 0.8),
                    ),
                  ),
                ),
                const Spacer(),
                Material(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(21),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(21),
                    onTap: () => widget.pindahTab(1),
                    // Lebar tombol mengikuti teks, jadi tidak menyentuh gambar
                    child: Container(
                      height: 42,
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            t('Mulai Deteksi', 'Start Detection'),
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: p.latar == const Color(0xFF141310)
                                  ? Colors.black
                                  : Warna.tinta,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _kartuTips(BuildContext context) {
    final p = context.palet;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.aksenMuda,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: p.kartu,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.lightbulb_outline, color: p.teks, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('Tips Perawatan', 'Care Tips'),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: p.teks,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  t('Periksa daun secara rutin dan hindari kelembapan berlebih.', 'Check leaves regularly and avoid excess moisture.'),
                  style: TextStyle(fontSize: 12, height: 1.4, color: p.teks),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// Ikon kategori: aktif = kotak gelap, tidak aktif = ikon polos
class _Kategori extends StatelessWidget {
  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;
  const _Kategori({
    required this.label,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaKotak = gelap ? p.aksen : Warna.tinta;
    final warnaIkonAktif = gelap ? Colors.black : Warna.lime;

    return Semantics(
      button: true,
      selected: aktif,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 66,
          child: Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: aktif ? warnaKotak : Colors.transparent,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: aktif
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.18),
                            blurRadius: 14,
                            offset: const Offset(0, 6),
                          ),
                        ]
                      : null,
                ),
                child: Icon(
                  ikon,
                  size: aktif ? 24 : 26,
                  color: aktif ? warnaIkonAktif : p.teks,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                  color: aktif ? p.teks : p.teksRedup,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _KartuPenyakit extends StatelessWidget {
  final Penyakit info;
  final String keterangan;
  final String tag;
  final String? gambar;
  final VoidCallback onTap;
  const _KartuPenyakit({
    required this.info,
    required this.keterangan,
    required this.tag,
    required this.gambar,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warna = info.sehat ? p.hijau : p.merah;

    final ikon = Center(
      child: Icon(
        info.sehat ? Icons.eco_outlined : Icons.eco,
        color: warna,
        size: 42,
      ),
    );

    return SizedBox(
      width: 176,
      child: Material(
        color: p.kartu,
        elevation: 1.5,
        shadowColor: Colors.black.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(26),
        child: InkWell(
          borderRadius: BorderRadius.circular(26),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ====================================================
                // >>> TEMPAT GAMBAR KARTU (2 dari 2) <<<
                // Gambar tampil otomatis kalau jalurnya sudah diisi di
                // _gambarPenyakit (bagian atas file ini). Tidak perlu
                // mengubah apa pun di sini.
                // ====================================================
                SizedBox(
                  height: 128,
                  width: double.infinity,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(18),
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
                        if (tag.isNotEmpty)
                          Positioned(
                            left: 8,
                            top: 8,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.88),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                tag,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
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
                Text(
                  keterangan,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: p.teksRedup),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        t('Lihat obat', 'View treatment'),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.teks,
                        ),
                      ),
                    ),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: p.aksen,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.arrow_forward,
                        size: 18,
                        color: gelap ? Colors.black : Warna.lime,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Statistik extends StatelessWidget {
  final String judul;
  final String nilai;
  const _Statistik({required this.judul, required this.nilai});

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Material(
      color: p.kartu,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(judul, style: TextStyle(color: p.teksRedup, fontSize: 12)),
            const SizedBox(height: 6),
            Text(
              nilai,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: p.teks,
              ),
            ),
          ],
        ),
      ),
    );
  }
}