import 'package:flutter/material.dart';

/// Global navigator so code outside the widget tree (e.g. a tapped system
/// notification) can open screens.
class AppNavigator {
  static final GlobalKey<NavigatorState> key = GlobalKey<NavigatorState>();

  static NavigatorState? get state => key.currentState;
}
