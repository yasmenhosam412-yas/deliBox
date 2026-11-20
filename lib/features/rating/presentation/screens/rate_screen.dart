import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../logic/rating_cubit.dart';
import '../../logic/rating_state.dart';

class RateScreen extends StatelessWidget {
  const RateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RatingCubit, RatingState>(
      listener: (context, state) {
        if (state is RatingLoading) {
          UiUtils.showLoadingDialog(context, message: "جاري حفظ تقييمك..");
        }
        if (state is RatingSuccess) {
          UiUtils.hideLoadingDialog(context);
          Navigator.pushNamedAndRemoveUntil(context, Routes.home, (route) => false);
        }
        if (state is RatingError) {
          UiUtils.hideLoadingDialog(context);
          UiUtils.showSnackBarError(
            context,
            state.error,
            onRetry: context.read<RatingCubit>().submitRating,
          );
        }
      },
      builder: (context, state) {
        final cubit = BlocProvider.of<RatingCubit>(context);

        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("التقييم إجباري لضمان جودة خدمة DeliBox")),
              );
            }
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            body: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Spacer(),

                    CircleAvatar(
                      radius: 46.r,
                      backgroundColor: ColorManager.gradientLight.withValues(alpha: 0.1),
                      child: const Icon(Icons.star_outline_rounded, color: ColorManager.primaryGreen, size: 48),
                    ),
                    SizedBox(height: 24.h),


                    Text("تقييمك لآخر طلب", style: getBoldStyle(fontSize: 22, color: ColorManager.gradientDark)),
                    SizedBox(height: 8.h),
                    Text(
                      "رأيك يهمنا جداً! من فضلك قيم تجربتك مع المندوب وجودة المنتجات لمساعدتنا على تحسين الخدمة بمشتول.",
                      style: getRegularStyle(fontSize: 13, color: Colors.grey),
                      textAlign: TextAlign.center,
                      textDirection: TextDirection.rtl,
                    ),
                    SizedBox(height: 32.h),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final starNumber = index + 1;
                        final isFilled = cubit.selectedStars >= starNumber;
                        return GestureDetector(
                          onTap: () => cubit.updateStars(starNumber),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            margin: EdgeInsets.symmetric(horizontal: 4.w),
                            child: Icon(
                              Icons.star_rounded,
                              color: isFilled ? Colors.amber : Colors.grey.withValues(alpha: 0.3),
                              size: 42.sp,
                            ),
                          ),
                        );
                      }),
                    ),
                    SizedBox(height: 32.h),

                    TextField(
                      controller: cubit.commentController,
                      maxLines: 3,
                      textDirection: TextDirection.rtl,
                      decoration: InputDecoration(
                        hintText: "اكتب لنا أي ملاحظات أو شكاوى بخصوص الطلب (اختياري)...",
                        hintStyle: getRegularStyle(fontSize: 12, color: Colors.grey.withValues(alpha: 0.7)),
                        hintTextDirection: TextDirection.rtl,
                        filled: true,
                        fillColor: Colors.grey.withValues(alpha: 0.04),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: Colors.grey.withValues(alpha: 0.15))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16.r), borderSide: BorderSide(color: ColorManager.primaryGreen)),
                      ),
                    ),

                    const Spacer(),

                    CustomButton(
                      text: "إرسال التقييم وإنهاء الطلب",
                      backgroundColor: cubit.selectedStars == 0 ? Colors.grey : ColorManager.gradientDark,
                      textColor: Colors.white,
                      onPressed: () => cubit.submitRating(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
