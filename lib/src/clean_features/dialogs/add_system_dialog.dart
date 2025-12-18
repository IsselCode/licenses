import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import '../../../core/app/consts.dart';

class AddSystemDialog extends StatelessWidget {

  final TextEditingController nameCtrl = TextEditingController();
  final GlobalKey<FormState> form = GlobalKey<FormState>();

  AddSystemDialog({super.key});

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    TextTheme textTheme = theme.textTheme;
    ColorScheme colorScheme = theme.colorScheme;

    return Dialog(
      child: Container(
        width: 350,
        padding: EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(24)
        ),
        child: SingleChildScrollView(
          child: Form(
            key: form,
            child: Column(
              spacing: 25,
              mainAxisSize: MainAxisSize.min,
              children: [
                Flex(
                  direction: Axis.vertical,
                  spacing: 10,
                  children: [
                    //* Titulo
                    Text("Crear Sistema", style: textTheme.headlineMedium,),
                    Text("Ingresa el nombre de tu nuevo sistema", style: textTheme.bodyMedium,),
                    //* Description
                  ],
                ),
                //* Campo de texto
                IsselTextFormField(
                  controller: nameCtrl,
                  hintText: "Vision General",
                  prefixIcon: Icons.app_registration_outlined,
                  fillColor: theme.scaffoldBackgroundColor,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Esto no puede estar vacío.";
                  },
                ),
                //* Action Boxes
                IsselButton(
                  text: "Crear",
                  onTap: () {

                    if (!form.currentState!.validate()) {
                      return ;
                    }

                    Navigator.pop(context, nameCtrl.text.trim());
                  },
                ),
                //* Cancelar
                IsselButton(
                  color: Colors.transparent,
                  textColor: AppColors.grey,
                  text: "¡No, Gracias!",
                  onTap: () => Navigator.pop(context, null),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
