import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class HomeCategories extends StatelessWidget {
  const HomeCategories({super.key});

  @override
  Widget build(BuildContext context) {


    final List<Map<String, String>> categories = [
      {"name": "صيدلية", "image": "assets/images/med.png"},
      {"name": "ماركت", "image": "assets/images/market.png"},
      {"name": "سوق", "image": "assets/images/veg.png"},
      {"name": "هاتلي", "image": "assets/images/del.png"},
      {"name": "منظفات", "image": "assets/images/clean.png"},
      {"name": "عطاره", "image": "assets/images/herb.png"},
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: categories.length,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 16.w,
          mainAxisSpacing: 20.h,
          childAspectRatio: 0.85,
        ),
        itemBuilder: (context, index) {
          return Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [

              Container(
                width: 75.w,
                height: 75.w,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 8,
                      spreadRadius: 1,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(40.r),
                  child: Padding(
                    padding: EdgeInsets.all(14.w),
                    child: Image.asset(
                      categories[index]["image"]!,
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) {
                        return Icon(Icons.storefront_rounded, color: ColorManager.gradientLight, size: 30.sp);
                      },
                    ),
                  ),
                ),
              ),
              SizedBox(height: 8.h),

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
