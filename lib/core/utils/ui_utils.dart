import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';
import '../widgets/bottom_bar_inset.dart';

enum SnackKind { success, error, warning, info }

class UiUtils {
  static void showLoadingDialog(
    BuildContext context, {
    String message = "جاري إرسال كود التحقق...",
  }) {
    showDialog(
      context: context,
      useRootNavigator: true,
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
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    }
  }

  /// Floating snackbar used everywhere in the app.
  static void showSnackBar(
    BuildContext context,
    String message, {
    SnackKind kind = SnackKind.info,
    String? actionLabel,
    VoidCallback? onAction,
    Duration? duration,
  }) {
    final text = message.trim();
    if (text.isEmpty) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    final accent = switch (kind) {
      SnackKind.success => ColorManager.limeGreen,
      SnackKind.error => const Color(0xFFFF8A80),
      SnackKind.warning => const Color(0xFFFFCC80),
      SnackKind.info => const Color(0xFFB7E4C7),
    };
    final icon = switch (kind) {
      SnackKind.success => Icons.check_circle_rounded,
      SnackKind.error => Icons.error_rounded,
      SnackKind.warning => Icons.warning_rounded,
      SnackKind.info => Icons.info_rounded,
    };

    final safeBottom = MediaQuery.paddingOf(context).bottom;
    final bar = BottomBarInset.of(context);
    final clearedByPadding = bar > 0 && safeBottom >= bar;
    final bottom = (clearedByPadding ? safeBottom : safeBottom + bar) + 12.h;

    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          elevation: 0,
          backgroundColor: ColorManager.gradientDark,
          behavior: SnackBarBehavior.floating,
          dismissDirection: DismissDirection.horizontal,
          margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, bottom),
          padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 10.h),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16.r),
          ),
          duration: duration ??
              (onAction != null
                  ? const Duration(seconds: 6)
                  : kind == SnackKind.error
                      ? const Duration(seconds: 4)
                      : const Duration(seconds: 3)),
          content: Row(
            children: [
              Container(
                width: 28.w,
                height: 28.w,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.18),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: accent, size: 18.sp),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  text,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: getMediumStyle(fontSize: 13, color: Colors.white),
                ),
              ),
              if (actionLabel != null && onAction != null)
                TextButton(
                  onPressed: () {
                    messenger.hideCurrentSnackBar();
                    onAction();
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: ColorManager.limeGreen,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    actionLabel,
                    style: getBoldStyle(
                      fontSize: 13,
                      color: ColorManager.limeGreen,
                    ),
                  ),
                ),
            ],
          ),
        ),
      );
  }

  /// Error snackbar. Pass [onRetry] to add an "إعادة المحاولة" action.
  static void showSnackBarError(
    BuildContext context,
    String msg, {
    VoidCallback? onRetry,
    String actionLabel = 'إعادة المحاولة',
  }) {
    showSnackBar(
      context,
      msg,
      kind: SnackKind.error,
      actionLabel: onRetry == null ? null : actionLabel,
      onAction: onRetry,
    );
  }

  static void showSnackBarSuccess(BuildContext context, String msg) {
    showSnackBar(context, msg, kind: SnackKind.success);
  }

  static void showSnackBarWarning(BuildContext context, String msg) {
    showSnackBar(context, msg, kind: SnackKind.warning);
  }
}
