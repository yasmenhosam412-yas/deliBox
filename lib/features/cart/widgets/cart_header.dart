import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

/// Title row of the cart: "سلة المشتريات", items count and a clear button.
class CartHeader extends StatelessWidget {
  final int itemCount;
  final bool enabled;
  final VoidCallback onClear;

  const CartHeader({
    super.key,
    required this.itemCount,
    required this.onClear,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      textDirection: TextDirection.rtl,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            textDirection: TextDirection.rtl,
            children: [
              Text(
                "سلة المشتريات",
                style: getBoldStyle(
                  fontSize: 22,
                  color: ColorManager.gradientDark,
                ),
              ),
              SizedBox(height: 2.h),
              Text(
                "$itemCount منتج في السلة",
                style: getRegularStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: enabled ? onClear : null,
          icon: Icon(Icons.delete_sweep_rounded, size: 20.sp),
          label: Text(
            "إفراغ السلة",
            style: getBoldStyle(fontSize: 13, color: ColorManager.error),
          ),
          style: TextButton.styleFrom(
            foregroundColor: ColorManager.error,
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
          ),
        ),
      ],
    );
  }
}
