import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';

import 'notched_dialog.dart';

class VisionDialog extends StatelessWidget {
  const VisionDialog({
    super.key,
    required this.title,
    required this.icon,
    this.description,
    this.content,
    this.actionLabel = 'Confirmar',
    this.cancelLabel = 'Cancelar',
    this.onAction,
    this.onCancel,
    this.destructive = false,
    this.actionEnabled = true,
  });

  final String title;
  final IconData icon;
  final String? description;
  final Widget? content;
  final String actionLabel;
  final String cancelLabel;
  final VoidCallback? onAction;
  final VoidCallback? onCancel;
  final bool destructive;
  final bool actionEnabled;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final actionHeight = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(48),
    );

    return NotchedDialog(
      badge: Icon(
        icon,
        size: 28,
        color: destructive ? colors.error : colors.primary,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 20,
        children: [
          Column(
            spacing: 8,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: theme.textTheme.titleLarge,
                  textAlign: TextAlign.center,
                ),
              ),
              if (description case final message?)
                Text(
                  message,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.outline,
                  ),
                  textAlign: TextAlign.center,
                ),
            ],
          ),
          ?content,
          if (onAction != null || onCancel != null)
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                if (onAction != null)
                  IsselButton(
                    text: actionLabel,
                    height: actionHeight,
                    color: destructive ? colors.error : null,
                    textColor: destructive ? colors.onError : null,
                    onTap: actionEnabled ? onAction : null,
                  ),
                if (onCancel != null)
                  IsselButton(
                    text: cancelLabel,
                    height: actionHeight,
                    color: Colors.transparent,
                    textColor: colors.onSurface,
                    onTap: onCancel,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}
