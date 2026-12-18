import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/desktop_shell.dart';
import 'package:licenses/core/app/desktop_window.dart';
import 'package:licenses/core/app/theme.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/inject_container.dart';
import 'package:licenses/src/clean_features/dialogs/confirm_dialog.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:licenses/src/issel/presentation/controllers/app_issel_controller.dart';
import 'package:licenses/src/views/home_view.dart';
import 'package:licenses/src/views/settings_view.dart';
import 'package:licenses/src/views/splash_view.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';
import 'package:window_manager/window_manager.dart';

import 'firebase_options.dart';
import 'src/controllers/authentication_controller.dart';

import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.windows) {
    FirebaseFirestore.instance.settings = const Settings(
      persistenceEnabled: false,
    );
  }

  await injectContainer();
  final navigation = locator<NavigationService>();
  final issel = isDesktopPlatform
      ? await AppIsselController.load(
          navigation: IsselNavigationService(
            navigatorKey: navigation.navigatorKey,
          ),
        )
      : null;
  await initializeDesktopWindow(startMaximized: issel?.startMaximized ?? false);
  if (hasCustomWindowCaption) await windowManager.setPreventClose(true);

  runApp(MyApp(issel: issel));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.issel});

  final AppIsselController? issel;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WindowListener {
  bool _closingWindow = false;

  @override
  void initState() {
    super.initState();
    if (hasCustomWindowCaption) windowManager.addListener(this);
  }

  @override
  void dispose() {
    if (hasCustomWindowCaption) windowManager.removeListener(this);
    widget.issel?.dispose();
    super.dispose();
  }

  @override
  Future<void> onWindowClose() async {
    if (_closingWindow) return;
    _closingWindow = true;
    try {
      if (widget.issel?.confirmOnClose ?? false) {
        final navigator =
            locator<NavigationService>().navigatorKey.currentState;
        final routeContext = navigator?.overlay?.context;
        if (routeContext == null || !routeContext.mounted) return;
        final confirmed = await showDialog<bool>(
          context: routeContext,
          builder: (_) => const ConfirmDialog(
            title: 'Cerrar Licencias',
            description: '¿Quieres cerrar la aplicación?',
            icon: Icons.power_settings_new,
            confirmLabel: 'Cerrar aplicación',
          ),
        );
        if (!mounted || confirmed != true) return;
      }
      await windowManager.destroy();
    } finally {
      _closingWindow = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final navigation = locator<NavigationService>();
    final desktop = isDesktopPlatform;
    final issel = widget.issel;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (context) => locator<AuthenticationController>(),
        ),
        ChangeNotifierProvider(
          create: (context) => locator<LicensesController>(),
        ),
      ],
      child: ToastificationWrapper(
        child: AnimatedBuilder(
          animation: Listenable.merge([issel]),
          builder: (context, _) => MaterialApp(
            debugShowCheckedModeBanner: false,
            title: issel?.config.title ?? 'Licencias',
            theme: lightTheme,
            darkTheme: desktop ? darkTheme : null,
            themeMode: issel?.config.themeMode ?? ThemeMode.light,
            navigatorKey: navigation.navigatorKey,
            navigatorObservers: [if (desktop) navigation],
            onGenerateRoute: (settings) {
              if (settings.name != Navigator.defaultRouteName) return null;
              return MaterialPageRoute<void>(
                settings: RouteSettings(
                  name: settings.name,
                  arguments: AppPage.splash,
                ),
                builder: (_) => const SplashView(),
              );
            },
            builder: (context, child) {
              final content = GlobalLoaderOverlay(
                overlayWidgetBuilder: (_) => Center(
                  child: Semantics(
                    label: 'Cargando',
                    child: IsselCircularProgressIndicator(),
                  ),
                ),
                child: child!,
              );
              return desktop
                  ? DesktopShell(
                      navigation: navigation,
                      config:
                          issel?.config.desktop ?? const IsselDesktopConfig(),
                      nativeCaption: hasCustomWindowCaption,
                      systems: const HomeView(),
                      settings: issel == null
                          ? null
                          : SettingsView(controller: issel),
                      child: content,
                    )
                  : content;
            },
          ),
        ),
      ),
    );
  }
}
