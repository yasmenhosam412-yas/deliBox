import 'package:delibox/features/cart/presentation/tabs/cart_tab.dart';
import 'package:delibox/features/favorite/presentation/tabs/favorite_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../core/widgets/custom_floating_nav_bar.dart';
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

  @override
  void initState() {
    super.initState();
    context.read<CartCubit>().fetchCart(silent: true);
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

        return PopScope(
          canPop: currentIndex == 0,
          onPopInvokedWithResult: (didPop, _) {
            if (!didPop) cubit.changeTab(0);
          },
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
        );
      },
    );
  }
}
