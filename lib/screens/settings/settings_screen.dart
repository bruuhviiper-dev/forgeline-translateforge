import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/common/app_state.dart';
import '../../core/billing/purchase_service.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/theme/app_colors.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final purchase = context.watch<PurchaseService>();
    final scheme   = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          if (purchase.isPro)
            _SectionCard(children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(color: AppColors.forgePurple, shape: BoxShape.circle),
                  child: const Icon(Icons.star_rounded, color: Colors.white, size: 18),
                ),
                title: Text('TranslateForge Pro', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                subtitle: Text('Unlimited translations • All languages', style: GoogleFonts.inter(fontSize: 12)),
              ),
            ])
          else
            _SectionCard(children: [
              ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(color: AppColors.forgePurpleLight, shape: BoxShape.circle),
                  child: Icon(Icons.star_outline_rounded, color: AppColors.forgePurpleDark, size: 18),
                ),
                title: Text('Upgrade to Pro', style: GoogleFonts.inter(fontWeight: FontWeight.w700)),
                subtitle: Text('Unlimited translations & all Pro features', style: GoogleFonts.inter(fontSize: 12)),
                trailing: FilledButton(
                  onPressed: () => context.push('/paywall'),
                  style: FilledButton.styleFrom(backgroundColor: AppColors.forgePurple, minimumSize: const Size(80, 36)),
                  child: const Text('Upgrade'),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.today_rounded),
                title: Text('Daily Usage', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
                trailing: Text(
                  '${appState.dailyOps} / ${AppState.freeDailyLimit}',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600, color: AppColors.forgePurple),
                ),
              ),
            ]),

          _SectionHeader(title: 'Notifications'),
          _SectionCard(children: [
            SwitchListTile(
              secondary: const Icon(Icons.notifications_rounded),
              title: Text('Daily reminder', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              subtitle: Text('Get a nudge every day at 9 AM', style: GoogleFonts.inter(fontSize: 12)),
              value: appState.notificationsEnabled,
              activeThumbColor: AppColors.forgePurple,
              onChanged: (v) async {
                await appState.setNotificationsEnabled(v);
                if (v) {
                  await NotificationService.scheduleDailyReminder();
                } else {
                  await NotificationService.cancelAll();
                }
              },
            ),
          ]),

          _SectionHeader(title: 'Display'),
          _SectionCard(children: [
            ListTile(
              leading: const Icon(Icons.brightness_6_rounded),
              title: Text('Theme', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              trailing: DropdownButton<ThemeMode>(
                value: appState.themeMode,
                underline: const SizedBox(),
                items: const [
                  DropdownMenuItem(value: ThemeMode.system, child: Text('System')),
                  DropdownMenuItem(value: ThemeMode.light,  child: Text('Light')),
                  DropdownMenuItem(value: ThemeMode.dark,   child: Text('Dark')),
                ],
                onChanged: (m) => appState.setThemeMode(m!),
              ),
            ),
          ]),

          _SectionHeader(title: 'More from Forgeline'),
          _SectionCard(children: [
            for (final app in _forgelineApps)
              ListTile(
                dense: true,
                leading: const Icon(Icons.apps_rounded, size: 20),
                title: Text(app, style: GoogleFonts.inter(fontSize: 14)),
                trailing: const Icon(Icons.open_in_new_rounded, size: 16),
                onTap: () {},
              ),
          ]),

          _SectionHeader(title: 'Support'),
          _SectionCard(children: [
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: Text('Privacy Policy', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.gavel_rounded),
              title: Text('Terms of Service', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              onTap: () {},
            ),
            ListTile(
              leading: const Icon(Icons.restore_rounded),
              title: Text('Restore Purchases', style: GoogleFonts.inter(fontWeight: FontWeight.w500)),
              onTap: () => context.read<PurchaseService>().restore(),
            ),
          ]),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Center(
              child: Text('TranslateForge v1.0.0 · Forgeline Labs',
                  style: GoogleFonts.inter(fontSize: 12, color: scheme.secondary)),
            ),
          ),
        ],
      ),
    );
  }

  static const _forgelineApps = [
    'ScanForge', 'QRForge', 'PDFForge', 'SignForge', 'MergeForge',
    'CompressForge', 'FormForge', 'ReceiptForge', 'WatermarkForge',
    'ConvertForge', 'PasswordForge', 'ImageForge', 'VideoForge', 'AudioForge',
  ];
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        child: Text(title,
            style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.secondary, letterSpacing: 0.5)),
      );
}

class _SectionCard extends StatelessWidget {
  final List<Widget> children;
  const _SectionCard({required this.children});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        child: Card(child: Column(children: children)),
      );
}
