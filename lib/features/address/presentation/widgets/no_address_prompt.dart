import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

/// Friendly empty state when the account has no delivery address yet.
class NoAddressPrompt extends StatelessWidget {
  final VoidCallback? onAddAddress;

  /// Short card for the home header. Otherwise a centered message.
  final bool compact;

  const NoAddressPrompt({
    super.key,
    this.onAddAddress,
    this.compact = false,
  });

  static const title = 'لا يوجد عنوان توصيل بعد';
  static const message = 'أضف عنوانك لنوصل طلباتك إلى المكان المناسب';

  @override
  Widget build(BuildContext context) {
    if (compact) return _compactCard();
    return _message();
  }

  Widget _message() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 72.w,
          height: 72.w,
          decoration: BoxDecoration(
            color: ColorManager.gradientLight.withValues(alpha: 0.16),
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.add_location_alt_rounded,
            color: ColorManager.gradientDark,
            size: 34.sp,
          ),
        ),
        SizedBox(height: 14.h),
        Text(
          title,
          textAlign: TextAlign.center,
          style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
        ),
        SizedBox(height: 6.h),
        Text(
          message,
          textAlign: TextAlign.center,
          style: getRegularStyle(
            fontSize: 13,
            color: ColorManager.subtitleColor,
          ),
        ),
        if (onAddAddress != null) ...[
          SizedBox(height: 18.h),
          SizedBox(
            width: double.infinity,
            height: 48.h,
            child: ElevatedButton.icon(
              onPressed: onAddAddress,
              icon: const Icon(
                Icons.add_location_alt_rounded,
                color: Colors.white,
              ),
              label: Text(
                'إضافة عنوان',
                style: getBoldStyle(fontSize: 15, color: Colors.white),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: ColorManager.gradientDark,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12.r),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _compactCard() {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14.r),
      child: InkWell(
        onTap: onAddAddress,
        borderRadius: BorderRadius.circular(14.r),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14.r),
            border: Border.all(color: const Color(0xFFE8EEEE)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.add_location_alt_rounded,
                    color: ColorManager.gradientDark,
                    size: 22.sp,
                  ),
                  SizedBox(width: 8.w),
                  Expanded(
                    child: Text(
                      title,
                      style: getBoldStyle(
                        fontSize: 13,
                        color: ColorManager.gradientDark,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4.h),
              Text(
                'أضف عنوانك لنوصل طلباتك بسهولة',
                style: getRegularStyle(
                  fontSize: 12,
                  color: ColorManager.subtitleColor,
                ),
              ),
              SizedBox(height: 8.h),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: ColorManager.gradientDark,
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(
                  'إضافة عنوان',
                  style: getBoldStyle(fontSize: 12, color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
