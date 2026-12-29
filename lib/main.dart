import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'firebase_options.dart';
import 'routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'studio_ui/studio_ui_host.dart';
import 'studio_ui/studio_ui_theme.dart';
import 'providers/theme_provider.dart';
import 'services/notification_service.dart';

@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

  await NotificationService.initialize();

  runApp(const ProviderScope(child: UniVaultApp()));
}

class UniVaultApp extends ConsumerWidget {
  const UniVaultApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return StudioUiHost(
      product: 'univault',
      builder: (_, ui) => MaterialApp.router(
      title: 'UniVault',
      debugShowCheckedModeBanner: false,
      theme: applyStudioUiTheme(AppTheme.light, ui),
      darkTheme: applyStudioUiTheme(AppTheme.dark, ui),
      themeMode: themeMode,
      routerConfig: router,
      ),
    );
  }
}
