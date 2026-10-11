import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';
import '../../features/home/logic/home_cubit.dart';

class CustomFloatingNavBar extends StatelessWidget {
  final HomeCubit homeCubit;

  const CustomFloatingNavBar({super.key, required this.homeCubit});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(12.w, 0, 12.w, 20.h),
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: ColorManager.gradientLight,
        borderRadius: BorderRadius.circular(30.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavbarItem(icon: Icons.home_filled, label: "الرئيسية", index: 0),
            _buildNavbarItem(icon: Icons.shopping_cart_rounded, label: "السلة", index: 1),
            _buildNavbarItem(icon: Icons.favorite_rounded, label: "المفضلة", index: 2),
            _buildNavbarItem(icon: Icons.person_rounded, label: "حسابي", index: 3),
          ],
        ),
      ),
    );
  }

  Widget _buildNavbarItem({required IconData icon, required String label, required int index}) {
    final isSelected = homeCubit.currentIndex == index;
    return GestureDetector(
      onTap: () => homeCubit.changeTab(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 6.h),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? ColorManager.gradientDark : ColorManager.textWhite.withValues(alpha: 0.7),
              size: 24.sp,
            ),
            SizedBox(height: 3.h),

            Text(
              label,
              style: isSelected
                  ? getBoldStyle(fontSize: 11, color: ColorManager.gradientDark)
                  : getRegularStyle(fontSize: 11, color: ColorManager.textWhite.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}
