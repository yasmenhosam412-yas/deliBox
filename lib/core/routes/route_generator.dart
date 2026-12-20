import 'package:delibox/features/favorite/logic/favorite_cubit.dart';
import 'package:delibox/features/home/data/repositories/home_repository.dart';
import 'package:delibox/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/address/logic/address_cubit.dart';
import '../../features/address/presentation/screens/address_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/otp_screen.dart';
import '../../features/custom_order/logic/custom_order_cubit.dart';
import '../../features/custom_order/presentation/screens/custom_order_screen.dart';
import '../../features/favorite/presentation/screens/favorite_screen.dart';
import '../../features/home/data/repositories/sub_category_repository.dart';
import '../../features/home/logic/home_cubit.dart';
import '../../features/home/manager/sub_category_cubit.dart';
import '../../features/budget_finder/presentation/screens/budget_finder_screen.dart';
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
import '../../features/product/presentation/screens/category_products_screen.dart';
import '../../features/store/store_screen.dart';
import '../../features/update_profile/screens/update_profile_screen.dart';
import '../../features/update_profile/widgets/wallet_screen.dart';
import '../../service/api/api_service.dart';
import '../network/dio_client.dart';
import 'routes.dart';

class RouteGenerator {
  static Route<dynamic> getRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/':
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
        AddressCubit? passedAddressCubit;
        if (settings.arguments is AddressCubit) {
          passedAddressCubit = settings.arguments as AddressCubit;
        } else if (settings.arguments is Map) {
          final cubitArg = (settings.arguments as Map)['addressCubit'];
          if (cubitArg is AddressCubit) {
            passedAddressCubit = cubitArg;
          }
        }

