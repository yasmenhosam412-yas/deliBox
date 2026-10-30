import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class AddressItemCard extends StatelessWidget {
  final String label, details;
  final VoidCallback? onDelete;

  const AddressItemCard({
    super.key,
    required this.label,
    required this.details,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          const Icon(Icons.location_on_rounded, color: ColorManager.gradientDark, size: 26),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                Text(
                  label,
                  style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
                ),
                SizedBox(height: 4.h),
                Text(
                  details,
                  style: getRegularStyle(fontSize: 13, color: Colors.black87),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (onDelete != null)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22),
              onPressed: onDelete,
            ),
        ],
      ),
    );
  }
}