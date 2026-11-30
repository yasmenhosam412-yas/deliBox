import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../logic/custom_order_cubit.dart';
import '../../logic/custom_order_state.dart';

import '../widgets/custom_order_header.dart';
import '../widgets/info_banner.dart';
import '../widgets/image_picker_section.dart';
import '../widgets/suggestions_bar.dart';
import '../widgets/payment_method_section.dart';

class CustomOrderScreen extends StatelessWidget {
  const CustomOrderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFB),
      body: SafeArea(
        child: BlocConsumer<CustomOrderCubit, CustomOrderState>(
          listener: (context, state) {
            if (state is CustomOrderLoading) {
              UiUtils.showLoadingDialog(
                  context, message: "جاري إرسال طلبك الخاص...");
            } else if (state is CustomOrderSuccess) {
              UiUtils.hideLoadingDialog(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: ColorManager.primaryGreen,
                  behavior: SnackBarBehavior.floating,
                  content: const Text(
                    "تم إرسال طلبك الخاص (هاتلي) بنجاح! تابع حركته الآن.",
                    style: TextStyle(fontFamily: 'Cairo', color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
              // العودة للخلف بعد نجاح الطلب
              Navigator.pop(context);
            } else if (state is CustomOrderError) {
              UiUtils.hideLoadingDialog(context);
              UiUtils.showSnackBarError(
                context,
                state.message,
                onRetry: () =>
                    context.read<CustomOrderCubit>().submitCustomOrder(),
              );
            }
          },
          builder: (context, state) {
            final cubit = context.read<CustomOrderCubit>();

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
              child: Column(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          const CustomOrderHeader(),
                          SizedBox(height: 16.h),
                          const InfoBanner(),
                          SizedBox(height: 20.h),

                          // --- رقم الهاتف (يُسحب تلقائياً من الكاش) ---
                          Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              "رقم الهاتف المسجل للطلب",
                              style: getMediumStyle(fontSize: 13,
                                  color: ColorManager.gradientDark),
                            ),
                          ),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: cubit.phoneController,
                            enabled: false,
                            // مغلق لأنه يُسحب من SharedPreferences
                            textDirection: TextDirection.ltr,
                            style: getBoldStyle(
                                fontSize: 16, color: ColorManager.gradientDark),
                            decoration: InputDecoration(
                              prefixIcon: Icon(Icons.phone_in_talk_rounded,
                                  color: ColorManager.primaryGreen),
                              filled: true,
                              fillColor: Colors.grey.withValues(alpha: 0.08),
                              hintText: "جاري جلب الرقم...",
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),

                          // --- تفاصيل الطلب ---
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text("اكتب كل احتياجاتك بدقة",
                                  style: getRegularStyle(
                                      fontSize: 12, color: Colors.grey)),
                              Text("تفاصيل الطلب *", style: getBoldStyle(
                                  fontSize: 14,
                                  color: ColorManager.gradientDark)),
                            ],
                          ),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: cubit.detailsController,
                            maxLines: 4,
                            textDirection: TextDirection.rtl,
                            style: getRegularStyle(
                                fontSize: 14, color: ColorManager.titleColor),
                            decoration: InputDecoration(
                              hintText: "اكتب بالتفصيل المنتجات المطلوبة (الاسم، التركيز، الكمية، أو المتجر المفضل)...",
                              hintStyle: getRegularStyle(fontSize: 13,
                                  color: Colors.grey.withValues(alpha: 0.7)),
                              hintTextDirection: TextDirection.rtl,
                              filled: true,
                              fillColor: Colors.white,
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: BorderSide(
                                    color: Colors.grey.withValues(alpha: 0.2)),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(16.r),
                                borderSide: const BorderSide(
                                    color: ColorManager.primaryGreen),
                              ),
                            ),
                          ),
                          SizedBox(height: 8.h),

                          // --- مقترحات سريعة ---
                          SuggestionsBar(onSuggestionTap: (text) =>
                              cubit.addSuggestionToFields(text)),
                          SizedBox(height: 24.h),

                          // --- إرفاق صورة (اختياري) ---
                          ImagePickerSection(
                            selectedImage: cubit.selectedImage,
                            onImageSelected: (image) =>
                                cubit.setCompressedImage(image),
                          ),
                          SizedBox(height: 24.h),

                          // --- وسيلة الدفع ---
                          PaymentMethodSection(
                            selectedMethod: cubit.selectedPaymentMethod,
                            onMethodChanged: (method) =>
                                cubit.changePaymentMethod(method),
                            transferReceipt: cubit.transferReceiptImage,
                            onReceiptSelected: (image) =>
                                cubit.setTransferReceiptImage(image),
                          ),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),

                  // --- زر الإرسال النهائي ---
                  CustomButton(
                    text: "إرسال طلب هاتلي للمندوب",
                    backgroundColor: ColorManager.gradientDark,
                    textColor: Colors.white,
                    onPressed: () => cubit.submitCustomOrder(),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}