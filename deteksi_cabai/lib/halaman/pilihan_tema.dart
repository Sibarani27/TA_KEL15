import 'package:flutter/material.dart';
import '../bahasa.dart';
import '../tema.dart';

// Lembar pilihan tampilan (Sistem / Terang / Gelap).
// Dipanggil dari navigasi bawah.
void bukaPilihanTema(BuildContext context) {
  showModalBottomSheet(
    context: context,
    builder: (_) => ListenableBuilder(
      listenable: Listenable.merge([kontrolTema, kontrolBahasa]),
      builder: (context, _) {
        final mode = kontrolTema.value;
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                t('Tampilan', 'Appearance'),
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: Icon(Icons.phone_android),
                      label: Text(t('Sistem', 'System')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: Icon(Icons.light_mode_outlined),
                      label: Text(t('Terang', 'Light')),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: Icon(Icons.dark_mode_outlined),
                      label: Text(t('Gelap', 'Dark')),
                    ),
                  ],
                  selected: {mode},
                  onSelectionChanged: (s) => kontrolTema.atur(s.first),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                t('Sistem mengikuti pengaturan tema di HP-mu.', 'System follows your phone theme setting.'),
                style: TextStyle(
                  color: context.palet.teksRedup,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 22),
              Text(
                t('Bahasa', 'Language'),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: 'id',
                      icon: Icon(Icons.translate),
                      label: Text('Indonesia'),
                    ),
                    ButtonSegment(
                      value: 'en',
                      icon: Icon(Icons.language),
                      label: Text('English'),
                    ),
                  ],
                  selected: {kontrolBahasa.value},
                  onSelectionChanged: (s) => kontrolBahasa.atur(s.first),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}