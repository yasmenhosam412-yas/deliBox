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
          borderRadius: BorderRadius.circular(30.r), // حواف دائرية كاملة تماماً كالصورة
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05), // ظلال خفيفة جداً ومريحة للعين
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl, // لضبط الترتيب العربي من اليمين لليسار تلقائياً
          children: [
            // 1. أيقونة اللوكيشن الحمراء المميزة
            const Icon(
              Icons.location_on_rounded,
              color: Colors.redAccent,
              size: 24,
            ),
            SizedBox(width: 8.w),

            // 2. نص العنوان (توصيل إلى: العنوان بالتفصيل)
            Expanded(
              child: RichText(
                textDirection: TextDirection.rtl,
                maxLines: 1,
                overflow: TextOverflow.ellipsis, // لقص النص بنقاط لو العنوان طويل جداً منعاً للإيرور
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

            // 3. سهم الاختيار الأزرق الجانبي المتناسق مع التصميم
            Icon(
              Icons.arrow_back_ios_new_rounded,
              color: const Color(0xFF0D47A1), // درجة الأزرق الداكنة المأخوذة من الصورة
              size: 18.sp,
            ),
          ],
        ),
      ),
    );
  }
}
