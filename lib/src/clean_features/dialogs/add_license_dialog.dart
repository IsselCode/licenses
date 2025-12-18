import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import 'package:licenses/src/clean_features/entities/system_entity.dart';
import 'package:licenses/src/clean_features/inputs/add_new_license_input.dart';
import 'package:licenses/src/controllers/licenses_controller.dart';
import 'package:provider/provider.dart';
import '../../../core/app/consts.dart';

class AddLicenseDialog extends StatefulWidget {


  AddLicenseDialog({super.key});

  @override
  State<AddLicenseDialog> createState() => _AddLicenseDialogState();
}

class _AddLicenseDialogState extends State<AddLicenseDialog> {


  late Future<void> getSystems;

  @override
  void initState() {
    super.initState();
    LicensesController licensesController = context.read();
    getSystems = licensesController.getSystems();
  }

  SystemEntity? systemEntity;
  final TextEditingController clientCtrl = TextEditingController();
  final TextEditingController pageCtrl = TextEditingController();
  final TextEditingController respCtrl = TextEditingController();
  int limit = 1;

  final GlobalKey<FormState> form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    ThemeData theme = Theme.of(context);
    TextTheme textTheme = theme.textTheme;
    ColorScheme colorScheme = theme.colorScheme;

    LicensesController licensesController = context.watch();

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
                //* Imagen
                IsselAssetContainer(
                  asset: AppAssets.key,
                  network: pageCtrl.text,
                  height: 84,
                  width: 84,
                ),

                Flex(
                  direction: Axis.vertical,
                  spacing: 10,
                  children: [
                    //* Titulo
                    Text("Crear", style: textTheme.headlineMedium,),
                    Text(
                      "¿Estas seguro que quieres remover esta base de datos?",
                      textAlign: TextAlign.center,
                    )
                    //* Description
                  ],
                ),

                // Formulario
                Flex(
                  spacing: 10,
                  direction: Axis.vertical,
                  children: [
                    FutureBuilder(
                      future: getSystems,
                      builder: (context, snapshot) {

                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return IsselShimmer(
                              width: double.infinity,
                              height: 60
                          );
                        }

                        return IsselDropdown2(
                          color: theme.scaffoldBackgroundColor,
                          height: 60,
                          items: licensesController.systems.map((e) {
                            return DropdownMenuItem(
                              value: e,
                              child: Text(e.name),
                            );
                          },).toList(),
                          value: systemEntity,
                          hintText: "Sistema",
                          onChanged: (value) {
                            systemEntity = value;
                            setState(() {});
                          },
                          validator: (value) {
                            if (value == null) return "Selecciona un sistema.";
                          },
                        );

                      },
                    ),

                    //* Cliente
                    IsselTextFormField(
                      controller: clientCtrl,
                      hintText: "Cliente",
                      prefixIcon: Icons.business_outlined,
                      fillColor: theme.scaffoldBackgroundColor,
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Esto no puede estar vacío.";
                      },
                    ),

                    //* Página Web
                    IsselTextFormField(
                      controller: pageCtrl,
                      hintText: "Página Web",
                      prefixIcon: Icons.web_outlined,
                      fillColor: theme.scaffoldBackgroundColor,
                      onChanged: (value) {
                        setState(() {});
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Esto no puede estar vacío.";
                      },
                    ),

                    //* Responsable
                    IsselTextFormField(
                      controller: respCtrl,
                      hintText: "Responsable",
                      prefixIcon: Icons.person_outline,
                      fillColor: theme.scaffoldBackgroundColor,
                      validator: (value) {
                        if (value == null || value.isEmpty) return "Esto no puede estar vacío.";
                      },
                    ),

                    // Limite
                    IsselStepperField(
                      backColor: theme.scaffoldBackgroundColor,
                      counterColor: colorScheme.surface,
                      title: "Limite",
                      minValue: 1,
                      maxValue: 99,
                      onChanged: (value) => limit = value,
                    )
                  ],
                ),


                //* Action Boxes
                IsselButton(
                  text: "Crear",
                  onTap: () {

                    if (!form.currentState!.validate()) {
                      return ;
                    }

                    AddNewLicenseInput input = AddNewLicenseInput(
                      url: pageCtrl.text,
                      responsablePersonName: respCtrl.text,
                      system: systemEntity!,
                      company: clientCtrl.text,
                      limit: limit
                    );

                    Navigator.pop(context, input);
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
