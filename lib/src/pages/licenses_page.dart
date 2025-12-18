import 'package:custom_refresh_indicator/custom_refresh_indicator.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:gap/gap.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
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
  const LicensesPage({super.key});

  @override
  State<LicensesPage> createState() => _LicensesPageState();
}

class _LicensesPageState extends State<LicensesPage> {


  late Future<void> getLicenses;

  @override
  void initState() {
    super.initState();
    LicensesController licensesController = context.read();
    getLicenses = licensesController.getLicenses();
  }

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;
    TextTheme textTheme = theme.textTheme;
    Size size = MediaQuery.of(context).size;

    LicensesController licensesController = context.watch();

    return CustomMaterialIndicator(
      onRefresh: () async {
        getLicenses = licensesController.getLicenses(refresh: true);
      },
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Licencias Activas",
                style: textTheme.titleLarge,
              ),
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: colorScheme.onPrimary,
                ),
                onPressed: addNewLicense,
                icon: Icon(
                  Icons.add_outlined,
                  color: colorScheme.primary,
                )
              )
            ],
          ),
          FutureBuilder(
            future: getLicenses,
            builder: (context, snapshot) {

              if (snapshot.connectionState == ConnectionState.waiting) {
                return Expanded(
                  child: IsselShimmer(
                    width: double.infinity,
                    height: double.infinity
                  ),
                );
              }

              return Expanded(
                child: ListView.separated(
                  itemCount: licensesController.showedLicenses.length,
                  separatorBuilder: (context, index) => const Gap(10),
                  itemBuilder: (context, index) {
                    LicenseEntity license = licensesController.showedLicenses[index];
                    return ListTile(
                      leading: Image.network(
                        'https://www.google.com/s2/favicons?sz=256&domain=${license.url}',
                        width: 50,
                        height: 50,
                      ),
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(license.company,),
                          Row(
                            spacing: 8,
                            children: [
                              Text(
                                license.license,
                                style: textTheme.bodyMedium?.copyWith(
                                    color: AppColors.grey
                                ),
                              ),
                              InkWell(
                                onTap: () => copyLicense(license.license),
                                child: const Icon(Icons.copy_outlined, size: 18),
                              )
                            ],
                          ),
                        ],
                      ),
                      contentPadding: EdgeInsets.all(0),
                      trailing: Material(
                        shape: CircleBorder(),
                        color: license.status ? colorScheme.primary : colorScheme.onPrimary,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(20), // para splash redondito
                          onTap: () => licenseInfo(license),
                          child: Padding(
                            padding: EdgeInsets.all(8), // área táctil un poco más grande
                            child: Icon(
                              Icons.arrow_forward_ios_outlined,
                              size: 16,
                              color: license.status ? colorScheme.onPrimary : colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              );

            },
          )
        ],
      ),
    );
  }

  Future<void> addNewLicense() async {
    AddNewLicenseInput? result = await showDialog<AddNewLicenseInput?>(
      context: context,
      builder: (context) => AddLicenseDialog(),
    );

    LicensesController licensesController = context.read();

    if (result != null) {
      context.loaderOverlay.show();
      CtrlResponse ctrlResponse = await licensesController.addLicense(result);
      context.loaderOverlay.hide();
      ToastService toastService = locator();
      if (ctrlResponse.success) {
        toastService.success("Licencia creada con éxito");
      } else {
        toastService.error(ctrlResponse.message!);
      }
    }

  }

  void licenseInfo(LicenseEntity license) {
    NavigationService navigationService = locator();
    navigationService.navigateTo(LicenseView(license: license));
  }

  Future<void> copyLicense(String license) async {
    Clipboard.setData(
      ClipboardData(text: license)
    );
    ToastService toastService = locator();
    toastService.success("Licencia copiada al portapapeles");
  }
}
