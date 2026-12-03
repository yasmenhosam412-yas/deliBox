import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/resources/color_manager.dart';
import '../../../../core/resources/styles_manager.dart';
import '../../../../core/utils/payment_config.dart';

class PaymentMethodSection extends StatelessWidget {
  final String selectedMethod;
  final Function(String) onMethodChanged;
  final File? transferReceipt;
  final Function(File) onReceiptSelected;

  const PaymentMethodSection({
    super.key,
    required this.selectedMethod,
    required this.onMethodChanged,
    required this.transferReceipt,
    required this.onReceiptSelected,
  });

  Future<void> _pickReceipt(BuildContext context, ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(
      source: source,
      maxWidth: 600,
      maxHeight: 600,
      imageQuality: 35,
    );
    if (pickedFile != null) {
      onReceiptSelected(File(pickedFile.path));
    }
    if (context.mounted) Navigator.pop(context);
  }

  void _showReceiptPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16.r))),
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: ColorManager.primaryGreen),
              title: Text('اختيار إيصال التحويل من المعرض', style: getMediumStyle(fontSize: 14, color: ColorManager.gradientDark)),
              onTap: () => _pickReceipt(context, ImageSource.gallery),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: ColorManager.primaryGreen),
              title: Text('تصوير الشاشة الفورية للإيصال', style: getMediumStyle(fontSize: 14, color: ColorManager.gradientDark)),
              onTap: () => _pickReceipt(context, ImageSource.camera),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text("طريقة الدفع", style: getBoldStyle(fontSize: 15, color: ColorManager.gradientDark)),
        SizedBox(height: 10.h),
        Row(
          children: [
            // 1. Electronic Wallet Card Selector
            Expanded(
              child: GestureDetector(
                onTap: () => onMethodChanged(PaymentConfig.wallet),
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: selectedMethod == PaymentConfig.wallet ? ColorManager.primaryGreen : Colors.grey.withValues(alpha: 0.2), width: 1.5),
                  ),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      Icon(selectedMethod == PaymentConfig.wallet ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: ColorManager.primaryGreen, size: 20),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("محفظة", style: getBoldStyle(fontSize: 13, color: ColorManager.gradientDark)),
                            Text("فودافون كاش", style: getRegularStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(Icons.phone_android_rounded, color: ColorManager.gradientDark.withValues(alpha: 0.6), size: 18),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(width: 8.w),

            Expanded(
              child: GestureDetector(
                onTap: () => onMethodChanged(PaymentConfig.cash),
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: selectedMethod == PaymentConfig.cash ? ColorManager.primaryGreen : Colors.grey.withValues(alpha: 0.2), width: 1.5),
                  ),
                  child: Row(
                    textDirection: TextDirection.rtl,
                    children: [
                      Icon(selectedMethod == PaymentConfig.cash ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: ColorManager.primaryGreen, size: 20),
                      SizedBox(width: 4.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text("نقدي", style: getBoldStyle(fontSize: 13, color: ColorManager.gradientDark)),
                            Text("عند الاستلام", style: getRegularStyle(fontSize: 10, color: Colors.grey)),
                          ],
                        ),
                      ),
                      SizedBox(width: 4.w),
                      Icon(Icons.payments_outlined, color: ColorManager.gradientDark.withValues(alpha: 0.6), size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          child: selectedMethod == PaymentConfig.wallet
              ? Container(
            width: double.infinity,
            margin: EdgeInsets.only(top: 12.h),
            padding: EdgeInsets.all(12.w),
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.04),
              borderRadius: BorderRadius.circular(12.r),
              border: Border.all(color: ColorManager.primaryGreen.withValues(alpha: 0.15)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Wallet Phone Field Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  textDirection: TextDirection.rtl,
                  children: [
                    Text("رقم محفظة كاش للتوصيل:", style: getBoldStyle(fontSize: 13, color: ColorManager.gradientDark)),
                    SelectableText(
                      PaymentConfig.walletNumber,
                      textDirection: TextDirection.ltr,
                      textAlign: TextAlign.left,
                      style: getBoldStyle(
                        fontSize: 14,
                        color: ColorManager.primaryGreen,
                      ),
                    ),
                  ],
                ),
                Divider(height: 16.h, color: Colors.grey.withValues(alpha: 0.15)),
                Text("من فضلك ارفع صورة التحويل سواء بالكاميرا أو الجاليري *", style: getMediumStyle(fontSize: 12, color: Colors.redAccent), textDirection: TextDirection.rtl),
                SizedBox(height: 8.h),

                GestureDetector(
                  onTap: () => _showReceiptPicker(context),
                  child: Container(
                    width: double.infinity,
                    height: 75.h,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10.r),
                      border: Border.all(color: ColorManager.primaryGreen.withValues(alpha: 0.3)),
                    ),
                    child: transferReceipt == null
                        ? Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.cloud_upload_outlined, color: ColorManager.gradientLight, size: 20),
                        SizedBox(width: 6.w),
                        Text("اضغط لإرفاق إيصال الدفع الرقمي", style: getBoldStyle(fontSize: 12, color: ColorManager.gradientDark)),
                      ],
                    )
                        : ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: Image.file(transferReceipt!, fit: BoxFit.cover),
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
}
