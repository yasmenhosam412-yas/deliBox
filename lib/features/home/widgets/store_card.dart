import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class StoreCard extends StatelessWidget {
  final String name;
  final String imagePath;
  final double rating;
  final String deliveryTime;
  final double deliveryPrice;
  final bool hasOffers;
  final String? exceptionalTag;
  final VoidCallback onTap;

  const StoreCard({
    super.key,
    required this.name,
    required this.imagePath,
    required this.rating,
    required this.deliveryTime,
    required this.deliveryPrice,
    this.hasOffers = false,
    this.exceptionalTag,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 90.w,
                  height: 90.w,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.circular(16.r),
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.15),
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Image.asset(imagePath, fit: BoxFit.cover),
                  ),
                ),
                if (hasOffers)
                  Positioned(
                    bottom: -6.h,
                    left: 10.w,
                    right: 10.w,
                    child: Container(
                      padding: EdgeInsets.symmetric(vertical: 2.h),
                      decoration: BoxDecoration(
                        color: ColorManager.primaryGreen,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        "Offers",
                        style: getBoldStyle(fontSize: 11, color: Colors.white),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                Positioned(
                  top: 4.h,
                  right: 4.w,
                  child: CircleAvatar(
                    radius: 12.r,
                    backgroundColor: Colors.white.withValues(alpha: 0.85),
                    child: const Icon(
                      Icons.favorite_rounded,
                      color: Colors.grey,
                      size: 14,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 14.w),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                textDirection: TextDirection.rtl,
                children: [
                  if (exceptionalTag != null)
                    Container(
                      margin: EdgeInsets.only(bottom: 4.h),
                      padding: EdgeInsets.symmetric(
                        horizontal: 8.w,
                        vertical: 2.h,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEBE3),
                        borderRadius: BorderRadius.circular(6.r),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            exceptionalTag!,
                            style: getBoldStyle(
                              fontSize: 11,
                              color: const Color(0xFFE65100),
                            ),
                          ),
                          SizedBox(width: 4.w),
                          const Icon(
                            Icons.emoji_events_rounded,
                            color: Color(0xFFE65100),
                            size: 12,
                          ),
                        ],
                      ),
                    ),

                  Row(
                    textDirection: TextDirection.rtl,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        name,
                        style: getBoldStyle(
                          fontSize: 16,
                          color: ColorManager.gradientDark,
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 4.w,
                          vertical: 1.h,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF7B1FA2),
                          borderRadius: BorderRadius.circular(4.r),
                        ),
                        child: Text(
                          "pro",
                          style: getBoldStyle(
                            fontSize: 10,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),

                  Row(
                    textDirection: TextDirection.rtl,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        "EGP $deliveryPrice",
                        style: getMediumStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Text(
                          "•",
                          style: TextStyle(
                            color: Colors.grey.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                      Text(
                        deliveryTime,
                        style: getRegularStyle(
                          fontSize: 13,
                          color: Colors.black87,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 4.w),
                        child: Text(
                          "•",
                          style: TextStyle(
                            color: Colors.grey.withValues(alpha: 0.5),
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            "$rating",
                            style: getBoldStyle(
                              fontSize: 13,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(width: 2.w),
                          const Icon(
                            Icons.star_rounded,
                            color: Colors.amber,
                            size: 16,
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
