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
                const SnackBar(
                  backgroundColor: ColorManager.primaryGreen,
                  content: Text("تم إرسال طلبك بنجاح!"),
                ),
              );
              Navigator.pop(context);
            } else if (state is CustomOrderError) {
              UiUtils.hideLoadingDialog(context);
              UiUtils.showSnackBarError(context, state.message);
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const CustomOrderHeader(),
                          SizedBox(height: 16.h),
                          const InfoBanner(),
                          SizedBox(height: 20.h),

                          Text("رقم الهاتف المسجل",
                              style: getBoldStyle(fontSize: 14,color: ColorManager.gradientDark )),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: cubit.phoneController,
                            enabled: false,
                            decoration: InputDecoration(
                              prefixIcon: const Icon(Icons.phone_android),
                              filled: true,
                              fillColor: Colors.grey.withValues(alpha : 0.05),
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                  borderSide: BorderSide.none),
                            ),
                          ),
                          SizedBox(height: 20.h),

                          Text("تفاصيل الطلب *",
                              style: getBoldStyle(fontSize: 14 , color: ColorManager.gradientDark)),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: cubit.detailsController,
                            maxLines: 4,
                            decoration: InputDecoration(
                              hintText: "ماذا تحتاج؟ (مثلاً: دواء معين، طلب من متجر...)",
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16.r)),
                            ),
                          ),
                          SizedBox(height: 8.h),
                          SuggestionsBar(
                              onSuggestionTap: cubit.addSuggestionToFields),
                          SizedBox(height: 24.h),

                          ImagePickerSection(
                            selectedImage: cubit.selectedImage,
                            onImageSelected: cubit.setCompressedImage,
                          ),
                          SizedBox(height: 24.h),

                          // ربط قسم الدفع بالبيانات القادمة من الباك أند
                          PaymentMethodSection(
                            selectedMethod: cubit.selectedPaymentMethod,
                            onMethodChanged: cubit.changePaymentMethod,
                            transferReceipt: cubit.transferReceiptImage,
                            onReceiptSelected: cubit.setTransferReceiptImage,
                            // افترضنا أن الويدجت تستقبل destinations لعرضها
                            // destinations: cubit.paymentDestinations,
                          ),
                          SizedBox(height: 16.h),
                        ],
                      ),
                    ),
                  ),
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