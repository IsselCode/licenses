import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/core/app/desktop_shell.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/src/clean_features/entities/license_entity.dart';
import 'package:licenses/src/clean_features/inputs/add_new_license_input.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:licenses/src/views/license_view.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import '../clean_features/dialogs/add_license_dialog.dart';
import '../clean_features/entities/ctrl_response.dart';
import '../../core/app/consts.dart';
import '../../inject_container.dart';

class LicensesPage extends StatefulWidget {
  const LicensesPage({
    super.key,
    required this.searchController,
    required this.onSearch,
  });

  final TextEditingController searchController;
  final ValueChanged<String> onSearch;

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {
  static const _toolbarHeight = 48.0;

  late Future<CtrlResponse> getLicenses;

  @override
  void initState() {
    super.initState();
    LicensesController licensesController = context.read();
    getLicenses = licensesController.getLicenses();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    LicensesController licensesController = context.watch();

    return CustomMaterialIndicator(
      onRefresh: refreshLicenses,
      child: Column(
        spacing: 12,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(child: _buildSearchField(colorScheme)),
              IsselButton(
                text: 'Nuevo',
                width: 112,
                height: _toolbarHeight,
                onTap: addNewLicense,
              ),
            ],
          ),
          FutureBuilder(
            future: getLicenses,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting &&
                  licensesController.showedLicenses.isEmpty) {
                return Expanded(
                  child: IsselShimmer(
                    width: double.infinity,
                    height: double.infinity,
                  ),
                );
              }

              final licenses = licensesController.showedLicenses;
              if (licenses.isEmpty) {
                final message = snapshot.data?.message ?? 'No hay licencias';
                return Expanded(
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Text(message, textAlign: TextAlign.center),
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Expanded(
                child: ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  itemCount: licenses.length,
                  separatorBuilder: (context, index) => const Gap(10),
                  itemBuilder: (context, index) =>
                      _buildLicenseRow(context, licenses[index]),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildLicenseRow(BuildContext context, LicenseEntity license) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return IsselPill(
      color: colors.surfaceContainer,
      height: null,
      padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
      onTap: () => licenseInfo(license),
      widget: Row(
        spacing: 8,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: IsselAssetContainer(
              asset: AppAssets.key,
              network: license.url.isEmpty ? null : license.url,
              width: 36,
              height: 36,
            ),
          ),
          Expanded(
            child: Text(license.company, style: theme.textTheme.bodyLarge),
          ),
          IsselCaptionButton(
            icon: const Icon(Icons.copy_outlined),
            tooltip: 'Copiar licencia',
            size: 48,
            iconSize: 18,
            onPressed: () => copyLicense(license.license),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField(ColorScheme colors) {
    return Material(
      color: colors.surfaceContainer,
      borderRadius: BorderRadius.circular(10),
      child: Row(
        children: [
          Expanded(
            child: IsselTextFormField(
              controller: widget.searchController,
              hintText: 'Buscar por licencia',
              prefixIcon: Icons.search,
              fillColor: Colors.transparent,
              height: _toolbarHeight,
              textInputAction: TextInputAction.search,
              onSubmitted: widget.onSearch,
            ),
          ),
          ValueListenableBuilder<TextEditingValue>(
            valueListenable: widget.searchController,
            builder: (context, value, _) {
              if (value.text.isEmpty) return const SizedBox.shrink();

              return TextFieldTapRegion(
                child: IsselCaptionButton(
                  icon: const Icon(Icons.close),
                  tooltip: 'Limpiar búsqueda',
                  color: colors.outline,
                  size: _toolbarHeight,
                  onPressed: () {
                    widget.searchController.clear();
                    widget.onSearch('');
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Future<void> refreshLicenses() async {
    final request = context.read<LicensesController>().getLicenses(
      refresh: true,
    );
    setState(() => getLicenses = request);
    final response = await request;
    if (mounted && !response.success && response.message != null) {
      locator<ToastService>().error(response.message!);
    }
  }

  Future<void> addNewLicense() async {
    AddNewLicenseInput? result = await showDialog<AddNewLicenseInput>(
      context: context,
      builder: (context) => const AddLicenseDialog(),
    );

    if (!mounted || result == null) return;

    final licensesController = context.read<LicensesController>();
    final overlay = context.loaderOverlay;
    overlay.show();
    final CtrlResponse ctrlResponse;
    try {
      ctrlResponse = await licensesController.addLicense(result);
    } finally {
      overlay.hide();
    }
    if (!mounted) return;
    final toastService = locator<ToastService>();
    if (ctrlResponse.success) {
      toastService.success("Licencia creada con éxito");
    } else {
      toastService.error(ctrlResponse.message!);
    }
  }

  void licenseInfo(LicenseEntity license) {
    NavigationService navigationService = locator();
    navigationService.navigateTo(
      LicenseView(license: license),
      page: AppPage.licenseDetails,
      fade: DesktopShell.sectionOf(context) != null,
    );
  }

  Future<void> copyLicense(String license) async {
    await Clipboard.setData(ClipboardData(text: license));
    if (mounted) {
      locator<ToastService>().success("Licencia copiada al portapapeles");
    }
  }
}
