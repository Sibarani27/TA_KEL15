import 'dart:io';
import 'package:flutter/material.dart';
import '../data/ekspor_pdf.dart';
import '../data/riwayat.dart';
import '../bahasa.dart';
import '../tema.dart';

class HalamanRiwayat extends StatelessWidget {
  const HalamanRiwayat({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListenableBuilder(
        listenable: riwayat,
        builder: (context, _) {
          final data = riwayat.daftar;
          return ListView.builder(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
            itemCount: data.isEmpty ? 2 : data.length + 1,
            itemBuilder: (context, i) {
              if (i == 0) return _Kepala(jumlah: data.length);
              if (data.isEmpty) return const _Kosong();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _ItemRiwayat(data: data[i - 1]),
              );
            },
          );
        },
      ),
    );
  }
}

class _Kepala extends StatelessWidget {
  final int jumlah;
  const _Kepala({required this.jumlah});

  Future<void> _ekspor(BuildContext context) async {
    try {
      await bagikanRiwayatPdf(riwayat.daftar);
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(t('PDF gagal dibuat: $e', 'Failed to create PDF: $e')),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t('Riwayat', 'History'),
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  jumlah == 0
                      ? t('Belum ada pemeriksaan', 'No scans yet')
                      : t('$jumlah pemeriksaan tersimpan di HP',
                          '$jumlah scans saved on this phone'),
                  style: TextStyle(color: p.teksRedup, fontSize: 13),
                ),
              ],
            ),
          ),
          Tooltip(
            message: t('Ekspor PDF', 'Export PDF'),
            child: Material(
              color: p.kartu,
              elevation: 1.5,
              shadowColor: Colors.black.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: jumlah == 0 ? null : () => _ekspor(context),
                child: SizedBox(
                  width: 46,
                  height: 46,
                  child: Icon(
                    Icons.picture_as_pdf_outlined,
                    color: jumlah == 0 ? p.teksRedup : p.teks,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Kosong extends StatelessWidget {
  const _Kosong();

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    return Padding(
      padding: const EdgeInsets.only(top: 60),
      child: Column(
        children: [
          Icon(Icons.history, size: 56, color: p.aksen),
          const SizedBox(height: 16),
          Text(
            t('Belum ada riwayat', 'No history yet'),
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          Text(
            t(
              'Ambil foto di tab Camera, lalu tekan "Simpan ke riwayat". Hasilnya muncul di sini.',
              'Take a photo in the Camera tab, then tap "Save to history". Results appear here.',
            ),
            textAlign: TextAlign.center,
            style: TextStyle(color: p.teksRedup, height: 1.4),
          ),
        ],
      ),
    );
  }
}

class _Foto extends StatelessWidget {
  final String? path;
  final double ukuran;
  const _Foto({required this.path, required this.ukuran});

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    Widget ikon() => Container(
          color: p.garis,
          child: Icon(Icons.eco_outlined, color: p.teksRedup),
        );
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: ukuran,
        height: ukuran,
        child: path == null
            ? ikon()
            : Image.file(
                File(path!),
                fit: BoxFit.cover,
                cacheWidth: (ukuran * 3).round(),
                errorBuilder: (_, __, ___) => ikon(),
              ),
      ),
    );
  }
}

class _ItemRiwayat extends StatelessWidget {
  final Pemeriksaan data;
  const _ItemRiwayat({required this.data});

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final info = data.info;
    final warna = info == null ? p.teksRedup : (info.sehat ? p.hijau : p.merah);

    return Material(
      color: p.kartu,
      elevation: 1.5,
      shadowColor: Colors.black.withValues(alpha: 0.2),
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () => showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          useSafeArea: true,
          builder: (_) => _Detail(data: data),
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _Foto(path: data.fotoPath, ukuran: 60),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      data.nama,
                      style: TextStyle(
                        color: warna,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      formatWaktu(data.waktu),
                      style: TextStyle(color: p.teksRedup, fontSize: 12),
                    ),
                    Text(
                      data.lahan.isEmpty
                          ? t('Tanpa nama lahan', 'No field name')
                          : data.lahan,
                      style: TextStyle(color: p.teksRedup, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: warna.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${(data.skor * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: warna,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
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

class _Detail extends StatelessWidget {
  final Pemeriksaan data;
  const _Detail({required this.data});

  Future<void> _hapus(BuildContext context) async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('Hapus pemeriksaan ini?', 'Delete this scan?')),
        content: Text(
          t(
            'Foto dan catatannya dihapus dari HP dan tidak bisa dikembalikan.',
            'The photo and notes are deleted from this phone and cannot be restored.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(t('Batal', 'Cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(t('Hapus', 'Delete')),
          ),
        ],
      ),
    );
    if (ya != true) return;
    await riwayat.hapus(data);
    if (context.mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palet;
    final info = data.info;
    final warna = info == null ? p.teksRedup : (info.sehat ? p.hijau : p.merah);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (data.fotoPath != null)
            ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Container(
                height: 260,
                width: double.infinity,
                color: Warna.tintaGelap,
                child: Image.file(
                  File(data.fotoPath!),
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(Icons.broken_image_outlined,
                        color: Colors.white38, size: 40),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            data.nama,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w800,
              color: warna,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            t('${(data.skor * 100).toStringAsFixed(0)}% yakin',
              '${(data.skor * 100).toStringAsFixed(0)}% confident'),
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            '${formatWaktu(data.waktu)}'
            '${data.lahan.isEmpty ? '' : '\n${t('Lahan', 'Field')}: ${data.lahan}'}',
            style: TextStyle(color: p.teksRedup, height: 1.4),
          ),
          if (info != null) ...[
            const SizedBox(height: 16),
            Text(t('Ciri yang tampak', 'Visible signs'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(info.ciri, style: const TextStyle(height: 1.4)),
            const SizedBox(height: 12),
            Text(t('Yang bisa dilakukan', 'What you can do'),
                style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 3),
            Text(info.saran, style: const TextStyle(height: 1.4)),
          ],
          const SizedBox(height: 12),
          Text(
            t('Hasil ini bantuan awal, bukan diagnosis pasti.',
              'This result is first-step guidance, not a definitive diagnosis.'),
            style: TextStyle(color: p.teksRedup, fontSize: 12),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _hapus(context),
              icon: const Icon(Icons.delete_outline),
              label: Text(t('Hapus pemeriksaan ini', 'Delete this scan')),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
                foregroundColor: p.merah,
                side: BorderSide(color: p.merah),
                shape: const StadiumBorder(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}