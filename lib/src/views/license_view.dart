import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/desktop_shell.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/src/clean_features/entities/license_entity.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../clean_features/dialogs/delete_license_dialog.dart';
import '../clean_features/entities/ctrl_response.dart';
import '../../core/app/consts.dart';
import '../../core/services/toast_service.dart';
import '../../inject_container.dart';
import '../controllers/licenses_controller.dart';

class LicenseView extends StatelessWidget {
  final LicenseEntity license;

  const LicenseView({super.key, required this.license});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    if (DesktopShell.sectionOf(context) != null) {
      return _buildDesktop(context, colors);
    }

    return Scaffold(
      appBar: AppBar(),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            SingleChildScrollView(
              child: Center(
                child: Column(
                  spacing: 10,
                  children: [
                    _image(256),
                    const Gap(10),
                    ..._information(),
                    _status(colors, colors.surface),
                    _usage(),
                    const Gap(100),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 10,
              child: IsselButton(
                text: "Eliminar",
                color: colors.error,
                onTap: () => deleteLicense(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDesktop(BuildContext context, ColorScheme colors) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 720;
            final padding = constraints.maxWidth < 600 ? 12.0 : 24.0;
            return Padding(
              padding: EdgeInsets.symmetric(horizontal: padding),
              child: Align(
                alignment: Alignment.topCenter,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 960),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          license.company,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      Expanded(
                        child: LayoutBuilder(
                          builder: (context, viewport) => SingleChildScrollView(
                            padding: EdgeInsets.symmetric(vertical: padding),
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                minHeight: wide
                                    ? (viewport.maxHeight - 2 * padding).clamp(
                                        0.0,
                                        double.infinity,
                                      )
                                    : 0,
                              ),
                              child: Align(
                                alignment: wide
                                    ? Alignment.center
                                    : Alignment.topCenter,
                                child: _desktopCard(context, colors, wide),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _desktopCard(BuildContext context, ColorScheme colors, bool wide) {
    final identity = SizedBox(
      width: 180,
      child: Column(
        spacing: 16,
        children: [
          _image(128, color: colors.surfaceContainer),
          _status(colors, colors.surfaceContainer),
        ],
      ),
    );
    final data = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        ..._information(
          backColor: colors.surfaceContainer,
          includeCompany: false,
        ),
        _usage(backColor: colors.surfaceContainer, valueColor: colors.surface),
      ],
    );

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      child: Padding(
        padding: EdgeInsets.all(wide ? 24 : 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            if (wide)
              Row(
                spacing: 24,
                children: [
                  identity,
                  Expanded(child: data),
                ],
              )
            else ...[
              Center(child: identity),
              data,
            ],
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: SizedBox(
                width: wide ? 180 : double.infinity,
                child: IsselButton(
                  text: 'Eliminar licencia',
                  height: 48,
                  color: colors.error,
                  onTap: () => deleteLicense(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _image(double size, {Color? color}) => IsselAssetContainer(
    asset: AppAssets.key,
    network: license.url.isEmpty ? null : license.url,
    height: size,
    width: size,
    color: color,
  );

  List<Widget> _information({Color? backColor, bool includeCompany = true}) => [
    IsselInfoField2(
      icon: Icons.apps_outlined,
      label: license.system,
      backColor: backColor,
    ),
    if (includeCompany)
      IsselInfoField2(icon: Icons.business_outlined, label: license.company),
    IsselInfoField2(
      icon: Icons.web_asset_outlined,
      label: license.url,
      backColor: backColor,
    ),
    IsselInfoField2(
      icon: Icons.workspace_premium_outlined,
      label: license.license,
      backColor: backColor,
      copy: true,
      copied: () =>
          locator<ToastService>().success('Licencia copiada al portapapeles'),
    ),
    IsselInfoField2(
      icon: Icons.person_outline,
      label: license.responsablePersonName,
      backColor: backColor,
    ),
  ];

  Widget _status(ColorScheme colors, Color inactiveColor) => IsselPill(
    text: license.status ? 'Activada' : 'No activada',
    color: license.status ? colors.primary : inactiveColor,
    textColor: license.status ? colors.onPrimary : colors.outline,
    alignment: AlignmentDirectional.centerStart,
  );

  Widget _usage({Color? backColor, Color? valueColor}) => Row(
    spacing: 10,
    children: [
      Expanded(
        child: IsselInfoField(
          title: 'Límite',
          value: license.limit.toString(),
          backColor: backColor,
          valueBackColor: valueColor,
        ),
      ),
      Expanded(
        child: IsselInfoField(
          title: 'Usos',
          value: license.uses.toString(),
          backColor: backColor,
          valueBackColor: valueColor,
        ),
      ),
    ],
  );

  Future<void> deleteLicense(BuildContext context) async {
    bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => DeleteLicenseDialog(item: license.license),
    );

    if (!context.mounted || result != true) return;

    final licensesController = context.read<LicensesController>();
    final overlay = context.loaderOverlay;
    overlay.show();
    final CtrlResponse ctrlResponse;
    try {
      ctrlResponse = await licensesController.deleteLicense(license);
    } finally {
      overlay.hide();
    }
    if (!context.mounted) return;

    final toastService = locator<ToastService>();
    if (ctrlResponse.success) {
      toastService.success("Licencia eliminada con éxito");
      locator<NavigationService>().goBack();
    } else {
      toastService.error(ctrlResponse.message!);
    }
  }
}
