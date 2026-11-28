import 'package:delibox/service/local_notification_service.dart';
import 'package:delibox/service/socket_service.dart';
import 'core/routes/app_navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:upgrader/upgrader.dart';
import 'core/app_bloc_observer.dart';
import 'core/routes/route_generator.dart';
import 'core/routes/routes.dart';
import 'features/auth/logic/auth_cubit.dart';
import 'core/network/dio_client.dart';
import 'features/cart/logic/cart_cubit.dart';
import 'features/cart/repositories/cart_repository.dart';
import 'features/favorite/logic/favorite_cubit.dart';
import 'service/api/api_service.dart';

Future<void> main() async {
  Bloc.observer = AppBlocObserver();
  WidgetsFlutterBinding.ensureInitialized();

  SharedPreferences prefs = await SharedPreferences.getInstance();

  await LocalNotificationService().init();

  String? token = prefs.getString('auth_token');
  if (token != null) {
    NotificationSocketService().initNotificationSocket();
  }

  runApp(DeliBox(token: token));
}

class DeliBox extends StatefulWidget {
  final String? token;

  const DeliBox({super.key, this.token});

  @override
  State<DeliBox> createState() => _DeliBoxState();
}

class _DeliBoxState extends State<DeliBox> {
  String? get token => widget.token;

  final Upgrader _upgrader = Upgrader(
    languageCode: 'ar',
    messages: UpgraderMessages(code: 'ar'),
  );

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      LocalNotificationService().handleLaunchNotification();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(430, 932),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (context) => AuthCubit()),
            BlocProvider(create: (context) => FavoriteCubit()),
            BlocProvider(
              create: (context) =>
                  CartCubit(CartRepository(ApiService(DioClient().dio))),
            ),
          ],
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            title: 'DeliBox',
            debugShowCheckedModeBanner: false,
            locale: const Locale('ar'),
            supportedLocales: const [Locale('ar')],
            localizationsDelegates: const [
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return Directionality(
                textDirection: TextDirection.rtl,
                child: UpgradeAlert(
                  navigatorKey: AppNavigator.key,
                  upgrader: _upgrader,
                  child:
                      child ??
                      const ColoredBox(
                        color: Color(0xFFF8F9FA),
                        child: SizedBox.expand(),
                      ),
                ),
              );
            },
            initialRoute: token != null ? Routes.home : Routes.login,
            onGenerateRoute: RouteGenerator.getRoute,
            onGenerateInitialRoutes: (initialRoute) {
              return [
                RouteGenerator.getRoute(RouteSettings(name: initialRoute)),
              ];
            },
          ),
        );
      },
    );
  }
}
