import 'package:deli_box/features/profile/presentation/screens/profile_screen.dart';
import 'package:dio/dio.dart';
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
import '../../features/home/data/repositories/sub_category_repository.dart';
import '../../features/home/data/web_services/sub_category_api_service.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/manager/sub_category_cubit.dart';
import '../../features/home/presentation/screens/hatly_services_screen.dart';
import '../../features/home/presentation/screens/main_layout.dart';
import '../../features/home/presentation/screens/sub_category_screen.dart';
import '../../features/product/presentation/screens/unified_products_screen.dart';
import '../../features/profile/presentation/screens/wallet_screen.dart';
import '../../features/rating/logic/rating_cubit.dart';
import '../../features/rating/presentation/screens/rate_screen.dart';
import '../../features/store/logic/store_screen_cubit.dart';
import '../../features/store/repositories/store_screen_repository.dart';
import '../../features/store/store_screen.dart';
import '../../service/api/api_service.dart';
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
          final String serviceId = argument['serviceId'] ?? ''; // تم جعله String هنا

          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (context) => SubCategoryCubit(
                SubCategoryRepository(
                  SubCategoryApiService(),
                ),
              )..fetchStores(serviceId),
              child: SubCategoryScreen(
                categoryTitle: categoryTitle,
                serviceId:  serviceId, // تأكد أيضاً أن الـ SubCategoryScreen تستقبل String
              ),
            ),
          );
        }

        return _errorRoute();

        return _errorRoute();

        return _errorRoute();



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

      case Routes.store: // أو Routes.restaurantDetails
        final args = settings.arguments;

        if (args is Map<String, dynamic>) {
          // استخدام toString() يحل المشكلة فوراً سواء كانت القيمة int أو String
          final String serviceId = args['serviceId']?.toString() ?? '';
          final String storeId = args['storeId']?.toString() ?? '';
          final String storeName = args['storeName']?.toString() ?? '';

          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (context) => StoreScreenCubit(
                StoreScreenRepository(ApiService(Dio())),
              )..fetchStoreData(serviceId, storeId),
              child: StoreScreen(
                serviceId: serviceId,
                storeId: storeId,
                storeName: storeName,
              ),
            ),
          );
        }

        return _errorRoute();



      case Routes.hatlyServices:
        return MaterialPageRoute(
          builder: (_) => const HatlyServicesScreen(),
        );

      case Routes.profile:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
        );

      case Routes.wallet:
        return MaterialPageRoute(
          builder: (_) => const WalletScreen(),
          settings: settings,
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