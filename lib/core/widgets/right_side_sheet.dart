import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Displays a responsive right-side slide-over panel for forms and details.
/// On narrow/mobile screens, adapts cleanly to the viewport width.
Future<T?> showRightSideSheet<T>({
  required BuildContext context,
  required String title,
  required WidgetBuilder builder,
  double width = 520,
}) {
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: true,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: const Duration(milliseconds: 220),
    pageBuilder: (
      BuildContext dialogContext,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
    ) {
      final ThemeData theme = Theme.of(dialogContext);
      final double screenWidth = MediaQuery.sizeOf(dialogContext).width;
      final bool isFullScreen = screenWidth < 520;
      final double effectiveWidth =
          isFullScreen ? screenWidth : math.min(width, screenWidth);

      return Align(
        alignment: Alignment.centerRight,
        child: Material(
          elevation: 16,
          color: theme.colorScheme.surface,
          borderRadius: isFullScreen
              ? BorderRadius.zero
              : const BorderRadius.horizontal(left: Radius.circular(16)),
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            width: effectiveWidth,
            height: double.infinity,
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.fromLTRB(20, 14, 12, 14),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(
                          color: theme.colorScheme.outlineVariant
                              .withValues(alpha: 0.5),
                        ),
                      ),
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Builder(builder: builder),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    },
    transitionBuilder: (
      BuildContext context,
      Animation<double> animation,
      Animation<double> secondaryAnimation,
      Widget child,
    ) {
      final Animation<Offset> offset = Tween<Offset>(
        begin: const Offset(1, 0),
        end: Offset.zero,
      ).animate(
        CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
      );
      return SlideTransition(position: offset, child: child);
    },
  );
}
