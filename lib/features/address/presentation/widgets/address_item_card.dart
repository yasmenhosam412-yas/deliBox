import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class AddressItemCard extends StatelessWidget {
  final String label, details;
  final bool isDefault;
  final VoidCallback? onDelete;
  final VoidCallback? onEdit;
  final VoidCallback? onTap;
  final VoidCallback? onMakePrimary;

  const AddressItemCard({
    super.key,
    required this.label,
    required this.details,
    this.isDefault = false,
    this.onDelete,
    this.onEdit,
    this.onTap,
    this.onMakePrimary,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: isDefault
            ? Border.all(color: ColorManager.primaryGreen, width: 1.2)
            : null,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(12.r),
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
                                "أساسي",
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
                          style: getRegularStyle(
                            fontSize: 12,
                            color: Colors.black87,
                          ),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (onEdit != null) ...[
            SizedBox(width: 8.w),
            IconButton(
              constraints: const BoxConstraints(),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.edit_outlined,
                color: ColorManager.gradientDark,
                size: 20,
              ),
              onPressed: onEdit,
            ),
          ],
          if (onDelete != null) ...[
            SizedBox(width: 8.w),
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
        ],
          ),
      if (!isDefault && onMakePrimary != null)
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton(
            onPressed: onMakePrimary,
            style: TextButton.styleFrom(
              padding: EdgeInsets.only(top: 4.h),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: Text(
              'اجعله العنوان الأساسي',
              style: getBoldStyle(
                fontSize: 12,
                color: ColorManager.gradientDark,
              ),
            ),
          ),
        ),
        ],
      ),
    );
  }
}
