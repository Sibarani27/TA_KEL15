import 'dart:async';
import 'package:flutter/material.dart';
import 'package:ultralytics_yolo/ultralytics_yolo.dart';
import '../data/model_cabai.dart';
import '../tema.dart';
import 'komponen.dart';
import '../data/penyakit.dart';

class ModeLive extends StatefulWidget {
  const ModeLive({super.key});

  @override
  State<ModeLive> createState() => _ModeLiveState();
}

class _ModeLiveState extends State<ModeLive> {
  final _kontrol = YOLOViewController();
  final _ms = ValueNotifier<double?>(null);
  final _fps = ValueNotifier<double?>(null);
  final _stabil = ValueNotifier<List<Deteksi>>([]);

  // Hasil beberapa frame terakhir (satu daftar per frame), supaya tidak berkedip
  final List<List<Deteksi>> _jendela = [];
  static const _ukuranJendela = 8;
  static const _minimalSama = 4;

  DateTime _terakhirUI = DateTime.fromMillisecondsSinceEpoch(0);
  DateTime _terakhirMasuk = DateTime.now();
  Timer? _pengawas;

  @override
  void initState() {
    super.initState();
    // Jika tidak ada hasil baru beberapa saat, kosongkan tampilan
    _pengawas = Timer.periodic(const Duration(milliseconds: 600), (_) {
      final lama = DateTime.now().difference(_terakhirMasuk).inMilliseconds;
      if (lama > 1500 && _stabil.value.isNotEmpty) {
        _jendela.clear();
        _stabil.value = [];
      }
    });
  }

  @override
  void dispose() {
    _pengawas?.cancel();
    _kontrol.dispose();
    _ms.dispose();
    _fps.dispose();
    _stabil.dispose();
    super.dispose();
  }

  void _onResult(List<YOLOResult> hasil) {
    _terakhirMasuk = DateTime.now();

    // Hanya hasil yang cukup yakin dan kelasnya dikenal yang dihitung
    final layak = hasil.where(
      (r) =>
          r.confidence >= ambangMinimal &&
          kamusPenyakit[kunciKelas(r.className)] != null,
    );

    // Skor tertinggi tiap kelas pada frame ini
    final perKelas = <String, Deteksi>{};
    for (final r in layak) {
      final lama = perKelas[r.className];
      if (lama == null || r.confidence > lama.skor) {
        perKelas[r.className] = Deteksi(r.className, r.confidence);
      }
    }
    _jendela.add(perKelas.values.toList());
    if (_jendela.length > _ukuranJendela) _jendela.removeAt(0);

    // Perbarui tampilan paling cepat tiap 250 ms
    final sekarang = DateTime.now();
    if (sekarang.difference(_terakhirUI).inMilliseconds < 250) return;
    _terakhirUI = sekarang;
    _stabil.value = _hitungStabil();
  }

  // Kelas dianggap stabil bila muncul di cukup banyak frame terakhir.
  // Skor = rata-rata pada frame saat kelas itu muncul.
  List<Deteksi> _hitungStabil() {
    final kumpulan = <String, List<double>>{};
    for (final frame in _jendela) {
      for (final d in frame) {
        kumpulan.putIfAbsent(d.nama, () => []).add(d.skor);
      }
    }
    final hasil = <Deteksi>[];
    for (final e in kumpulan.entries) {
      if (e.value.length < _minimalSama) continue;
      final rata = e.value.reduce((a, b) => a + b) / e.value.length;
      hasil.add(Deteksi(e.key, rata));
    }
    hasil.sort((a, b) => b.skor.compareTo(a.skor));
    return hasil;
  }

  Widget _lencana(Widget isi) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(10),
      ),
      child: isi,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        BingkaiBidik(
          isi: YOLOView(
            modelPath: jalurModel,
            controller: _kontrol,
            confidenceThreshold: ambangMinimal,
            onResult: _onResult,
            onPerformanceMetrics: (m) {
              _ms.value = m.processingTimeMs;
              _fps.value = m.fps;
            },
          ),
          atas: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _lencana(
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.circle, size: 8, color: Colors.redAccent),
                    SizedBox(width: 6),
                    Text(
                      'Live',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              _lencana(
                ValueListenableBuilder<double?>(
                  valueListenable: _ms,
                  builder: (_, ms, __) {
                    final fps = _fps.value;
                    final teks = ms == null
                        ? '...'
                        : '${ms.toStringAsFixed(0)} ms'
                            '${fps == null ? '' : ' | ${fps.toStringAsFixed(0)} fps'}';
                    return Text(
                      teks,
                      style: const TextStyle(color: Colors.white, fontSize: 12),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => _kontrol.switchCamera(),
          icon: const Icon(Icons.flip_camera_android_outlined),
          label: const Text('Ganti kamera'),
          style: gayaSekunder(context),
        ),
        const SizedBox(height: 16),
        ValueListenableBuilder<List<Deteksi>>(
          valueListenable: _stabil,
          builder: (_, daftar, __) {
            if (daftar.isEmpty) {
              return KartuPesan(
                'Arahkan kamera ke daun atau buah cabai, lalu tahan beberapa detik.',
                warna: p.teksRedup,
              );
            }
            return KartuHasil(hasil: daftar, ringkas: true);
          },
        ),
        const SizedBox(height: 10),
        Text(
          'Mode live lebih berat. Jika gambar patah-patah, gunakan mode Foto.',
          style: TextStyle(color: p.teksRedup, fontSize: 12),
        ),
      ],
    );
  }
}