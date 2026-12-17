import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:screen_retriever/screen_retriever.dart';
import 'package:snap_layouts/snap_layouts.dart';
import 'package:window_manager/window_manager.dart';

bool get isDesktopPlatform =>
    !kIsWeb &&
    switch (defaultTargetPlatform) {
      TargetPlatform.windows ||
      TargetPlatform.macOS ||
      TargetPlatform.linux => true,
      _ => false,
    };

bool get hasCustomWindowCaption =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.windows;

Future<void> initializeDesktopWindow({bool startMaximized = false}) async {
  if (!hasCustomWindowCaption) return;

  await windowManager.ensureInitialized();
  final display = await screenRetriever.getPrimaryDisplay();
  final workArea = display.visibleSize ?? display.size;
  final initialSize = Size(
    math.min(1280, workArea.width),
    math.min(720, workArea.height),
  );

  // The Windows runner shows the window after Flutter renders its first frame.
  await windowManager.waitUntilReadyToShow(
    WindowOptions(
      title: 'Licencias',
      titleBarStyle: TitleBarStyle.hidden,
      windowButtonVisibility: false,
      size: initialSize,
      minimumSize: Size(
        math.min(360, initialSize.width),
        math.min(440, initialSize.height),
      ),
    ),
  );
  final origin = display.visiblePosition ?? Offset.zero;
  await windowManager.setPosition(
    origin +
        Offset(
          (workArea.width - initialSize.width) / 2,
          (workArea.height - initialSize.height) / 2,
        ),
  );
  if (startMaximized) await windowManager.maximize();
}

Widget buildWindowDragArea(BuildContext _, Widget child) =>
    DragToMoveArea(child: child);

class DesktopWindowControls extends StatefulWidget {
  const DesktopWindowControls({super.key, this.height = 32});

  final double height;

  @override
  State<DesktopWindowControls> createState() => _DesktopWindowControlsState();
}

class _DesktopWindowControlsState extends State<DesktopWindowControls>
    with WindowListener, WidgetsBindingObserver {
  final _maximizeButtonKey = GlobalKey();
  bool _isMaximized = false;
  bool _receivedWindowState = false;
  bool _regionUpdateQueued = false;

  @override
  void initState() {
    super.initState();
    windowManager.addListener(this);
    WidgetsBinding.instance.addObserver(this);
    unawaited(_readInitialWindowState());
  }

  Future<void> _readInitialWindowState() async {
    final maximized = await windowManager.isMaximized();
    if (mounted && !_receivedWindowState) {
      setState(() => _isMaximized = maximized);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    windowManager.removeListener(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    _scheduleSnapRegionUpdate();

    return Row(
      key: ValueKey(brightness),
      mainAxisSize: MainAxisSize.min,
      children: [
        _captionButton(
          label: 'Minimizar ventana',
          activate: windowManager.minimize,
          child: WindowCaptionButton.minimize(
            brightness: brightness,
            onPressed: windowManager.minimize,
          ),
        ),
        _captionButton(
          key: _maximizeButtonKey,
          label: _isMaximized ? 'Restaurar ventana' : 'Maximizar ventana',
          activate: _toggleMaximized,
          child: _isMaximized
              ? SnapLayoutsButton.unmaximize(
                  brightness: brightness,
                  onPressed: _toggleMaximized,
                )
              : SnapLayoutsButton.maximize(
                  brightness: brightness,
                  onPressed: _toggleMaximized,
                ),
        ),
        _captionButton(
          label: 'Cerrar ventana',
          activate: windowManager.close,
          child: WindowCaptionButton.close(
            brightness: brightness,
            onPressed: windowManager.close,
          ),
        ),
      ],
    );
  }

  Widget _captionButton({
    Key? key,
    required String label,
    required VoidCallback activate,
    required Widget child,
  }) => SizedBox.square(
    key: key,
    dimension: widget.height,
    child: Semantics(
      button: true,
      label: label,
      onTap: activate,
      child: Tooltip(
        message: label,
        excludeFromSemantics: true,
        child: InkWell(
          excludeFromSemantics: true,
          hoverColor: Colors.transparent,
          highlightColor: Colors.transparent,
          splashFactory: NoSplash.splashFactory,
          onTap: activate,
          child: ExcludeSemantics(child: child),
        ),
      ),
    ),
  );

  Future<void> _toggleMaximized() =>
      _isMaximized ? windowManager.unmaximize() : windowManager.maximize();

  @override
  void onWindowMaximize() => _setMaximized(true);

  @override
  void onWindowUnmaximize() => _setMaximized(false);

  void _setMaximized(bool value) {
    _receivedWindowState = true;
    if (_isMaximized != value) setState(() => _isMaximized = value);
  }

  @override
  void didChangeMetrics() => _scheduleSnapRegionUpdate();

  @override
  void onWindowResize() => _scheduleSnapRegionUpdate();

  void _scheduleSnapRegionUpdate() {
    if (_regionUpdateQueued) return;
    _regionUpdateQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _regionUpdateQueued = false;
      if (!mounted) return;
      final buttonContext = _maximizeButtonKey.currentContext;
      final box = buttonContext?.findRenderObject();
      if (buttonContext == null || box is! RenderBox || !box.hasSize) return;

      final scale = MediaQuery.devicePixelRatioOf(buttonContext);
      final bounds = box.localToGlobal(Offset.zero) & box.size;
      unawaited(
        snapLayouts.updateSnapLayoutsRect(
          left: (bounds.left * scale).round(),
          top: (bounds.top * scale).round(),
          right: (bounds.right * scale).round(),
          bottom: (bounds.bottom * scale).round(),
        ),
      );
    });
    WidgetsBinding.instance.ensureVisualUpdate();
  }
}
