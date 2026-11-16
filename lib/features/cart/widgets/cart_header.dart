import 'package:delibox/features/cart/models/cart_response_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';


class CartSuccessAlert extends StatelessWidget {
  const CartSuccessAlert({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5E9),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: ColorManager.gradientLight, width: 1),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          const Icon(Icons.check_circle_rounded, color: ColorManager.primaryGreen),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              "تمت إضافة المنتج إلى السلة بنجاح.",
              style: getMediumStyle(fontSize: 14, color: ColorManager.gradientDark),
            ),
          ),
          Text("الآن", style: getLightStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }
}

class CartStoreCard extends StatelessWidget {
  const CartStoreCard({super.key, CartStoreModel? store});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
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
          Container(
            width: 50.w,
            height: 50.w,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 6),
              ],
            ),
            child: const Icon(Icons.storefront_rounded, color: ColorManager.gradientDark),
          ),
          SizedBox(width: 12.w),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                Text("سوبرماركت كارفور", style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
                SizedBox(height: 4.h),
                Text("فرع المعادي - شارع 9", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 6.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20.r),
            ),
            child: Row(
              children: [
                Icon(Icons.access_time_filled_rounded, color: ColorManager.accentOrange, size: 16),
                SizedBox(width: 4.w),
                Text("20-30 دقيقة", style: getBoldStyle(fontSize: 11, color: Colors.black)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
