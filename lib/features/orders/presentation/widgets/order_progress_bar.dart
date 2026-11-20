import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../models/order_status.dart';

/// Compact segmented progress indicator for an order's current stage.
class OrderProgressBar extends StatelessWidget {
  final OrderStatus status;

  const OrderProgressBar({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final color = status.color;
    final reached = status.isCancelled ? OrderStatus.flow.length : status.step + 1;

    return Row(
      textDirection: TextDirection.rtl,
      children: List.generate(OrderStatus.flow.length, (index) {
        final active = index < reached;
        return Expanded(
          child: Container(
            height: 5.h,
            margin: EdgeInsetsDirectional.only(
              end: index == OrderStatus.flow.length - 1 ? 0 : 4.w,
            ),
            decoration: BoxDecoration(
              color: active ? color : Colors.grey.shade300,
              borderRadius: BorderRadius.circular(4.r),
            ),
          ),
        );
      }),
    );
  }
}
