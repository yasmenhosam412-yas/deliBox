import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class AddressItemCard extends StatelessWidget {
  final String label, details;
  final bool isDefault;
  final VoidCallback? onDelete;

  const AddressItemCard({
    super.key,
    required this.label,
    required this.details,
    this.isDefault = false,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Icon(
            Icons.location_on_rounded,
            color: ColorManager.gradientDark,
            size: 22,
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        label,
                        style: getBoldStyle(
                          fontSize: 14,
                          color: ColorManager.gradientDark,
                        ),
                      ),
                    ),
                    if (isDefault)
                      Text(
                        "افتراضي",
                        style: getBoldStyle(
                          fontSize: 11,
                          color: ColorManager.primaryGreen,
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 2.h),
                Text(
                  details,
                  style: getRegularStyle(fontSize: 12, color: Colors.black87),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.delete_outline_rounded,
                color: Colors.redAccent,
                size: 20,
              ),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}
