import 'package:flutter/material.dart';
import '../bahasa.dart';
import '../tema.dart';
import 'camera.dart';
import 'home.dart';
import 'obat.dart';
import 'pilihan_tema.dart';
import 'riwayat.dart';

class Cangkang extends StatefulWidget {
  const Cangkang({super.key});

  @override
  State<Cangkang> createState() => _CangkangState();
}

class _CangkangState extends State<Cangkang> {
  // Nomor tab: 0 Home, 1 Camera, 2 Obat, 3 Riwayat
  int _tab = 0;
  String? _filterObat; // kunci penyakit yang dibawa dari Home, null = semua

  // Pindah tab biasa: filter obat dikosongkan
  void _pindah(int i) => setState(() {
        _tab = i;
        _filterObat = null;
      });

  // Dari kartu penyakit di Home: buka tab Obat dengan filter penyakit itu
  void _bukaObat(String kunci) => setState(() {
        _tab = 2;
        _filterObat = kunci;
      });

  @override
  Widget build(BuildContext context) {
    final halaman = <Widget>[
      HalamanHome(pindahTab: _pindah, bukaObat: _bukaObat),
      const HalamanCamera(),
      HalamanObat(key: ValueKey(_filterObat), filterAwal: _filterObat),
      const HalamanRiwayat(),
    ];

    return Scaffold(
      // Hanya tab aktif yang dibangun, jadi kamera dan model
      // berhenti saat pindah tab.
      body: halaman[_tab],
      bottomNavigationBar: _NavBawah(
        terpilih: _tab,
        pilih: _pindah,
        bukaTampilan: () => bukaPilihanTema(context),
      ),
    );
  }
}

// Navigasi bawah berbentuk pil gelap. Tombol Camera di tengah menonjol ke atas.
// Urutan: Home, Obat, [Camera], Riwayat, Tampilan.
class _NavBawah extends StatelessWidget {
  final int terpilih;
  final ValueChanged<int> pilih;
  final VoidCallback bukaTampilan;
  const _NavBawah({
    required this.terpilih,
    required this.pilih,
    required this.bukaTampilan,
  });

  static const double _tinggiPil = 70;
  static const double _tonjol = 26;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaPil = gelap ? const Color(0xFF2A2924) : Warna.tinta;
    const warnaAktif = Warna.lime;
    final warnaDiam = Colors.white.withValues(alpha: 0.6);

    Widget butir(String label, IconData ikon, bool aktif, VoidCallback aksi) {
      return Expanded(
        child: Semantics(
          button: true,
          selected: aktif,
          label: label,
          child: InkResponse(
            onTap: aksi,
            radius: 34,
            child: SizedBox(
              height: _tinggiPil,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(ikon, size: 25, color: aktif ? warnaAktif : warnaDiam),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.w600,
                      color: aktif ? warnaAktif : warnaDiam,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
        child: SizedBox(
          height: _tinggiPil + _tonjol,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                height: _tinggiPil,
                child: Container(
                  decoration: BoxDecoration(
                    color: warnaPil,
                    borderRadius: BorderRadius.circular(_tinggiPil / 2),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.25),
                        blurRadius: 24,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      butir(t('Home', 'Home'), Icons.home_outlined, terpilih == 0,
                          () => pilih(0)),
                      butir(t('Obat', 'Medicine'), Icons.medication_outlined, terpilih == 2,
                          () => pilih(2)),
                      const SizedBox(width: 76), // ruang untuk tombol tengah
                      butir(t('Riwayat', 'History'), Icons.history, terpilih == 3,
                          () => pilih(3)),
                      butir(t('Tampilan', 'Display'), Icons.brightness_6_outlined, false,
                          bukaTampilan),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Center(
                  child: Semantics(
                    button: true,
                    selected: terpilih == 1,
                    label: t('Kamera', 'Camera'),
                    child: GestureDetector(
                      onTap: () => pilih(1),
                      child: Container(
                        width: 66,
                        height: 66,
                        decoration: BoxDecoration(
                          color: Warna.lime,
                          shape: BoxShape.circle,
                          boxShadow: [
                            // cincin berwarna latar = efek lekukan
                            BoxShadow(color: p.latar, spreadRadius: 7),
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 16,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.photo_camera_outlined,
                          size: 30,
                          color: Warna.tinta,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}