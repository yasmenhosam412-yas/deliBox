import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/resources/color_manager.dart';
import '../../../core/resources/styles_manager.dart';
import '../../../core/utils/payment_config.dart';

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

  const CartPaymentSection({
    super.key,
    required this.method,
    required this.onMethodChanged,
    required this.receipt,
    required this.onReceiptChanged,
    required this.totalAmount,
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
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            const SnackBar(
              content: Text("تعذر اختيار الصورة، حاول مرة أخرى"),
              backgroundColor: ColorManager.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
      }
    }
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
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

  Future<void> _copyNumber(BuildContext context) async {
    final digits = PaymentConfig.walletNumber.replaceAll(' ', '');
    await Clipboard.setData(ClipboardData(text: digits));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          content: Text("تم نسخ الرقم"),
          duration: Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
        ),
      );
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
                  subtitle: PaymentConfig.walletName,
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
              "حوّل المبلغ إلى الرقم التالي:",
              style: getMediumStyle(
                fontSize: 13,
                color: ColorManager.gradientDark,
              ),
            ),
            SizedBox(height: 8.h),
            Row(
              children: [
                Expanded(
                  child: SelectableText(
                    PaymentConfig.walletNumber,
                    textDirection: TextDirection.ltr,
                    textAlign: TextAlign.right,
                    style: getBoldStyle(
                      fontSize: 18,
                      color: ColorManager.primaryGreen,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _copyNumber(context),
                  tooltip: "نسخ الرقم",
                  icon: const Icon(
                    Icons.copy_rounded,
                    color: ColorManager.gradientDark,
                    size: 20,
                  ),
                ),
              ],
            ),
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
