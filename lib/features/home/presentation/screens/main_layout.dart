import 'package:deli_box/features/cart/presentation/tabs/cart_tab.dart';
import 'package:deli_box/features/favorite/presentation/tabs/favorite_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/custom_floating_nav_bar.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../../profile/presentation/tabs/profile_tab.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../tabs/home_tab.dart';

class MainLayout extends StatelessWidget {
  const MainLayout({super.key});

  @override
  Widget build(BuildContext context) {

    final List<Widget> tabsPages = [
      const HomeTab(),
      const CartTab(),
      const FavoriteTab(),
      const ProfileTab(),
    ];

    return BlocBuilder<HomeCubit, HomeState>(
      builder: (context, state) {
        final cubit = BlocProvider.of<HomeCubit>(context);

        return Scaffold(
          backgroundColor: const Color(0xFFFBFBFB),
          body: Stack(
            children: [
              Positioned.fill(
                child: tabsPages[cubit.currentIndex],
              ),

              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: CustomFloatingNavBar(
                  homeCubit: cubit,
                  currentIndex: cubit.currentIndex,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
