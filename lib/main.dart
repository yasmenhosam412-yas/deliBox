import 'package:delibox/service/socket_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shared_preferences/shared_preferences.dart';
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

  String? token = prefs.getString('auth_token');
  if (token != null) {
    NotificationSocketService().initNotificationSocket();
  }

  runApp(DeliBox(token: token));
}

class DeliBox extends StatelessWidget {
  final String? token;

  const DeliBox({super.key, this.token});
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
            title: 'DeliBox',
            debugShowCheckedModeBanner: false,
            initialRoute:token != null ? Routes.home :  Routes.login,
            onGenerateRoute: RouteGenerator.getRoute,
          ),
        );
      },
    );
  }
}
