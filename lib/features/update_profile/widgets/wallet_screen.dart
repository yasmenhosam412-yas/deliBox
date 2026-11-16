import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "المحفظة",
          style: getBoldStyle(fontSize: 20, color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.black, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 🔹 أيقونة المحفظة / الكارت
            Container(
              width: 80.w,
              height: 80.w,
              decoration: BoxDecoration(
                color: ColorManager.gradientDark,
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: const Icon(
                Icons.account_balance_wallet_rounded,
                color: Colors.white,
                size: 40,
              ),
            ),
            SizedBox(height: 20.h),

            // 🔹 قسم النقاط
            Text(
              "لديك 65.0 نقطة",
              style: getBoldStyle(fontSize: 16, color: Colors.black),
              textDirection: TextDirection.rtl,
            ),
            SizedBox(height: 6.h),
            Text(
              "65.0 نقطة تعادل 0.65 جنيه",
              style: getRegularStyle(fontSize: 13, color: Colors.black87),
              textDirection: TextDirection.rtl,
            ),
            SizedBox(height: 16.h),

            // زر استبدال النقاط
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: () {
                  // إجراء تجميلي مؤقت
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "استبدال النقاط",
                  style: getBoldStyle(fontSize: 15, color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 30.h),

            // 🔹 رصيد المحفظة الدائري
            Text(
              "رصيد المحفظة",
              style: getBoldStyle(fontSize: 16, color: Colors.black),
              textDirection: TextDirection.rtl,
            ),
            SizedBox(height: 16.h),
            Container(
              width: 140.w,
              height: 140.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.grey.shade200,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "0.0",
                    style: getBoldStyle(fontSize: 28, color: ColorManager.gradientDark),
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    "جنيه",
                    style: getBoldStyle(fontSize: 14, color: Colors.black),
                  ),
                ],
              ),
            ),
            SizedBox(height: 30.h),

            // 🔹 الأزرار السفلية (معاملات المحفظة & شحن المحفظة)
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: () {
                  // إجراء تجميلي مؤقت
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "معاملات المحفظة",
                  style: getBoldStyle(fontSize: 15, color: Colors.white),
                ),
              ),
            ),
            SizedBox(height: 12.h),
            SizedBox(
              width: double.infinity,
              height: 50.h,
              child: ElevatedButton(
                onPressed: () {
                  // إجراء تجميلي مؤقت
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: ColorManager.gradientDark,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  "شحن المحفظة",
                  style: getBoldStyle(fontSize: 15, color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}