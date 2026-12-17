import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:issel_code_widgets/issel_core.dart';

import '../../core/app/desktop_window.dart';
import '../../core/services/toast_service.dart';
import '../../inject_container.dart';
import '../issel/presentation/controllers/app_issel_controller.dart';

class SettingsView extends StatelessWidget {
  const SettingsView({super.key, required this.controller});

  final AppIsselController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, viewport) {
            final wide = viewport.maxWidth >= 720;
            final padding = wide ? 24.0 : 12.0;
            return SingleChildScrollView(
              padding: EdgeInsets.all(padding),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (viewport.maxHeight - 2 * padding).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Align(
                  alignment: wide ? Alignment.center : Alignment.topCenter,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 960),
                    child: Card(
                      color: colors.surface,
                      elevation: 0,
                      margin: EdgeInsets.zero,
                      child: Padding(
                        padding: EdgeInsets.all(wide ? 24 : 16),
                        child: ListenableBuilder(
                          listenable: controller,
                          builder: (context, _) => ExcludeFocus(
                            excluding: controller.isSaving,
                            child: AbsorbPointer(
                              absorbing: controller.isSaving,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                spacing: 16,
                                children: [
                                  _heading(context, 'Apariencia'),
                                  IsselThemeSelector(
                                    controller: controller.theme,
                                    onChanged: (value) => _save(
                                      context,
                                      controller.setThemeMode(value),
                                    ),
                                    descriptions: const {
                                      ThemeMode.system:
                                          'Usa el tema del sistema.',
                                      ThemeMode.light: 'Usa la paleta clara.',
                                      ThemeMode.dark: 'Usa la paleta oscura.',
                                    },
                                    wideBreakpoint: 700,
                                    previewHeight: 96,
                                  ),
                                  if (hasCustomWindowCaption) ...[
                                    const SizedBox(height: 4),
                                    _heading(context, 'Ventana'),
                                    _windowPreference(
                                      context,
                                      title: 'Iniciar maximizada',
                                      value: controller.startMaximized,
                                      onChanged: controller.setStartMaximized,
                                    ),
                                    _windowPreference(
                                      context,
                                      title: 'Confirmar al cerrar',
                                      value: controller.confirmOnClose,
                                      onChanged: controller.setConfirmOnClose,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String text) => Semantics(
    header: true,
    child: Text(text, style: Theme.of(context).textTheme.titleMedium),
  );

  Widget _windowPreference(
    BuildContext context, {
    required String title,
    required bool value,
    required Future<AppResult<void>> Function(bool) onChanged,
  }) {
    final colors = Theme.of(context).colorScheme;
    final textScaler = MediaQuery.textScalerOf(context);
    final height = (textScaler.scale(16) * 2 + 16).clamp(52.0, double.infinity);
    void change(bool enabled) => _save(context, onChanged(enabled));

    return Semantics(
      label: title,
      toggled: value,
      enabled: !controller.isSaving,
      onTap: controller.isSaving ? null : () => change(!value),
      excludeSemantics: true,
      child: IsselToggleField(
        title: title,
        value: value,
        height: height,
        width: (height * 0.65).clamp(60.0, double.infinity),
        backColor: colors.surfaceContainer,
        valueBackColor: colors.surface,
        onChanged: change,
      ),
    );
  }

  Future<void> _save(
    BuildContext context,
    Future<AppResult<void>> operation,
  ) async {
    final result = await operation;
    if (!context.mounted) return;
    if (result case AppError<void>(:final failure)) {
      locator<ToastService>().error(failure.message);
    }
  }
}
