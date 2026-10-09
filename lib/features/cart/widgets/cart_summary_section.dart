import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class CartSummarySection extends StatelessWidget {
  const CartSummarySection({super.key});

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
        textDirection: TextDirection.rtl,
        children: [
          Text("ملخص الحساب", style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
          SizedBox(height: 16.h),
          _buildSummaryRow("المجموع الفرعي (2 منتج)", "30.00 ج.م"),
          SizedBox(height: 8.h),
          _buildSummaryRow("رسوم التوصيل السريع ⚡", "15.00 ج.م"),
          SizedBox(height: 8.h),
          _buildSummaryRow("الضريبة المضافة (14%)", "مشمولة بالأسعار"),
          SizedBox(height: 8.h),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("كوبون الخصم (DELIBOX2025)", style: getRegularStyle(fontSize: 14, color: ColorManager.primaryGreen)),
              Text("-20.00 ج.م", style: getBoldStyle(fontSize: 14, color: ColorManager.primaryGreen)),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("الإجمالي النهائي للدفع", style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
              Text("25.00 ج.م", style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      textDirection: TextDirection.rtl,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: getRegularStyle(fontSize: 14, color: Colors.black87)),
        Text(value, style: getMediumStyle(fontSize: 14, color: Colors.black)),
      ],
    );
  }
}
