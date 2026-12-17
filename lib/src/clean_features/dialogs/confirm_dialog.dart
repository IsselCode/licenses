import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';

import 'vision_dialog.dart';

class ConfirmDialog extends StatefulWidget {
  const ConfirmDialog({
    super.key,
    required this.title,
    required this.icon,
    this.description,
    this.confirmLabel = 'Confirmar',
    this.cancelLabel = 'Cancelar',
    this.destructive = false,
    this.expectedText,
  });

  final String title;
  final IconData icon;
  final String? description;
  final String confirmLabel;
  final String cancelLabel;
  final bool destructive;
  final String? expectedText;

  @override
  State<ConfirmDialog> createState() => _ConfirmDialogState();
}

class _ConfirmDialogState extends State<ConfirmDialog> {
  String _enteredText = '';

  bool get _canConfirm =>
      widget.expectedText == null ||
      (_enteredText.isNotEmpty && _enteredText == widget.expectedText);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final expectedText = widget.expectedText;

    return VisionDialog(
      title: widget.title,
      icon: widget.icon,
      description: widget.description,
      destructive: widget.destructive,
      content: expectedText == null
          ? null
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Text.rich(
                  TextSpan(
                    text: 'Escribe ',
                    children: [
                      TextSpan(
                        text: expectedText,
                        style: TextStyle(
                          color: colors.error,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const TextSpan(text: ' para confirmar.'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                IsselTextFormField(
                  hintText: 'Confirmación',
                  fillColor: colors.surfaceContainer,
                  textInputAction: TextInputAction.done,
                  onChanged: (value) => setState(() => _enteredText = value),
                  onSubmitted: (_) => _confirm(),
                ),
              ],
            ),
      actionLabel: widget.confirmLabel,
      cancelLabel: widget.cancelLabel,
      actionEnabled: _canConfirm,
      onAction: _confirm,
      onCancel: () => Navigator.of(context).pop(false),
    );
  }

  void _confirm() {
    if (_canConfirm && ModalRoute.isCurrentOf(context) == true) {
      Navigator.of(context).pop(true);
    }
  }
}
