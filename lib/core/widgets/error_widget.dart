import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../resources/color_manager.dart';
import '../resources/styles_manager.dart';

/// Full-area error state with an optional retry button.
///
/// [onRetry] may be sync or async. While an async retry is running the button
/// shows a spinner and ignores further taps, so users can't spam requests.
class CustomErrorWidget extends StatefulWidget {
  final String title;
  final String message;
  final FutureOr<void> Function()? onRetry;
  final String buttonText;
  final IconData icon;

  const CustomErrorWidget({
    super.key,
    this.title = 'عذراً، حدث خطأ!',
    this.message = 'حدث خطأ غير متوقع، حاول مرة أخرى',
    this.onRetry,
    this.buttonText = 'إعادة المحاولة',
    this.icon = Icons.error_outline_rounded,
  });

  @override
  State<CustomErrorWidget> createState() => _CustomErrorWidgetState();
}

class _CustomErrorWidgetState extends State<CustomErrorWidget> {
  bool _retrying = false;

  Future<void> _handleRetry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    try {
      await widget.onRetry?.call();
    } catch (_) {
      // The caller is responsible for reporting its own errors.
    } finally {
      if (mounted) setState(() => _retrying = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final content = _buildContent();

        // Inside a list / sheet (unbounded height) just size to the content;
        // a nested scroll view there would throw.
        if (!constraints.hasBoundedHeight) return content;

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: content,
          ),
        );
      },
    );
  }

  Widget _buildContent() {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(24.w),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 90.w,
                height: 90.w,
                decoration: BoxDecoration(
                  color: ColorManager.error.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.icon,
                  size: 45.sp,
                  color: ColorManager.error,
                ),
              ),
              SizedBox(height: 24.h),
              Text(
                widget.title,
                style: getBoldStyle(
                  fontSize: 20,
                  color: ColorManager.gradientDark,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 12.h),
              Text(
                widget.message,
                style: getRegularStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ).copyWith(height: 1.6),
                textAlign: TextAlign.center,
              ),
              if (widget.onRetry != null) ...[
                SizedBox(height: 24.h),
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: ElevatedButton.icon(
                    onPressed: _retrying ? null : _handleRetry,
                    icon: _retrying
                        ? SizedBox(
                            width: 18.w,
                            height: 18.w,
                            child: const CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.refresh_rounded),
                    label: Text(
                      widget.buttonText,
                      style: getBoldStyle(fontSize: 15, color: Colors.white),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorManager.gradientDark,
                      disabledBackgroundColor: ColorManager.gradientDark
                          .withValues(alpha: 0.6),
                      foregroundColor: Colors.white,
                      disabledForegroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
