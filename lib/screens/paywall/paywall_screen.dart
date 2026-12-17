import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/theme/app_colors.dart';

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final purchase = context.watch<PurchaseService>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('TranslateForge Pro'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.forgePurple,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.translate_rounded,
                    color: Colors.white, size: 36),
              ),
              const SizedBox(height: 20),
              Text('Unlock TranslateForge Pro',
                  style: GoogleFonts.inter(
                      fontSize: 24, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(
                'Remove the daily limit and translate as much as you want — 50+ languages, completely offline.',
                style: GoogleFonts.inter(
                    fontSize: 15,
                    color: scheme.secondary,
                    height: 1.5),
              ),
              const SizedBox(height: 24),
              _ProBenefit(icon: Icons.all_inclusive_rounded,
                  text: 'Unlimited translations — no daily cap'),
              _ProBenefit(icon: Icons.language_rounded,
                  text: '50+ languages available offline'),
              _ProBenefit(icon: Icons.history_rounded,
                  text: 'Full translation history — never lose a result'),
              _ProBenefit(icon: Icons.wifi_off_rounded,
                  text: '100% offline — your text never leaves your device'),
              const Spacer(),
              if (purchase.products.isEmpty) ...[
                Text(
                  'Connect to the internet to load pricing.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(
                      fontSize: 13, color: scheme.secondary),
                ),
              ] else ...[
                for (final p in purchase.products)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: FilledButton(
                      onPressed: () => purchase.purchase(p),
                      style: FilledButton.styleFrom(
                          backgroundColor: AppColors.forgePurple),
                      child: Text(
                        '${p.title} — ${p.price}',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => purchase.restore(),
                child: Text('Restore purchases',
                    style: GoogleFonts.inter(color: scheme.secondary)),
              ),
              Text(
                'Subscription auto-renews. Cancel anytime in Google Play.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                    fontSize: 11, color: scheme.secondary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProBenefit extends StatelessWidget {
  final IconData icon;
  final String text;
  const _ProBenefit({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Icon(icon, color: AppColors.forgePurple, size: 20),
        const SizedBox(width: 12),
        Expanded(
            child: Text(text,
                style: GoogleFonts.inter(fontSize: 14,
                    color: Theme.of(context).colorScheme.onSurface))),
      ]),
    );
  }
}
