import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class CartProductsList extends StatelessWidget {
  const CartProductsList({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: TextDirection.rtl,
        children: [
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("المنتجات المطلوبة", style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
              Text("عنصر واحد (الكمية: 2)", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          SizedBox(height: 16.h),

          Row(
            textDirection: TextDirection.rtl,
            children: [
              Container(
                width: 60.w,
                height: 60.w,
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: const Icon(Icons.local_drink_rounded, color: ColorManager.gradientLight),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  textDirection: TextDirection.rtl,
                  children: [
                    Text("بيبسي كانز 330 مل", style: getBoldStyle(fontSize: 15, color: ColorManager.gradientDark)),
                    SizedBox(height: 4.h),
                    Text("15.00 ج.م للواحدة", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
                    Text("30.00 ج.م", style: getBoldStyle(fontSize: 14, color: ColorManager.gradientLight)),
                  ],
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(20.r),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.add_circle_rounded, color: ColorManager.gradientDark),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8.w),
                      child: Text("2", style: getBoldStyle(fontSize: 14, color: Colors.black)),
                    ),
                    const Icon(Icons.remove_circle_rounded, color: Colors.grey),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(),
          // ملاحظة العميل
          Row(
            textDirection: TextDirection.rtl,
            children: [
              const Icon(Icons.note_alt_outlined, color: Colors.orange),
              SizedBox(width: 8.w),
              Text("ملاحظة: بسرعه بالله عليك", style: getRegularStyle(fontSize: 13, color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }
}

class CartCouponWidget extends StatelessWidget {
  const CartCouponWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text("كوبون التخفيض والعروض", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
          SizedBox(height: 8.h),
          Row(
            textDirection: TextDirection.rtl,
            children: [
              Expanded(
                child: Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    textDirection: TextDirection.rtl,
                    children: [
                      const Icon(Icons.confirmation_number_outlined, color: Colors.grey),
                      Text("DELIBOX2025", style: getBoldStyle(fontSize: 14, color: Colors.black)),
                    ],
                  ),
                ),
              ),
              SizedBox(width: 12.w),

              Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                decoration: BoxDecoration(
                  color: ColorManager.gradientDark,
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check, color: Colors.white, size: 16),
                    SizedBox(width: 4.w),
                    Text("مُطبَّق", style: getBoldStyle(fontSize: 14, color: Colors.white)),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Text("✓ تم خصم 20 ج.م بنجاح مع كود الترحيب!", style: getMediumStyle(fontSize: 12, color: ColorManager.primaryGreen)),
        ],
      ),
    );
  }
}
