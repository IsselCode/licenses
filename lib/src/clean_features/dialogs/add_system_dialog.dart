import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';

import 'vision_dialog.dart';

class AddSystemDialog extends StatefulWidget {
  const AddSystemDialog({super.key});

  @override
  State<AddSystemDialog> createState() => _AddSystemDialogState();
}

class _AddSystemDialogState extends State<AddSystemDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const fieldLabel = 'Nombre del sistema';

    return Form(
      key: _form,
      child: VisionDialog(
        title: 'Crear sistema',
        icon: Icons.app_registration_outlined,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 6,
          children: [
            ExcludeSemantics(
              child: Text(fieldLabel, style: theme.textTheme.bodyMedium),
            ),
            Semantics(
              label: fieldLabel,
              child: IsselTextFormField(
                controller: _name,
                hintText: '',
                autofocus: true,
                fillColor: theme.colorScheme.surfaceContainer,
                height: 52,
                textInputAction: TextInputAction.done,
                validator: (value) => value == null || value.trim().isEmpty
                    ? 'Ingresa un nombre.'
                    : null,
                onSubmitted: (_) => _submit(),
              ),
            ),
          ],
        ),
        actionLabel: 'Crear',
        onAction: _submit,
        onCancel: () => Navigator.of(context).pop(),
      ),
    );
  }

  void _submit() {
    if (ModalRoute.isCurrentOf(context) == true &&
        _form.currentState!.validate()) {
      Navigator.of(context).pop(_name.text.trim());
    }
  }
}
