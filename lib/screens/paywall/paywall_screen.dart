import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/theme/app_colors.dart';

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  String? _selectedId;

  static const _planOrder = [
    'translateforge_annual',
    'translateforge_weekly',
    'translateforge_monthly',
  ];

  void _selectDefault(List<ProductDetails> products) {
    if (_selectedId != null) return;
    for (final id in _planOrder) {
      if (products.any((p) => p.id == id)) {
        _selectedId = id;
        return;
      }
    }
    if (products.isNotEmpty) _selectedId = products.first.id;
  }

  String _planLabel(String id) {
    if (id.contains('annual'))  return 'Annual';
    if (id.contains('monthly')) return 'Monthly';
    if (id.contains('weekly'))  return 'Weekly';
    if (id.contains('lifetime')) return 'Lifetime';
    return id;
  }

  bool _isAnchor(String id) => id.contains('annual');

  @override
  Widget build(BuildContext context) {
    final purchase = context.watch<PurchaseService>();
    final scheme   = Theme.of(context).colorScheme;

    final subs     = purchase.products.where((p) => !p.id.contains('lifetime')).toList()
      ..sort((a, b) => _planOrder.indexOf(a.id).compareTo(_planOrder.indexOf(b.id)));
    final lifetime = purchase.products.where((p) => p.id.contains('lifetime')).toList();

    if (subs.isNotEmpty) _selectDefault(subs);

    final selectedProduct = purchase.products
        .where((p) => p.id == _selectedId)
        .firstOrNull;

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
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Hero
              Center(
                child: Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.forgePurple,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Icon(Icons.translate_rounded, color: Colors.white, size: 36),
                ),
              ),
              const SizedBox(height: 16),
              Text('Unlock TranslateForge Pro',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              Text(
                'Unlimited translations, 50+ languages, 100% offline.',
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(fontSize: 14, color: scheme.secondary, height: 1.5),
              ),
              const SizedBox(height: 20),

              // Benefits
              _ProBenefit(icon: Icons.all_inclusive_rounded,  text: 'Unlimited translations — no daily cap'),
              _ProBenefit(icon: Icons.language_rounded,       text: '50+ languages available offline'),
              _ProBenefit(icon: Icons.history_rounded,        text: 'Full translation history'),
              _ProBenefit(icon: Icons.wifi_off_rounded,       text: '100% private — text never leaves your device'),

              const SizedBox(height: 24),

              // Plan selector
              if (purchase.products.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text(
                    'Connect to the internet to load pricing.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(fontSize: 13, color: scheme.secondary),
                  ),
                )
              else ...[
                // Subscription tiles
                ...subs.map((p) => _PlanTile(
                  product: p,
                  label: _planLabel(p.id),
                  isSelected: _selectedId == p.id,
                  isBestValue: _isAnchor(p.id),
                  onTap: () => setState(() => _selectedId = p.id),
                )),

                const SizedBox(height: 16),

                if (_selectedId != null && _isAnchor(_selectedId!) && selectedProduct != null) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.forgePurple.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.forgePurple.withValues(alpha: 0.4)),
                    ),
                    child: Text(
                      '7-day free trial, then ${selectedProduct.price}/year. '
                      'The subscription auto-renews at ${selectedProduct.price}/year '
                      'unless cancelled at least 24h before the renewal date. '
                      'Cancel anytime in Google Play before the trial ends to avoid charges.',
                      style: GoogleFonts.inter(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.forgePurple),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],

                // CTA button
                FilledButton(
                  onPressed: selectedProduct == null
                      ? null
                      : () => purchase.purchase(selectedProduct),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.forgePurple,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    selectedProduct == null
                        ? 'Select a plan'
                        : 'Start for ${selectedProduct.price}',
                    style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                ),

                const SizedBox(height: 10),
                Text(
                  'Subscription auto-renews. Cancel anytime in Google Play.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.inter(fontSize: 11, color: scheme.secondary),
                ),

                // Lifetime option
                if (lifetime.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 8),
                  Text('Or get lifetime access',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(fontSize: 13, color: scheme.secondary)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => purchase.purchase(lifetime.first),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.forgePurple,
                      side: BorderSide(color: AppColors.forgePurple),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    child: Text(
                      'Lifetime — ${lifetime.first.price}',
                      style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ],

              const SizedBox(height: 8),
              TextButton(
                onPressed: () => purchase.restore(),
                child: Text('Restore purchases',
                    style: GoogleFonts.inter(color: scheme.secondary)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PlanTile extends StatelessWidget {
  final ProductDetails product;
  final String label;
  final bool isSelected, isBestValue;
  final VoidCallback onTap;

  const _PlanTile({
    required this.product,
    required this.label,
    required this.isSelected,
    required this.isBestValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          border: Border.all(
            color: isSelected ? AppColors.forgePurple : Theme.of(context).colorScheme.outlineVariant,
            width: isSelected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isSelected ? AppColors.forgePurple.withValues(alpha: 0.06) : null,
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
              color: isSelected ? AppColors.forgePurple : Theme.of(context).colorScheme.outline,
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(label,
                          style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 15)),
                      if (isBestValue) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.forgePurple,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text('BEST VALUE',
                              style: GoogleFonts.inter(
                                  fontSize: 10, fontWeight: FontWeight.w700, color: Colors.white)),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            Text(product.price,
                style: GoogleFonts.inter(fontWeight: FontWeight.w700, fontSize: 15,
                    color: AppColors.forgePurple)),
          ],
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
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(children: [
        Icon(icon, color: AppColors.forgePurple, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Text(text,
            style: GoogleFonts.inter(fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface))),
      ]),
    );
  }
}
