import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/routes/routes.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../../core/widgets/custom_button.dart';
import '../../logic/custom_order_cubit.dart';
import '../../logic/custom_order_state.dart';

import '../widgets/info_banner.dart';
import '../widgets/image_picker_section.dart';
import '../widgets/suggestions_bar.dart';
import '../widgets/payment_method_section.dart';

class CustomOrderScreen extends StatefulWidget {
  const CustomOrderScreen({super.key});

  @override
  State<CustomOrderScreen> createState() => _CustomOrderScreenState();
}

class _CustomOrderScreenState extends State<CustomOrderScreen> {
  var _loadingDialogOpen = false;

  void _closeLoadingDialog() {
    if (!_loadingDialogOpen || !mounted) return;
    _loadingDialogOpen = false;
    // The dialog is on the root navigator. Popping the nearest one
    // would remove the Hatly page instead.
    Navigator.of(context, rootNavigator: true).pop();
  }

  void _openOrder(int? orderId) {
    final navigator = Navigator.of(context);
    navigator.popUntil((route) => route.isFirst);
    if (orderId != null && orderId > 0) {
      navigator.pushNamed(Routes.orderTracking, arguments: orderId);
      return;
    }
    navigator.pushNamed(Routes.orders);
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<CustomOrderCubit>();
    final title = cubit.serviceTitle?.trim();
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F5),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        toolbarHeight: 68,
        iconTheme: const IconThemeData(color: ColorManager.gradientDark),
        title: Column(
          children: [
            Text(
              (title == null || title.isEmpty) ? 'طلب هاتلي' : title,
              style: getBoldStyle(
                fontSize: 18,
                color: ColorManager.gradientDark,
              ),
            ),
            Text(
              'نوصل طلبك من أي مكان',
              style: getRegularStyle(
                fontSize: 12,
                color: ColorManager.subtitleColor,
              ),
            ),
          ],
        ),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: ColoredBox(
            color: Color(0xFFE8EEEE),
            child: SizedBox(height: 1, width: double.infinity),
          ),
        ),
      ),
      body: BlocConsumer<CustomOrderCubit, CustomOrderState>(
          listener: (context, state) {
            if (state is CustomOrderLoading) {
              _loadingDialogOpen = true;
              UiUtils.showLoadingDialog(
                  context, message: "جاري إرسال طلبك الخاص...");
            } else if (state is CustomOrderSuccess) {
              _closeLoadingDialog();
              _openOrder(state.orderId);
            } else if (state is CustomOrderError) {
              _closeLoadingDialog();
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

            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 20.h),
                    child: Column(
                      children: [
                        const InfoBanner(),
                        SizedBox(height: 14.h),
                        _section(
                          title: 'المستلم',
                          icon: Icons.person_outline_rounded,
                          children: [
                            _field(
                              label: 'الاسم',
                              child: TextField(
                                controller: cubit.recipientNameController,
                                textDirection: TextDirection.rtl,
                                style: _inputStyle(),
                                decoration: _fieldDecoration('اسم من سيستلم الطلب'),
                              ),
                            ),
                            _field(
                              label: 'الهاتف',
                              child: TextField(
                                controller: cubit.phoneController,
                                keyboardType: TextInputType.phone,
                                textDirection: TextDirection.ltr,
                                style: _inputStyle(),
                                decoration: _fieldDecoration('رقم هاتف المستلم'),
                              ),
                            ),
                          ],
                        ),
                        _section(
                          title: 'المسار',
                          icon: Icons.route_rounded,
                          children: [
                            _field(
                              label: 'الاستلام',
                              child: TextField(
                                controller: cubit.pickupAddressController,
                                maxLines: 2,
                                textDirection: TextDirection.rtl,
                                style: _inputStyle(),
                                decoration: _fieldDecoration(
                                  'من أين يحضر المندوب الطلب؟',
                                ),
                              ),
                            ),
                            _field(
                              label: 'التسليم',
                              trailing: TextButton.icon(
                                onPressed: () async {
                                  await Navigator.pushNamed(
                                    context,
                                    Routes.address,
                                  );
                                  if (!context.mounted) return;
                                  await context
                                      .read<CustomOrderCubit>()
                                      .refreshDeliveryAddress(
                                        overwriteDropoff: true,
                                      );
                                },
                                icon: Icon(
                                  Icons.my_location_rounded,
                                  size: 16.sp,
                                  color: ColorManager.gradientDark,
                                ),
                                label: Text(
                                  'عنواني',
                                  style: getBoldStyle(
                                    fontSize: 12,
                                    color: ColorManager.gradientDark,
                                  ),
                                ),
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 8.w,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                              child: TextField(
                                controller: cubit.dropoffAddressController,
                                maxLines: 2,
                                textDirection: TextDirection.rtl,
                                style: _inputStyle(),
                                decoration: _fieldDecoration(
                                  'أين يسلم المندوب الطلب؟',
                                ),
                              ),
                            ),
                          ],
                        ),
                        _section(
                          title: 'تفاصيل الطلب',
                          icon: Icons.edit_note_rounded,
                          children: [
                            TextField(
                              controller: cubit.detailsController,
                              maxLines: 4,
                              textDirection: TextDirection.rtl,
                              style: _inputStyle(),
                              decoration: _fieldDecoration(
                                'الاسم، الكمية، أو المتجر المفضل',
                              ),
                            ),
                            SizedBox(height: 10.h),
                            SuggestionsBar(
                              onSuggestionTap: cubit.addSuggestionToFields,
                            ),
                          ],
                        ),
                        ImagePickerSection(
                          selectedImage: cubit.selectedImage,
                          onImageSelected: cubit.setCompressedImage,
                        ),
                        SizedBox(height: 16.h),
                        PaymentMethodSection(
                          selectedMethod: cubit.selectedPaymentMethod,
                          onMethodChanged: cubit.changePaymentMethod,
                          transferReceipt: cubit.transferReceiptImage,
                          onReceiptSelected: cubit.setTransferReceiptImage,
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.fromLTRB(
                    16.w,
                    12.h,
                    16.w,
                    12.h + MediaQuery.paddingOf(context).bottom,
                  ),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    border: Border(top: BorderSide(color: Color(0xFFE8EEEE))),
                  ),
                  child: CustomButton(
                    text: 'إرسال الطلب',
                    backgroundColor: ColorManager.gradientDark,
                    textColor: Colors.white,
                    onPressed: cubit.submitCustomOrder,
                  ),
                ),
              ],
            );
          },
      ),
    );
  }

  TextStyle _inputStyle() {
    return getRegularStyle(fontSize: 14, color: ColorManager.titleColor);
  }

  Widget _section({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(bottom: 14.h),
      padding: EdgeInsets.fromLTRB(14.w, 14.h, 14.w, 14.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: const Color(0xFFE8EEEE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32.w,
                height: 32.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: ColorManager.gradientLight.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10.r),
                ),
                child: Icon(icon, size: 18.sp, color: ColorManager.gradientDark),
              ),
              SizedBox(width: 8.w),
              Text(
                title,
                style: getBoldStyle(
                  fontSize: 15,
                  color: ColorManager.gradientDark,
                ),
              ),
            ],
          ),
          SizedBox(height: 14.h),
          ...children,
        ],
      ),
    );
  }

  Widget _field({
    required String label,
    required Widget child,
    Widget? trailing,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                label,
                style: getMediumStyle(
                  fontSize: 13,
                  color: ColorManager.subtitleColor,
                ),
              ),
              const Spacer(),
              if (trailing != null) trailing,
            ],
          ),
          SizedBox(height: 6.h),
          child,
        ],
      ),
    );
  }

  InputDecoration _fieldDecoration(String hint) {
    return InputDecoration(
      hintText: hint,
      hintStyle: getRegularStyle(fontSize: 13, color: const Color(0xFF9AABA3)),
      hintTextDirection: TextDirection.rtl,
      filled: true,
      fillColor: const Color(0xFFF4F7F5),
      contentPadding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 12.h),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14.r),
        borderSide: const BorderSide(color: ColorManager.gradientLight),
      ),
    );
  }
}