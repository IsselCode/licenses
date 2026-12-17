import 'package:flutter/material.dart';

import 'confirm_dialog.dart';

class DeleteLicenseDialog extends StatelessWidget {
  const DeleteLicenseDialog({super.key, required this.item});

  final String item;

  @override
  Widget build(BuildContext context) => ConfirmDialog(
    title: 'Eliminar licencia',
    icon: Icons.delete_outline,
    expectedText: item,
    confirmLabel: 'Eliminar',
    destructive: true,
  );
}
