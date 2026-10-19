import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../widgets/store_card.dart';


class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      body: SafeArea(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: [



            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // خط فاصل ناعم بين الأقسام والمطاعم كالتصميم
                  Divider(height: 1.h, color: Colors.grey.withValues(alpha: 0.15)),
                  SizedBox(height: 16.h),

                  // عنوان قائمة المطاعم الموجه لـ مشتول
                  Text(
                    "المطاعم الأكثر شعبية بمشتول",
                    style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                  ),
                  SizedBox(height: 12.h),

                  // 2. عرض كروت المطاعم الثلاثة تحت بعضها انسيابياً وبألوان الهوية الرسمية
                  StoreCard(
                    name: "Bazooka",
                    imagePath: "assets/images/food.png", // يمكنكِ تبديلها بـ لوجو بازوكا المخصص لاحقاً
                    rating: 4.5,
                    deliveryTime: "15-25 mins",
                    deliveryPrice: 9.99,
                    hasOffers: true,
                    onTap: () => Navigator.pushNamed(context, Routes.restaurantDetails, arguments: "Bazooka"),
                  ),
                  SizedBox(height: 12.h),

                  StoreCard(
                    name: "Kafo Cafe",
                    imagePath: "assets/images/food.png",
                    rating: 4.6,
                    deliveryTime: "10-20 mins",
                    deliveryPrice: 8.99,
                    hasOffers: false,
                    onTap: () => Navigator.pushNamed(context, Routes.restaurantDetails, arguments: "Kafo Cafe"),
                  ),
                  SizedBox(height: 12.h),

                  StoreCard(
                    name: "Buffalo Burger",
                    imagePath: "assets/images/food.png",
                    rating: 4.6,
                    deliveryTime: "20-30 mins",
                    deliveryPrice: 8.99,
                    hasOffers: true,
                    exceptionalTag: "Exceptional",
                    onTap: () => Navigator.pushNamed(context, Routes.restaurantDetails, arguments: "Buffalo Burger"),
                  ),
                  SizedBox(height: 20.h),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
