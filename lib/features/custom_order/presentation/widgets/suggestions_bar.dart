import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';

class SuggestionsBar extends StatelessWidget {
  final Function(String) onSuggestionTap;

  const SuggestionsBar({super.key, required this.onSuggestionTap});

  final List<String> suggestions = const ["+ اسم الدواء والتركيز", "+ أقبل البديل المماثل", "+ إحضار الفاتورة الرسمية"];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: EdgeInsets.only(bottom: 6.h, right: 4.w),
          child: Text("مقترحات سريعة:", style: getRegularStyle(fontSize: 12, color: Colors.grey)),
        ),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          reverse: true,
          physics: const BouncingScrollPhysics(),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: suggestions.map((text) => GestureDetector(
              onTap: () => onSuggestionTap(text.replaceAll("+ ", "")),
              child: Container(
                margin: EdgeInsets.only(left: 6.w),
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8.r),
                ),
                child: Text(text, style: getMediumStyle(fontSize: 12, color: ColorManager.gradientDark)),
              ),
            )).toList(),
          ),
        ),
      ],
    );
  }
}
