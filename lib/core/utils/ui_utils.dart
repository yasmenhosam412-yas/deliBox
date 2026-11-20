import 'package:flutter/material.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';

class UiUtils {
  static void showLoadingDialog(
    BuildContext context, {
    String message = "جاري إرسال كود التحقق...",
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return PopScope(
          canPop: false,
          onPopInvokedWithResult: (didPop, result) {
            if (didPop) return;
          },
          child: AlertDialog(
            backgroundColor: ColorManager.backgroundBlack,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            content: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              textDirection: TextDirection.rtl,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    ColorManager.limeGreen,
                  ),
                ),
                const SizedBox(width: 24),

                Expanded(
                  child: Text(
                    message,
                    style: getRegularStyle(
                      fontSize: 16,
                      color: ColorManager.textWhite,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  static void hideLoadingDialog(BuildContext context) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    }
  }

  /// Red error snackbar. Pass [onRetry] to add an "إعادة المحاولة" action.
  static showSnackBarError(
    BuildContext context,
    String msg, {
    VoidCallback? onRetry,
  }) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
        duration: onRetry != null
            ? const Duration(seconds: 6)
            : const Duration(seconds: 4),
        action: onRetry == null
            ? null
            : SnackBarAction(
                label: "إعادة المحاولة",
                textColor: Colors.white,
                onPressed: onRetry,
              ),
      ),
    );
  }

  static showSnackBarSuccess(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  static showSnackBarWarning(BuildContext context, String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: Colors.orange,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
