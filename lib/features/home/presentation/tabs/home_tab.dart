import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/routes/route_generator.dart';
import '../../../../core/routes/routes.dart';
import '../screens/home_screen.dart';

/// Keeps the floating nav clearance inside each route. The [Navigator] key
/// must not sit under this [MediaQuery], or moving the key deactivates it
/// while its dependents are still attached.
Route<dynamic> _withNavClearance(
  Route<dynamic> route,
  MediaQueryData media,
  double clearance,
) {
  final builder = _routeBuilder(route);
  if (builder == null) return route;
  return MaterialPageRoute<dynamic>(
    settings: route.settings,
    fullscreenDialog: route is PageRoute && route.fullscreenDialog,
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
        child: builder(context),
      );
    },
  );
}

WidgetBuilder? _routeBuilder(Route<dynamic> route) {
  try {
    final value = (route as dynamic).builder;
    if (value is WidgetBuilder) return value;
  } catch (_) {}
  return null;
}

/// Home tab hosts its own navigator so store/product screens stay above the
/// floating nav bar (shopping flow never covers the bottom tabs).
class HomeTab extends StatefulWidget {
  const HomeTab({super.key});

  /// The navigator that is currently on screen. A new home route must not
  /// reuse the previous key while the old tab is still mounted.
  static GlobalKey<NavigatorState>? _activeKey;

  /// Space reserved for [CustomFloatingNavBar] + system inset.
  static double navBarClearance(BuildContext context) =>
      110.h + MediaQuery.of(context).padding.bottom;

  /// True when [context] is a route on the home tab, under the floating bar.
  static bool covers(BuildContext context) {
    final nav = _activeKey?.currentState;
    return nav != null && Navigator.maybeOf(context) == nav;
  }

  static bool get canPop => _activeKey?.currentState?.canPop() ?? false;

  static void popToRoot() {
    _activeKey?.currentState?.popUntil((route) => route.isFirst);
  }

  static Future<bool> maybePop() async {
    final nav = _activeKey?.currentState;
    if (nav == null || !nav.canPop()) return false;
    return nav.maybePop();
  }

  @override
  State<HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    HomeTab._activeKey = _navigatorKey;
  }

  @override
  void dispose() {
    if (identical(HomeTab._activeKey, _navigatorKey)) {
      HomeTab._activeKey = null;
    }
    super.dispose();
  }

  bool _isHomeRoute(String? name) {
    return name == null ||
        name == Navigator.defaultRouteName ||
        name == '/' ||
        name == Routes.home;
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final clearance = 110.h;

    return Navigator(
      key: _navigatorKey,
      onGenerateInitialRoutes: (navigator, initialRoute) {
        return [
          _withNavClearance(
            MaterialPageRoute<dynamic>(
              settings: const RouteSettings(name: '/'),
              builder: (_) => const HomeScreen(),
            ),
            media,
            clearance,
          ),
        ];
      },
      onGenerateRoute: (settings) {
        final Route<dynamic> route = _isHomeRoute(settings.name)
            ? MaterialPageRoute<dynamic>(
                settings: const RouteSettings(name: '/'),
                builder: (_) => const HomeScreen(),
              )
            : RouteGenerator.getRoute(settings);
        return _withNavClearance(route, media, clearance);
      },
    );
  }
}
