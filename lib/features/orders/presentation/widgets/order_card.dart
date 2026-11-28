import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../models/order_model.dart';
import 'order_progress_bar.dart';

class OrderCard extends StatelessWidget {
  final OrderModel order;
  final VoidCallback onTap;
  final VoidCallback? onRate;

  const OrderCard({
    super.key,
    required this.order,
    required this.onTap,
    this.onRate,
  });

  @override
  Widget build(BuildContext context) {
    final status = order.status;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16.r),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              textDirection: TextDirection.rtl,
              children: [
                Expanded(
                  child: Text(
                    'طلب #${order.displayNumber}',
                    textDirection: TextDirection.rtl,
                    style: getBoldStyle(
                      fontSize: 16,
                      color: ColorManager.titleColor,
                    ),
                  ),
                ),
                _StatusChip(
                  label: status.label,
                  color: status.color,
                  icon: status.icon,
                ),
              ],
            ),
            if (order.itemsSummary != null && order.itemsSummary!.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  order.itemsSummary!,
                  textDirection: TextDirection.rtl,
                  style: getRegularStyle(
                    fontSize: 13,
                    color: ColorManager.subtitleColor,
                  ),
                ),
              ),
            ] else if (order.storeName != null && order.storeName!.isNotEmpty) ...[
              SizedBox(height: 6.h),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  order.storeName!,
                  textDirection: TextDirection.rtl,
                  style: getRegularStyle(
                    fontSize: 13,
                    color: ColorManager.subtitleColor,
                  ),
                ),
              ),
            ],
            SizedBox(height: 14.h),
            OrderProgressBar(status: status),
            SizedBox(height: 12.h),
            Row(
              textDirection: TextDirection.rtl,
              children: [
                Text(
                  formatOrderDate(order.createdAt),
                  style: getRegularStyle(
                    fontSize: 12,
                    color: ColorManager.subtitleColor,
                  ),
                ),
                const Spacer(),
                if (order.total != null)
                  Text(
                    '${formatPrice(order.total!)} ج.م',
                    textDirection: TextDirection.rtl,
                    style: getBoldStyle(
                      fontSize: 14,
                      color: ColorManager.gradientDark,
                    ),
                  ),
              ],
            ),
            if (onRate != null) ...[
              SizedBox(height: 12.h),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onRate,
                  icon: Icon(Icons.star_rounded, size: 18.sp),
                  label: Text(
                    'تقييم الطلب',
                    style: getBoldStyle(
                      fontSize: 14,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: ColorManager.gradientDark,
                    side: const BorderSide(color: ColorManager.gradientDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    padding: EdgeInsets.symmetric(vertical: 10.h),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final String label;
  final Color color;
  final IconData icon;

  const _StatusChip({
    required this.label,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 5.h),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20.r),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        textDirection: TextDirection.rtl,
        children: [
          Icon(icon, size: 14.sp, color: color),
          SizedBox(width: 4.w),
          Text(label, style: getBoldStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}

String formatPrice(num value) =>
    value == value.roundToDouble() ? value.toInt().toString() : value.toStringAsFixed(2);

String formatOrderDate(DateTime? date) {
  if (date == null) return '';
  final local = date.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${local.year}/${two(local.month)}/${two(local.day)}  ${two(local.hour)}:${two(local.minute)}';
}
