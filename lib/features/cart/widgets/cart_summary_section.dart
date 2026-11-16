import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../models/cart_response_model.dart';

class CartSummarySection extends StatelessWidget {
  final List<CartItemModel> items;

  const CartSummarySection({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    double subTotal = 0.0;
    for (var item in items) {
      double unitPrice = double.tryParse(item.product?.unitPrice ?? '0') ?? 0.0;
      subTotal += unitPrice * item.quantity;
    }

    const double deliveryFee = 15.0;
    double total = subTotal + deliveryFee;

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
          _buildSummaryRow("المجموع الفرعي (${items.length} عنصر)", "${subTotal.toStringAsFixed(2)} ج.م"),
          SizedBox(height: 8.h),
          _buildSummaryRow("رسوم التوصيل السريع ⚡", "$deliveryFee.00 ج.م"),
          SizedBox(height: 8.h),
          _buildSummaryRow("الضريبة المضافة (14%)", "مشمولة بالأسعار"),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(),
          ),
          Row(
            textDirection: TextDirection.rtl,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("الإجمالي النهائي للدفع", style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
              Text("${total.toStringAsFixed(2)} ج.م", style: getBoldStyle(fontSize: 20, color: ColorManager.gradientDark)),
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