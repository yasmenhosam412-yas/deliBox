import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../widgets/cart_header.dart';
import '../../widgets/cart_products.dart';
import '../../widgets/cart_summary_section.dart';

class CartTab extends StatelessWidget {
  const CartTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Column(
                  children: [
                    const CartSuccessAlert(),
                    SizedBox(height: 16.h),
                    const CartStoreCard(),
                    SizedBox(height: 16.h),
                    const CartProductsList(),
                    SizedBox(height: 16.h),
                    const CartCouponWidget(),
                    SizedBox(height: 16.h),
                    const CartSummarySection(),
                    SizedBox(height: 20.h),
                  ],
                ),
              ),
            ),

            Container(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 95.h),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -4),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 54.h,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushNamed(context, Routes.rate);
                    // API
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: ColorManager.gradientDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14.r)),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    textDirection: TextDirection.rtl,
                    children: [
                      const Icon(Icons.shopping_bag_rounded, color: Colors.white),
                      SizedBox(width: 7.w),
                      Text("تأكيد الطلب والدفع  ←", style: getBoldStyle(fontSize: 16, color: Colors.white)

                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
