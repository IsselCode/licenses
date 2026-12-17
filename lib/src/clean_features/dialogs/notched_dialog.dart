import 'package:flutter/material.dart';
import 'package:issel_code_widgets/issel_code_widgets.dart';

class NotchedDialog extends StatelessWidget {
  const NotchedDialog({super.key, required this.badge, required this.child});

  final Widget badge;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final desktop = context
        .findAncestorWidgetOfExactType<IsselDesktopScaffold>();
    final captionOffset = desktop != null && !desktop.edgeToEdge
        ? desktop.config.captionHeight / 2
        : 0.0;

    return Transform.translate(
      offset: Offset(0, -captionOffset),
      child: Dialog(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        clipBehavior: Clip.none,
        constraints: const BoxConstraints(maxWidth: 400),
        insetPadding: EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 32 + captionOffset,
        ),
        child: SizedBox(
          width: 400,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 48),
                child: SingleChildScrollView(
                  primary: false,
                  padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                  child: child,
                ),
              ),
              Positioned(
                top: -30,
                left: 0,
                right: 0,
                child: Center(
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      color: colors.surfaceContainer,
                      shape: BoxShape.circle,
                      border: Border.all(color: colors.surface, width: 6),
                    ),
                    child: Center(child: badge),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
