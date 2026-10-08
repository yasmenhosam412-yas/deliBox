import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class AddressBar extends StatelessWidget {
  const AddressBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(30.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [

            const Icon(
              Icons.location_on_rounded,
              color: Colors.redAccent,
              size: 24,
            ),
            SizedBox(width: 8.w),


            Expanded(
              child: RichText(
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "توصيل إلى: ",
                      style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
                    ),
                    TextSpan(
                      text: "مشتول - شارع المسجد - عماره 3",
                      style: getRegularStyle(fontSize: 13, color: Colors.black87),
                    ),
                  ],
                ),
              ),
            ),


            Icon(
              Icons.arrow_back_ios_new_rounded,
              color: const Color(0xFF0D47A1),
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }
}
