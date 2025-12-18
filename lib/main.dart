import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:licenses/core/app/theme.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/inject_container.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:licenses/src/views/splash_view.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:toastification/toastification.dart';

import 'firebase_options.dart';
import 'src/controllers/authentication_controller.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await injectContainer();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => locator<AuthenticationController>(),),
        ChangeNotifierProvider(create: (context) => locator<LicensesController>(),)
      ],
      child: GlobalLoaderOverlay(
        child: ToastificationWrapper(
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Licencias',
            theme: lightTheme,
            navigatorKey: locator<NavigationService>().navigatorKey,
            home: SplashView(),
          )
        ),
      )
    );
  }
}
