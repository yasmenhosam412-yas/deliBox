import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/widgets/custom_floating_nav_bar.dart';
import '../../../cart/presentation/tabs/cart_tab.dart';
import '../../../favorite/presentation/tabs/favorite_tab.dart';
import '../../../profile/presentation/screens/profile_screen.dart';
import '../../logic/home_cubit.dart';
import '../../logic/home_state.dart';
import '../tabs/home_tab.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  final List<Widget> _tabs = const [
    HomeTab(),
    CartTab(),
    FavoriteTab(),
    ProfileTab(),
  ];

  @override
  Widget build(BuildContext context) {
    final homeCubit = BlocProvider.of<HomeCubit>(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.white, Color(0xFFF1FAF5), Colors.white],
            stops: [0.0, 0.7, 1.0],
          ),
        ),
        child: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (context, state) {
              int activeIndex = homeCubit.currentIndex;
              if (state is HomeTabChanged) {
                activeIndex = state.index;
              }

              return Scaffold(
                backgroundColor: Colors.transparent,
                body: _tabs[activeIndex],
                bottomNavigationBar: CustomFloatingNavBar(homeCubit: homeCubit),
              );
            },
          ),
        ),
      ),
    );
  }
}
