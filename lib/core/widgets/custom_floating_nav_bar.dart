import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../features/cart/logic/cart_cubit.dart';
import '../../features/cart/logic/cart_state.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';
import '../../features/home/logic/home_cubit.dart';

class CustomFloatingNavBar extends StatelessWidget {
  final HomeCubit homeCubit;
  final int currentIndex;

  const CustomFloatingNavBar({super.key, required this.homeCubit, required this.currentIndex});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(32.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 15,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavbarItem(icon: Icons.home_rounded, label: "الرئيسية", index: 0),
            // Badge shows the real number of items in the cart.
            BlocBuilder<CartCubit, CartState>(
              // Only react to loaded carts, so the badge doesn't flicker to 0
              // while the cart is reloading.
              buildWhen: (previous, current) => current is CartSuccess,
              builder: (context, state) {
                final count = state is CartSuccess
                    ? (state.cartModel.data?.items.length ?? 0)
                    : 0;
                return _buildOrderTabWithBadge(
                  icon: Icons.assignment_outlined,
                  label: "الطلبات",
                  index: 1,
                  badgeCount: count,
                );
              },
            ),
            _buildCenterCircleItem(), // 👈 زر ديلي بوكس الأخضر المضيء في المنتصف كالصورة تماماً
            _buildNavbarItem(icon: Icons.favorite_border_rounded, label: "المفضلة", index: 2),
            _buildNavbarItem(icon: Icons.person_outline_rounded, label: "حسابي", index: 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavbarItem({required IconData icon, required String label, required int index}) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => homeCubit.changeTab(index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? ColorManager.gradientDark : Colors.grey.withValues(alpha: 0.6),
            size: 24.sp,
          ),
          SizedBox(height: 3.h),
          Text(
            label,
            style: isSelected
                ? getBoldStyle(fontSize: 11, color: ColorManager.gradientDark)
                : getRegularStyle(fontSize: 11, color: Colors.grey.withValues(alpha: 0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTabWithBadge({required IconData icon, required String label, required int index, required int badgeCount}) {
    final isSelected = currentIndex == index;
    return GestureDetector(
      onTap: () => homeCubit.changeTab(index),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? ColorManager.gradientDark : Colors.grey.withValues(alpha: 0.6),
                size: 24.sp,
              ),
              SizedBox(height: 3.h),
              Text(
                label,
                style: isSelected
                    ? getBoldStyle(fontSize: 11, color: ColorManager.gradientDark)
                    : getRegularStyle(fontSize: 11, color: Colors.grey.withValues(alpha: 0.7)),
              ),
            ],
          ),
          if (badgeCount > 0)
            Positioned(
              top: -2.h,
              right: -2.w,
              child: Container(
                constraints: BoxConstraints(minWidth: 16.r, minHeight: 16.r),
                padding: EdgeInsets.symmetric(horizontal: 4.w),
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.redAccent,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(color: Colors.white, width: 1.2),
                ),
                child: Text(
                  badgeCount > 99 ? "99+" : "$badgeCount",
                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold, height: 1.1),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCenterCircleItem() {
    return Transform.translate(
      offset: Offset(0, -10.h),
      child: Container(
        width: 54.w,
        height: 54.w,
        decoration: BoxDecoration(
          color: ColorManager.gradientDark,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: ColorManager.gradientDark.withValues(alpha: 0.3),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.bolt_rounded, color: Colors.white, size: 20.sp),
            Text(
              "ديلي بوكس",
              style: getBoldStyle(fontSize: 9, color: Colors.white),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
