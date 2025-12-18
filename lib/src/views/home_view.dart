import 'package:flutter/material.dart';
import 'package:gap/gap.dart';
import 'package:licenses/src/clean_features/entities/ctrl_response.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/src/clean_features/widgets/licenses_and_systems_widget.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:provider/provider.dart';
import '../../inject_container.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    ColorScheme colorScheme = theme.colorScheme;
    TextTheme textTheme = theme.textTheme;
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: colorScheme.primary,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Flex(
                crossAxisAlignment: CrossAxisAlignment.start,
                direction: Axis.vertical,
                children: [
                  Flex(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      direction: Axis.vertical,
                      spacing: 20,
                      children: [
                        Text(
                          "¡Bienvenido!",
                          style: textTheme.displayLarge?.copyWith(color: colorScheme.onPrimary),
                        ),
                        SizedBox(
                          width: size.width * 0.75,
                          child: Text(
                            "Gestiona y supervisa las licencias de todos tus sistemas.",
                            style: textTheme.titleMedium?.copyWith(color: colorScheme.onPrimary),
                          ),
                        )
                      ]
                  ),
                  const Gap(30),
                  // Busqueda
                  IsselTextFormField(
                    hintText: "Buscar por licencia",
                    prefixIcon: Icons.workspace_premium_outlined,
                    onSubmitted: (value) => onSearch(context, value),
                  ),
                ],
              ),
            ),
            const Gap(30),
            LicensesAndSystemsWidget()
          ],
        ),
      )
    );
  }

  Future<void> onSearch(BuildContext context, String value) async {
    LicensesController licensesController = context.read();
    CtrlResponse response = await licensesController.searchLicense(value);
    ToastService toastService = locator();
    if (response.success) {
      if (response.message != null) {
        toastService.success(response.message!);
      }
    }
    else {
      toastService.error(response.message!);
    }
  }

}
