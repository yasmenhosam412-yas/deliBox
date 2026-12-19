import 'package:flutter/widgets.dart';

/// Height of a bar drawn over the bottom of the shell, such as the floating nav.
///
/// Snackbars read this so they sit above that bar. Screens that already add the
/// same space to [MediaQuery] padding are not lifted a second time.
class BottomBarInset extends InheritedWidget {
  final double height;

  const BottomBarInset({
    super.key,
    required this.height,
    required super.child,
  });

  static double of(BuildContext context) {
    return context.findAncestorWidgetOfExactType<BottomBarInset>()?.height ?? 0;
  }

  @override
  bool updateShouldNotify(BottomBarInset oldWidget) => height != oldWidget.height;
}
