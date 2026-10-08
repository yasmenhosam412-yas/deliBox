import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  @override
  Widget build(BuildContext context) {
    // قائمة الأقسام الستة كاملة بالأسماء ومسارات الصور الافتراضية
    // (تأكدي من إضافة الصور الجديدة في مجلد assets/images بنفس الأسماء المكتوبة)
    final List<Map<String, String>> categories = [
      {"name": "صيدلية", "image": "assets/images/med.png"},
      {"name": "ماركت", "image": "assets/images/market.png"},
      {"name": "سوق", "image": "assets/images/veg.png"},
      {"name": "هاتلي", "image": "assets/images/del.png"},       // أضيفي صورة مناسبة باسم hatly.png
      {"name": "منظفات", "image": "assets/images/clean.png"},   // أضيفي صورة مناسبة باسم cleaners.png
      {"name": "عطاره", "image": "assets/images/herb.png"},      // أضيفي صورة مناسبة باسم spices.png
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: GridView.builder(
        shrinkWrap: true, // مهم جداً لمنع تعارض الارتفاع داخل الـ ScrollView
        physics: const NeverScrollableScrollPhysics(), // تجعل الاسكرولر الخارجي هو المسؤول عن الحركة
        itemCount: categories.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // عرض 3 عناصر بالظبط في كل صف
          crossAxisSpacing: 16.w, // المسافة الأفقية بين الدوائر
          mainAxisSpacing: 20.h,  // المسافة الرأسية بين الصفين
          childAspectRatio: 0.85,  // تناسب الطول مع العرض لضمان عدم تداخل النص مع الدائرة
        ),
        itemBuilder: (context, index) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // الدائرة البيضاء الحاضنة للصورة بالكامل مع الـ Shadow الأسود البروفيشنال
              Container(
                width: 75.w, // حجم مرن ومناسب جداً للـ 3 خانات جنب بعض
                height: 75.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1), // ظلال سوداء ناعمة لإبراز الدائرة
                      blurRadius: 8,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40.r),
                  child: Padding(
                    padding: EdgeInsets.all(14.w), // مسافة حماية لتبدو الأيقونة شيك بالداخل
                    child: Image.asset(
                      categories[index]["image"]!,
                      fit: BoxFit.contain, // تأخذ أبعاد الصورة بالكامل
                      // كود حماية لمنع ضرب الشاشة في حال لم تقومي بنقل الصور الجديدة بعد
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.storefront_rounded, color: ColorManager.gradientLight, size: 30.sp);
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),
              // كتابة الاسم تحت كل دائرة بخط Cairo العربي الاحترافي
              Text(
                categories[index]["name"]!,
                style: getMediumStyle(fontSize: 13, color: ColorManager.gradientDark),
                textAlign: TextAlign.center,
              ),
            ],
          );
        },
      ),
    );
  }
}
