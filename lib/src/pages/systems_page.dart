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

  late Future<void> getSystems;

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
    TextTheme textTheme = theme.textTheme;
    Size size = MediaQuery.of(context).size;

    // Controllers
    LicensesController licensesController = context.watch();

    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "Sistemas Disponibles",
              style: textTheme.titleLarge,
            ),
            IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.onPrimary,
                ),
                onPressed: () => addNewSystem(context),
                icon: Icon(
                  Icons.add_outlined,
                  color: colorScheme.primary,
                )
            ),
          ],
        ),
        FutureBuilder(
          future: getSystems,
          builder: (context, snapshot) {

            if (snapshot.connectionState == ConnectionState.waiting){
              return Expanded(
                child: IsselShimmer(
                  width: double.infinity,
                  height: double.infinity,
                  delay: Duration(milliseconds: 10),
                ),
              );
            }

            if (licensesController.systems.length == 0) {
              return Expanded(child: Center(child: Text("No hay sistemas"),));
            }

            return Expanded(
              child: ListView.separated(
                itemCount: licensesController.systems.length,
                separatorBuilder: (context, index) => const Gap(10),
                itemBuilder: (context, index) {
                  SystemEntity system = licensesController.systems[index];
                  return ListTile(
                      title: Text(system.name),
                      contentPadding: EdgeInsets.zero,
                      trailing: IconButton(
                          onPressed: () => deleteSystem(system),
                          icon: Icon(
                            Icons.delete_outline_outlined,
                            color: Colors.red,
                            size: 16,
                          )
                      )
                  );
                },
              ),
            );

          },
        ),
      ],
    );
  }

  Future<void> addNewSystem(BuildContext context) async {
    String? result = await showDialog<String?>(
      context: context,
      builder: (context) => AddSystemDialog(),
    );

    LicensesController licensesController = context.read();

    if (result != null) {
      context.loaderOverlay.show();
      CtrlResponse ctrlResponse = await licensesController.addSystem(result);
      context.loaderOverlay.hide();
      ToastService toastService = locator();
      if (ctrlResponse.success) {
        toastService.success("$result creado con éxito");
      } else {
        toastService.error(ctrlResponse.message!);
      }
    }
  }

  Future<void> deleteSystem(SystemEntity system) async {
    bool? result = await showDialog<bool?>(
      context: context,
      builder: (context) => DeleteSystemDialog(item: system.name),
    );

    LicensesController licensesController = context.read();

    if (result != null && result) {
      context.loaderOverlay.show();
      CtrlResponse ctrlResponse = await licensesController.deleteSystem(system);
      context.loaderOverlay.hide();
      ToastService toastService = locator();
      if (ctrlResponse.success) {
        toastService.success("${system.name} eliminado con éxito");
      } else {
        toastService.error(ctrlResponse.message!);
      }
    }
  }
}
