import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class InfoBanner extends StatelessWidget {
  final String? message;

  const InfoBanner({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final text = message?.trim();
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: const Color(0xFFE8F5EE),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: ColorManager.gradientDark,
            size: 20.sp,
          ),
          SizedBox(width: 8.w),
          Expanded(
            child: Text(
              (text == null || text.isEmpty)
                  ? 'إذا لم يتوفر المنتج في أول متجر، قد تزيد تكلفة التوصيل حتى نجده من أقرب فرع.'
                  : text,
              style: getRegularStyle(
                fontSize: 12,
                color: ColorManager.gradientDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
