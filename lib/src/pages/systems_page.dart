import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/src/clean_features/entities/ctrl_response.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/src/clean_features/entities/system_entity.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../inject_container.dart';
import '../clean_features/dialogs/add_system_dialog.dart';
import '../clean_features/dialogs/delete_system_dialog.dart';

class SystemsPage extends StatefulWidget {
  const SystemsPage({super.key});

  @override
  State<SystemsPage> createState() => _SystemsPageState();
}

class _SystemsPageState extends State<SystemsPage> {
  late Future<CtrlResponse> getSystems;

  @override
  void initState() {
    super.initState();
    LicensesController licensesController = context.read();
    getSystems = licensesController.getSystems();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;

    // Controllers
    LicensesController licensesController = context.watch();

    return Column(
      spacing: 12,
      children: [
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: IsselButton(
            text: 'Nuevo',
            width: 112,
            height: 48,
            onTap: addNewSystem,
          ),
        ),
        FutureBuilder(
          future: getSystems,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Expanded(
                child: IsselShimmer(
                  width: double.infinity,
                  height: double.infinity,
                  delay: Duration(milliseconds: 10),
                ),
              );
            }

            if (licensesController.systems.isEmpty) {
              return Expanded(
                child: Center(
                  child: Text(
                    snapshot.data?.message ?? 'No hay sistemas',
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            }

            return Expanded(
              child: ListView.separated(
                itemCount: licensesController.systems.length,
                separatorBuilder: (context, index) => const Gap(10),
                itemBuilder: (context, index) {
                  SystemEntity system = licensesController.systems[index];
                  return IsselPill(
                    color: colorScheme.surfaceContainer,
                    height: null,
                    padding: const EdgeInsetsDirectional.fromSTEB(12, 4, 4, 4),
                    widget: Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: Text(
                            system.name,
                            style: theme.textTheme.bodyLarge,
                          ),
                        ),
                        IsselCaptionButton(
                          icon: const Icon(Icons.delete_outline),
                          tooltip: 'Eliminar sistema',
                          size: 48,
                          iconSize: 16,
                          color: colorScheme.error,
                          onPressed: () => deleteSystem(system),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Future<void> addNewSystem() async {
    String? result = await showDialog<String>(
      context: context,
      builder: (context) => const AddSystemDialog(),
    );

    if (!mounted || result == null) return;

    final licensesController = context.read<LicensesController>();
    final overlay = context.loaderOverlay;
    overlay.show();
    final CtrlResponse ctrlResponse;
    try {
      ctrlResponse = await licensesController.addSystem(result);
    } finally {
      overlay.hide();
    }
    if (!mounted) return;
    final toastService = locator<ToastService>();
    if (ctrlResponse.success) {
      toastService.success("$result creado con éxito");
    } else {
      toastService.error(ctrlResponse.message!);
    }
  }

  Future<void> deleteSystem(SystemEntity system) async {
    bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => DeleteSystemDialog(item: system.name),
    );

    if (!mounted || result != true) return;

    final licensesController = context.read<LicensesController>();
    final overlay = context.loaderOverlay;
    overlay.show();
    final CtrlResponse ctrlResponse;
    try {
      ctrlResponse = await licensesController.deleteSystem(system);
    } finally {
      overlay.hide();
    }
    if (!mounted) return;
    final toastService = locator<ToastService>();
    if (ctrlResponse.success) {
      toastService.success("${system.name} eliminado con éxito");
    } else {
      toastService.error(ctrlResponse.message!);
    }
  }
}
