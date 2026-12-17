import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';

import '../services/navigation_service.dart';
import 'consts.dart';
import 'desktop_window.dart';

class DesktopShell extends StatefulWidget {
  const DesktopShell({
    super.key,
    required this.navigation,
    required this.child,
    this.config = const IsselDesktopConfig(),
    this.nativeCaption = false,
    this.settings,
    this.systems,
  });

  final NavigationService navigation;
  final Widget child;
  final IsselDesktopConfig config;
  final bool nativeCaption;
  final Widget? settings;
  final Widget? systems;

  static TabSwitcherAlignStates? sectionOf(BuildContext context) {
    if (context.dependOnInheritedWidgetOfExactType<_DesktopScope>() == null) {
      return null;
    }
    return ModalRoute.settingsOf(context)?.arguments == AppPage.systems
        ? TabSwitcherAlignStates.right
        : TabSwitcherAlignStates.left;
  }

  @override
  State<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends State<DesktopShell> {
  static const _licenses = IsselNavigationItem(
    id: 'licenses',
    label: 'Licencias',
    icon: Icons.workspace_premium_outlined,
  );
  static const _systems = IsselNavigationItem(
    id: 'systems',
    label: 'Sistemas',
    icon: Icons.apps_outlined,
  );
  static const _settings = IsselNavigationItem(
    id: 'settings',
    label: 'Configuración',
    icon: Icons.settings_outlined,
  );

  // The Issel scaffold changes its layout tree between edge-to-edge and normal.
  final _contentKey = GlobalKey();
  bool? _wideSidebarOpen;
  bool _compactSidebarOpen = false;

  @override
  Widget build(BuildContext context) {
    return Overlay.wrap(
      child: ValueListenableBuilder(
        valueListenable: widget.navigation.topPage,
        builder: (context, route, child) {
          final splash = route.page == AppPage.splash;
          final detail = route.page == AppPage.licenseDetails;
          final signInSettings = route.page == AppPage.settings;
          final workspaceSettings = route.page == AppPage.workspaceSettings;
          final systemsOpen = route.page == AppPage.systems;
          final inWorkspace =
              route.page == AppPage.workspace ||
              detail ||
              workspaceSettings ||
              systemsOpen;
          final config = widget.config;
          final selected = workspaceSettings
              ? _settings
              : systemsOpen
              ? _systems
              : _licenses;

          return LayoutBuilder(
            builder: (context, constraints) {
              final compact = constraints.maxWidth < config.sidebarBreakpoint;
              final sidebarOpen =
                  inWorkspace &&
                  (compact ? _compactSidebarOpen : _wideSidebarOpen ?? true);
              final showBack = detail || signInSettings;
              final showMenu = inWorkspace && (!sidebarOpen || compact);

              return IsselDesktopScaffold(
                config: config,
                edgeToEdge: splash,
                sidebarOpen: sidebarOpen,
                onSidebarClose: route.dialogOpen
                    ? null
                    : () => _setSidebarOpen(compact, false),
                sidebar: inWorkspace
                    ? ExcludeFocus(
                        excluding: !sidebarOpen || route.dialogOpen,
                        child: IgnorePointer(
                          ignoring: !sidebarOpen || route.dialogOpen,
                          child: IsselNavigationPane(
                            width: config.sidebarWidth,
                            header: Image.asset(AppAssets.logoText, height: 48),
                            items: [
                              _licenses,
                              if (widget.systems != null) _systems,
                              if (widget.settings != null) _settings,
                            ],
                            selectedId: selected.id,
                            onSelected: _selectSection,
                          ),
                        ),
                      )
                    : null,
                caption: splash
                    ? const SizedBox.shrink()
                    : IsselDesktopCaption(
                        height: config.captionHeight,
                        backgroundColor: Theme.of(
                          context,
                        ).scaffoldBackgroundColor,
                        leading: showBack
                            ? IsselCaptionButton(
                                tooltip: 'Volver',
                                icon: const Icon(Icons.arrow_back),
                                size: config.captionHeight,
                                onPressed: route.dialogOpen
                                    ? null
                                    : () => widget
                                          .navigation
                                          .navigatorKey
                                          .currentState
                                          ?.maybePop(),
                              )
                            : showMenu
                            ? IsselCaptionButton(
                                tooltip: sidebarOpen
                                    ? 'Cerrar menú'
                                    : 'Abrir menú',
                                icon: Icon(
                                  sidebarOpen ? Icons.close : Icons.menu,
                                ),
                                size: config.captionHeight,
                                onPressed: route.dialogOpen
                                    ? null
                                    : () => _setSidebarOpen(
                                        compact,
                                        !sidebarOpen,
                                      ),
                              )
                            : null,
                        title: inWorkspace
                            ? IsselBreadcrumbs(
                                items: [
                                  IsselBreadcrumbItem(label: selected.label),
                                  if (detail)
                                    const IsselBreadcrumbItem(label: 'Detalle'),
                                ],
                              )
                            : Text(
                                signInSettings ? _settings.label : 'Licencias',
                              ),
                        actions: [
                          if (widget.settings case final settings?
                              when route.page == AppPage.signIn)
                            IsselCaptionButton(
                              icon: Icon(_settings.icon),
                              tooltip: _settings.label,
                              size: config.captionHeight,
                              onPressed: route.dialogOpen
                                  ? null
                                  : () => widget.navigation.openSettings(
                                      settings,
                                    ),
                            ),
                        ],
                        dragAreaBuilder: widget.nativeCaption
                            ? buildWindowDragArea
                            : null,
                        windowControls: widget.nativeCaption
                            ? DesktopWindowControls(
                                height: config.captionHeight,
                              )
                            : null,
                      ),
                child: _DesktopScope(key: _contentKey, child: child!),
              );
            },
          );
        },
        child: widget.child,
      ),
    );
  }

  void _setSidebarOpen(bool compact, bool open) {
    setState(() {
      if (compact) {
        _compactSidebarOpen = open;
      } else {
        _wideSidebarOpen = open;
      }
    });
  }

  void _selectSection(String id) {
    if (id == _settings.id) {
      final settings = widget.settings;
      if (settings != null) widget.navigation.openSettings(settings);
    } else if (id == _systems.id) {
      final systems = widget.systems;
      if (systems != null) {
        widget.navigation.openWorkspaceSection(AppPage.systems, systems);
      }
    } else {
      widget.navigation.openWorkspaceSection(AppPage.workspace);
    }
  }
}

class _DesktopScope extends InheritedWidget {
  const _DesktopScope({super.key, required super.child});

  @override
  bool updateShouldNotify(_DesktopScope oldWidget) => false;
}
