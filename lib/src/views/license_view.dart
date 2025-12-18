import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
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

  const LicenseView({
    super.key,
    required this.license
  });

  @override
  Widget build(BuildContext context) {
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
                    IsselAssetContainer(
                      asset: AppAssets.key,
                      network: license.url,
                      height: 256,
                      width: 256,
                    ),
                    const Gap(10),
                    IsselInfoField2(
                      icon: Icons.apps_outlined,
                      label: license.system
                    ),
                    IsselInfoField2(
                      icon: Icons.business_outlined,
                      label: license.company
                    ),
                    IsselInfoField2(
                      icon: Icons.web_asset_outlined,
                      label: license.url
                    ),
                    IsselInfoField2(
                      icon: Icons.workspace_premium_outlined,
                      label: license.license
                    ),
                    IsselInfoField2(
                      icon: Icons.person_outline,
                      label: license.responsablePersonName,
                    ),
                    IsselInfoField2(
                      icon: Icons.check_outlined,
                      label: license.status ? "Activada" : "No Activada",
                    ),
                    Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: IsselInfoField(
                              title: "limite",
                              value: license.limit.toString()
                          ),
                        ),
                        Expanded(
                          child: IsselInfoField(
                              title: "Usos",
                              value: license.uses.toString()
                          ),
                        ),
                      ],
                    ),
                    const Gap(100)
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
                color: Colors.red,
                onTap: () => deleteLicense(context),
              ),
            )
          ],
        ),
      ),
    );
  }

  Future<void> deleteLicense(BuildContext context) async {

    bool? result = await showDialog<bool?>(
      context: context,
      builder: (context) => DeleteLicenseDialog(item: license.license),
    );

    LicensesController licensesController = context.read();

    if (result != null && result) {
      context.loaderOverlay.show();
      CtrlResponse ctrlResponse = await licensesController.deleteLicense(license);
      context.loaderOverlay.hide();
      ToastService toastService = locator();
      if (ctrlResponse.success) {
        toastService.success("Licencia eliminada con éxito");
        NavigationService navigationService = locator();
        navigationService.goBack();
      } else {
        toastService.error(ctrlResponse.message!);
      }
    }
  }

}
