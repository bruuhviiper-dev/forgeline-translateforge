import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';

class LanguagesScreen extends StatelessWidget {
  const LanguagesScreen({super.key});

  static const _all = {
    'en': 'English',    'es': 'Spanish',    'pt': 'Portuguese',
    'fr': 'French',     'de': 'German',     'it': 'Italian',
    'ja': 'Japanese',   'ko': 'Korean',     'zh': 'Chinese',
    'ar': 'Arabic',     'ru': 'Russian',    'hi': 'Hindi',
    'tr': 'Turkish',    'pl': 'Polish',     'nl': 'Dutch',
    'sv': 'Swedish',    'da': 'Danish',     'fi': 'Finnish',
    'nb': 'Norwegian',  'cs': 'Czech',      'ro': 'Romanian',
    'hu': 'Hungarian',  'uk': 'Ukrainian',  'bn': 'Bengali',
    'id': 'Indonesian', 'ms': 'Malay',      'th': 'Thai',
    'vi': 'Vietnamese', 'af': 'Afrikaans',  'sq': 'Albanian',
  };

  // Pre-bundled (Phase 3: will be populated from ML Kit)
  static const _bundled = {'en', 'es', 'pt'};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Languages')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Download language packs to translate offline. English, Spanish and Portuguese are pre-installed.',
              style: GoogleFonts.inter(fontSize: 13, color: Theme.of(context).colorScheme.secondary),
            ),
          ),
          Expanded(
            child: ListView.separated(
              itemCount: _all.length,
              separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
              itemBuilder: (context, i) {
                final entry = _all.entries.elementAt(i);
                final isBundled = _bundled.contains(entry.key);
                return ListTile(
                  leading: const Icon(Icons.language_rounded),
                  title: Text(entry.value, style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                  trailing: isBundled
                      ? Row(mainAxisSize: MainAxisSize.min, children: [
                          const Icon(Icons.check_circle_rounded, color: AppColors.forgePurple, size: 20),
                          const SizedBox(width: 4),
                          Text('Installed', style: GoogleFonts.inter(fontSize: 12, color: AppColors.forgePurple)),
                        ])
                      : IconButton(
                          icon: const Icon(Icons.download_rounded),
                          color: AppColors.forgePurple,
                          tooltip: 'Download (~20 MB)',
                          onPressed: () {
                            // Phase 3: ML Kit model download
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Language packs download coming soon.')),
                            );
                          },
                        ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
