import 'dart:async';

import 'package:delibox/features/cart/presentation/tabs/cart_tab.dart';
import 'package:delibox/features/favorite/presentation/tabs/favorite_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/routes/routes.dart';
import '../../../core/widgets/bottom_bar_inset.dart';
import '../../../core/widgets/custom_floating_nav_bar.dart';
import '../../../service/pending_rating_service.dart';
import '../../../service/socket_service.dart';
import '../../../service/unread_notifications_service.dart';
import '../../update_profile/profile_setup.dart';
import '../../cart/logic/cart_cubit.dart';
import '../../profile/presentation/tabs/profile_tab.dart';
import '../logic/home_cubit.dart';
import '../logic/home_state.dart';
import '../presentation/tabs/home_tab.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  static const int _cartTabIndex = 1;

  final Set<int> _visitedTabs = {0};
  StreamSubscription<AppNotification>? _ratingEventsSub;

  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().fetchCart(silent: true);
    UnreadNotificationsService.instance.start();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _promptProfileSetup();
      if (!mounted) return;
      await _promptPendingStoreRating();
    });
    _ratingEventsSub = NotificationSocketService().events.listen((event) {
      if (event.orderId == null || !event.isDelivered || event.isCustomOrder) {
        return;
      }
      PendingRatingService.instance.openRatingForDeliveredOrder(
        orderId: event.orderId!,
        storeId: event.storeId,
      );
    });
  }

  @override
  void dispose() {
    _ratingEventsSub?.cancel();
    super.dispose();
  }

  /// Opens complete-profile once when the name is still empty. Skip is allowed.
  Future<void> _promptProfileSetup() async {
    if (!mounted) return;
    try {
      final show = await ProfileSetup.shouldPrompt();
      if (!show || !mounted) return;
      await Navigator.pushNamed(
        context,
        Routes.updateProfile,
        arguments: const {'allowSkip': true},
      );
    } catch (_) {
      // Missing profile must not block home.
    }
  }

  /// If a delivered order was queued while away, open the rate screen.
  Future<void> _promptPendingStoreRating() async {
    if (!mounted) return;

    try {
      final pending = await PendingRatingService.instance.getPending();
      if (pending == null || !mounted) return;

      await PendingRatingService.instance.openRatingForDeliveredOrder(
        orderId: pending.orderId,
        storeName: pending.storeName,
        storeId: pending.storeId,
      );
    } catch (_) {
      // Silent — rating prompt must never block home.
    }
  }

  Widget _buildTab(int index) {
    switch (index) {
      case 0:
        return const HomeTab();
      case 1:
        return const CartTab();
      case 2:
        return const FavoriteTab();
      default:
        return const ProfileTab();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<HomeCubit, HomeState>(
      listenWhen: (previous, current) => current is HomeTabChanged,
      buildWhen: (previous, current) => current is HomeTabChanged,
      listener: (context, state) {
        if (state is! HomeTabChanged) return;

        final alreadyVisited = _visitedTabs.contains(state.index);
        if (state.index == _cartTabIndex && alreadyVisited) {
          context.read<CartCubit>().fetchCart(silent: true);
        }
      },
      builder: (context, state) {
        final cubit = BlocProvider.of<HomeCubit>(context);
        final currentIndex = cubit.currentIndex;
        _visitedTabs.add(currentIndex);

        // Never pop the root `/home` route — that leaves a black empty navigator.
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, _) async {
            if (didPop) return;
            // Nested shopping / favorites stacks first.
            if (currentIndex == 0 && await HomeTab.maybePop()) return;
            if (currentIndex == 2 && await FavoriteTab.maybePop()) return;
            if (currentIndex != 0) {
              cubit.changeTab(0);
              return;
            }
            SystemNavigator.pop();
          },
          child: BottomBarInset(
            height: 110.h,
            child: Scaffold(
              backgroundColor: const Color(0xFFFBFBFB),
              body: Stack(
                children: [
                  Positioned.fill(
                    child: IndexedStack(
                      index: currentIndex,
                      children: List.generate(
                        4,
                        (index) => _visitedTabs.contains(index)
                            ? _buildTab(index)
                            : const SizedBox.shrink(),
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: CustomFloatingNavBar(
                      homeCubit: cubit,
                      currentIndex: currentIndex,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
