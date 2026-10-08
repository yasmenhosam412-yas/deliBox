import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import 'adress_bar.dart';

class HomeAppBar extends StatelessWidget {
  const HomeAppBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(height: 16.h),
        // 1. شريط البحث الـ SearchBar الاحترافي
        const AddressBar(),
        SizedBox(height: 16.h),

        // 2. لوجو العرض (أول صورة) مع الـ Padding لحمايتها من الحواف
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Container(
            width: double.infinity,
            height: 160.h,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              image: const DecorationImage(
                image: AssetImage('assets/images/pic.png'), // مسار صورة العرض الأولى
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
