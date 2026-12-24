import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/resources/color_manager.dart';
import '../../../core/utils/ui_utils.dart';
import '../../../core/resources/styles_manager.dart';
import '../../../core/utils/payment_config.dart';
import '../../product/data/models/payment_destination_model.dart';

/// Payment method picker for the cart: cash on delivery, or wallet transfer
/// (shows the number to transfer to and lets the user attach the receipt).
class CartPaymentSection extends StatelessWidget {
  /// [PaymentConfig.cash] or [PaymentConfig.wallet].
  final String method;
  final ValueChanged<String> onMethodChanged;
  final File? receipt;
  final ValueChanged<File?> onReceiptChanged;

  /// Amount the customer has to transfer.
  final double totalAmount;
  final List<PaymentDestinationModel> destinations;
  final int? selectedDestinationId;
  final ValueChanged<int> onDestinationSelected;
  final bool destinationsLoading;
  final String? destinationsError;
  final VoidCallback onRetryDestinations;

  const CartPaymentSection({
    super.key,
    required this.method,
    required this.onMethodChanged,
    required this.receipt,
    required this.onReceiptChanged,
    required this.totalAmount,
    required this.destinations,
    required this.selectedDestinationId,
    required this.onDestinationSelected,
    required this.destinationsLoading,
    required this.destinationsError,
    required this.onRetryDestinations,
  });

  bool get _isWallet => method == PaymentConfig.wallet;

  Future<void> _pickReceipt(BuildContext context, ImageSource source) async {
    Navigator.pop(context);
    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 1200,
        maxHeight: 1200,
        imageQuality: 60,
      );
      if (picked != null) onReceiptChanged(File(picked.path));
    } catch (_) {
      if (context.mounted) {
        UiUtils.showSnackBarError(context, "تعذر اختيار الصورة، حاول مرة أخرى");
      }
    }
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      useRootNavigator: true,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (sheetContext) => Directionality(
        textDirection: TextDirection.rtl,
        child: SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.photo_library_rounded,
                  color: ColorManager.primaryGreen,
                ),
                title: Text(
                  'اختيار صورة التحويل من المعرض',
                  style: getMediumStyle(
                    fontSize: 14,
                    color: ColorManager.gradientDark,
                  ),
                ),
                onTap: () => _pickReceipt(sheetContext, ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(
                  Icons.camera_alt_rounded,
                  color: ColorManager.primaryGreen,
                ),
                title: Text(
                  'تصوير إيصال التحويل',
                  style: getMediumStyle(
                    fontSize: 14,
                    color: ColorManager.gradientDark,
                  ),
                ),
                onTap: () => _pickReceipt(sheetContext, ImageSource.camera),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _copyNumber(BuildContext context, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    UiUtils.showSnackBarSuccess(context, "تم نسخ الرقم");
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "طريقة الدفع",
            style: getBoldStyle(fontSize: 16, color: ColorManager.gradientDark),
          ),
          SizedBox(height: 12.h),
          Row(
            textDirection: TextDirection.rtl,
            children: [
              Expanded(
                child: _MethodOption(
                  selected: !_isWallet,
                  icon: Icons.payments_outlined,
                  title: "نقدي",
                  subtitle: "عند الاستلام",
                  onTap: () => onMethodChanged(PaymentConfig.cash),
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: _MethodOption(
                  selected: _isWallet,
                  icon: Icons.phone_android_rounded,
                  title: "تحويل",
                  subtitle: "فودافون / انستا",
                  onTap: () => onMethodChanged(PaymentConfig.wallet),
                ),
              ),
            ],
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isWallet
                ? _buildTransferDetails(context)
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferDetails(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: 14.h),
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: ColorManager.primaryGreen.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(
          color: ColorManager.primaryGreen.withValues(alpha: 0.2),
        ),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "اختر رقم التحويل:",
              style: getMediumStyle(
                fontSize: 13,
                color: ColorManager.gradientDark,
              ),
            ),
            SizedBox(height: 8.h),
            _buildDestinations(context),
            SizedBox(height: 8.h),
            Text(
              "المبلغ المطلوب: ${totalAmount.toStringAsFixed(2)} ج.م",
              style: getBoldStyle(
                fontSize: 13,
                color: ColorManager.gradientDark,
              ),
            ),
            Divider(height: 22.h, color: Colors.grey.withValues(alpha: 0.2)),
            Text(
              "ارفع صورة التحويل (من الكاميرا أو المعرض) *",
              style: getMediumStyle(fontSize: 12, color: Colors.redAccent),
            ),
            SizedBox(height: 8.h),
            GestureDetector(
              onTap: () => _showPicker(context),
              child: Container(
                width: double.infinity,
                height: receipt == null ? 80.h : 160.h,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10.r),
                  border: Border.all(
                    color: ColorManager.primaryGreen.withValues(alpha: 0.35),
                  ),
                ),
                child: receipt == null
                    ? Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.cloud_upload_outlined,
                            color: ColorManager.gradientLight,
                            size: 22,
                          ),
                          SizedBox(width: 8.w),
                          Text(
                            "اضغط لإرفاق صورة التحويل",
                            style: getBoldStyle(
                              fontSize: 12,
                              color: ColorManager.gradientDark,
                            ),
                          ),
                        ],
                      )
                    : Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10.r),
                            child: Image.file(receipt!, fit: BoxFit.cover),
                          ),
                          PositionedDirectional(
                            top: 6.h,
                            end: 6.w,
                            child: InkWell(
                              onTap: () => onReceiptChanged(null),
                              child: CircleAvatar(
                                radius: 14.r,
                                backgroundColor: Colors.black54,
                                child: const Icon(
                                  Icons.close_rounded,
                                  color: Colors.white,
                                  size: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (receipt != null)
              Padding(
                padding: EdgeInsets.only(top: 6.h),
                child: TextButton.icon(
                  onPressed: () => _showPicker(context),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: const Text("تغيير الصورة"),
                ),
              ),
          ],
        ),
      ),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            destinationsError ?? 'تعذر تحميل أرقام التحويل',
            style: getMediumStyle(fontSize: 12, color: Colors.redAccent),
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
                crossAxisAlignment: CrossAxisAlignment.start,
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

class _MethodOption extends StatelessWidget {
  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MethodOption({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12.r),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: selected
              ? ColorManager.primaryGreen.withValues(alpha: 0.08)
              : Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: selected
                ? ColorManager.primaryGreen
                : Colors.grey.withValues(alpha: 0.25),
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
            SizedBox(width: 6.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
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
            Icon(
              icon,
              color: ColorManager.gradientDark.withValues(alpha: 0.6),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }
}
