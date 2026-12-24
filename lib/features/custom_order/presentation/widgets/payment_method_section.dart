import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/payment_config.dart';
import '../../../../core/utils/ui_utils.dart';
import '../../../product/data/models/payment_destination_model.dart';

class PaymentMethodSection extends StatelessWidget {
  final String selectedMethod;
  final Function(String) onMethodChanged;
  final File? transferReceipt;
  final Function(File) onReceiptSelected;
  final List<PaymentDestinationModel> destinations;
  final int? selectedDestinationId;
  final ValueChanged<int> onDestinationSelected;
  final bool destinationsLoading;
  final String? destinationsError;
  final VoidCallback onRetryDestinations;

  const PaymentMethodSection({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.transferReceipt,
    required this.onReceiptSelected,
    required this.destinations,
    required this.selectedDestinationId,
    required this.onDestinationSelected,
    required this.destinationsLoading,
    required this.destinationsError,
    required this.onRetryDestinations,
  });

  bool get _isTransfer => selectedMethod == PaymentConfig.wallet;

  Future<void> _pickReceipt(
    BuildContext parentContext,
    BuildContext sheetContext,
    ImageSource source,
  ) async {
    Navigator.of(sheetContext, rootNavigator: true).pop();
    try {
      final pickedFile = await ImagePicker().pickImage(
        source: source,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 35,
      );
      if (pickedFile != null) {
        onReceiptSelected(File(pickedFile.path));
      }
    } catch (_) {
      if (parentContext.mounted) {
        UiUtils.showSnackBarError(
          parentContext,
          "تعذر فتح الكاميرا أو المعرض، حاول مرة أخرى",
        );
      }
    }
  }

  void _showReceiptPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (sheetContext) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: ColorManager.primaryGreen,
              ),
              title: Text(
                'اختيار إيصال التحويل من المعرض',
                style: getMediumStyle(
                  fontSize: 14,
                  color: ColorManager.gradientDark,
                ),
              ),
              onTap: () => _pickReceipt(context, sheetContext, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: ColorManager.primaryGreen,
              ),
              title: Text(
                'تصوير الشاشة الفورية للإيصال',
                style: getMediumStyle(
                  fontSize: 14,
                  color: ColorManager.gradientDark,
                ),
              ),
              onTap: () => _pickReceipt(context, sheetContext, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyNumber(BuildContext context, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    UiUtils.showSnackBarSuccess(context, 'تم نسخ الرقم');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          'طريقة الدفع',
          style: getBoldStyle(fontSize: 15, color: ColorManager.gradientDark),
        ),
        SizedBox(height: 10.h),
        Row(
          children: [
            Expanded(
              child: _MethodCard(
                selected: _isTransfer,
                title: 'تحويل',
                subtitle: 'فودافون / انستا',
                icon: Icons.phone_android_rounded,
                onTap: () => onMethodChanged(PaymentConfig.wallet),
              ),
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: _MethodCard(
                selected: selectedMethod == PaymentConfig.cash,
                title: 'نقدي',
                subtitle: 'عند الاستلام',
                icon: Icons.payments_outlined,
                onTap: () => onMethodChanged(PaymentConfig.cash),
              ),
            ),
          ],
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: _isTransfer
              ? Container(
                  width: double.infinity,
                  margin: EdgeInsets.only(top: 12.h),
                  padding: EdgeInsets.all(12.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.04),
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(
                      color: ColorManager.primaryGreen.withValues(alpha: 0.15),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'اختر رقم التحويل:',
                        style: getBoldStyle(
                          fontSize: 13,
                          color: ColorManager.gradientDark,
                        ),
                      ),
                      SizedBox(height: 8.h),
                      _buildDestinations(context),
                      Divider(
                        height: 16.h,
                        color: Colors.grey.withValues(alpha: 0.15),
                      ),
                      Text(
                        'من فضلك ارفع صورة التحويل سواء بالكاميرا أو الجاليري *',
                        style: getMediumStyle(
                          fontSize: 12,
                          color: Colors.redAccent,
                        ),
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 8.h),
                      GestureDetector(
                        onTap: () => _showReceiptPicker(context),
                        child: Container(
                          width: double.infinity,
                          height: 75.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.r),
                            border: Border.all(
                              color: ColorManager.primaryGreen.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                          child: transferReceipt == null
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(
                                      Icons.cloud_upload_outlined,
                                      color: ColorManager.gradientLight,
                                      size: 20,
                                    ),
                                    SizedBox(width: 6.w),
                                    Text(
                                      'اضغط لإرفاق إيصال الدفع الرقمي',
                                      style: getBoldStyle(
                                        fontSize: 12,
                                        color: ColorManager.gradientDark,
                                      ),
                                    ),
                                  ],
                                )
                              : ClipRRect(
                                  borderRadius: BorderRadius.circular(10.r),
                                  child: Image.file(
                                    transferReceipt!,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _buildDestinations(BuildContext context) {
    if (destinationsLoading) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 12.h),
        child: const Center(
          child: CircularProgressIndicator(color: ColorManager.primaryGreen),
        ),
      );
    }

    if (destinations.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            destinationsError ?? 'تعذر تحميل أرقام التحويل',
            style: getMediumStyle(fontSize: 12, color: Colors.redAccent),
            textDirection: TextDirection.rtl,
          ),
          TextButton(
            onPressed: onRetryDestinations,
            child: Text(
              'إعادة المحاولة',
              style: getBoldStyle(
                fontSize: 12,
                color: ColorManager.primaryGreen,
              ),
            ),
          ),
        ],
      );
    }

    return Column(
      children: [
        for (final destination in destinations) ...[
          _DestinationTile(
            destination: destination,
            selected: destination.id == selectedDestinationId,
            onTap: () => onDestinationSelected(destination.id),
            onCopy: () => _copyNumber(context, destination.phone),
          ),
          if (destination != destinations.last) SizedBox(height: 8.h),
        ],
      ],
    );
  }
}

class _MethodCard extends StatelessWidget {
  final bool selected;
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _MethodCard({
    required this.selected,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selected
                ? ColorManager.primaryGreen
                : Colors.grey.withValues(alpha: 0.2),
            width: 1.5,
          ),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: ColorManager.primaryGreen,
              size: 20,
            ),
            SizedBox(width: 4.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: getBoldStyle(
                      fontSize: 13,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: getRegularStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
            SizedBox(width: 4.w),
            Icon(
              icon,
              color: ColorManager.gradientDark.withValues(alpha: 0.6),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

class _DestinationTile extends StatelessWidget {
  final PaymentDestinationModel destination;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  const _DestinationTile({
    required this.destination,
    required this.selected,
    required this.onTap,
    required this.onCopy,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
        decoration: BoxDecoration(
          color: selected
              ? ColorManager.primaryGreen.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: selected
                ? ColorManager.primaryGreen
                : Colors.grey.withValues(alpha: 0.2),
          ),
        ),
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_off_rounded,
              color: ColorManager.primaryGreen,
              size: 20,
            ),
            SizedBox(width: 8.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    destination.name,
                    style: getBoldStyle(
                      fontSize: 13,
                      color: ColorManager.gradientDark,
                    ),
                  ),
                  SelectableText(
                    destination.phone,
                    textDirection: TextDirection.ltr,
                    style: getBoldStyle(
                      fontSize: 14,
                      color: ColorManager.primaryGreen,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onCopy,
              tooltip: 'نسخ الرقم',
              icon: const Icon(
                Icons.copy_rounded,
                color: ColorManager.gradientDark,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
