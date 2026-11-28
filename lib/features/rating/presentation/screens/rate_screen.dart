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
          UiUtils.showLoadingDialog(context, message: 'جاري حفظ تقييمك..');
        }
        if (state is RatingSuccess) {
          UiUtils.hideLoadingDialog(context);
          Navigator.pushNamedAndRemoveUntil(
            context,
            Routes.home,
            (route) => false,
          );
        }
        if (state is RatingAlreadyDone) {
          UiUtils.hideLoadingDialog(context);
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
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
        final cubit = context.read<RatingCubit>();
        final order = cubit.order;

        return Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(20.w, 24.h, 20.w, 12.h),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: 46.r,
                          backgroundColor: ColorManager.gradientLight
                              .withValues(alpha: 0.1),
                          child: const Icon(
                            Icons.star_outline_rounded,
                            color: ColorManager.primaryGreen,
                            size: 48,
                          ),
                        ),
                        SizedBox(height: 24.h),
                        Text(
                          'قيّم طلبك',
                          style: getBoldStyle(
                            fontSize: 22,
                            color: ColorManager.gradientDark,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        SizedBox(height: 8.h),
                        Text(
                          'رأيك في الطلب يساعدنا نحسّن التجربة في المرة الجاية.',
                          style: getRegularStyle(
                            fontSize: 13,
                            color: Colors.grey,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        if (order != null && order.orderedItems.isNotEmpty) ...[
                          SizedBox(height: 20.h),
                          _OrderedItemsCard(items: order.orderedItems),
                        ],
                        SizedBox(height: 28.h),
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
                                  color: isFilled
                                      ? Colors.amber
                                      : Colors.grey.withValues(alpha: 0.3),
                                  size: 42.sp,
                                ),
                              ),
                            );
                          }),
                        ),
                        SizedBox(height: 24.h),
                        TextField(
                          controller: cubit.commentController,
                          maxLines: 3,
                          textDirection: TextDirection.rtl,
                          decoration: InputDecoration(
                            hintText:
                                'اكتب ملاحظاتك عن المكان أو الطلب (اختياري)...',
                            hintStyle: getRegularStyle(
                              fontSize: 12,
                              color: Colors.grey.withValues(alpha: 0.7),
                            ),
                            hintTextDirection: TextDirection.rtl,
                            filled: true,
                            fillColor: Colors.grey.withValues(alpha: 0.04),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: BorderSide(
                                color: Colors.grey.withValues(alpha: 0.15),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16.r),
                              borderSide: const BorderSide(
                                color: ColorManager.primaryGreen,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 16.h),
                  child: CustomButton(
                    text: 'إرسال التقييم',
                    backgroundColor: cubit.selectedStars == 0
                        ? Colors.grey
                        : ColorManager.gradientDark,
                    textColor: Colors.white,
                    onPressed: () => cubit.submitRating(),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OrderedItemsCard extends StatelessWidget {
  final List<String> items;

  const _OrderedItemsCard({required this.items});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: Colors.grey.withValues(alpha: 0.15)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'طلبك',
            style: getRegularStyle(
              fontSize: 12,
              color: ColorManager.subtitleColor,
            ),
          ),
          SizedBox(height: 10.h),
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0) SizedBox(height: 8.h),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.shopping_bag_outlined,
                  color: ColorManager.gradientDark,
                  size: 18.sp,
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Text(
                    items[i],
                    style: getBoldStyle(
                      fontSize: 15,
                      color: ColorManager.titleColor,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
