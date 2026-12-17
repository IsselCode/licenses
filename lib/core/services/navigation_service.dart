import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

enum AppPage {
  public,
  splash,
  signIn,
  workspace,
  systems,
  licenseDetails,
  settings,
  workspaceSettings,
}

class NavigationService extends NavigatorObserver {
  NavigationService({AppPage initialPage = AppPage.public})
    : _currentPage = initialPage,
      _topPage = ValueNotifier((page: initialPage, dialogOpen: false));

  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  final ValueNotifier<({AppPage page, bool dialogOpen})> _topPage;
  AppPage _currentPage;
  Route<dynamic>? _topRoute;

  ValueListenable<({AppPage page, bool dialogOpen})> get topPage => _topPage;

  @override
  void didChangeTop(Route<dynamic> topRoute, Route<dynamic>? previousTopRoute) {
    _topRoute = topRoute;
    final dialogOpen = topRoute is PopupRoute;
    if (!dialogOpen) {
      final page = topRoute.settings.arguments;
      _currentPage = page is AppPage ? page : AppPage.public;
    }
    final next = (page: _currentPage, dialogOpen: dialogOpen);
    // Navigator can announce its initial route while the shell is building.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_topRoute == topRoute) _topPage.value = next;
    });
  }

  void navigateTo(
    Widget route, {
    AppPage page = AppPage.public,
    bool fade = false,
  }) {
    final navigator = navigatorKey.currentState;
    if (navigator == null) return;

    final settings = RouteSettings(
      name: route.runtimeType.toString(),
      arguments: page,
    );
    navigator.push(
      fade
          ? _fadeRoute(navigator.context, route, settings)
          : MaterialPageRoute<void>(builder: (_) => route, settings: settings),
    );
  }

  void pushReplacement(Widget route) {
    navigatorKey.currentState?.pushReplacement(
      MaterialPageRoute(
        builder: (context) => route,
        settings: RouteSettings(name: route.runtimeType.toString()),
      ),
    );
  }

  void pushAndRemoveUntil(Widget route, {AppPage page = AppPage.public}) {
    navigatorKey.currentState?.pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => route,
        settings: RouteSettings(
          name: route.runtimeType.toString(),
          arguments: page,
        ),
      ),
      (route) => false,
    );
  }

  void openSettings(Widget route) {
    if (_topRoute is PopupRoute) return;
    switch (_currentPage) {
      case AppPage.signIn:
        navigateTo(route, page: AppPage.settings);
      case AppPage.workspace:
      case AppPage.systems:
      case AppPage.licenseDetails:
        openWorkspaceSection(AppPage.workspaceSettings, route);
      case AppPage.public:
      case AppPage.splash:
      case AppPage.settings:
      case AppPage.workspaceSettings:
        break;
    }
  }

  void openWorkspaceSection(AppPage page, [Widget? destination]) {
    final navigator = navigatorKey.currentState;
    if (navigator == null || _topRoute is PopupRoute || _currentPage == page) {
      return;
    }
    if (destination == null) {
      returnToWorkspace();
      return;
    }

    navigator.pushAndRemoveUntil(
      _fadeRoute(
        navigator.context,
        destination,
        RouteSettings(
          name: destination.runtimeType.toString(),
          arguments: page,
        ),
      ),
      _isWorkspaceRoot,
    );
  }

  void returnToWorkspace() {
    navigatorKey.currentState?.popUntil(_isWorkspaceRoot);
  }

  static bool _isWorkspaceRoot(Route<dynamic> route) =>
      route.settings.arguments == AppPage.workspace || route.isFirst;

  void popUntilWidget(Type widgetType) {
    navigatorKey.currentState?.popUntil(
      (route) => route.settings.name == widgetType.toString(),
    );
  }

  void goBack() {
    navigatorKey.currentState?.pop();
  }

  static PageRouteBuilder<void> _fadeRoute(
    BuildContext context,
    Widget destination,
    RouteSettings settings,
  ) {
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: duration,
      reverseTransitionDuration: duration,
      pageBuilder: (_, _, _) => destination,
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: animation.drive(CurveTween(curve: Curves.easeInOutCubic)),
        child: child,
      ),
    );
  }
}
