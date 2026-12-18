import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';

class CustomOrderHeader extends StatelessWidget {
  final String? title;

  const CustomOrderHeader({super.key, this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      textDirection: TextDirection.rtl,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_forward_ios_rounded, color: Colors.black87),
          onPressed: () {
            final navigator = Navigator.of(context);
            if (navigator.canPop()) {
              navigator.pop();
              return;
            }
            Navigator.of(context, rootNavigator: true).pushNamedAndRemoveUntil(
              Routes.home,
              (route) => false,
            );
          },
        ),
        Column(
          children: [
            Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 4.h),
              decoration: BoxDecoration(
                color: ColorManager.primaryGreen.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20.r),
              ),
              child: Text("DeliBox", style: getBoldStyle(fontSize: 12, color: ColorManager.primaryGreen)),
            ),
            SizedBox(height: 4.h),
            Text(
              (title == null || title!.trim().isEmpty)
                  ? "طلب خاص (هاتلي)"
                  : title!.trim(),
              style: getBoldStyle(fontSize: 22, color: ColorManager.gradientDark),
              textAlign: TextAlign.center,
            ),
            Text("اطلب أي شيء من أي مكان نوصله لبابك", style: getRegularStyle(fontSize: 13, color: Colors.grey)),
          ],
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}
