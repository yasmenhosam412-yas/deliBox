import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/routes/routes.dart';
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
              final navigator = Navigator.of(context);
              final orderId = state.orderId;
              final orderLabel = orderId != null ? ' رقم #$orderId' : '';
              final message = state.message.trim().isNotEmpty
                  ? state.message.trim()
                  : 'تم إرسال طلب هاتلي بنجاح$orderLabel';
              navigator.pop();
              final host = navigator.context;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!host.mounted) return;
                UiUtils.showSnackBar(
                  host,
                  message,
                  kind: SnackKind.success,
                  duration: const Duration(seconds: 5),
                  actionLabel: orderId == null ? null : 'تتبع الطلب',
                  onAction: orderId == null
                      ? null
                      : () => navigator.pushNamed(
                            Routes.orderTracking,
                            arguments: orderId,
                          ),
                );
              });
            } else if (state is CustomOrderError) {
              if (ModalRoute.of(context)?.isCurrent != true) {
                UiUtils.hideLoadingDialog(context);
              }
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
                          CustomOrderHeader(title: cubit.serviceTitle),
                          SizedBox(height: 16.h),
                          InfoBanner(message: cubit.description),
                          SizedBox(height: 20.h),

                          _label("عنوان الاستلام *"),
                          SizedBox(height: 6.h),
                          _field(
                            controller: cubit.pickupAddressController,
                            hint: "من أين يستلم المندوب الطلب؟",
                            maxLines: 2,
                          ),
                          SizedBox(height: 20.h),

                          _label("اسم المستلم *"),
                          SizedBox(height: 6.h),
                          _field(
                            controller: cubit.recipientNameController,
                            hint: "اسم الشخص الذي سيستلم الطلب",
                          ),
                          SizedBox(height: 20.h),

                          _label("رقم هاتف المستلم *"),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: cubit.phoneController,
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.next,
                            maxLength: 11,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                            ],
                            decoration: InputDecoration(
                              hintText: "01xxxxxxxxx",
                              counterText: '',
                              prefixIcon: const Icon(Icons.phone_android),
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12.r)),
                            ),
                          ),
                          SizedBox(height: 20.h),

                          _label("عنوان التسليم *"),
                          SizedBox(height: 6.h),
                          TextField(
                            controller: cubit.dropoffAddressController,
                            maxLines: 2,
                            textInputAction: TextInputAction.next,
                            onChanged: cubit.onDropoffAddressEdited,
                            decoration: InputDecoration(
                              hintText: "إلى أين يتم توصيل الطلب؟",
                              filled: true,
                              fillColor: Colors.white,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12.r),
                              ),
                            ),
                          ),
                          SizedBox(height: 20.h),

                          _label("تفاصيل الطلب *"),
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

                          PaymentMethodSection(
                            selectedMethod: cubit.selectedPaymentMethod,
                            onMethodChanged: cubit.changePaymentMethod,
                            transferReceipt: cubit.transferReceiptImage,
                            onReceiptSelected: cubit.setTransferReceiptImage,
                            destinations: cubit.paymentDestinations,
                            selectedDestinationId: cubit.selectedDestinationId,
                            onDestinationSelected:
                                cubit.selectPaymentDestination,
                            destinationsLoading: cubit.destinationsLoading,
                            destinationsError: cubit.destinationsError,
                            onRetryDestinations: cubit.fetchPaymentDestinations,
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

  Widget _label(String text) {
    return Text(
      text,
      style: getBoldStyle(fontSize: 14, color: ColorManager.gradientDark),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      textInputAction: TextInputAction.next,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
        ),
      ),
    );
  }
}