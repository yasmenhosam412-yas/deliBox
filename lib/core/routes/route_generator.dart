import 'package:delibox/features/home/data/repositories/home_repository.dart';
import 'package:delibox/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/address/logic/address_cubit.dart';
import '../../features/address/presentation/screens/address_details_screen.dart';
import '../../features/address/presentation/screens/address_screen.dart';
import '../../features/address/presentation/widgets/map_picker_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/custom_order/logic/custom_order_cubit.dart';
import '../../features/custom_order/presentation/screens/custom_order_screen.dart';
import '../../features/favorite/presentation/screens/favorite_screen.dart';
import '../../features/home/data/repositories/sub_category_repository.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/manager/sub_category_cubit.dart';
import '../../features/home/presentation/screens/hatly_services_screen.dart';

import '../../features/home/presentation/screens/sub_category_screen.dart';
import '../../features/home/widgets/main_layout.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/orders/logic/orders_cubit.dart';
import '../../features/orders/models/order_model.dart';
import '../../features/orders/presentation/screens/order_tracking_screen.dart';
import '../../features/orders/presentation/screens/orders_screen.dart';
import '../../features/orders/repositories/orders_repository.dart';
import '../../features/product_details/screens/product_details_screen.dart';
import '../../features/profile/logic/profile_cubit.dart';
import '../../features/profile/repositories/profile_repository.dart';
import '../../features/rating/logic/rating_cubit.dart';
import '../../features/rating/presentation/screens/rate_screen.dart';
import '../../features/store/logic/store_screen_cubit.dart';
import '../../features/store/repositories/store_screen_repository.dart';
import '../../features/store/store_screen.dart';
import '../../features/update_profile/screens/update_profile_screen.dart';
import '../../features/update_profile/widgets/wallet_screen.dart';
import '../../service/api/api_service.dart';
import '../network/dio_client.dart';
import 'routes.dart';

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case Routes.login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case Routes.otp:
        final args = settings.arguments;
        if (args is String) {
          return MaterialPageRoute(
            builder: (_) => OtpScreen(phoneNumber: args),
          );
        }
        return _errorRoute();

      case Routes.home:
        final AddressCubit? passedAddressCubit =
            settings.arguments is AddressCubit
            ? settings.arguments as AddressCubit
            : null;

        return MaterialPageRoute(
          builder: (_) => MultiBlocProvider(
            providers: [
              BlocProvider(
                create: (context) =>
                    HomeCubit(HomeRepository(ApiService(DioClient().dio)))
                      ..getServices(),
              ),
              BlocProvider(
                create: (context) =>
                    ProfileCubit(ProfileRepository(ApiService(DioClient().dio)))
                      ..getProfileData(),
              ),
              // FavoriteCubit is provided app-wide in main.dart so favorites
              // stay in sync across home, store, and product screens.
              BlocProvider<AddressCubit>.value(
                value: passedAddressCubit ?? (AddressCubit()..fetchAddresses()),
              ),
            ],
            child: const MainLayout(),
          ),
        );

      case Routes.restaurantDetails:
        final argument = settings.arguments;

        if (argument is Map<String, dynamic>) {
          final String categoryTitle = argument['categoryTitle'] ?? '';
          final String serviceId = argument['serviceId'] ?? '';

          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (context) => SubCategoryCubit(
                SubCategoryRepository(ApiService(DioClient().dio)),
              )..fetchStores(serviceId),
              child: SubCategoryScreen(
                categoryTitle: categoryTitle,
                serviceId: serviceId,
              ),
            ),
          );
        }
        return _errorRoute();

      case Routes.address:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => AddressCubit()..fetchAddresses(),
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

      case Routes.rate:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => RatingCubit(),
            child: const RateScreen(),
          ),
        );

      case Routes.mapPicker:
        return MaterialPageRoute(builder: (_) => const MapPickerScreen());

      case Routes.addressDetails:
        final args = settings.arguments;
        if (args is Map<String, dynamic> && args['cubit'] is AddressCubit) {
          final double lat = args['latitude'] ?? 0.0;
          final double lng = args['longitude'] ?? 0.0;
          final String phone = args['phoneNumber'] ?? '';

          return MaterialPageRoute(
            builder: (_) => BlocProvider.value(
              value: args['cubit'] as AddressCubit,
              child: AddressDetailsScreen(
                latitude: lat,
                longitude: lng,
                phoneNumber: phone,
              ),
            ),
          );
        }
        return _errorRoute();

      case Routes.store:
        final args = settings.arguments;

        if (args is Map<String, dynamic>) {
          final String serviceId = args['serviceId']?.toString() ?? '';
          final String storeId = args['storeId']?.toString() ?? '';
          final String storeName = args['storeName']?.toString() ?? '';

          return MaterialPageRoute(
            builder: (_) => BlocProvider(
              create: (context) => StoreScreenCubit(
                StoreScreenRepository(ApiService(DioClient().dio)),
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
        return MaterialPageRoute(builder: (_) => const HatlyServicesScreen());

      case Routes.profile:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) =>
                ProfileCubit(ProfileRepository(ApiService(DioClient().dio)))
                  ..getProfileData(),
            child: const ProfileScreen(),
          ),
        );

      case Routes.wallet:
        return MaterialPageRoute(
          builder: (_) => const WalletScreen(),
          settings: settings,
        );

      case Routes.updateProfile:
        final args = settings.arguments;
        String phoneNumber = '';
        ProfileCubit? passedCubit;

        if (args is Map<String, dynamic>) {
          phoneNumber = args['phoneNumber'] ?? '';
          passedCubit = args['cubit'] as ProfileCubit?;
        }

        return MaterialPageRoute(
          builder: (_) => BlocProvider.value(
            value:
                passedCubit ??
                ProfileCubit(ProfileRepository(ApiService(DioClient().dio))),
            child: UpdateProfileScreen(phoneNumber: phoneNumber),
          ),
        );

      case Routes.cart:
        // CartCubit is provided app-wide in main.dart.
        return MaterialPageRoute(builder: (_) => const CartScreen());

      case Routes.favorite:
        return MaterialPageRoute(
          builder: (_) => const FavoriteScreen(),
          settings: settings,
        );

      case Routes.notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
        );

      case Routes.orders:
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) =>
                OrdersCubit(OrdersRepository(ApiService(DioClient().dio)))
                  ..fetchOrders(),
            child: const OrdersScreen(),
          ),
        );

      case Routes.orderTracking:
        final args = settings.arguments;
        if (args is OrderModel) {
          return MaterialPageRoute(
            builder: (_) =>
                OrderTrackingScreen(orderId: args.id, initialOrder: args),
          );
        }
        if (args is int) {
          return MaterialPageRoute(
            builder: (_) => OrderTrackingScreen(orderId: args),
          );
        }
        return _errorRoute();

      case Routes.productDetails:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          final String serviceId = args['serviceId'] ?? '';
          final String storeId = args['storeId'] ?? '';
          final String productId = args['productId'] ?? '';

          return MaterialPageRoute(
            builder: (_) => ProductDetailsScreen(
              serviceId: serviceId,
              storeId: storeId,
              productId: productId,
            ),
          );
        }
        return _errorRoute();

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
