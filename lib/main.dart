import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'core/common/app_state.dart';
import 'core/billing/purchase_service.dart';
import 'core/notifications/notification_service.dart';
import 'core/theme/app_theme.dart';
import 'navigation/app_router.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final appState = AppState();
  await appState.init();
  await NotificationService.init();
  runApp(TranslateForgeApp(appState: appState));
}

class TranslateForgeApp extends StatefulWidget {
  final AppState appState;
  const TranslateForgeApp({super.key, required this.appState});

  @override
  State<TranslateForgeApp> createState() => _TranslateForgeAppState();
}

class _TranslateForgeAppState extends State<TranslateForgeApp> {
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _router = AppRouter.build(widget.appState);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: widget.appState),
        ChangeNotifierProvider(create: (_) => PurchaseService()..init()),
      ],
      child: Consumer<AppState>(
        builder: (_, state, _) => MaterialApp.router(
          title: 'TranslateForge',
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: state.themeMode,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        ),
      ),
    );
  }
}
