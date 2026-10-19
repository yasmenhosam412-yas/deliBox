import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class AddressItemCard extends StatelessWidget {
  final String title, description;
  const AddressItemCard({super.key, required this.title, required this.description});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(14.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          const Icon(Icons.location_on_rounded, color: ColorManager.primaryGreen, size: 26),
          SizedBox(width: 12.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                Text(title, style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark)),
                SizedBox(height: 4.h),
                Text(description, style: getRegularStyle(fontSize: 13, color: Colors.black87), maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Row(
            children: [
              IconButton(icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent, size: 22), onPressed: () {}),
              Container(
                padding: EdgeInsets.all(10.w),
                decoration: const BoxDecoration(color: ColorManager.gradientLight, shape: BoxShape.circle),
                child: const Icon(Icons.shopping_basket_rounded, color: Colors.white, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
