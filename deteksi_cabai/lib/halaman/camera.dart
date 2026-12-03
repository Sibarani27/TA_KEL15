import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../tema.dart';
import 'mode_foto.dart';
import 'mode_live.dart';

class HalamanCamera extends StatefulWidget {
  const HalamanCamera({super.key});

  @override
  State<HalamanCamera> createState() => _HalamanCameraState();
}

class _HalamanCameraState extends State<HalamanCamera> {
  bool _live = false;

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: (gelap ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark)
          .copyWith(statusBarColor: Colors.transparent),
      child: SafeArea(
        bottom: false,
        child: Column(
          children: [
            // Judul: logo kotak di kiri, judul di tengah
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Row(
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
                          'Deteksi',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.3,
                            color: p.teks,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Arahkan ke satu daun',
                          style: TextStyle(fontSize: 11.5, color: p.teksRedup),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 46),
                ],
              ),
            ),

            // Pilihan Foto / Live berbentuk pil
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: p.kartu,
                  borderRadius: BorderRadius.circular(999),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _Pilihan(
                      label: 'Foto',
                      ikon: Icons.photo_camera_outlined,
                      aktif: !_live,
                      saatDitekan: () => setState(() => _live = false),
                    ),
                    _Pilihan(
                      label: 'Live',
                      ikon: Icons.videocam_outlined,
                      aktif: _live,
                      saatDitekan: () => setState(() => _live = true),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                // Hanya satu mode yang dibangun, supaya model dan kamera
                // tidak berjalan bersamaan.
                child: _live ? const ModeLive() : const ModeFoto(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Pilihan extends StatelessWidget {
  final String label;
  final IconData ikon;
  final bool aktif;
  final VoidCallback saatDitekan;
  const _Pilihan({
    required this.label,
    required this.ikon,
    required this.aktif,
    required this.saatDitekan,
  });

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final gelap = Theme.of(context).brightness == Brightness.dark;
    final warnaAktif = gelap ? Colors.black : Colors.white;
    final warna = aktif ? warnaAktif : p.teksRedup;

    return Expanded(
      child: Semantics(
        button: true,
        selected: aktif,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: saatDitekan,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 40,
            decoration: BoxDecoration(
              color: aktif ? p.aksen : Colors.transparent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(ikon, size: 18, color: warna),
                const SizedBox(width: 7),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: aktif ? FontWeight.w700 : FontWeight.w600,
                    color: warna,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}