import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../core/translation/translator_service.dart';

class LanguagesScreen extends StatefulWidget {
  const LanguagesScreen({super.key});

  @override
  State<LanguagesScreen> createState() => _LanguagesScreenState();
}

class _LanguagesScreenState extends State<LanguagesScreen> {
  static const _all = <String, String>{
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

  final Map<String, bool> _downloaded = {};
  final Set<String> _downloading = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
  }

  Future<void> _refreshStatus() async {
    setState(() => _loading = true);
    for (final code in _all.keys) {
      _downloaded[code] = await TranslatorService.isDownloaded(code);
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _download(String code) async {
    setState(() => _downloading.add(code));
    try {
      await TranslatorService.downloadModel(code);
      _downloaded[code] = true;
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Download failed. Check your connection.')),
        );
      }
    } finally {
      if (mounted) setState(() => _downloading.remove(code));
    }
  }

  Future<void> _delete(String code) async {
    final name = _all[code] ?? code;
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Remove $name?'),
        content: const Text('You can re-download it anytime.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    );
    if (ok == true) {
      await TranslatorService.deleteModel(code);
      if (mounted) setState(() => _downloaded[code] = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final entries = _all.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Languages'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refreshStatus,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Text(
              'Download language packs to translate offline (~25 MB each). Tap a downloaded language to remove it.',
              style: GoogleFonts.inter(fontSize: 13, color: scheme.secondary),
            ),
          ),
          if (_loading)
            const Expanded(child: Center(child: CircularProgressIndicator()))
          else
            Expanded(
              child: ListView.separated(
                itemCount: entries.length,
                separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
                itemBuilder: (context, i) {
                  final code = entries[i].key;
                  final name = entries[i].value;
                  final isDownloaded = _downloaded[code] ?? false;
                  final isInProgress = _downloading.contains(code);

                  return ListTile(
                    leading: const Icon(Icons.language_rounded),
                    title: Text(name,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                    trailing: isInProgress
                        ? const SizedBox(
                            width: 20, height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : isDownloaded
                            ? GestureDetector(
                                onTap: () => _delete(code),
                                child: Row(mainAxisSize: MainAxisSize.min, children: [
                                  const Icon(Icons.check_circle_rounded,
                                      color: AppColors.forgePurple, size: 20),
                                  const SizedBox(width: 4),
                                  Text('Installed',
                                      style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: AppColors.forgePurple)),
                                ]),
                              )
                            : IconButton(
                                icon: const Icon(Icons.download_rounded),
                                color: AppColors.forgePurple,
                                tooltip: 'Download (~25 MB)',
                                onPressed: () => _download(code),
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
