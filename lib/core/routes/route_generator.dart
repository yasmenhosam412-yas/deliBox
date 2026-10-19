import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/address/logic/address_cubit.dart';
import '../../features/address/presentation/screens/address_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/custom_order/logic/custom_order_cubit.dart';
import '../../features/custom_order/presentation/screens/custom_order_screen.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/presentation/screens/home_screen.dart';

import '../resources/color_manager.dart';
import 'routes.dart';

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {


      case Routes.login:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        );


      case Routes.otp:
        final args = settings.arguments;

        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => OtpScreen(phoneNumber: args),
          );
        }
        return _errorRoute();


      case Routes.home:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => HomeCubit(),
            child: const HomeScreen(),
          ),
        );


      case Routes.address:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AddressCubit(),
            child: const AddressScreen(),
          ),
        );

      case Routes.customOrder:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => CustomOrderCubit(),
            child: const CustomOrderScreen(),
          ),
        );
      case Routes.restaurantDetails:
        final restaurantName = settings.arguments as String;
        return MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: Text(restaurantName), backgroundColor: ColorManager.gradientLight),
            body: Center(child: Text("مرحباً بك في صفحة $restaurantName الحقيقية (قيد التطوير الأسبوع القادم)")),
          ),
        );


      default:
        return _errorRoute();
    }
  }


  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (_) => const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Text(
            "خطأ في التنقل! الشاشة غير موجودة",
            style: TextStyle(color: Colors.white, fontSize: 18),
          ),
        ),
      ),
    );
  }
}
