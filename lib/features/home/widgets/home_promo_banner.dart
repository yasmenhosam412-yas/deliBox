import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class HomePromoBanner extends StatelessWidget {
  final VoidCallback onOrderTap;
  const HomePromoBanner({super.key, required this.onOrderTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            ColorManager.gradientDark,
            ColorManager.primaryGreen,
            ColorManager.gradientLight,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          // Top Tag Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            textDirection: TextDirection.rtl,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.flash_on_rounded,
                      color: Colors.greenAccent,
                      size: 14,
                    ),
                    SizedBox(width: 4.w),
                    Text(
                      "إعلان حصري • DeliBox Express",
                      style: getBoldStyle(fontSize: 11, color: Colors.white),
                    ),
                  ],
                ),
              ),
              CircleAvatar(
                radius: 16.r,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Icon(
                  Icons.all_inclusive_rounded,
                  color: Colors.white,
                  size: 16,
                ),
              ),
            ],
          ),
          SizedBox(height: 16.h),

          // Main Marketing Headers
          Text(
            "أي حاجة في بالك؟",
            style: getBoldStyle(fontSize: 22, color: Colors.white),
          ),
          Text(
            "صورها وديلي بوكس يجيبهالك!",
            style: getBoldStyle(fontSize: 20, color: Colors.greenAccent),
          ),
          SizedBox(height: 6.h),
          Text(
            "مشوار مستعجل، أوراق، أو طلب من أي مكان؟ مناديبنا جاهزون لخدمتك بأسرع وقت.",
            style: getRegularStyle(
              fontSize: 12,
              color: Colors.white.withValues(alpha: 0.85),
            ),
            textAlign: TextAlign.right,
            textDirection: TextDirection.rtl,
          ),
          SizedBox(height: 20.h),

          // Code Box and Action Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text(
                  "خصم 20% بكود: DELI20",
                  style: getBoldStyle(fontSize: 12, color: Colors.white),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 10.h,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ),
                onPressed: onOrderTap,
                child: Row(
                  children: [
                    const Icon(
                      Icons.arrow_back_rounded,
                      color: ColorManager.gradientDark,
                      size: 16,
                    ),
                    SizedBox(width: 6.w),
                    Text(
                      "اطلب الآن",
                      style: getBoldStyle(
                        fontSize: 14,
                        color: ColorManager.gradientDark,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