        return MaterialPageRoute(
          settings: settings,
          builder: (context) =>
              MultiBlocProvider(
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
              BlocProvider<FavoriteCubit>.value(
                value: context.read<FavoriteCubit>(),
              ),
              BlocProvider<AddressCubit>.value(
                value: passedAddressCubit ?? (AddressCubit()..fetchAddresses()),
              ),
            ],
            child: const MainLayout(),
          ),
        );

      case Routes.restaurantDetails:
        final argument = settings.arguments;
        if (argument is Map) {
          final args = Map<String, dynamic>.from(argument);
          final String categoryTitle = args['categoryTitle']?.toString() ?? '';
          final String serviceId = args['serviceId']?.toString() ?? '';
          final String categoryType = args['categoryType']?.toString() ?? '';

          return MaterialPageRoute(
            builder: (_) =>
                BlocProvider(
                  create: (context) =>
                  SubCategoryCubit(
                    SubCategoryRepository(ApiService(DioClient().dio)),
                  )
                    ..fetchStores(serviceId),
                  child: SubCategoryScreen(
                    categoryTitle: categoryTitle,
                    serviceId: serviceId,
                    categoryType: categoryType,
                  ),
                ),
          );
        }
        return _errorRoute();

      case Routes.profile:
        return MaterialPageRoute(
          builder: (_) =>
              BlocProvider(
                create: (context) =>
                ProfileCubit(ProfileRepository(ApiService(DioClient().dio)))
                  ..getProfileData(),
                child: const ProfileScreen(),
              ),
        );

      case Routes.updateProfile:
        final args = settings.arguments;
        String phoneNumber = '';
        ProfileCubit? profileCubit;
        Map<String, dynamic>? userData;
        var fromAuth = false;
        var allowSkip = false;

        if (args is Map<String, dynamic>) {
          phoneNumber = args['phoneNumber']?.toString() ?? '';
          fromAuth = args['fromAuth'] == true;
          allowSkip = args['allowSkip'] == true;
          final cubitArg = args['cubit'];
          if (cubitArg is ProfileCubit) {
            profileCubit = cubitArg;
          }
          final dataArg = args['userData'];
          if (dataArg is Map) {
            userData = Map<String, dynamic>.from(dataArg);
          }
        }

        // Reuse the existing ProfileCubit so update success refreshes the profile tab.
        final existingCubit = profileCubit;
        return MaterialPageRoute(
          builder: (_) {
            if (existingCubit != null) {
              return BlocProvider<ProfileCubit>.value(
                value: existingCubit,
                child: UpdateProfileScreen(
                  phoneNumber: phoneNumber,
                  initialUserData: userData,
                  fromAuth: fromAuth,
                  allowSkip: allowSkip,
                ),
              );
            }

            return BlocProvider(
              create: (_) =>
                  ProfileCubit(ProfileRepository(ApiService(DioClient().dio)))
                    ..getProfileData(),
              child: UpdateProfileScreen(
                phoneNumber: phoneNumber,
                initialUserData: userData,
                fromAuth: fromAuth,
                allowSkip: allowSkip,
              ),
            );
          },
        );

      case Routes.favorite:
        return MaterialPageRoute(
          builder: (_) => const FavoriteScreen(),
          settings: settings,
        );

      case Routes.hatlyServices:
        return MaterialPageRoute(
          builder: (_) => const HatlyServicesScreen(),
          settings: settings,
        );

      case Routes.budgetFinder:
        return MaterialPageRoute(
          builder: (_) => const BudgetFinderScreen(),
          settings: settings,
        );

      case Routes.store:
        final args = settings.arguments;
        if (args is Map) {
          final storeArgs = Map<String, dynamic>.from(args);
          final String serviceId = storeArgs['serviceId']?.toString() ?? '';
          final String storeId = storeArgs['storeId']?.toString() ?? '';
          final String storeName = storeArgs['storeName']?.toString() ?? '';

          return MaterialPageRoute(
            settings: settings,
            builder: (_) =>
                BlocProvider(
                  create: (context) =>
                  StoreScreenCubit(
                    StoreScreenRepository(ApiService(DioClient().dio)),
                  )
                    ..fetchStoreData(serviceId, storeId),
                  child: StoreScreen(
                    serviceId: serviceId,
                    storeId: storeId,
                    storeName: storeName,
                  ),
                ),
          );
        }
        return _errorRoute();

      case Routes.categoryProducts:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          final categoryIdRaw = args['categoryId'];
          final categoryId = categoryIdRaw is num
              ? categoryIdRaw.toInt()
              : int.tryParse(categoryIdRaw?.toString() ?? '') ?? 0;

          return MaterialPageRoute(
            settings: settings,
            builder: (_) => CategoryProductsScreen(
              serviceId: args['serviceId']?.toString() ?? '',
              storeId: args['storeId']?.toString() ?? '',
              categoryId: categoryId,
              categoryName: args['categoryName']?.toString() ?? 'المنتجات',
            ),
          );
        }
        return _errorRoute();

      case Routes.productDetails:
        final args = settings.arguments;
        if (args is Map<String, dynamic>) {
          return MaterialPageRoute(
            builder: (_) =>
                ProductDetailsScreen(
                  serviceId: args['serviceId'] ?? '',
                  storeId: args['storeId'] ?? '',
                  productId: args['productId'] ?? '',
                ),
          );
        }
        return _errorRoute();

      case Routes.notifications:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
        );

      case Routes.orders:
        return MaterialPageRoute(
          builder: (_) =>
              BlocProvider(
                create: (context) =>
                OrdersCubit(OrdersRepository(ApiService(DioClient().dio)))
                  ..fetchOrders(),
                child: const OrdersScreen(),
              ),
        );

      case Routes.orderTracking:
        final opened = _orderFromArguments(settings.arguments);
        if (opened == null || opened.id <= 0) return _errorRoute();
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => OrderTrackingScreen(
            orderId: opened.id,
            initialOrder: opened.order,
          ),
        );

      case Routes.address:
        final args = settings.arguments;
        final fromAuth = args is Map && args['fromAuth'] == true;
        final passedCubit = args is Map && args['cubit'] is AddressCubit
            ? args['cubit'] as AddressCubit
            : null;

        // fromAuth: keep cubit alive with `.value` so it can be handed to `/home`
        // without being closed when this route is removed.
        if (fromAuth && passedCubit == null) {
          final addressCubit = AddressCubit()..fetchAddresses();
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => BlocProvider<AddressCubit>.value(
              value: addressCubit,
              child: const AddressScreen(fromAuth: true),
            ),
          );
        }

        if (passedCubit != null) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => BlocProvider<AddressCubit>.value(
              value: passedCubit,
              child: AddressScreen(fromAuth: fromAuth),
            ),
          );
        }

        return MaterialPageRoute(
          settings: settings,
          builder: (_) => BlocProvider(
            create: (context) => AddressCubit()..fetchAddresses(),
            child: const AddressScreen(fromAuth: false),
          ),
        );

      case Routes.wallet:
        return MaterialPageRoute(builder: (_) => const WalletScreen());

      case Routes.customOrder:
        final customArgs = settings.arguments;
        final customMap = customArgs is Map
            ? Map<String, dynamic>.from(customArgs)
            : const <String, dynamic>{};
        final serviceTitle = customArgs is String
            ? customArgs
            : (customMap['title'] ?? customMap['serviceTitle'])?.toString();
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => CustomOrderCubit(
              serviceTitle: serviceTitle,
              serviceId: customMap['serviceId']?.toString(),
              storeId: customMap['storeId']?.toString(),
              description: customMap['description']?.toString(),
              storeType: customMap['storeType']?.toString(),
            ),
            child: const CustomOrderScreen(),
          ),
        );

      case Routes.rate:
        final args = settings.arguments;
        int orderId = 0;
        String? storeName;
        int? storeId;
        OrderModel? initialOrder;
        if (args is Map) {
          final id = args['orderId'] ?? args['order_id'];
          orderId = id is num
              ? id.toInt()
              : int.tryParse(id?.toString() ?? '') ?? 0;
          storeName = (args['storeName'] ?? args['store_name'])?.toString();
          final rawStore = args['storeId'] ?? args['store_id'];
          storeId = rawStore is num
              ? rawStore.toInt()
              : int.tryParse(rawStore?.toString() ?? '');
          if (args['order'] is OrderModel) {
            initialOrder = args['order'] as OrderModel;
            orderId = initialOrder.id;
            storeId ??= initialOrder.storeId;
          }
        }
        if (initialOrder?.isCustomOrder == true) {
          return MaterialPageRoute(
            settings: settings,
            builder: (_) => OrderTrackingScreen(
              orderId: orderId,
              initialOrder: initialOrder,
            ),
          );
        }
        return MaterialPageRoute(
          builder: (_) => BlocProvider(
            create: (context) => RatingCubit(
              orderId: orderId,
              storeName: storeName ?? initialOrder?.storeName,
              storeId: storeId,
              order: initialOrder,
            ),
            child: const RateScreen(),
          ),
          settings: settings,
        );

      default:
        return _errorRoute();
    }
  }

  static ({int id, OrderModel? order})? _orderFromArguments(Object? args) {
    if (args is OrderModel) return (id: args.id, order: args);

    int? id;
    if (args is int) {
      id = args;
    } else if (args is num) {
      id = args.toInt();
    } else if (args is String) {
      id = int.tryParse(args);
    } else if (args is Map) {
      final raw = args['orderId'] ?? args['id'] ?? args['order_id'];
      id = raw is num ? raw.toInt() : int.tryParse(raw?.toString() ?? '');
    }
    if (id == null || id <= 0) return null;
    return (id: id, order: null);
  }

  static Route<dynamic> _errorRoute() {
    return MaterialPageRoute(
      builder: (context) => Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else {
                Navigator.of(context).pushNamedAndRemoveUntil(
                  Routes.home,
                  (route) => false,
                );
              }
            },
          ),
        ),
        body: const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Text(
              'تعذر فتح الشاشة المطلوبة',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Color(0xFF1B4332),
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}