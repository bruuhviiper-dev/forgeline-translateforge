import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/common/app_state.dart';
import '../../core/theme/app_colors.dart';
import '../../data/translation_db.dart';
import '../../data/translation_record.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _inputCtrl = TextEditingController();
  String _result = '';
  bool _translating = false;
  String _sourceLang = 'en';
  String _targetLang = 'es';

  static const _langNames = {
    'en': 'English', 'es': 'Spanish', 'pt': 'Portuguese',
    'fr': 'French',  'de': 'German',  'it': 'Italian',
    'ja': 'Japanese','ko': 'Korean',  'zh': 'Chinese',
    'ar': 'Arabic',  'ru': 'Russian', 'hi': 'Hindi',
  };

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  Future<void> _translate() async {
    final text = _inputCtrl.text.trim();
    if (text.isEmpty) return;

    final appState  = context.read<AppState>();
    final purchase  = context.read<PurchaseService>();

    if (!purchase.isPro && !appState.canExport) {
      context.push('/paywall');
      return;
    }

    setState(() { _translating = true; _result = ''; });

    // Placeholder — real ML Kit call goes in Phase 3
    await Future.delayed(const Duration(milliseconds: 400));
    const translated = '[Translation coming in Phase 3 — ML Kit integration]';
    setState(() { _result = translated; _translating = false; });

    await appState.incrementOps();
    await TranslationDb.insert(TranslationRecord(
      sourceText: text, resultText: translated,
      sourceLang: _sourceLang, targetLang: _targetLang,
      createdAt: DateTime.now(),
    ));
  }

  void _swap() => setState(() {
    final tmp = _sourceLang;
    _sourceLang = _targetLang;
    _targetLang = tmp;
    if (_result.isNotEmpty) {
      _inputCtrl.text = _result;
      _result = '';
    }
  });

  @override
  Widget build(BuildContext context) {
    final scheme  = Theme.of(context).colorScheme;
    final appState  = context.watch<AppState>();
    final purchase  = context.watch<PurchaseService>();
    final isPro   = purchase.isPro;

    return Scaffold(
      appBar: AppBar(
        title: const Text('TranslateForge'),
        actions: [
          if (!isPro)
            TextButton(
              onPressed: () => context.push('/paywall'),
              child: Text('Pro', style: TextStyle(color: AppColors.forgePurple, fontWeight: FontWeight.w700)),
            ),
        ],
      ),
      body: Column(
        children: [
          if (!isPro)
            _UsageBar(ops: appState.dailyOps, limit: AppState.freeDailyLimit, onUpgrade: () => context.push('/paywall')),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Language selector row
                  Row(
                    children: [
                      Expanded(child: _LangChip(lang: _sourceLang, label: _langNames[_sourceLang] ?? _sourceLang, onTap: () => _pickLang(isSource: true))),
                      IconButton(icon: const Icon(Icons.swap_horiz_rounded), onPressed: _swap, color: AppColors.forgePurple),
                      Expanded(child: _LangChip(lang: _targetLang, label: _langNames[_targetLang] ?? _targetLang, onTap: () => _pickLang(isSource: false))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Input field
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_langNames[_sourceLang] ?? _sourceLang,
                              style: GoogleFonts.inter(fontSize: 12, color: scheme.secondary, fontWeight: FontWeight.w500)),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _inputCtrl,
                            maxLines: 6,
                            minLines: 4,
                            decoration: const InputDecoration(
                              hintText: 'Enter text to translate…',
                              border: InputBorder.none,
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                            ),
                            style: GoogleFonts.inter(fontSize: 16),
                          ),
                          Align(
                            alignment: Alignment.centerRight,
                            child: IconButton(
                              icon: const Icon(Icons.clear_rounded),
                              onPressed: () { _inputCtrl.clear(); setState(() => _result = ''); },
                              iconSize: 18,
                              color: scheme.secondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Translate button
                  FilledButton.icon(
                    onPressed: _translating ? null : _translate,
                    icon: _translating
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.translate_rounded),
                    label: Text(_translating ? 'Translating…' : 'Translate'),
                  ),
                  // Result
                  if (_result.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Card(
                      color: AppColors.forgePurpleLight,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(_langNames[_targetLang] ?? _targetLang,
                                style: GoogleFonts.inter(fontSize: 12, color: AppColors.forgePurpleDark, fontWeight: FontWeight.w500)),
                            const SizedBox(height: 6),
                            SelectableText(_result, style: GoogleFonts.inter(fontSize: 16, color: AppColors.ink)),
                            Align(
                              alignment: Alignment.centerRight,
                              child: IconButton(
                                icon: const Icon(Icons.copy_rounded, size: 18),
                                color: AppColors.forgePurple,
                                onPressed: () {
                                  Clipboard.setData(ClipboardData(text: _result));
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('Copied'), duration: Duration(seconds: 2)),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickLang({required bool isSource}) async {
    final pick = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => _LangPicker(selected: isSource ? _sourceLang : _targetLang, langs: _langNames),
    );
    if (pick != null) {
      setState(() {
        if (isSource) { _sourceLang = pick; }
        else { _targetLang = pick; }
        _result = '';
      });
    }
  }
}

class _UsageBar extends StatelessWidget {
  final int ops, limit;
  final VoidCallback onUpgrade;
  const _UsageBar({required this.ops, required this.limit, required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('$ops / $limit free translations today',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    LinearProgressIndicator(
                      value: ops / limit,
                      backgroundColor: Colors.grey.shade200,
                      color: AppColors.forgePurple,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              TextButton(
                onPressed: onUpgrade,
                child: Text('Upgrade', style: TextStyle(color: AppColors.forgePurple, fontWeight: FontWeight.w600)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LangChip extends StatelessWidget {
  final String lang, label;
  final VoidCallback onTap;
  const _LangChip({required this.lang, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(label, style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 14)),
            const SizedBox(width: 4),
            const Icon(Icons.expand_more_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}

class _LangPicker extends StatelessWidget {
  final String selected;
  final Map<String, String> langs;
  const _LangPicker({required this.selected, required this.langs});

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: [
        const SizedBox(height: 8),
        Center(child: Text('Select Language', style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16))),
        const SizedBox(height: 8),
        ...langs.entries.map((e) => ListTile(
          title: Text(e.value),
          trailing: e.key == selected ? const Icon(Icons.check_rounded, color: AppColors.forgePurple) : null,
          onTap: () => Navigator.of(context).pop(e.key),
        )),
        const SizedBox(height: 16),
      ],
    );
  }
}
