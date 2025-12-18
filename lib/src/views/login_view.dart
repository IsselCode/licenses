import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/src/clean_features/entities/ctrl_response.dart';
import 'package:licenses/core/services/navigation_service.dart';
import 'package:licenses/core/services/toast_service.dart';
import 'package:licenses/src/controllers/authentication_controller.dart';
import 'package:licenses/src/views/home_view.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../../core/app/consts.dart';
import '../../core/services/reg_exp_service.dart';
import '../../inject_container.dart';

class LoginView extends StatelessWidget {

  LoginView({super.key});

  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  final TextEditingController emailCtrl = TextEditingController();
  final TextEditingController passCtrl = TextEditingController();

  @override
  Widget build(BuildContext context) {
    // Tema
    ThemeData theme = Theme.of(context);
    TextTheme textTheme = theme.textTheme;
    ColorScheme colorScheme = theme.colorScheme;

    // Controladores

    // Servicios
    FormFieldValidationService formFieldValidationService = locator();

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: SizedBox(
            width: 273,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              spacing: 30,
              children: [

                //* logo
                Image.asset(AppAssets.logo, height: 192, width: 192,),
                
                //* Texto
                Text("Ingresar", style: textTheme.displayLarge,),

                // Formulario
                Form(
                  key: formKey,
                  child: Flex(
                    direction: Axis.vertical,
                    children: [
                      IsselTextFormField(
                        hintText: "Correo electrónico",
                        prefixIcon: Icons.email_outlined,
                        controller: emailCtrl,
                        validator: formFieldValidationService.email,
                      ),

                      const SizedBox(height: 20,),

                      IsselTextFormField(
                        hintText: "Contraseña",
                        prefixIcon: Icons.lock_outline,
                        controller: passCtrl,
                        obscureText: true,
                        validator: (value) {
                          if (value == null || value.isEmpty) return "Campo requerido";
                        },
                      ),

                      const SizedBox(height: 20,),

                      IsselButton(
                        text: "Ingresar",
                        onTap: () => validateForm(context),
                      ),
                    ],
                  ),
                ),

                //* Espacio Extra
                const SizedBox(height: 50,)

              ],
            ),
          ),
        ),
      )
    );
  }

  void validateForm(BuildContext context) async {

    if (!formKey.currentState!.validate()){
      return;
    }

    AuthenticationController authController = context.read();
    context.loaderOverlay.show();
    CtrlResponse response = await authController.signIn(emailCtrl.text, passCtrl.text);
    context.loaderOverlay.hide();

    if (response.success) {
      NavigationService navigationService = locator();
      navigationService.pushAndRemoveUntil(HomeView());
    } else {
      ToastService toastService = locator();
      toastService.error(response.message ?? "");
    }

  }

}
