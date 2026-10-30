import 'package:deli_box/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/address/logic/address_cubit.dart';
import '../../features/address/presentation/screens/address_details_screen.dart';
import '../../features/address/presentation/screens/address_screen.dart';
import '../../features/address/presentation/widgets/map_picker_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/custom_order/logic/custom_order_cubit.dart';
import '../../features/custom_order/presentation/screens/custom_order_screen.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/presentation/screens/hatly_services_screen.dart';
import '../../features/home/presentation/screens/main_layout.dart';
import '../../features/home/presentation/screens/sub_category_screen.dart';
import '../../features/product/presentation/screens/unified_products_screen.dart';
import '../../features/rating/logic/rating_cubit.dart';
import '../../features/rating/presentation/screens/rate_screen.dart';
import '../../features/store/store_screen.dart';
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
            child: const MainLayout(),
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
        final argument = settings.arguments;

        if (argument is Map<String, dynamic>) {
          final String categoryTitle = argument['categoryTitle'] ?? '';
          final int serviceId = argument['serviceId'] ?? 1;

          return MaterialPageRoute(
            builder: (_) => SubCategoryScreen(
              categoryTitle: categoryTitle,
              serviceId: serviceId,
            ),
          );
        } else if (argument == "مطاعم وكافيهات") {
          return MaterialPageRoute(
            builder: (_) => const SubCategoryScreen(
              categoryTitle: "مطاعم وكافيهات",
              serviceId: 1,
            ),
          );
        } else if (argument == "سوبر ماركت") {
          return MaterialPageRoute(
            builder: (_) => const SubCategoryScreen(
              categoryTitle: "سوبر ماركت",
              serviceId: 2,
            ),
          );
        } else {
          return MaterialPageRoute(
            builder: (_) => UnifiedProductsScreen(
              title: argument?.toString() ?? '',
              serviceId: '',
              storeId: '',
            ),
          );
        }

      case Routes.rate:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => RatingCubit(),
            child: const RateScreen(),
          ),
        );

      case Routes.mapPicker:
        return MaterialPageRoute(
          builder: (_) => const MapPickerScreen(),
        );

      case Routes.AddressDetails:
        final args = settings.arguments as Map<String, dynamic>;
        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value: args['cubit'] as AddressCubit,
            child: AddressDetailsScreen(
              latitude: args['latitude'],
              longitude: args['longitude'],
            ),
          ),
        );

      case Routes.store:
        final args = settings.arguments;

        int serviceId = 1;
        int storeId = 1;

        if (args is Map<String, dynamic>) {
          serviceId = args['serviceId'] ?? 1;
          storeId = args['storeId'] ?? 1;
        }

        return MaterialPageRoute(
          builder: (_) => StoreScreen(
             serviceId: serviceId,
            storeId: storeId, storeName:'',
          ),
        );



      case Routes.hatlyServices:
        return MaterialPageRoute(
          builder: (_) => const HatlyServicesScreen(),
        );

      case Routes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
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