import 'package:flutter/material.dart';

import 'confirm_dialog.dart';

class DeleteSystemDialog extends StatelessWidget {
  const DeleteSystemDialog({super.key, required this.item});

  final String item;

  @override
  Widget build(BuildContext context) => ConfirmDialog(
    title: 'Eliminar sistema',
    icon: Icons.delete_outline,
    expectedText: item,
    confirmLabel: 'Eliminar',
    destructive: true,
  );
}
