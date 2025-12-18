import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';
import '../../../core/app/consts.dart';

class DeleteLicenseDialog extends StatefulWidget {

  final String item;


  DeleteLicenseDialog({
    super.key,
    required this.item,
  });

  @override
  State<DeleteLicenseDialog> createState() => _DeleteLicenseDialogState();
}

class _DeleteLicenseDialogState extends State<DeleteLicenseDialog> {
  final TextEditingController nameCtrl = TextEditingController();
  final GlobalKey<FormState> form = GlobalKey<FormState>();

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
                    Text(widget.item, style: textTheme.headlineMedium, maxLines: 1,),
                    Text(
                      "¿Estas seguro que quieres remover este elemento?",
                      style: textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                    //* Description
                  ],
                ),
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    text: "Por favor, escribe: ",
                      style: textTheme.bodyMedium,
                      children: [
                      TextSpan(
                        text: "'${widget.item}' ",
                        style: textTheme.bodyMedium?.copyWith(
                          color: Colors.red,
                          fontWeight: FontWeight.bold
                        )
                      ),
                      TextSpan(
                        text: "Para eliminar",
                        style: textTheme.bodyMedium
                      )
                    ]
                  ),
                ),
                //* Campo de texto
                IsselTextFormField(
                  onChanged: (value) {
                    setState(() {});
                  },
                  controller: nameCtrl,
                  hintText: widget.item,
                  prefixIcon: Icons.delete_outline_outlined,
                  fillColor: theme.scaffoldBackgroundColor,
                  validator: (value) {
                    if (value == null || value.isEmpty) return "Esto no puede estar vacío.";
                  },
                ),
                //* Action Boxes
                IsselButton(
                  text: "Eliminar",
                  color: Colors.red,
                  onTap: nameCtrl.text == widget.item ? () {

                    if (!form.currentState!.validate()) {
                      return ;
                    }

                    Navigator.pop(context, true);
                  } : null,
                ),
                //* Cancelar
                IsselButton(
                  color: Colors.transparent,
                  textColor: AppColors.grey,
                  text: "¡No, Gracias!",
                  onTap: () => Navigator.pop(context, false),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
