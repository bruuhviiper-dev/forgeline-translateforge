import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../data/translation_db.dart';
import '../../data/translation_record.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<TranslationRecord> _records = [];
  bool _favoritesOnly = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final records = await TranslationDb.getAll(favoritesOnly: _favoritesOnly);
    if (mounted) setState(() { _records = records; _loading = false; });
  }

  Future<void> _toggleFavorite(TranslationRecord rec) async {
    await TranslationDb.toggleFavorite(rec.id!, !rec.isFavorite);
    _load();
  }

  Future<void> _delete(TranslationRecord rec) async {
    await TranslationDb.delete(rec.id!);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('History'),
        actions: [
          IconButton(
            icon: Icon(_favoritesOnly ? Icons.star_rounded : Icons.star_outline_rounded,
                color: _favoritesOnly ? AppColors.forgePurple : null),
            tooltip: 'Favorites only',
            onPressed: () { setState(() => _favoritesOnly = !_favoritesOnly); _load(); },
          ),
          if (_records.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_rounded),
              tooltip: 'Clear all',
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Clear history?'),
                    content: const Text('This will delete all translations.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                      TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
                    ],
                  ),
                );
                if (ok == true) { await TranslationDb.clearAll(); _load(); }
              },
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _records.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.history_rounded, size: 64, color: scheme.secondary.withValues(alpha: 0.4)),
                      const SizedBox(height: 16),
                      Text(_favoritesOnly ? 'No favorites yet' : 'No translations yet',
                          style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text('Your translations will appear here.',
                          style: GoogleFonts.inter(fontSize: 14, color: scheme.secondary)),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  itemCount: _records.length,
                  separatorBuilder: (_, _) => const Divider(height: 1, indent: 16),
                  itemBuilder: (context, i) {
                    final rec = _records[i];
                    return _HistoryTile(
                      record: rec,
                      onFavorite: () => _toggleFavorite(rec),
                      onDelete: () => _delete(rec),
                    );
                  },
                ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final TranslationRecord record;
  final VoidCallback onFavorite;
  final VoidCallback onDelete;
  const _HistoryTile({required this.record, required this.onFavorite, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        color: scheme.error,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        child: const Icon(Icons.delete_rounded, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(record.sourceText, style: GoogleFonts.inter(fontWeight: FontWeight.w500, fontSize: 14),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(record.resultText, style: GoogleFonts.inter(fontSize: 13, color: AppColors.forgePurple),
            maxLines: 1, overflow: TextOverflow.ellipsis),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('${record.sourceLang}→${record.targetLang}',
                style: GoogleFonts.inter(fontSize: 11, color: scheme.secondary)),
            const SizedBox(width: 4),
            GestureDetector(
              onTap: onFavorite,
              child: Icon(
                record.isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
                color: record.isFavorite ? AppColors.forgePurple : scheme.secondary,
                size: 20,
              ),
            ),
          ],
        ),
        onTap: () {
          Clipboard.setData(ClipboardData(text: record.resultText));
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Copied to clipboard'), duration: Duration(seconds: 2)),
          );
        },
      ),
    );
  }
}
