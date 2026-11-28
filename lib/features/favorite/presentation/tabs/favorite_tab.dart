import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../screens/favorite_screen.dart';

Route<dynamic> _withNavClearance(
  MaterialPageRoute<dynamic> route,
  MediaQueryData media,
  double clearance,
) {
  return MaterialPageRoute<dynamic>(
    settings: route.settings,
    builder: (context) {
      return MediaQuery(
        data: media.copyWith(
          padding: media.padding.copyWith(
            bottom: media.padding.bottom + clearance,
          ),
          viewPadding: media.viewPadding.copyWith(
            bottom: media.viewPadding.bottom + clearance,
          ),
        ),
        child: route.builder(context),
      );
    },
  );
}

/// Nested navigator so product details opened from favorites stay above the
/// floating nav bar.
class FavoriteTab extends StatelessWidget {
  const FavoriteTab({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Future<bool> maybePop() async {
    final nav = navigatorKey.currentState;
    if (nav == null || !nav.canPop()) return false;
    return nav.maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final clearance = 110.h;

    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) {
        return _withNavClearance(
          MaterialPageRoute<dynamic>(
            settings: settings,
            builder: (_) => const FavoriteScreen(isTab: true),
          ),
          media,
          clearance,
        );
      },
    );
  }
}
